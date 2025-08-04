//
//  CartView.swift
//  apprest
//
//  Created by Charly PG on 03/08/25.
//

import SwiftUI

struct CartView: View {
    @EnvironmentObject var orderManager: OrderManager
    @State private var showingCheckout = false
    
    var body: some View {
        NavigationStack {
            Group {
                if orderManager.cart.isEmpty {
                    emptyCartView
                } else {
                    cartListView
                }
            }
            .navigationTitle("Tu Carrito")
            .toolbar {
                if !orderManager.cart.isEmpty {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        checkoutButton
                    }
                }
            }
            .sheet(isPresented: $showingCheckout) {
                CheckoutView()
                    .environmentObject(orderManager)
            }
        }
    }
    
    private var emptyCartView: some View {
        VStack(spacing: 20) {
            Image(systemName: "cart.fill")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.3))
            Text("Tu carrito está vacío")
                .font(.title2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var cartListView: some View {
        List {
            ForEach($orderManager.cart) { $item in
                CartItemRow(item: $item)
            }
            .onDelete { indices in
                orderManager.cart.remove(atOffsets: indices)
            }
            
            Section {
                HStack {
                    Text("Total:")
                        .font(.headline)
                    Spacer()
                    Text("$\(orderManager.total, specifier: "%.2f")")
                        .font(.title3.bold())
                        .foregroundColor(.orange)
                }
            }
        }
    }
    
    private var checkoutButton: some View {
        Button {
            showingCheckout = true
        } label: {
            Label("Pagar", systemImage: "creditcard")
        }
    }
}

struct CartItemRow: View {
    @Binding var item: OrderManager.CartItem
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.product.nombre)
                    .font(.headline)
                
                Text("\(item.quantity) × $\(item.product.precio)")
                    .foregroundColor(.secondary)
                    .font(.subheadline)
                
                if let request = item.specialRequest, !request.isEmpty {
                    Text("Notas: \(request)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            
            Spacer()
            
            Text("$\(Double(item.product.precio)! * Double(item.quantity), specifier: "%.2f")")
                .fontWeight(.medium)
        }
        .padding(.vertical, 8)
    }
}

struct CartView_Previews: PreviewProvider {
    static var previews: some View {
        let manager = OrderManager()
        // Añadir productos de prueba al carrito
        manager.cart = [
            OrderManager.CartItem(
                product: Product(
                    id: 1,
                    categoria_id: 1,
                    sucursal_id: 1,
                    nombre: "Pizza Pepperoni",
                    descripcion: "Deliciosa pizza",
                    precio: "12.99",
                    imagen_principal: ProductImage(url_imagen: "", descripcion: ""),
                    created_at: "",
                    updated_at: ""
                ),
                quantity: 2,
                specialRequest: "Sin cebolla"
            )
        ]
        
        return NavigationStack {
            CartView()
                .environmentObject(manager)
        }
    }
}
