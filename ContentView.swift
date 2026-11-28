import SwiftUI
import Foundation
import UserNotifications

// MARK: - Main Tab Container View
struct MainContainerView: View {
    @ObservedObject var themeManager = ThemeManager.shared
    
    @State private var items: [FoodItem] = [
        FoodItem(name: "ミルク", category: "乳製品 (Dairy)", location: "冷蔵庫", purchaseDate: Date(), expirationDate: Date().addingTimeInterval(86400 * 5), quantity: 1, unit: "個"),
        FoodItem(name: "トマト", category: "生鮮食品 (Produce)", location: "冷蔵庫", purchaseDate: Date(), expirationDate: Date().addingTimeInterval(86400 * 16), quantity: 1, unit: "個")
    ]
    @StateObject var viewModel = FoodViewModel()
    
    var body: some View {
        TabView {
            InventoryView(foodItems: $items)
                .tabItem {
                    Label("在庫一覧", systemImage: "list.bullet")
                }
            
            ContentView(items: $items)
                .tabItem {
                    Label("カテゴリー", systemImage: "square.grid.2x2")
                }
            RecipeView()
                    .tabItem {
                        Label("AI レシピ", systemImage: "sparkles")
                    }
        }
        .environment(\.colorScheme, themeManager.isDarkMode ? .dark : .light)
        .tint(getThemeColor())
        .onAppear {
            viewModel.fetchFoodItems()
        }
    }
    
    private func getThemeColor() -> Color {
        switch themeManager.selectedThemeColor {
        case "サクラピンク":
            return Color.pink
        case "オレンジ":
            return Color.orange
        default:
            return Color.blue
        }
    }
}

// MARK: - Primary Content Input View
struct ContentView: View {
    @Binding var items: [FoodItem]
    @State private var showingAddForm = false
    
    @ObservedObject var themeManager = ThemeManager.shared
    
    let categories = [
        FoodCategory(name: "乳製品 (Dairy)", icon: "drop.fill", color: .cyan, defaultLocation: "冷蔵庫"),
        FoodCategory(name: "生鮮食品 (Produce)", icon: "leaf.fill", color: .green, defaultLocation: "冷蔵庫"),
        FoodCategory(name: "パントリー (Pantry)", icon: "archivebox.fill", color: .orange, defaultLocation: "常温戸棚"),
        FoodCategory(name: "肉・魚 (Meats)", icon: "fork.knife", color: .red, defaultLocation: "冷凍庫"),
        FoodCategory(name: "冷凍食品 (Frozen)", icon: "snowflake", color: .blue, defaultLocation: "冷凍庫"),
        FoodCategory(name: "飲料 (Beverages)", icon: "cup.and.saucer.fill", color: .purple, defaultLocation: "冷蔵庫")
    ]
    
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    private var lightGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.72, green: 0.94, blue: 0.83),
                Color(red: 0.98, green: 0.93, blue: 0.67),
                Color(red: 0.96, green: 0.76, blue: 0.83)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private var darkGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.02, green: 0.18, blue: 0.16),
                Color(red: 0.08, green: 0.04, blue: 0.18),
                Color(red: 0.38, green: 0.02, blue: 0.25)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private func itemCount(for categoryName: String) -> Int {
        items.filter { $0.category == categoryName }.count
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                if themeManager.isDarkMode {
                    darkGradient.ignoresSafeArea()
                } else {
                    lightGradient.ignoresSafeArea()
                }
                
                VStack(spacing: 0) {
                    HStack {
                        Text("管理ダッシュボード")
                            .font(.title2.bold())
                            .foregroundColor(.primary)
                        Spacer()
                        Button(action: {
                            showingAddForm = true
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "plus")
                                Text("食品を追加")
                            }
                            .font(.subheadline.bold())
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                    }
                    .padding()
                    .background(themeManager.isDarkMode ? Color.black.opacity(0.2) : Color.white.opacity(0.3))
                    
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(categories) { category in
                                NavigationLink(destination: CategoryDetailView(category: category, allItems: $items)) {
                                    VStack(alignment: .leading, spacing: 12) {
                                        HStack {
                                            Image(systemName: category.icon)
                                                .font(.title3)
                                                .foregroundColor(.white)
                                                .padding(10)
                                                .background(category.color)
                                                .clipShape(Circle())
                                            Spacer()
                                            
                                            Text("\(itemCount(for: category.name))")
                                                .font(.title3.bold())
                                                .foregroundColor(.primary.opacity(0.7))
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(category.name)
                                                .font(.headline)
                                                .foregroundColor(.primary)
                                                .minimumScaleFactor(0.8)
                                                .lineLimit(1)
                                            Text("推奨: \(category.defaultLocation)")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
                                    .padding()
                                    .background(themeManager.isDarkMode ? Color.black.opacity(0.35) : Color.white.opacity(0.55))
                                    .cornerRadius(20)
                                    .shadow(color: Color.black.opacity(themeManager.isDarkMode ? 0.2 : 0.05), radius: 8, x: 0, y: 4)
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("カテゴリー")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "gearshape")
                            .font(.body)
                            .foregroundColor(.primary)
                    }
                }
            }
            .sheet(isPresented: $showingAddForm) {
                AddManualItemFormView(items: $items)
            }
        }
    }
}

// MARK: - Inventory View
struct InventoryView: View {
    @State private var searchText = ""
    @State private var selectedLocation = "冷蔵庫"
    @Binding var foodItems: [FoodItem]
    
    @ObservedObject var themeManager = ThemeManager.shared
    
    let locations = [
        (id: "冷蔵庫", emoji: "🧊", title: "冷蔵庫"),
        (id: "冷凍庫", emoji: "❄️", title: "冷凍庫"),
        (id: "常温戸棚", emoji: "📦", title: "常温戸棚")
    ]
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd"
        return formatter
    }
    
    var filteredItems: [FoodItem] {
        foodItems.filter { item in
            let matchesLocation = item.location == selectedLocation
            let matchesSearch = searchText.isEmpty || item.name.localizedCaseInsensitiveContains(searchText)
            return matchesLocation && matchesSearch
        }.sorted(by: { $0.expirationDate < $1.expirationDate })
    }
    
    private func iconForCategory(_ categoryName: String) -> String {
        switch categoryName {
        case "乳製品 (Dairy)":       return "drop.fill"
        case "生鮮食品 (Produce)":    return "leaf.fill"
        case "パントリー (Pantry)":   return "archivebox.fill"
        case "肉・魚 (Meats)":       return "fork.knife"
        case "冷凍食品 (Frozen)":     return "snowflake"
        case "飲料 (Beverages)":     return "cup.and.saucer.fill"
        default:                     return "questionmark.circle.fill"
        }
    }
    
    private func colorForCategory(_ categoryName: String) -> Color {
        switch categoryName {
        case "乳製品 (Dairy)":       return .cyan
        case "生鮮食品 (Produce)":    return .green
        case "パントリー (Pantry)":   return .orange
        case "肉・魚 (Meats)":       return .red
        case "冷凍食品 (Frozen)":     return .blue
        case "飲料 (Beverages)":     return .purple
        default:                     return .gray
        }
    }
    
    private var lightGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.72, green: 0.94, blue: 0.83),
                Color(red: 0.98, green: 0.93, blue: 0.67),
                Color(red: 0.96, green: 0.76, blue: 0.83)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    private var darkGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.02, green: 0.18, blue: 0.16),
                Color(red: 0.08, green: 0.04, blue: 0.18),
                Color(red: 0.38, green: 0.02, blue: 0.25)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                if themeManager.isDarkMode {
                    darkGradient.ignoresSafeArea()
                } else {
                    lightGradient.ignoresSafeArea()
                }
                
                VStack(spacing: 0) {
                    HStack(spacing: 8) {
                        ForEach(locations, id: \.id) { loc in
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selectedLocation = loc.id
                                }
                            }) {
                                HStack(spacing: 4) {
                                    Text(loc.emoji)
                                    Text(loc.title)
                                        .font(.system(size: 18, weight: .bold))
                                }
                                .padding(.vertical, 10)
                                .frame(maxWidth: .infinity)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(selectedLocation == loc.id ?
                                              (themeManager.isDarkMode ? Color.white.opacity(0.2) : Color.white) :
                                                Color.clear)
                                )
                                .foregroundColor(selectedLocation == loc.id ? .primary : .secondary)
                                .shadow(color: selectedLocation == loc.id && !themeManager.isDarkMode ? Color.black.opacity(0.05) : Color.clear, radius: 2, x: 0, y: 1)
                            }
                        }
                    }
                    .padding(4)
                    .background(themeManager.isDarkMode ? Color.black.opacity(0.2) : Color.black.opacity(0.05))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    .padding(.top, 10)
                    .padding(.bottom, 16)
                    
                    List {
                        ForEach(filteredItems) { item in
                            HStack(spacing: 14) {
                                Image(systemName: iconForCategory(item.category))
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(10)
                                    .background(colorForCategory(item.category))
                                    .clipShape(Circle())
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Text("数量: \(item.quantity) \(item.unit)")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Text("賞味期限: \(item.expirationDate, formatter: dateFormatter)")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundColor(item.status.color)
                            }
                            .padding(.vertical, 6)
                            .listRowBackground(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(themeManager.isDarkMode ? Color.black.opacity(0.3) : Color.white.opacity(0.5))
                                    .padding(.vertical, 4)
                            )
                            .listRowSeparator(.hidden)
                        }
                        .onDelete(perform: deleteItems)
                    }
                    .scrollContentBackground(.hidden)
                    .environment(\.defaultMinListHeaderHeight, 0)
                }
            }
            .navigationTitle("在庫管理")
            .searchable(text: $searchText)
        }
    }
    
    private func deleteItems(at offsets: IndexSet) {
        offsets.forEach { index in
            let itemToDelete = filteredItems[index]
            if let originalIndex = foodItems.firstIndex(where: { $0.id == itemToDelete.id }) {
                foodItems.remove(at: originalIndex)
            }
        }
    }
}

// MARK: - Category Detail View
struct CategoryDetailView: View {
    let category: FoodCategory
    @Binding var allItems: [FoodItem]
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy/MM/dd"
        return formatter
    }
    
    var filteredItems: [FoodItem] {
        allItems.filter { $0.category == category.name }
    }
    
    var body: some View {
        List {
            Section(header: Text("推奨される保管場所: \(category.defaultLocation)")) {
                if filteredItems.isEmpty {
                    Text("このカテゴリの食品はありません")
                        .foregroundColor(.secondary)
                        .italic()
                } else {
                    ForEach(filteredItems) { item in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(item.name).font(.headline)
                                Text("位置: \(item.location) | 数量: \(item.quantity) \(item.unit)")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Text("賞味期限: \(item.expirationDate, formatter: dateFormatter)")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(item.status.color)
                        }
                    }
                }
            }
        }
        .navigationTitle(category.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: ExpirationDataScanner
struct ExpirationDateScannerSheet: View {
    @Binding var isPresented: Bool
    @Binding var recognizedText: String

    var body: some View {
        OCRDateScanner(recognizedText: $recognizedText)
            .ignoresSafeArea()
    }
}

// MARK: - Scanned Item Entry Form
struct AddManualItemFormView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var items: [FoodItem]

    @State private var name = ""
    @State private var category = "乳製品 (Dairy)"
    @State private var location = "冷蔵庫"
    @State private var quantity = 1
    @State private var unit = "個"
    @State private var expirationDate = Date()

    @State private var showingDateScanner = false
    @State private var rawOCRText = ""
    @State private var showOCRFailure = false
    @State private var expirationIsMonthOnly = false

    let availableCategories = [
        (name: "乳製品 (Dairy)", icon: "drop.fill", location: "冷蔵庫"),
        (name: "生鮮食品 (Produce)", icon: "leaf.fill", location: "冷蔵庫"),
        (name: "パントリー (Pantry)", icon: "archivebox.fill", location: "常温戸棚"),
        (name: "肉・魚 (Meats)", icon: "fork.knife", location: "冷凍庫"),
        (name: "冷凍食品 (Frozen)", icon: "snowflake", location: "冷凍庫"),
        (name: "飲料 (Beverages)", icon: "cup.and.saucer.fill", location: "冷蔵庫")
    ]

    let locationsList = ["冷蔵庫", "冷凍庫", "常温戸棚"]

    private var displayDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.dateFormat = expirationIsMonthOnly ? "MMM yyyy" : "MMM d, yyyy"
        return formatter.string(from: expirationDate)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {

                    // 商品情報
                    VStack(alignment: .leading, spacing: 0) {
                        Text("商品情報")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 4)
                            .padding(.bottom, 10)

                        VStack(spacing: 0) {
                            TextField("食品名", text: $name)
                                .font(.body)
                                .onChange(of: name) { _, newValue in
                                    autoCategorizeName(newValue)
                                }
                                .padding(.horizontal, 16)
                                .frame(minHeight: 58)

                            Divider()
                                .padding(.leading, 16)

                            HStack {
                                Text("カテゴリー")
                                Spacer()

                                Picker("", selection: $category) {
                                    ForEach(availableCategories, id: \.name) { cat in
                                        Text(cat.name).tag(cat.name)
                                    }
                                }
                                .labelsHidden()
                                .tint(.orange)
                                .onChange(of: category) { _, newCat in
                                    if let match = availableCategories.first(where: { $0.name == newCat }) {
                                        location = match.location
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .frame(minHeight: 58)

                            Divider()
                                .padding(.leading, 16)

                            HStack {
                                Text("保存場所")
                                Spacer()

                                Picker("", selection: $location) {
                                    ForEach(locationsList, id: \.self) { loc in
                                        Text(loc).tag(loc)
                                    }
                                }
                                .labelsHidden()
                                .tint(.orange)
                            }
                            .padding(.horizontal, 16)
                            .frame(minHeight: 58)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(uiColor: .secondarySystemBackground))
                        )
                    }

                    // 数量 & 賞味期限
                    VStack(alignment: .leading, spacing: 0) {
                        Text("数量 & 賞味期限")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 4)
                            .padding(.bottom, 10)

                        VStack(spacing: 0) {
                            HStack {
                                Text("数量: \(quantity) \(unit)")
                                Spacer()

                                Stepper("", value: $quantity, in: 1...99)
                                    .labelsHidden()
                            }
                            .padding(.horizontal, 16)
                            .frame(minHeight: 64)

                            Divider()
                                .padding(.leading, 16)

                            HStack {
                                Text("賞味期限")
                                Spacer()

                                Text(displayDate)
                                    .foregroundColor(.primary)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 9)
                                    .background(
                                        Capsule()
                                            .fill(Color(uiColor: .tertiarySystemFill))
                                    )

                                Button {
                                    showingDateScanner = true
                                } label: {
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundColor(.orange)
                                        .frame(width: 42, height: 42)
                                        .background(Color.orange.opacity(0.12))
                                        .clipShape(Circle())
                                }
                                .accessibilityLabel("賞味期限をカメラで読み取る")
                            }
                            .padding(.horizontal, 16)
                            .frame(minHeight: 70)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(uiColor: .secondarySystemBackground))
                        )
                    }
                }
                .padding(20)
            }
            .background(Color(uiColor: .systemBackground))
            .navigationTitle("商品の追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveItem()
                    }
                    .fontWeight(.semibold)
                }
            }
            .sheet(isPresented: $showingDateScanner) {
                ExpirationDateScannerSheet(
                    isPresented: $showingDateScanner,
                    recognizedText: $rawOCRText
                )
                .onChange(of: rawOCRText) { _, newValue in
                    guard !newValue.isEmpty else { return }

                    if let parsedDate = parseDateFromText(newValue) {
                        expirationIsMonthOnly = containsMonthOnlyExpiry(newValue)
                        expirationDate = parsedDate
                        rawOCRText = ""
                        showingDateScanner = false
                    } else {
                        rawOCRText = ""
                        showOCRFailure = true
                    }
                }
            }
            .alert("賞味期限を読み取れませんでした", isPresented: $showOCRFailure) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("賞味期限がはっきり写るようにして、もう一度撮影してください。")
            }
        }
    }

    private func saveItem() {
        let newItem = FoodItem(
            name: name.isEmpty ? "未登録" : name,
            category: category,
            location: location,
            purchaseDate: Date(),
            expirationDate: expirationDate,
            barcode: nil,
            quantity: quantity,
            unit: unit
        )

        items.append(newItem)
        dismiss()
    }

    private func parseDateFromText(_ text: String) -> Date? {
        var cleanedText = text
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "\n", with: "")
            .replacingOccurrences(of: "．", with: ".")
            .replacingOccurrences(of: "。", with: ".")
            .replacingOccurrences(of: "／", with: "/")
            .replacingOccurrences(of: "－", with: "-")
            .replacingOccurrences(of: "ー", with: "-")
            .replacingOccurrences(of: "−", with: "-")

        let fullWidth = "０１２３４５６７８９"
        let halfWidth = "0123456789"

        for (from, to) in zip(fullWidth, halfWidth) {
            cleanedText = cleanedText.replacingOccurrences(of: String(from), with: String(to))
        }

        for word in ["賞味期限", "消費期限", "期限", "BESTBEFORE", "BEST BEFORE"] {
            cleanedText = cleanedText.replacingOccurrences(
                of: word,
                with: "",
                options: [.caseInsensitive]
            )
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.isLenient = false

        let formats = [
            // Full dates
            "yyyy/MM/dd", "yyyy.MM.dd", "yyyy-MM-dd", "yyyyMMdd",
            "yy/MM/dd", "yy.MM.dd", "yy-MM-dd", "yyMMdd",
            "yyyy年MM月dd日", "yyyy年M月d日",
            "yy年MM月dd日", "yy年M月d日",

            // Month-only expiry dates such as 2028.04 / 2028/04 / 2028年04月
            "yyyy/MM", "yyyy.MM", "yyyy-MM",
            "yyyy年MM月", "yyyy年M月",
            "yy/MM", "yy.MM", "yy-MM",
            "yy年MM月", "yy年M月"
        ]

        for format in formats {
            formatter.dateFormat = format
            if let date = formatter.date(from: cleanedText) {
                return date
            }
        }

        let patterns = [
            // Full dates
            #"(?<!\d)(20\d{2})[./-](\d{1,2})[./-](\d{1,2})(?!\d)"#,
            #"(?<!\d)(\d{2})[./-](\d{1,2})[./-](\d{1,2})(?!\d)"#,
            #"(?<!\d)(20\d{2})(\d{2})(\d{2})(?!\d)"#,
            #"(?<!\d)(\d{2})(\d{2})(\d{2})(?!\d)"#,
            #"(?<!\d)(20\d{2})年(\d{1,2})月(\d{1,2})日?"#,
            #"(?<!\d)(\d{2})年(\d{1,2})月(\d{1,2})日?"#,

            // Month-only expiry dates: 2028.04 / 2028/04 / 2028年04月
            #"(?<!\d)(20\d{2})[./-](\d{1,2})(?!\d)"#,
            #"(?<!\d)(\d{2})[./-](\d{1,2})(?!\d)"#,
            #"(?<!\d)(20\d{2})年(\d{1,2})月"#,
            #"(?<!\d)(\d{2})年(\d{1,2})月"#
        ]

        for pattern in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { continue }

            let range = NSRange(cleanedText.startIndex..., in: cleanedText)

            if let match = regex.firstMatch(in: cleanedText, range: range),
               let matchRange = Range(match.range, in: cleanedText) {

                let candidate = String(cleanedText[matchRange])

                // First try the exact OCR result.
                for format in formats {
                    formatter.dateFormat = format
                    if let date = formatter.date(from: candidate) {
                        return date
                    }
                }

                let components = candidate
                    .components(separatedBy: CharacterSet(charactersIn: "./-年月日"))
                    .filter { !$0.isEmpty && Int($0) != nil }

                // Full date: yyyy / MM / dd
                if components.count == 3 {
                    var year = components[0]
                    if year.count == 2 {
                        year = "20" + year
                    }

                    let rebuilt = "\(year)/\(components[1])/\(components[2])"
                    formatter.dateFormat = "yyyy/MM/dd"

                    if let date = formatter.date(from: rebuilt) {
                        return date
                    }
                }

                // Month-only expiry: yyyy / MM.
                // A Date needs a day internally, so use the first day of that month.
                // The UI will show it as the detected month/year.
                if components.count == 2 {
                    var year = components[0]
                    if year.count == 2 {
                        year = "20" + year
                    }

                    let rebuilt = "\(year)/\(components[1])"
                    formatter.dateFormat = "yyyy/MM"

                    if let date = formatter.date(from: rebuilt) {
                        return date
                    }
                }
            }
        }

        return nil
    }

    private func containsMonthOnlyExpiry(_ text: String) -> Bool {
        let normalized = text
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "．", with: ".")
            .replacingOccurrences(of: "／", with: "/")
            .replacingOccurrences(of: "－", with: "-")

        let monthOnlyPatterns = [
            #"(?<!\d)20\d{2}[./-]\d{1,2}(?![./-]\d)"#,
            #"(?<!\d)\d{2}[./-]\d{1,2}(?![./-]\d)"#,
            #"(?<!\d)20\d{2}年\d{1,2}月"#,
            #"(?<!\d)\d{2}年\d{1,2}月"#
        ]

        for pattern in monthOnlyPatterns {
            if let regex = try? NSRegularExpression(pattern: pattern),
               regex.firstMatch(
                    in: normalized,
                    range: NSRange(normalized.startIndex..., in: normalized)
               ) != nil {
                return true
            }
        }

        return false
    }

    private func autoCategorizeName(_ itemName: String) {
        let text = itemName.lowercased()

        if text.contains("肉") || text.contains("魚") ||
            text.contains("meat") || text.contains("fish") {
            category = "肉・魚 (Meats)"
        } else if text.contains("アイス") || text.contains("冷凍") ||
                    text.contains("frozen") {
            category = "冷凍食品 (Frozen)"
        } else if text.contains("茶") || text.contains("水") ||
                    text.contains("ジュース") || text.contains("beverage") {
            category = "飲料 (Beverages)"
        } else if text.contains("米") || text.contains("パスタ") ||
                    text.contains("缶") || text.contains("pantry") {
            category = "パントリー (Pantry)"
        } else if text.contains("キャベツ") || text.contains("野菜") ||
                    text.contains("りんご") || text.contains("produce") {
            category = "生鮮食品 (Produce)"
        } else if text.contains("ヨーグルト") || text.contains("チーズ") ||
                    text.contains("乳") || text.contains("dairy") {
            category = "乳製品 (Dairy)"
        }
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @ObservedObject var themeManager = ThemeManager.shared
    @ObservedObject var notificationManager = NotificationManager.shared
    
    var body: some View {
        Form {
            Section(header: Text("モード")) {
                Toggle("ダークモード", isOn: $themeManager.isDarkMode)
            }
            
            Section(header: Text("通知設定")) {
                HStack {
                    Text("通知の許可ステータス")
                    Spacer()
                    
                    Button(action: {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }) {
                        Text("設定を開く")
                            .foregroundColor(.blue)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .navigationTitle("設定")
            .onAppear {
                notificationManager.checkAuthorization()
            }
        }
    }
}
