import Foundation

struct Food: Codable, Identifiable {
    var id = UUID()
    var foodCode: String = ""
    var foodName: String = ""
    var energyKCal: Double = 0
    var protein: Double = 0
    var fat: Double = 0
    var CHO: Double = 0
    var dietaryFiber: Double = 0
    var Ca: Double = 0
    var Fe: Double = 0
    var Zn: Double = 0
    var Se: Double = 0
    var vitaminA: Double = 0
    var vitaminC: Double = 0
    var vitaminD: Double = 0
    var edible: Double = 100

    enum CodingKeys: String, CodingKey {
        case foodCode, foodName, energyKCal, protein, fat, CHO, dietaryFiber
        case Ca, Fe, Zn, Se, edible
        case vitaminA = "维生素A"
        case vitaminC = "维生素C"
        case vitaminD = "维生素D"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        foodCode = (try? c.decode(String.self, forKey: .foodCode)) ?? ""
        foodName = (try? c.decode(String.self, forKey: .foodName)) ?? ""
        energyKCal = (try? c.decode(Double.self, forKey: .energyKCal)) ?? 0
        protein = (try? c.decode(Double.self, forKey: .protein)) ?? 0
        fat = (try? c.decode(Double.self, forKey: .fat)) ?? 0
        CHO = (try? c.decode(Double.self, forKey: .CHO)) ?? 0
        dietaryFiber = (try? c.decode(Double.self, forKey: .dietaryFiber)) ?? 0
        Ca = (try? c.decode(Double.self, forKey: .Ca)) ?? 0
        Fe = (try? c.decode(Double.self, forKey: .Fe)) ?? 0
        Zn = (try? c.decode(Double.self, forKey: .Zn)) ?? 0
        Se = (try? c.decode(Double.self, forKey: .Se)) ?? 0
        vitaminA = (try? c.decode(Double.self, forKey: .vitaminA)) ?? 0
        vitaminC = (try? c.decode(Double.self, forKey: .vitaminC)) ?? 0
        vitaminD = (try? c.decode(Double.self, forKey: .vitaminD)) ?? 0
        edible = (try? c.decode(Double.self, forKey: .edible)) ?? 100
        id = UUID()
    }

    init() {}
}

struct FoodEntry: Codable, Identifiable {
    var id = UUID()
    var food: Food
    var grams: Double
    var meal: MealType
    var date: Date
}

enum MealType: String, Codable, CaseIterable {
    case breakfast = "早餐"
    case lunch = "午餐"
    case dinner = "晚餐"
    case snack = "加餐"
}

struct Exercise: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var muscle: String
    var equipment: String

    enum CodingKeys: String, CodingKey {
        case id, name, muscle, equipment
    }

    init(id: UUID = UUID(), name: String, muscle: String, equipment: String) {
        self.id = id
        self.name = name
        self.muscle = muscle
        self.equipment = equipment
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(UUID.self, forKey: .id)) ?? UUID()
        name = (try? c.decode(String.self, forKey: .name)) ?? ""
        muscle = (try? c.decode(String.self, forKey: .muscle)) ?? ""
        equipment = (try? c.decode(String.self, forKey: .equipment)) ?? ""
    }
}

struct WorkoutSet: Codable, Identifiable {
    var id = UUID()
    var weight: Double
    var reps: Int
}

struct WorkoutEntry: Codable, Identifiable {
    var id = UUID()
    var exercise: Exercise
    var sets: [WorkoutSet]
    var date: Date
}

struct WeightEntry: Codable, Identifiable {
    var id = UUID()
    var weight: Double
    var date: Date
}

enum Goal: String, Codable, CaseIterable {
    case cut = "减脂"
    case maintain = "维持"
    case bulk = "增肌"
}

struct UserProfile: Codable {
    var weightKg: Double = 70
    var heightCm: Double = 175
    var age: Int = 30
    var isMale: Bool = true
    var activityFactor: Double = 1.375
    var goal: Goal = .maintain
}