//
//  mesafacil.swift
//  apprest
//
//  Created by Charly PG on 25/06/25.
//
import SwiftUI
@main
struct mesafacil: App {
    @StateObject var authManager = AuthManager()
    @StateObject var orderManager = OrderManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
                .environmentObject(orderManager)
        }
    }
}
