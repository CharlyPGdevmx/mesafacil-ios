//
//  RegisterView.swift
//  apprest
//
//  Created by Charly PG on 25/06/25.
//

import SwiftUI

// Estructura para los datos de registro con todos los campos solicitados
struct RegistrationData: Codable {
    let email: String
    let nombre: String
    let apellido: String
    let password: String
    let password_confirmation: String
    let telefono: String
    let direccion: Direccion
    
    struct Direccion: Codable {
        let calle_linea_1: String
        let calle_linea_2: String
        let ciudad: String
        let estado_provincia: String
        let codigo_postal: String
    }
}

// Respuesta de la API, estructura
struct ApiResponse: Codable {
    let message: String?
    let errors: [String: [String]]? // For validation errors
    let success: Bool? // Added success field based on Laravel controller
    let two_factor_required: Bool? // Added for 2FA requirement
    let email_sent: Bool? // Added for email sent status
    let code: Int? // Added for status code from API
}

struct RegisterView: View {
    @State private var email = ""
    @State private var nombre = ""
    @State private var apellido = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var telefono = ""
    @State private var calleLinea1 = ""
    @State private var calleLinea2 = ""
    @State private var ciudad = ""
    @State private var estadoProvincia = ""
    @State private var codigoPostal = ""
    
    @State private var showingAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @State private var isLoading = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                VStack {
                    Image(uiImage: UIImage(named: "MFlogo")!)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 150, height: 150)
                        .padding(.top, 20)
                    
                    Text("Registro de usuario")
                        .font(.largeTitle)
                        .fontWeight(.regular)
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)
                        .padding(.top, 10)
                }
            }
            Form {
                Section(header: Text("Información Personal")) {
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("Nombre", text: $nombre)
                    TextField("Apellido", text: $apellido)
                    TextField("Teléfono", text: $telefono)
                        .keyboardType(.phonePad)
                    SecureField("Contraseña", text: $password)
                    SecureField("Confirmar contraseña", text: $confirmPassword)
                }
                
                Section(header: Text("Dirección")) {
                    TextField("Calle Línea 1", text: $calleLinea1)
                    TextField("Calle Línea 2", text: $calleLinea2)
                    TextField("Ciudad", text: $ciudad)
                    TextField("Estado/Provincia", text: $estadoProvincia)
                    TextField("Código Postal", text: $codigoPostal)
                        .keyboardType(.numberPad)
                }
                
                Section {
                    Button(action: {
                        register()
                    }) {
                        if isLoading {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("Registrarse")
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .disabled(!formIsValid || isLoading)
                    .padding()
                    .background(formIsValid && !isLoading ? Color(red: 0.843, green: 0.553, blue: 0.086) : Color.gray)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                    .listRowInsets(EdgeInsets())
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
            .alert(alertTitle, isPresented: $showingAlert) {
                Button("OK", role: .cancel) {
                    if alertTitle == "Éxito" {
                        dismiss()
                    }
                }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private var formIsValid: Bool {
        !email.isEmpty && !nombre.isEmpty && !apellido.isEmpty &&
        !password.isEmpty && !confirmPassword.isEmpty &&
        !telefono.isEmpty && !calleLinea1.isEmpty &&
        !ciudad.isEmpty && !estadoProvincia.isEmpty &&
        !codigoPostal.isEmpty
    }
    
    private func register() {
        // Validaciones previas
        guard isValidName(nombre) else {
            showAlert(title: "Error", message: "El nombre solo puede contener letras y espacios (max 50 caracteres)")
            return
        }
        
        guard isValidName(apellido) else {
            showAlert(title: "Error", message: "El apellido solo puede contener letras y espacios (max 50 caracteres)")
            return
        }
        
        guard isValidEmail(email) else {
            showAlert(title: "Error", message: "Por favor ingresa un email válido")
            return
        }
        
        guard password == confirmPassword else {
            showAlert(title: "Error", message: "Las contraseñas no coinciden")
            return
        }
        
        guard isValidPassword(password) else {
            showAlert(title: "Error", message: "La contraseña debe tener al menos 8 caracteres, incluyendo mayúsculas, minúsculas y números")
            return
        }
        
        guard isValidPhone(telefono) else {
            showAlert(title: "Error", message: "Por favor ingresa un número de teléfono válido")
            return
        }
        
        guard isValidPostalCode(codigoPostal) else {
            showAlert(title: "Error", message: "Por favor ingresa un código postal válido")
            return
        }
        
        isLoading = true
        
        // Crear el objeto de dirección
        let direccion = RegistrationData.Direccion(
            calle_linea_1: calleLinea1,
            calle_linea_2: calleLinea2,
            ciudad: ciudad,
            estado_provincia: estadoProvincia,
            codigo_postal: codigoPostal
        )
        
        // Crear los datos de registro
        let registrationData = RegistrationData(
            email: email,
            nombre: nombre,
            apellido: apellido,
            password: password,
            password_confirmation: confirmPassword,
            telefono: telefono,
            direccion: direccion
        )
        
        // Simulate API call delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.isLoading = false
            
            // --- Local Simulation Logic ---
            if self.email.contains("error") { // Example of simulating an error from the server
                self.showAlert(title: "Error de validación", message: "Este correo electrónico ya está registrado.")
            } else {
                self.showAlert(title: "Éxito", message: "Registro completado con éxito. Se ha enviado un correo de verificación.")
                print("Datos enviados: \(registrationData)")
            }
            // --- End Local Simulation Logic ---
        }
    }
    
    private func showAlert(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showingAlert = true
    }
    
    // Función para validar nombre y apellido
    private func isValidName(_ name: String) -> Bool {
        let nameRegex = "^[a-zA-Z\\s]{1,50}$"
        let namePredicate = NSPredicate(format:"SELF MATCHES %@", nameRegex)
        return namePredicate.evaluate(with: name)
    }
    
    // Función para validar email
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,255}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }
    
    // Función para validar contraseña
    private func isValidPassword(_ password: String) -> Bool {
        // Mínimo 8 caracteres, al menos una mayúscula, una minúscula y un número
        let passwordRegex = "^(?=.*[A-Z])(?=.*[a-z])(?=.*\\d).{8,}$"
        let passwordPredicate = NSPredicate(format:"SELF MATCHES %@", passwordRegex)
        return passwordPredicate.evaluate(with: password)
    }
    
    // Función para validar teléfono
    private func isValidPhone(_ phone: String) -> Bool {
        let phoneRegex = "^[0-9]{10,15}$"
        let phonePredicate = NSPredicate(format:"SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: phone)
    }
    
    // Función para validar código postal
    private func isValidPostalCode(_ postalCode: String) -> Bool {
        let postalRegex = "^[0-9]{5}$"
        let postalPredicate = NSPredicate(format:"SELF MATCHES %@", postalRegex)
        return postalPredicate.evaluate(with: postalCode)
    }
}

struct RegisterView_Previews: PreviewProvider {
    static var previews: some View {
        RegisterView()
    }
}
