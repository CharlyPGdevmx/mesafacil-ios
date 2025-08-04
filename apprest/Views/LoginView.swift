//
//  LoginView.swift
//  apprest
//
//  Created by Charly PG on 25/06/25.
//
import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var isShowingRegister = false
    
    var body: some View {
        NavigationStack {
            VStack {
                Image(uiImage: UIImage(named: "MFlogo")!)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 150, height: 150)
                    .padding(.top, 20)
                
                Text("Inicio de sesión")
                    .font(.largeTitle)
                    .fontWeight(.regular)
                    .foregroundColor(.black)
                    .multilineTextAlignment(.center)
                    .padding(.top, 10)
                
                if authManager.isLoading {
                    ProgressView()
                        .padding()
                } else {
                    VStack(spacing: 20) {
                        // Botón de SSO
                        Button(action: {
                            authManager.startOAuthFlow()
                        }) {
                            Text("Iniciar sesión con SSO")
                                .frame(maxWidth: .infinity)
                        }
                        .padding()
                        .background(Color(red: 0.843, green: 0.553, blue: 0.086))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                        
                        // Botón de Registro
                        Button(action: {
                            isShowingRegister = true
                        }) {
                            Text("Registrarse")
                                .frame(maxWidth: .infinity)
                        }
                        .padding()
                        .background(Color.gray.opacity(0.2))
                        .foregroundColor(Color(red: 0.843, green: 0.553, blue: 0.086))
                        .cornerRadius(10)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color(red: 0.843, green: 0.553, blue: 0.086), lineWidth: 1)
                        )
                    }
                    .padding(.horizontal)
                }
                
                if let error = authManager.error {
                    Text(error)
                        .foregroundColor(.red)
                        .padding()
                }
                
                Spacer()
            }
            .sheet(isPresented: $isShowingRegister) {
                RegisterView()
                    .environmentObject(authManager)
            }
        }
    }
}
