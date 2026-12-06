import Foundation

final class UserDataService {
    private let fileName = "ghost_user_data.json"

    func load() -> UserData {
        guard let data = try? Data(contentsOf: fileURL) else {
            return UserData(categories: [], goals: [], actions: [], timelineEvents: [], racePeriods: [], planLimits: [], selectedPeriodID: nil)
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let decoded = try? decoder.decode(UserData.self, from: data) else {
            return UserData(categories: [], goals: [], actions: [], timelineEvents: [], racePeriods: [], planLimits: [], selectedPeriodID: nil)
        }
        return decoded
    }

    func save(_ data: UserData) {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        guard let encoded = try? encoder.encode(data) else { return }
        try? encoded.write(to: fileURL, options: [.atomic])
    }

    private var fileURL: URL {
        let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return directory.appendingPathComponent(fileName)
    }
}
