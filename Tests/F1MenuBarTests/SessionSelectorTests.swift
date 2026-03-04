import Foundation
import Testing
@testable import F1MenuBar

struct SessionSelectorTests {
    @Test
    func prefersLiveSessionWhenWithinRange() {
        let now = Date(timeIntervalSince1970: 1_000)
        let live = makeSession(
            sessionKey: 1,
            sessionName: "Practice 2",
            start: now.addingTimeInterval(-300),
            end: now.addingTimeInterval(1_200)
        )
        let next = makeSession(
            sessionKey: 2,
            sessionName: "Qualifying",
            start: now.addingTimeInterval(7_200),
            end: now.addingTimeInterval(10_800)
        )

        let selection = SessionSelector.select(from: [next, live], now: now)

        switch selection {
        case let .live(current, upcoming):
            #expect(current.sessionKey == 1)
            #expect(upcoming?.sessionKey == 2)
        default:
            Issue.record("Expected live selection")
        }
    }

    @Test
    func selectsEarliestUpcomingWhenNoLiveSession() {
        let now = Date(timeIntervalSince1970: 2_000)
        let later = makeSession(
            sessionKey: 5,
            sessionName: "Race",
            start: now.addingTimeInterval(8_000),
            end: now.addingTimeInterval(10_000)
        )
        let sooner = makeSession(
            sessionKey: 4,
            sessionName: "Sprint",
            start: now.addingTimeInterval(4_000),
            end: now.addingTimeInterval(5_000)
        )

        let selection = SessionSelector.select(from: [later, sooner], now: now)

        switch selection {
        case let .upcoming(session):
            #expect(session.sessionKey == 4)
        default:
            Issue.record("Expected upcoming selection")
        }
    }

    @Test
    func returnsNoneWhenNoFutureOrLiveSessions() {
        let now = Date(timeIntervalSince1970: 3_000)
        let finished = makeSession(
            sessionKey: 7,
            sessionName: "Practice 1",
            start: now.addingTimeInterval(-4_000),
            end: now.addingTimeInterval(-2_000)
        )

        let selection = SessionSelector.select(from: [finished], now: now)

        #expect(selection == .none)
    }
}
