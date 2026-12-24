import Foundation

final class DataStore: ObservableObject {
    @Published var foodEntries: [FoodEntry] = []
    @Published var workouts: [WorkoutEntry] = []
    @Published var weightEntries: [WeightEntry] = []
    @Published var profile = UserProfile()

    private let foodEntriesKey = "foodEntries"
    private let workoutsKey = "workouts"
    private let weightKey = "weightEntries"
    private let profileKey = "userProfile"

    init() { load() }

    private var docs: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    func load() {
        foodEntries = loadFromDisk([FoodEntry].self, key: foodEntriesKey) ?? []
        workouts = loadFromDisk([WorkoutEntry].self, key: workoutsKey) ?? []
        weightEntries = loadFromDisk([WeightEntry].self, key: weightKey) ?? []
        profile = loadFromDisk(UserProfile.self, key: profileKey) ?? UserProfile()
    }

    func save() {
        saveToDisk(foodEntries, key: foodEntriesKey)
        saveToDisk(workouts, key: workoutsKey)
        saveToDisk(weightEntries, key: weightKey)
        saveToDisk(profile, key: profileKey)
    }

    private func saveToDisk<T: Encodable>(_ value: T, key: String) {
        let url = docs.appendingPathComponent("\(key).json")
        if let data = try? JSONEncoder().encode(value) {
            try? data.write(to: url)
        }
    }

    private func loadFromDisk<T: Decodable>(_ type: T.Type, key: String) -> T? {
        let url = docs.appendingPathComponent("\(key).json")
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}