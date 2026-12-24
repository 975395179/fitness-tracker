import Foundation

struct MicronutrientTarget {
    let name: String
    let unit: String
    let target: Double
    let keyPath: KeyPath<Food, Double>
    let foodHint: String
}

enum MicronutrientTargets {
    static let adult: [MicronutrientTarget] = [
        .init(name: "钙", unit: "mg", target: 800, keyPath: \.Ca, foodHint: "奶制品、豆制品、深绿色蔬菜"),
        .init(name: "铁", unit: "mg", target: 12, keyPath: \.Fe, foodHint: "红肉、动物肝脏、菠菜"),
        .init(name: "锌", unit: "mg", target: 12.5, keyPath: \.Zn, foodHint: "牡蛎、牛肉、坚果"),
        .init(name: "硒", unit: "μg", target: 60, keyPath: \.Se, foodHint: "海产品、鸡蛋、坚果"),
        .init(name: "维生素A", unit: "μgRAE", target: 800, keyPath: \.vitaminA, foodHint: "动物肝脏、胡萝卜、南瓜"),
        .init(name: "维生素C", unit: "mg", target: 100, keyPath: \.vitaminC, foodHint: "鲜枣、猕猴桃、青椒"),
        .init(name: "维生素D", unit: "μg", target: 10, keyPath: \.vitaminD, foodHint: "日晒、蛋黄、深海鱼")
    ]
}