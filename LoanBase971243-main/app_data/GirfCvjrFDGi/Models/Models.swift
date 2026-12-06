import Foundation

struct SummaryPayload: Codable {
    let periodLabel: String
    let totalSpent: Double
    let ghostSpent: Double
    let savings: Double
    let categories: [Category]
    let goals: [Goal]
    let actions: [ActionStep]
}

struct Category: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let icon: String
    let spent: Double
    let ghost: Double
    let trend: TrendDirection
    let risk: CategoryRisk
}

enum TrendDirection: String, Codable, CaseIterable, Identifiable {
    case up
    case down
    case flat

    var id: String { rawValue }
}

enum CategoryRisk: String, Codable, CaseIterable, Identifiable {
    case low
    case medium
    case high

    var id: String { rawValue }
}

struct Goal: Identifiable, Codable {
    let id: String
    let title: String
    let target: Double
    let progress: Double
    let reward: String
}

struct ActionStep: Identifiable, Codable {
    let id: String
    let title: String
    let detail: String
    let completed: Bool
}

struct RacePayload: Codable {
    let periods: [RacePeriod]
}

struct RacePeriod: Identifiable, Codable {
    let id: String
    let title: String
    var days: [RaceDay]
}

struct RaceDay: Identifiable, Codable {
    let id: String
    let label: String
    let spent: Double
    let ghost: Double
}

struct TimelinePayload: Codable {
    let events: [TimelineEvent]
}

struct TimelineEvent: Identifiable, Codable {
    let id: String
    let title: String
    let category: String
    let amount: Double
    let time: Date
    let impact: TimelineImpact
}

enum TimelineImpact: String, Codable, CaseIterable, Identifiable {
    case positive
    case neutral
    case negative

    var id: String { rawValue }
}

struct PlanLimit: Identifiable, Codable {
    let id: String
    let name: String
    let icon: String
    var limit: Double
    let risk: CategoryRisk
}

struct CategoryTrendPoint: Identifiable {
    let id = UUID()
    let label: String
    let value: Double
}

struct UserData: Codable {
    var categories: [Category]
    var goals: [Goal]
    var actions: [ActionStep]
    var timelineEvents: [TimelineEvent]
    var racePeriods: [RacePeriod]
    var planLimits: [PlanLimit]
    var selectedPeriodID: String?
}
