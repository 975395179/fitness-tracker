import SwiftUI

struct FoodPickerView: View {
    @EnvironmentObject var store: DataStore
    @Environment(\.dismiss) var dismiss

    @State private var query = ""
    @State private var selectedFood: Food?
    @State private var grams: Double = 100
    @State private var meal: MealType = .breakfast
    @State private var allFoods: [Food] = []

    var filtered: [Food] {
        guard !query.isEmpty else { return allFoods }
        return allFoods.filter { $0.foodName.contains(query) }
    }

    var body: some View {
        NavigationView {
            VStack {
                TextField("搜索食物", text: $query)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .padding(.horizontal)

                List(filtered) { food in
                    Button {
                        grams = 100
                        selectedFood = food
                    } label: {
                        HStack {
                            Text(food.foodName)
                            Spacer()
                            Text("\(Int(food.energyKCal)) kcal/100g")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("添加食物")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                }
            }
            .onAppear { loadFoods() }
            .sheet(item: $selectedFood) { food in
                PortionSheet(food: food, grams: $grams, meal: $meal) {
                    let entry = FoodEntry(food: food, grams: grams, meal: meal, date: Date())
                    store.foodEntries.append(entry)
                    store.save()
                    dismiss()
                }
            }
        }
        .navigationViewStyle(.stack)
    }

    private func loadFoods() {
        guard allFoods.isEmpty else { return }
        if let url = Bundle.main.url(forResource: "foods", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([Food].self, from: data) {
            allFoods = decoded
        }
    }
}

struct PortionSheet: View {
    let food: Food
    @Binding var grams: Double
    @Binding var meal: MealType
    let onConfirm: () -> Void
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            Form {
                Section("食物") {
                    Text(food.foodName)
                    Text("\(Int(food.energyKCal)) kcal / 100g").foregroundColor(.secondary)
                }
                Section("份量") {
                    TextField("克数", value: $grams, format: .number).keyboardType(.decimalPad)
                    Picker("餐次", selection: $meal) {
                        ForEach(MealType.allCases, id: \.self) { Text($0.rawValue) }
                    }
                }
                Section {
                    Button("添加到今日饮食") { onConfirm() }
                }
            }
            .navigationTitle("确认份量")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") { dismiss() }
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}