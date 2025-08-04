//
//  PasswordRecoveryView.swift
//  apprest
//
//  Created by Charly PG on 25/06/25.
//


import SwiftUI
struct PasswordRecoveryView: View {
    @State private var email = ""
    @State private var showingAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Correo electrónico", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
                
                Section {
                    Button("Enviar enlace de recuperación") {
                        sendRecoveryLink()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color(red: 0.843, green: 0.553, blue: 0.086))
                    .disabled(email.isEmpty)
                }
            }
            .navigationTitle("Recuperación de contraseña")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
            .alert(alertTitle, isPresented: $showingAlert) {
                Button("OK", role: .cancel) {
                    if alertTitle == "Enlace enviado" {
                        dismiss()
                    }
                }
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func sendRecoveryLink() {
        guard isValidEmail(email) else {
            alertTitle = "Error"
            alertMessage = "Por favor ingresa un email válido"
            showingAlert = true
            return
        }
        
        // Aquí iría la llamada al endpoint de recuperación de contraseña
        alertTitle = "Enlace enviado"
        alertMessage = "Hemos enviado un enlace de recuperación a \(email). Por favor revisa tu correo electrónico."
        showingAlert = true
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }
}
