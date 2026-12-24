import SwiftUI

struct AdviceView: View {
    @EnvironmentObject var store: DataStore

    private var todayEntries: [FoodEntry] {
        store.foodEntries.filter { Calendar.current.isDateInToday($0.date) }
    }

    var body: some View {
        NavigationView {
            List {
                Section("今日饮食建议") {
                    let advice = DietAdvisor.advice(for: todayEntries, profile: store.profile)
                    ForEach(advice) { item in
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: icon(for: item.severity))
                                .foregroundColor(color(for: item.severity))
                            Text(item.text)
                        }
                        .padding(.vertical, 2)
                    }
                }

                Section("个人目标（修改后自动保存）") {
                    Stepper("身高：\(Int(store.profile.heightCm)) cm",
                            value: $store.profile.heightCm, in: 140...220, step: 1)
                        .onChange(of: store.profile.heightCm) { _ in store.save() }

                    Stepper("年龄：\(store.profile.age) 岁",
                            value: $store.profile.age, in: 12...90)
                        .onChange(of: store.profile.age) { _ in store.save() }

                    Toggle("男性", isOn: $store.profile.isMale)
                        .onChange(of: store.profile.isMale) { _ in store.save() }

                    Picker("目标", selection: $store.profile.goal) {
                        ForEach(Goal.allCases, id: \.self) { Text($0.rawValue) }
                    }
                    .onChange(of: store.profile.goal) { _ in store.save() }

                    Picker("活动水平", selection: $store.profile.activityFactor) {
                        Text("久坐").tag(1.2)
                        Text("轻度活动").tag(1.375)
                        Text("中度活动").tag(1.55)
                        Text("高强度").tag(1.725)
                    }
                    .onChange(of: store.profile.activityFactor) { _ in store.save() }

                    HStack {
                        Text("今日热量目标")
                        Spacer()
                        Text("\(Int(NutritionCalculator.dailyCalorieTarget(profile: store.profile))) kcal")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("建议与目标")
        }
        .navigationViewStyle(.stack)
    }

    private func icon(for severity: DietAdvice.Severity) -> String {
        switch severity {
        case .good: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .low: return "arrow.down.circle.fill"
        }
    }

    private func color(for severity: DietAdvice.Severity) -> Color {
        switch severity {
        case .good: return .green
        case .warning: return .orange
        case .low: return .red
        }
    }
}