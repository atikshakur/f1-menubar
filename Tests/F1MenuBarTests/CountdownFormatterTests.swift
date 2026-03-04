import Foundation
import Testing
@testable import F1MenuBar

struct CountdownFormatterTests {
    @Test
    func formatsZeroMinutes() {
        let now = Date(timeIntervalSince1970: 0)
        let target = now

        #expect(CountdownFormatter.menuBar(until: target, now: now) == "0m")
    }

    @Test
    func formatsFiftyNineMinutes() {
        let now = Date(timeIntervalSince1970: 0)
        let target = now.addingTimeInterval(59 * 60)

        #expect(CountdownFormatter.menuBar(until: target, now: now) == "59m")
    }

    @Test
    func formatsOneHourAndMinutes() {
        let now = Date(timeIntervalSince1970: 0)
        let target = now.addingTimeInterval((1 * 60 + 15) * 60)

        #expect(CountdownFormatter.menuBar(until: target, now: now) == "1h 15m")
    }

    @Test
    func formatsOneDayAndHours() {
        let now = Date(timeIntervalSince1970: 0)
        let target = now.addingTimeInterval((24 * 60 + 180) * 60)

        #expect(CountdownFormatter.menuBar(until: target, now: now) == "1d 3h")
    }
}
