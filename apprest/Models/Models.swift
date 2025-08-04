//
//  Models.swift
//  apprest
//
//  Created by Charly PG on 03/08/25.
//

import Foundation

struct Product: Codable, Identifiable {
    let id: Int
    let categoria_id: Int
    let sucursal_id: Int
    let nombre: String
    let descripcion: String
    let precio: String
    let imagen_principal: ProductImage
    let created_at: String
    let updated_at: String
}

struct ProductImage: Codable {
    let url_imagen: String
    let descripcion: String
}

struct ProductListResponse: Codable {
    let code: String
    let status: String
    let message: String
    let data: [Product]
}

struct Category: Codable, Identifiable {
    let id: Int
    let nombre: String
    let descripcion: String?
    let created_at: String
    let updated_at: String
}

struct CategoryListResponse: Codable {
    let code: String
    let status: String
    let message: String
    let data: [Category]
}

struct Branch: Codable, Identifiable {
    let id: Int
    let nombre: String
    let direccion: String
    let ciudad: String
    let telefono: String
    let created_at: String
    let updated_at: String
}

struct BranchListResponse: Codable {
    let code: String
    let status: String
    let message: String
    let data: [Branch]
}
struct Order: Codable, Identifiable {
    let id: Int
    let estadoPedido: String
    let modalidad: String
    let totalPedido: Double
    let createdAt: String
}

struct OrderListResponse: Codable {
    let code: String
    let status: String
    let message: String
    let data: [Order]
}

struct OrderDetail: Codable {
    let id: Int
    let sucursalId: Int
    let clientefd: Int
    let estadoPedido: String
    let modalidad: String
    let totalPedido: Double
    let items: [OrderItem]
    let createdAt: String
}

struct OrderItem: Codable {
    let productoId: Int
    let cantidad: Int
    let precioUnitario: Double
    let nota: String?
}

struct OrderResponse: Codable {
    let code: String
    let status: String
    let message: String
    let data: Order
}
