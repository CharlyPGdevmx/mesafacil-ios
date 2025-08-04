//
//  AuthManager.swift
//  apprest
//
//  Created by Charly PG on 02/07/25.
//
import Foundation
import AuthenticationServices
import UIKit

// MARK: - Context Provider
final class AuthSessionContextProvider: NSObject, ASWebAuthenticationPresentationContextProviding {
    private let window: UIWindow
    
    init(window: UIWindow) {
        self.window = window
    }
    
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        return window
    }
}

// MARK: - Auth Manager
final class AuthManager: ObservableObject {
    static let shared = AuthManager() 
    // MARK: - Published Properties
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var error: String?
    
    // MARK: - Private Constants
    private let clientId = "app123"
    private let redirectURI = "miapp://callback"
    private let baseURL = "http://127.0.0.1:8000/api/v1"
    
    // MARK: - Session Variables
    private var authSession: ASWebAuthenticationSession?
    private var contextProvider: AuthSessionContextProvider? // Referencia única
    
    // MARK: - OAuth Flow
    func startOAuthFlow() {
        isLoading = true
        error = nil
        
        guard let authURL = URL(string: "\(baseURL)/oauth/authorize?client_id=\(clientId)&redirect_uri=\(redirectURI)&response_type=code") else {
            error = "URL de autorización inválida"
            isLoading = false
            return
        }
        
        guard let window = UIApplication.shared.connectedScenes
            .filter({ $0.activationState == .foregroundActive })
            .compactMap({ $0 as? UIWindowScene })
            .first?.windows
            .first(where: { $0.isKeyWindow }) else {
                error = "No se pudo obtener la ventana principal"
                isLoading = false
                return
        }
        
        contextProvider = AuthSessionContextProvider(window: window)
        
        authSession = ASWebAuthenticationSession(
            url: authURL,
            callbackURLScheme: "miapp"
        ) { [weak self] callbackURL, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.error = "Error en autenticación: \(error.localizedDescription)"
                    return
                }
                
                guard let callbackURL = callbackURL,
                      let code = URLComponents(url: callbackURL, resolvingAgainstBaseURL: false)?
                        .queryItems?
                        .first(where: { $0.name == "code" })?
                        .value else {
                    self?.error = "Código de autorización no encontrado"
                    return
                }
                
                self?.exchangeCodeForToken(code: code)
            }
        }
        
        authSession?.presentationContextProvider = contextProvider
        authSession?.prefersEphemeralWebBrowserSession = true // Evita compartir cookies
        authSession?.start()
    }
    
    // MARK: - Token Handling
    private func exchangeCodeForToken(code: String) {
        isLoading = true
        
        guard let tokenURL = URL(string: "\(baseURL)/oauth/token") else {
            error = "URL de token inválida"
            isLoading = false
            return
        }
        
        var request = URLRequest(url: tokenURL)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        
        let body = [
            "grant_type": "authorization_code",
            "code": code,
            "redirect_uri": redirectURI,
            "client_id": clientId,
            "client_secret": "app-secret"
        ].map { "\($0.key)=\($0.value)" }.joined(separator: "&")
        
        request.httpBody = body.data(using: .utf8)
        
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                
                if let error = error {
                    self?.error = "Error en la red: \(error.localizedDescription)"
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    self?.error = "Respuesta inválida del servidor"
                    return
                }
                
                guard (200...299).contains(httpResponse.statusCode) else {
                    let errorMessage = try? JSONDecoder().decode(ApiError.self, from: data ?? Data()).message
                    self?.error = errorMessage ?? "Error HTTP \(httpResponse.statusCode)"
                    return
                }
                
                guard let data = data else {
                    self?.error = "Datos de token no recibidos"
                    return
                }
                
                do {
                    let response = try JSONDecoder().decode(TokenResponse.self, from: data)
                    self?.saveTokens(response)
                    self?.isAuthenticated = true
                } catch {
                    self?.error = "Error decodificando token: \(error.localizedDescription)"
                }
            }
        }.resume()
    }
    
    private func saveTokens(_ response: TokenResponse) {
        UserDefaults.standard.set(response.access_token, forKey: "accessToken")
        UserDefaults.standard.set(response.refresh_token, forKey: "refreshToken")
        
        if let expiresIn = response.expires_in {
            let expiryDate = Date().addingTimeInterval(TimeInterval(expiresIn))
            UserDefaults.standard.set(expiryDate, forKey: "tokenExpiryDate")
        }
    }
    
    func logout() {
        UserDefaults.standard.removeObject(forKey: "accessToken")
        UserDefaults.standard.removeObject(forKey: "refreshToken")
        UserDefaults.standard.removeObject(forKey: "tokenExpiryDate")
        isAuthenticated = false
    }
    
    // MARK: - Token Validation
    var isValidToken: Bool {
        guard let expiryDate = UserDefaults.standard.object(forKey: "tokenExpiryDate") as? Date else {
            return false
        }
        return expiryDate > Date()
    }
    
    // MARK: - Authenticated Requests
    func authenticatedRequest<T: Decodable>(
         endpoint: String,
         method: String = "GET",
         body: Data? = nil
     ) async throws -> T {
         guard let token = UserDefaults.standard.string(forKey: "accessToken") else {
             throw APIError.unauthenticated
         }
         
         guard let url = URL(string: "\(baseURL)/\(endpoint)") else {
             throw APIError.invalidURL
         }
         
         var request = URLRequest(url: url)
         request.httpMethod = method
         request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
         request.setValue("application/json", forHTTPHeaderField: "Content-Type")
         
         if let body = body {
             request.httpBody = body
         }
         
         let (data, response) = try await URLSession.shared.data(for: request)
         
         guard let httpResponse = response as? HTTPURLResponse else {
             throw APIError.invalidResponse
         }
         
         guard (200...299).contains(httpResponse.statusCode) else {
             let errorResponse = try? JSONDecoder().decode(APIErrorResponse.self, from: data)
             throw APIError.serverError(message: errorResponse?.message ?? "Error desconocido")
         }
         
         return try JSONDecoder().decode(T.self, from: data)
     }
 }

 struct APIErrorResponse: Decodable {
     let message: String
 }

 enum APIError: Error {
     case unauthenticated
     case invalidURL
     case invalidResponse
     case serverError(message: String)
 }

// MARK: - Data Models
struct TokenResponse: Decodable {
    let access_token: String
    let refresh_token: String
    let expires_in: Int?
    let token_type: String
}

struct ApiError: Decodable {
    let code: String?
    let message: String?
}

// MARK: - Auth Errors
enum AuthError: LocalizedError {
    case unauthenticated
    case tokenExpired
    case invalidURL
    case invalidResponse
    case serverError(code: Int, message: String)
    
    var errorDescription: String? {
        switch self {
        case .unauthenticated: return "No autenticado"
        case .tokenExpired: return "Token expirado"
        case .invalidURL: return "URL inválida"
        case .invalidResponse: return "Respuesta inválida"
        case .serverError(let code, let message): return "Error \(code): \(message)"
        }
    }
}
