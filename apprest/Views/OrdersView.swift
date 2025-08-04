//
//  OrdersView.swift
//  apprest
//
//  Created by Charly PG on 03/08/25.
//
import SwiftUI

struct OrdersView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var orders: [Order] = []
    @State private var isLoading = false
    @State private var errorMessage: String? // Cambiado de error a errorMessage
    
    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    ProgressView()
                } else if orders.isEmpty {
                    emptyOrdersView
                } else {
                    ordersListView
                }
            }
            .navigationTitle("Mis Pedidos")
            .task {
                await loadOrders()
            }
            .alert("Error", isPresented: .constant(errorMessage != nil)) {
                Button("OK") { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "Error desconocido")
            }
        }
    }
    
    private var emptyOrdersView: some View {
        VStack(spacing: 20) {
            Image(systemName: "list.bullet.rectangle.portrait")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.3))
            Text("No tienes pedidos recientes")
                .font(.title2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var ordersListView: some View {
        List {
            ForEach(orders) { order in
                NavigationLink {
                    OrderDetailView(orderId: order.id)
                        .environmentObject(authManager)
                } label: {
                    OrderRow(order: order)
                }
            }
        }
        .refreshable {
            await loadOrders()
        }
    }
    
    private func loadOrders() async {
        isLoading = true
        do {
            let response: OrderListResponse = try await authManager.authenticatedRequest(
                endpoint: "pedidos",
                method: "GET"
            )
            orders = response.data
        } catch {
            errorMessage = error.localizedDescription // Asignamos el mensaje de error
        }
        isLoading = false
    }
}

struct OrderRow: View {
    let order: Order
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Pedido #\(order.id)")
                    .font(.headline)
                Spacer()
                Text(order.estadoPedido)
                    .foregroundColor(orderStatusColor)
            }
            
            Text(formattedDate(order.createdAt))
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack {
                Text(order.modalidad.capitalized)
                Spacer()
                Text("$\(order.totalPedido, specifier: "%.2f")")
                    .font(.headline)
            }
        }
        .padding(.vertical, 8)
    }
    
    private var orderStatusColor: Color {
        switch order.estadoPedido.lowercased() {
        case "pendiente": return .orange
        case "completado": return .green
        case "cancelado": return .red
        default: return .primary
        }
    }
    
    private func formattedDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        guard let date = formatter.date(from: dateString) else { return dateString }
        
        let displayFormatter = DateFormatter()
        displayFormatter.dateStyle = .medium
        displayFormatter.timeStyle = .short
        return displayFormatter.string(from: date)
    }
}

struct OrderDetailView: View {
    let orderId: Int
    @EnvironmentObject var authManager: AuthManager
    @State private var orderDetails: OrderDetail?
    @State private var isLoading = false
    @State private var errorMessage: String? // Cambiado de error a errorMessage
    
    var body: some View {
        Group {
            if isLoading {
                ProgressView()
            } else if let order = orderDetails {
                orderDetailView(order: order)
            } else {
                Text("No se encontraron detalles del pedido")
            }
        }
        .navigationTitle("Detalle del Pedido")
        .task {
            await loadOrderDetails()
        }
        .alert("Error", isPresented: .constant(errorMessage != nil)) {
            Button("OK") { errorMessage = nil }
        } message: {
            Text(errorMessage ?? "Error desconocido")
        }
    }
    
    private func orderDetailView(order: OrderDetail) -> some View {
        List {
            Section("Información del Pedido") {
                HStack {
                    Text("Estado")
                    Spacer()
                    Text(order.estadoPedido)
                        .foregroundColor(orderStatusColor(for: order.estadoPedido))
                }
                
                HStack {
                    Text("Fecha")
                    Spacer()
                    Text(formattedDate(order.createdAt))
                }
                
                HStack {
                    Text("Total")
                    Spacer()
                    Text("$\(order.totalPedido, specifier: "%.2f")")
                        .font(.headline)
                }
            }
            
            Section("Productos") {
                ForEach(order.items, id: \.productoId) { item in
                    HStack {
                        Text("\(item.cantidad)x")
                        Text("Producto #\(item.productoId)")
                        Spacer()
                        Text("$\(item.precioUnitario * Double(item.cantidad), specifier: "%.2f")")
                    }
                }
            }
        }
    }
    
    private func loadOrderDetails() async {
        isLoading = true
        do {
            orderDetails = try await authManager.authenticatedRequest(
                endpoint: "pedidos/\(orderId)",
                method: "GET"
            )
        } catch {
            errorMessage = error.localizedDescription // Asignamos el mensaje de error
        }
        isLoading = false
    }
    
    private func orderStatusColor(for status: String) -> Color {
        switch status.lowercased() {
        case "pendiente": return .orange
        case "completado": return .green
        case "cancelado": return .red
        default: return .primary
        }
    }
    
    private func formattedDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        guard let date = formatter.date(from: dateString) else { return dateString }
        
        let displayFormatter = DateFormatter()
        displayFormatter.dateStyle = .medium
        displayFormatter.timeStyle = .short
        return displayFormatter.string(from: date)
    }
}

struct OrdersView_Previews: PreviewProvider {
    static var previews: some View {
        let authManager = AuthManager()
        authManager.isAuthenticated = true
        
        return OrdersView()
            .environmentObject(authManager)
    }
}
