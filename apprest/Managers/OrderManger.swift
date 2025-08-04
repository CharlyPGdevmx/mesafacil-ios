//
//  OrderManger.swift
//  apprest
//
//  Created by Charly PG on 03/08/25.
//

import Foundation

class OrderManager: ObservableObject {
    @Published var cart: [CartItem] = []
    @Published var currentOrder: Order?
    @Published var isLoading = false
    
    struct CartItem: Identifiable {
        let id = UUID()
        let product: Product
        var quantity: Int
        var specialRequest: String?
    }
    
    // Añadir al carrito con manejo de errores
    func addToCart(product: Product, quantity: Int, specialRequest: String? = nil) {
        if let index = cart.firstIndex(where: { $0.product.id == product.id }) {
            cart[index].quantity += quantity
            cart[index].specialRequest = specialRequest ?? cart[index].specialRequest
        } else {
            cart.append(CartItem(product: product, quantity: quantity, specialRequest: specialRequest))
        }
    }
    
    // Eliminar por índice (para usar con onDelete)
    func removeFromCart(at indexSet: IndexSet) {
        cart.remove(atOffsets: indexSet)
    }
    
    // Eliminar por producto ID
    func removeFromCart(productId: Int) {
        cart.removeAll { $0.product.id == productId }
    }
    
    // Enviar pedido
    func submitOrder() async throws -> Order {
        guard !cart.isEmpty else {
            throw OrderError.emptyCart
        }
        
        isLoading = true
        defer { isLoading = false }
        
        let orderItems = cart.map { item in
            [
                "productoId": item.product.id,
                "cantidad": item.quantity,
                "precioUnitario": Double(item.product.precio) ?? 0.0,
                "nota": item.specialRequest ?? ""
            ]
        }
        
        let orderData: [String: Any] = [
            "items": orderItems,
            "sucursalId": 1,
            "modalidadPedidoId": 1
        ]
        
        let jsonData = try JSONSerialization.data(withJSONObject: orderData)
        
        do {
            let response: OrderResponse = try await AuthManager.shared.authenticatedRequest(
                endpoint: "pedidos",
                method: "POST",
                body: jsonData
            )
            
            currentOrder = response.data
            cart.removeAll()
            return response.data
        } catch {
            throw error
        }
    }
    
    // Calcular total
    var total: Double {
        cart.reduce(0) { result, item in
            result + (Double(item.product.precio) ?? 0.0) * Double(item.quantity)
        }
    }
    
    // Errores personalizados
    enum OrderError: Error {
        case emptyCart
        case invalidData
    }
}
