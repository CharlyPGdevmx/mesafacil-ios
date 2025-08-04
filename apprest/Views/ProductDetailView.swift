//
//  ProductDetailView.swift
//  apprest
//
//  Created by Charly PG on 03/08/25.
//
import SwiftUI

struct ProductDetailView: View {
    let product: Product
    @State private var quantity = 1
    @State private var specialRequest = ""
    @EnvironmentObject var orderManager: OrderManager
    @Environment(\.dismiss) var dismiss
    
    var totalPrice: Double {
        (Double(product.precio) ?? 0) * Double(quantity)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Imagen del producto
                AsyncImage(url: URL(string: product.imagen_principal.url_imagen)) { phase in
                    if let image = phase.image {
                        image
                            .resizable()
                            .scaledToFit()
                    } else if phase.error != nil {
                        Image(systemName: "photo")
                            .resizable()
                            .scaledToFit()
                            .foregroundColor(.gray)
                    } else {
                        ProgressView()
                    }
                }
                .frame(height: 200)
                .cornerRadius(10)
                
                // Información del producto
                VStack(alignment: .leading, spacing: 8) {
                    Text(product.nombre)
                        .font(.title.bold())
                    
                    Text(product.descripcion)
                        .font(.body)
                        .foregroundColor(.secondary)
                    
                    Text("$\(product.precio)")
                        .font(.title2)
                        .foregroundColor(.orange)
                }
                
                // Selector de cantidad
                Stepper("Cantidad: \(quantity)", value: $quantity, in: 1...10)
                    .padding(.vertical)
                
                // Notas especiales
                TextField("Notas especiales (opcional)", text: $specialRequest)
                    .textFieldStyle(.roundedBorder)
                
                // Total y botón
                VStack(spacing: 16) {
                    HStack {
                        Text("Total:")
                            .font(.headline)
                        Spacer()
                        Text("$\(totalPrice, specifier: "%.2f")")
                            .font(.title2.bold())
                            .foregroundColor(.orange)
                    }
                    
                    Button(action: addToCart) {
                        Text("Agregar al carrito")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
                .padding(.top)
            }
            .padding()
        }
        .navigationTitle("Detalle")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func addToCart() {
        orderManager.addToCart(
            product: product,
            quantity: quantity,
            specialRequest: specialRequest.isEmpty ? nil : specialRequest
        )
        dismiss()
    }
}

struct ProductDetailView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            ProductDetailView(product: Product(
                id: 1,
                categoria_id: 1,
                sucursal_id: 1,
                nombre: "Pizza Pepperoni",
                descripcion: "Deliciosa pizza con pepperoni y queso mozzarella",
                precio: "12.99",
                imagen_principal: ProductImage(
                    url_imagen: "https://example.com/pizza.jpg",
                    descripcion: "Pizza pepperoni"
                ),
                created_at: "",
                updated_at: ""
            ))
            .environmentObject(OrderManager())
        }
    }
}
