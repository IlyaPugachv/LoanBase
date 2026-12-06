import Foundation

enum TrendLibrary {
    static func points(for categoryID: String) -> [CategoryTrendPoint] {
        switch categoryID {
        case "groceries":
            return [
                CategoryTrendPoint(label: "M", value: 18),
                CategoryTrendPoint(label: "T", value: 22),
                CategoryTrendPoint(label: "W", value: 16),
                CategoryTrendPoint(label: "T", value: 20),
                CategoryTrendPoint(label: "F", value: 24)
            ]
        case "transport":
            return [
                CategoryTrendPoint(label: "M", value: 8),
                CategoryTrendPoint(label: "T", value: 12),
                CategoryTrendPoint(label: "W", value: 10),
                CategoryTrendPoint(label: "T", value: 14),
                CategoryTrendPoint(label: "F", value: 16)
            ]
        default:
            return [
                CategoryTrendPoint(label: "M", value: 12),
                CategoryTrendPoint(label: "T", value: 9),
                CategoryTrendPoint(label: "W", value: 14),
                CategoryTrendPoint(label: "T", value: 11),
                CategoryTrendPoint(label: "F", value: 13)
            ]
        }
    }
}
