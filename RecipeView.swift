//
//  RecipeView.swift
//  Freshi フレッシ
//
//  Created by KHIT SU LWIN on 2026/08/01.
//
import Foundation
import SwiftUI

struct RecipeView: View {
    @State private var recipe: RecipeDisplayData?
    @State private var isLoading = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black
                    .ignoresSafeArea()

                VStack(spacing: 0) {

                    if isLoading {
                        Spacer()

                        ProgressView()
                            .tint(.purple)
                            .scaleEffect(1.4)

                        Text("AIでレシピを考えています...")
                            .foregroundColor(.white)
                            .font(.headline)
                            .padding(.top, 20)

                        Spacer()

                    } else if let recipe = recipe {

                        ScrollView {
                            VStack(alignment: .leading, spacing: 24) {

                                // MARK: - Title
                                VStack(alignment: .leading, spacing: 8) {
                                    Text("AIレシピ")
                                        .font(.subheadline)
                                        .foregroundColor(.purple)

                                    Text(recipe.title)
                                        .font(.largeTitle)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                }

                                // MARK: - Time & Calories
                                HStack(spacing: 10) {
                                    InfoCard(
                                        icon: "clock",
                                        title: "準備時間",
                                        value: recipe.prep_time
                                    )

                                    InfoCard(
                                        icon: "flame",
                                        title: "調理時間",
                                        value: recipe.cook_time
                                    )

                                    InfoCard(
                                        icon: "bolt.fill",
                                        title: "カロリー",
                                        value: "\(recipe.calories_per_serving) kcal"
                                    )
                                }

                                // MARK: - Ingredients
                                VStack(alignment: .leading, spacing: 14) {
                                    SectionTitle(
                                        icon: "basket",
                                        title: "材料"
                                    )

                                    VStack(spacing: 0) {
                                        ForEach(recipe.ingredients) { ingredient in
                                            HStack {
                                                Text(ingredient.name)
                                                    .foregroundColor(.white)

                                                Spacer()

                                                Text(ingredient.amount)
                                                    .foregroundColor(.gray)
                                            }
                                            .padding(.vertical, 12)

                                            Divider()
                                                .background(Color.gray.opacity(0.3))
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color.white.opacity(0.06))
                                    )
                                }

                                // MARK: - Instructions
                                VStack(alignment: .leading, spacing: 14) {
                                    SectionTitle(
                                        icon: "list.number",
                                        title: "作り方"
                                    )

                                    VStack(alignment: .leading, spacing: 16) {
                                        ForEach(
                                            Array(recipe.instructions.enumerated()),
                                            id: \.offset
                                        ) { index, instruction in

                                            HStack(
                                                alignment: .top,
                                                spacing: 12
                                            ) {
                                                Text("\(index + 1)")
                                                    .font(.headline)
                                                    .foregroundColor(.white)
                                                    .frame(
                                                        width: 30,
                                                        height: 30
                                                    )
                                                    .background(
                                                        Circle()
                                                            .fill(Color.purple)
                                                    )

                                                Text(instruction)
                                                    .foregroundColor(.white)
                                                    .font(.body)
                                                    .fixedSize(
                                                        horizontal: false,
                                                        vertical: true
                                                    )
                                            }
                                        }
                                    }
                                    .padding(16)
                                    .background(
                                        RoundedRectangle(cornerRadius: 16)
                                            .fill(Color.white.opacity(0.06))
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 20)
                            .padding(.bottom, 30)
                        }

                    } else if !errorMessage.isEmpty {

                        Spacer()

                        VStack(spacing: 12) {
                            Image(systemName: "exclamationmark.triangle")
                                .font(.system(size: 45))
                                .foregroundColor(.red)

                            Text("エラーが発生しました")
                                .font(.headline)
                                .foregroundColor(.white)

                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }

                        Spacer()

                    } else {

                        Spacer()

                        VStack(spacing: 16) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 55))
                                .foregroundColor(.purple)

                            Text("AIレシピ")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)

                            Text("手元にある食材から\nAIがレシピを提案します")
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }

                        Spacer()
                    }

                    // MARK: - Generate Button
                    Button(action: generateRecipe) {
                        HStack {
                            Image(systemName: isLoading
                                  ? "hourglass"
                                  : "sparkles")

                            Text(isLoading
                                 ? "レシピを生成中..."
                                 : "AIレシピを生成")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple)
                        .cornerRadius(16)
                    }
                    .disabled(isLoading)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("AIレシピ")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    // MARK: - Generate Recipe

    func generateRecipe() {
        isLoading = true
        errorMessage = ""

        guard let url = URL(
            string: "https://my-freshi-backend-server.onrender.com/api/generate-recipe"
        ) else {
            isLoading = false
            errorMessage = "URLが正しくありません。"
            return
        }

        let body: [String: Any] = [
            "items": ["ミルク", "トマト"],
            "servings": 2
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(
            "application/json",
            forHTTPHeaderField: "Content-Type"
        )

        request.httpBody = try? JSONSerialization.data(
            withJSONObject: body
        )

        URLSession.shared.dataTask(with: request) { data, response, error in

            DispatchQueue.main.async {
                isLoading = false
            }

            if let error = error {
                DispatchQueue.main.async {
                    errorMessage = error.localizedDescription
                }
                return
            }

            guard let data = data else {
                DispatchQueue.main.async {
                    errorMessage = "サーバーからデータを受信できませんでした。"
                }
                return
            }

            do {
                let decodedRecipe = try JSONDecoder().decode(
                    RecipeDisplayData.self,
                    from: data
                )

                DispatchQueue.main.async {
                    recipe = decodedRecipe
                }

            } catch {
                DispatchQueue.main.async {
                    errorMessage = "レシピデータの読み込みに失敗しました。\n\(error.localizedDescription)"
                }
            }
        }
        .resume()
    }
}


// MARK: - Recipe Data

struct RecipeDisplayData: Codable {
    let title: String
    let prep_time: String
    let cook_time: String
    let calories_per_serving: Int
    let ingredients: [RecipeIngredient]
    let instructions: [String]
}

struct RecipeIngredient: Codable, Identifiable {
    let id = UUID()
    let name: String
    let amount: String
}


// MARK: - Components

struct InfoCard: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 7) {
            Image(systemName: icon)
                .foregroundColor(.purple)

            Text(title)
                .font(.caption)
                .foregroundColor(.gray)

            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white.opacity(0.06))
        )
    }
}


struct SectionTitle: View {
    let icon: String
    let title: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.purple)

            Text(title)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
        }
    }
}
