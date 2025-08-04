//
//  Main.swift
//  apprest
//
//  Created by Charly PG on 03/08/25.
//
import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var orderManager: OrderManager
    
    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Inicio", systemImage: "house")
                }
            
            CartView()
                .badge(orderManager.cart.count)
                .tabItem {
                    Label("Carrito", systemImage: "cart")
                }
            
            OrdersView()
                .tabItem {
                    Label("Pedidos", systemImage: "list.bullet")
                }
        }
    }
}

struct MainTabView_Previews: PreviewProvider {
    static var previews: some View {
        MainTabView()
            .environmentObject(OrderManager())
    }
}
