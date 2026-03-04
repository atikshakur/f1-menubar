import Foundation
import Testing
@testable import F1MenuBar

struct SessionDisplayNameTests {
    @Test
    func mapsPracticeSessionsToFpLabels() {
        let now = Date(timeIntervalSince1970: 1_000)
        let end = now.addingTimeInterval(3_600)

        #expect(makeSession(sessionName: "Practice 1", start: now, end: end).displaySessionName == "FP1")
        #expect(makeSession(sessionName: "Practice 2", start: now, end: end).displaySessionName == "FP2")
        #expect(makeSession(sessionName: "Practice 3", start: now, end: end).displaySessionName == "FP3")
    }

    @Test
    func mapsSprintQualifyingToSq() {
        let now = Date(timeIntervalSince1970: 1_000)
        let end = now.addingTimeInterval(3_600)

        #expect(makeSession(sessionName: "Sprint Qualifying", start: now, end: end).displaySessionName == "SQ")
    }

    @Test
    func preservesSprintQualifyingRaceAsRequested() {
        let now = Date(timeIntervalSince1970: 1_000)
        let end = now.addingTimeInterval(3_600)

        #expect(makeSession(sessionName: "Sprint", start: now, end: end).displaySessionName == "Sprint")
        #expect(makeSession(sessionName: "Qualifying", start: now, end: end).displaySessionName == "Qualifying")
        #expect(makeSession(sessionName: "Race", start: now, end: end).displaySessionName == "Race")
    }
}
