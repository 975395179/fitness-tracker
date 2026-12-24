import Foundation

struct DietAdvice: Identifiable {
    let id = UUID()
    let text: String
    let severity: Severity

    enum Severity { case good, warning, low }
}

enum DietAdvisor {
    static func advice(for entries: [FoodEntry], profile: UserProfile) -> [DietAdvice] {
        var result: [DietAdvice] = []
        let calorieTarget = NutritionCalculator.dailyCalorieTarget(profile: profile)
        let calorieIntake = NutritionCalculator.total(for: entries, keyPath: \.energyKCal)

        if calorieIntake > 0 {
            if calorieIntake < calorieTarget * 0.85 {
                result.append(.init(
                    text: "今日热量低于目标约 \(Int(calorieTarget - calorieIntake)) kcal，注意不要过度节食。",
                    severity: .warning
                ))
            } else if calorieIntake > calorieTarget * 1.1 {
                result.append(.init(
                    text: "今日热量超出目标约 \(Int(calorieIntake - calorieTarget)) kcal。",
                    severity: .warning
                ))
            }
        }

        let protein = NutritionCalculator.total(for: entries, keyPath: \.protein)
        let proteinTarget = profile.weightKg * 1.6
        if protein < proteinTarget * 0.8 {
            result.append(.init(
                text: "蛋白质 \(Int(protein))g，低于建议的 \(Int(proteinTarget))g，可增加鸡胸、鱼虾或蛋类。",
                severity: .low
            ))
        }

        for item in MicronutrientTargets.adult {
            let intake = NutritionCalculator.total(for: entries, keyPath: item.keyPath)
            let ratio = intake / item.target
            if ratio < 0.7 {
                result.append(.init(
                    text: "\(item.name)约为推荐量的 \(Int(ratio * 100))%，可增加：\(item.foodHint)。",
                    severity: .low
                ))
            }
        }

        if entries.isEmpty {
            result.append(.init(text: "还没有今日记录，先去“饮食”页添加食物。", severity: .warning))
        } else if result.filter({ $0.severity == .low }).isEmpty {
            result.append(.init(text: "今日主要营养素基本达标，继续保持。", severity: .good))
        }

        return Array(result.prefix(6))
    }
}