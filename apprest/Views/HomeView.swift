//
//  HomeView.swift
//  apprest
//
//  Created by Charly PG on 01/07/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var products: [Product] = []
    @State private var categories: [Category] = []
    @State private var isLoading = false
    @State private var error: String?
    
    var popularProducts: [Product] {
        Array(products.prefix(4))
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading) {
                    // Header con ubicación
                    HStack {
                        Image(systemName: "location")
                        Text("Torreón, Coahuila")
                        Spacer()
                    }
                    .padding()
                    
                    // Barra de búsqueda
                    HStack {
                        Image(systemName: "magnifyingglass")
                        TextField("Busca tu comida", text: .constant(""))
                            .textFieldStyle(.roundedBorder)
                    }
                    .padding(.horizontal)
                    
                    // Categorías
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(categories) { category in
                                CategoryCard(category: category)
                            }
                        }
                        .padding()
                    }
                    
                    // Productos populares
                    Text("Platillos Populares")
                        .font(.title2)
                        .bold()
                        .padding(.horizontal)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(popularProducts) { product in
                                NavigationLink {
                                    ProductDetailView(product: product)
                                } label: {
                                    ProductCard(product: product)
                                }
                            }
                        }
                        .padding()
                    }
                    
                    Spacer()
                }
            }
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cerrar sesión") {
                        authManager.logout()
                    }
                }
            }
            .task {
                await loadData()
            }
            .alert("Error", isPresented: .constant(error != nil)) {
                Button("OK") { error = nil }
            } message: {
                Text(error ?? "")
            }
        }
    }
    
    private func loadData() async {
        isLoading = true
        do {
            // Cambiamos la llamada para usar el nuevo método
            let productsResponse: ProductListResponse = try await authManager.authenticatedRequest(
                endpoint: "products",
                method: "GET"
            )
            
            let categoriesResponse: CategoryListResponse = try await authManager.authenticatedRequest(
                endpoint: "categories",
                method: "GET"
            )
            
            self.products = productsResponse.data
            self.categories = categoriesResponse.data
        } catch {
            self.error = error.localizedDescription
        }
        isLoading = false
    }
}

struct CategoryCard: View {
    let category: Category
    
    var body: some View {
        VStack {
            Image(systemName: "tag.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .foregroundColor(.orange)
            Text(category.nombre)
                .font(.caption)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct ProductCard: View {
    let product: Product
    
    var body: some View {
        VStack(alignment: .leading) {
            AsyncImage(url: URL(string: product.imagen_principal.url_imagen)) { image in
                image.resizable()
            } placeholder: {
                Color.gray
            }
            .frame(width: 150, height: 100)
            .cornerRadius(10)
            
            Text(product.nombre)
                .font(.headline)
            
            Text("$\(product.precio)")
                .font(.subheadline)
                .foregroundColor(.orange)
        }
        .frame(width: 150)
    }
}


