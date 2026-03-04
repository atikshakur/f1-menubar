import Foundation
@testable import F1MenuBar

func makeSession(
    sessionKey: Int = 1000,
    meetingKey: Int = 2000,
    sessionName: String = "Race",
    start: Date,
    end: Date,
    country: String? = "Australia",
    location: String? = "Melbourne"
) -> OpenF1Session {
    OpenF1Session(
        sessionKey: sessionKey,
        meetingKey: meetingKey,
        sessionName: sessionName,
        sessionType: nil,
        dateStart: start,
        dateEnd: end,
        countryName: country,
        location: location
    )
}

final class MockFetcher: OpenF1Fetching {
    private let result: Result<[OpenF1Session], Error>

    init(result: Result<[OpenF1Session], Error>) {
        self.result = result
    }

    @MainActor
    func fetchSessions(now: Date) async throws -> [OpenF1Session] {
        try result.get()
    }
}
