import Foundation

struct RemoteDataService {
    private let session: URLSession = .shared

    func loadSummary(demoEnabled: Bool) async -> Result<SummaryPayload, Error> {
        await load(endpointKey: "GhostSummaryURL", fallback: MockJSON.summary, demoEnabled: demoEnabled)
    }

    func loadRace(demoEnabled: Bool) async -> Result<RacePayload, Error> {
        await load(endpointKey: "GhostRaceURL", fallback: MockJSON.race, demoEnabled: demoEnabled)
    }

    func loadTimeline(demoEnabled: Bool) async -> Result<TimelinePayload, Error> {
        await load(endpointKey: "GhostTimelineURL", fallback: MockJSON.timeline, demoEnabled: demoEnabled)
    }

    private func load<T: Decodable>(endpointKey: String, fallback: String, demoEnabled: Bool) async -> Result<T, Error> {
        if demoEnabled {
            return decode(fallback)
        }

        if let urlString = Bundle.main.object(forInfoDictionaryKey: endpointKey) as? String,
           let url = URL(string: urlString) {
            do {
                let (data, _) = try await session.data(from: url)
                return decode(data)
            } catch {
                return decode(fallback)
            }
        }

        return decode(fallback)
    }

    private func decode<T: Decodable>(_ jsonString: String) -> Result<T, Error> {
        guard let data = jsonString.data(using: .utf8) else {
            return .failure(DataError.invalidData)
        }
        return decode(data)
    }

    private func decode<T: Decodable>(_ data: Data) -> Result<T, Error> {
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return .success(try decoder.decode(T.self, from: data))
        } catch {
            return .failure(error)
        }
    }
}

enum DataError: Error {
    case invalidData
}
