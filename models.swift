//
//  model.swift
//  EXIPIREX
//
//  Created by KHIT SU LWIN on 2026/06/30.
//
import SwiftUI
import Foundation

struct FoodCategory: Identifiable, Hashable { // Hashable ထည့်ပေးပါ
    let id = UUID()
    let name: String
    let icon: String
    let color: Color
    let defaultLocation: String
    
    // Hashable အတွက် လိုအပ်သော ပြင်ဆင်မှု
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: FoodCategory, rhs: FoodCategory) -> Bool {
        lhs.id == rhs.id
    }
}
// MARK: - 4. Food Item Model & Status
enum ExpirationStatus: String, CaseIterable, Codable {
    case green    // 7日以上
    case yellow   // 3〜6日
    case orange   // 残り1日
    case red      // 期限切れ
    
    var color: Color {
        switch self {
        case .green: return Color.green
        case .yellow: return Color.yellow
        case .orange: return Color.orange
        case .red: return Color.red
        }
    }
    
    var label: String {
        switch self {
        case .green: return "良好 (7日以上)"
        case .yellow: return "注意 (3〜6日)"
        case .orange: return "警告 (残り1日)"
        case .red: return "期限切れ"
        }
    }
}

struct FoodItem: Identifiable, Codable {
    var id = UUID()
    var name: String
    var category: String
    var location: String // "冷蔵庫", "冷凍庫", "常温戸棚"
    var purchaseDate: Date
    var expirationDate: Date
    var barcode: String?
    var quantity: Int
    var unit: String
    
    var daysRemaining: Int {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: Date())
        let end = calendar.startOfDay(for: expirationDate)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }
    
    var status: ExpirationStatus {
        let remaining = daysRemaining
        if remaining < 0 { return .red }
        else if remaining <= 1 { return .orange }
        else if remaining <= 6 { return .yellow }
        else { return .green }
    }
}

// MARK: - Recipe Models
struct RecipeRequestItem: Encodable {
    let name: String
    let category: String
    let location: String
    let daysRemaining: Int
    
    init(from foodItem: FoodItem) {
        self.name = foodItem.name
        self.category = foodItem.category
        self.location = foodItem.location
        self.daysRemaining = foodItem.daysRemaining
    }
}

struct RecipeRequestPayload: Encodable {
    let items: [RecipeRequestItem]
    let servings: Int
}

struct RecipeResponseData: Decodable, Identifiable {
    var id = UUID()
    let title: String
    let description: String
    let cookingTimeMinutes: Int
    let ingredients: [String]
    let instructions: [String]
    let expiringItemsUsed: [String]
    
    enum CodingKeys: String, CodingKey {
        case title, description, cookingTimeMinutes, ingredients, instructions, expiringItemsUsed
    }
}
