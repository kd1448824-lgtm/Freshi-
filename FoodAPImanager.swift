//
//  FoodAPImanager.swift
//  Freshi フレッシ
//
//  Created by KHIT SU LWIN on 2026/07/02.
//
import Foundation

class FoodAPIManager {
    static let shared = FoodAPIManager() // Singleton standard
    private init() {}
    
    func fetchProductName(from barcode: String, completion: @escaping (String?) -> Void) {
        let urlString = "https://world.openfoodfacts.org/api/v0/product/\(barcode).json"
        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }
        
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, error == nil else {
                completion(nil)
                return
            }
            do {
                let decodedData = try JSONDecoder().decode(ProductResponse.self, from: data)
                DispatchQueue.main.async {
                    completion(decodedData.product?.productName)
                }
            } catch {
                completion(nil)
            }
        }.resume()
    }
}
