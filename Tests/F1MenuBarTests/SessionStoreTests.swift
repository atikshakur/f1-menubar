import Foundation
import Testing
@testable import F1MenuBar

struct SessionStoreTests {
    @Test
    @MainActor
    func usesCachedDataThenMarksStaleWhenRefreshFails() async throws {
        let suite = "SessionStoreTests.\(UUID().uuidString)"
        guard let defaults = UserDefaults(suiteName: suite) else {
            Issue.record("Unable to create UserDefaults suite")
            return
        }
        defaults.removePersistentDomain(forName: suite)

        let fixedNow = Date(timeIntervalSince1970: 10_000)
        let session = makeSession(
            sessionKey: 77,
            sessionName: "Qualifying",
            start: fixedNow.addingTimeInterval(3_600),
            end: fixedNow.addingTimeInterval(7_200)
        )

        let initialStore = SessionStore(
            client: MockFetcher(result: .success([session])),
            userDefaults: defaults,
            nowProvider: { fixedNow },
            enableTimers: false
        )
        initialStore.start()

        for _ in 0 ..< 5 {
            await Task.yield()
        }

        switch initialStore.state {
        case let .upcoming(snapshot, _):
            #expect(snapshot.primary.sessionKey == 77)
        default:
            Issue.record("Expected upcoming state after successful fetch")
        }

        enum SampleError: LocalizedError {
            case offline

            var errorDescription: String? {
                "offline"
            }
        }

        let failingStore = SessionStore(
            client: MockFetcher(result: .failure(SampleError.offline)),
            userDefaults: defaults,
            nowProvider: { fixedNow },
            enableTimers: false
        )
        failingStore.start()

        for _ in 0 ..< 5 {
            await Task.yield()
        }

        switch failingStore.state {
        case let .stale(snapshot, message, _):
            #expect(snapshot.primary.sessionKey == 77)
            #expect(message == "offline")
        default:
            Issue.record("Expected stale state with cached session")
        }

        defaults.removePersistentDomain(forName: suite)
    }
}
