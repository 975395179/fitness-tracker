import SwiftUI

struct DietView: View {
    @EnvironmentObject var store: DataStore
    @State private var showPicker = false

    private var todayEntries: [FoodEntry] {
        store.foodEntries.filter { Calendar.current.isDateInToday($0.date) }
    }

    var body: some View {
        NavigationView {
            List {
                Section {
                    DailySummaryCard(entries: todayEntries, profile: store.profile)
                }

                ForEach(MealType.allCases, id: \.self) { meal in
                    let items = todayEntries.filter { $0.meal == meal }
                    if !items.isEmpty {
                        Section(meal.rawValue) {
                            ForEach(items) { entry in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(entry.food.foodName)
                                        Text("\(Int(entry.grams)) g")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Text("\(Int(NutritionCalculator.scaled(entry.food.energyKCal, grams: entry.grams))) kcal")
                                        .font(.subheadline)
                                }
                            }
                            .onDelete { indexSet in
                                let ids = indexSet.map { items[$0].id }
                                store.foodEntries.removeAll { ids.contains($0.id) }
                                store.save()
                            }
                        }
                    }
                }
            }
            .navigationTitle("饮食")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showPicker = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showPicker) {
                FoodPickerView().environmentObject(store)
            }
        }
        .navigationViewStyle(.stack)
    }
}

struct DailySummaryCard: View {
    let entries: [FoodEntry]
    let profile: UserProfile

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            let target = NutritionCalculator.dailyCalorieTarget(profile: profile)
            let intake = NutritionCalculator.total(for: entries, keyPath: \.energyKCal)

            HStack {
                VStack(alignment: .leading) {
                    Text("今日热量").font(.caption).foregroundColor(.secondary)
                    Text("\(Int(intake)) kcal").font(.title3).bold()
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("目标 \(Int(target))").font(.caption).foregroundColor(.secondary)
                    ProgressView(value: min(intake / max(target, 1), 1.0))
                        .frame(width: 120)
                }
            }

            HStack(spacing: 16) {
                macro("蛋白质", NutritionCalculator.total(for: entries, keyPath: \.protein))
                macro("碳水", NutritionCalculator.total(for: entries, keyPath: \.CHO))
                macro("脂肪", NutritionCalculator.total(for: entries, keyPath: \.fat))
            }

            Divider()

            Text("微量元素（摄入 / 推荐）").font(.caption).foregroundColor(.secondary)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(MicronutrientTargets.adult, id: \.name) { item in
                    let value = NutritionCalculator.total(for: entries, keyPath: item.keyPath)
                    HStack {
                        Text(item.name).font(.caption)
                        Spacer()
                        Text("\(Int(value))/\(Int(item.target))\(item.unit)")
                            .font(.caption2)
                            .foregroundColor(value / item.target < 0.7 ? .orange : .secondary)
                    }
                }
            }
        }
        .padding(.vertical, 8)
    }

    private func macro(_ name: String, _ grams: Double) -> some View {
        VStack(alignment: .leading) {
            Text(name).font(.caption2).foregroundColor(.secondary)
            Text("\(Int(grams))g").font(.subheadline)
        }
    }
}