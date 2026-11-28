//
//  ProductResponse.swift
//  Freshi フレッシ
//
//  Created by KHIT SU LWIN on 2026/07/02.
//

import Foundation

// API Result Wrapper
struct ProductResponse: Codable {
    let product: ProductDetails?
    let status: Int?
}

// Product Information
struct ProductDetails: Codable {
    let productName: String?
    
    enum CodingKeys: String, CodingKey {
        case productName = "product_name" // API returns product_name
    }
}
