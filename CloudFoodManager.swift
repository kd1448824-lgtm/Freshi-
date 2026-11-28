//
//  CloudFoodManager.swift
//  Freshi フレッシ
//
//  Created by KHIT SU LWIN on 2026/07/03.
//
import FirebaseFirestore
import FirebaseAuth

class CloudFoodManager {
    static let shared = CloudFoodManager()
    
    private let db = Firestore.firestore()
    
    private var userId: String? {
        Auth.auth().currentUser?.uid
    }
    
    func addFoodItem(_ item: FoodItem) {
        guard let userId = userId else { return }
        
        do {
            try db.collection("users")
                .document(userId)
                .collection("foodItems")
                .document(item.id.uuidString)
                .setData(from: item)
        } catch {
            print("Error saving: \(error)")
        }
    }
}
