//
//  ViewModel.swift
//  Freshi フレッシ
//
//  Created by KHIT SU LWIN on 2026/07/03.
//

import Foundation
import FirebaseFirestore
import Combine
import FirebaseAuth

class FoodViewModel: ObservableObject {
    
    @Published var items: [FoodItem] = []
    
    private let db = Firestore.firestore()
    
    private var userId: String? {
        Auth.auth().currentUser?.uid
    }
    
    // 🔄 LOAD DATA FROM CLOUD (PUT HERE)
    func fetchFoodItems() {
        guard let userId = userId else { return }
        
        db.collection("users")
            .document(userId)
            .collection("foodItems")
            .getDocuments { snapshot, error in
                
                if let error = error {
                    print("Error fetching: \(error)")
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                
                self.items = documents.compactMap {
                    try? $0.data(as: FoodItem.self)
                }
            }
    }
}
