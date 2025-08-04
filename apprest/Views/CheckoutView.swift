//
//  CheckoutView.swift
//  apprest
//
//  Created by Charly PG on 03/08/25.
//

import SwiftUI

struct CheckoutView: View {
    @EnvironmentObject var orderManager: OrderManager
    @Environment(\.dismiss) var dismiss
    @State private var deliveryAddress = ""
    @State private var paymentMethod = "Efectivo"
    @State private var showingConfirmation = false
    
    var body: some View {
        NavigationStack {
            Form {
                deliverySection
                paymentSection
                orderSummarySection
            }
            .navigationTitle("Finalizar Compra")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
            .alert("Pedido Confirmado", isPresented: $showingConfirmation) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Tu pedido ha sido procesado con éxito")
            }
        }
    }
    
    private var deliverySection: some View {
        Section("Dirección de Entrega") {
            TextField("Calle y número", text: $deliveryAddress)
            TextField("Colonia", text: .constant(""))
            TextField("Referencias", text: .constant(""))
        }
    }
    
    private var paymentSection: some View {
        Section("Método de Pago") {
            Picker("Seleccione", selection: $paymentMethod) {
                Text("Efectivo").tag("Efectivo")
                Text("Tarjeta").tag("Tarjeta")
            }
            .pickerStyle(.segmented)
        }
    }
    
    private var orderSummarySection: some View {
        Section {
            ForEach(orderManager.cart) { item in
                HStack {
                    Text(item.product.nombre)
                    Spacer()
                    Text("\(item.quantity) × $\(item.product.precio)")
                }
            }
            
            HStack {
                Text("Total")
                Spacer()
                Text("$\(orderManager.total, specifier: "%.2f")")
                    .font(.headline)
            }
            
            Button(action: submitOrder) {
                if orderManager.isLoading {
                    ProgressView()
                } else {
                    Text("Confirmar Pedido")
                }
            }
            .disabled(orderManager.isLoading)
        }
    }
    
    private func submitOrder() {
        Task {
            do {
                _ = try await orderManager.submitOrder()
                showingConfirmation = true
            } catch {
                print("Error al enviar pedido: \(error)")
            }
        }
    }
}
