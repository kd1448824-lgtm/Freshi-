//
//  RecipeAPIManager.swift
//  Freshi フレッシ
//
//  Created by KHIT SU LWIN on 2026/08/01.
//

import Foundation

class RecipeAPIManager {
    static let shared = RecipeAPIManager()
    private init() {}
    
    // Local Testing အတွက် (Server တက်နေသည့် IP Address ထည့်ရန်)
    private let serverURLString = "https://my-freshi-backend-server.onrender.com/api/generate-recipe"
    
    func generateRecipe(from foodItems: [FoodItem], servings: Int = 2, completion: @escaping (Result<RecipeResponseData, Error>) -> Void) {
        guard let url = URL(string: serverURLString) else {
            completion(.failure(NSError(domain: "InvalidURL", code: 400)))
            return
        }
        
        let requestItems = foodItems.map { RecipeRequestItem(from: $0) }
        let payload = RecipeRequestPayload(items: requestItems, servings: servings)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONEncoder().encode(payload)
        } catch {
            completion(.failure(error))
            return
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "NoData", code: 500)))
                }
                return
            }
            
            do {
                let recipe = try JSONDecoder().decode(RecipeResponseData.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(recipe))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }.resume()
    }
}
