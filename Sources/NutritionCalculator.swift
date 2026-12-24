import Foundation

struct NutritionCalculator {
    static func bmr(profile: UserProfile) -> Double {
        let base = 10 * profile.weightKg + 6.25 * profile.heightCm - 5 * Double(profile.age)
        return profile.isMale ? base + 5 : base - 161
    }

    static func tdee(profile: UserProfile) -> Double {
        bmr(profile: profile) * profile.activityFactor
    }

    static func dailyCalorieTarget(profile: UserProfile) -> Double {
        let tdee = tdee(profile: profile)
        switch profile.goal {
        case .cut: return tdee - 400
        case .maintain: return tdee
        case .bulk: return tdee + 300
        }
    }

    static func scaled(_ value: Double, grams: Double) -> Double {
        value * grams / 100.0
    }

    static func total(for entries: [FoodEntry], keyPath: KeyPath<Food, Double>) -> Double {
        entries.reduce(0) { $0 + scaled($1.food[keyPath: keyPath], grams: $1.grams) }
    }
}