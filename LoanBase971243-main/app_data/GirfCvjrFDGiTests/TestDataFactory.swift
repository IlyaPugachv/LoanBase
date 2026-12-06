import Foundation
@testable import GirfCvjrFDGi

enum TestDataFactory {
    static func summary() -> SummaryPayload {
        decode(MockJSON.summary)
    }

    static func race() -> RacePayload {
        decode(MockJSON.race)
    }

    static func timeline() -> TimelinePayload {
        decode(MockJSON.timeline)
    }

    private static func decode<T: Decodable>(_ json: String) -> T {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try! decoder.decode(T.self, from: json.data(using: .utf8)!)
    }
}
