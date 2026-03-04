import Foundation
import Testing
@testable import F1MenuBar

struct DateParsingTests {
    @Test
    func parsesFractionalSecondsDate() throws {
        let json = """
        {
          "session_key": 100,
          "meeting_key": 200,
          "session_name": "Practice 1",
          "date_start": "2026-03-15T04:30:00.123000+00:00",
          "date_end": "2026-03-15T05:30:00.000000+00:00",
          "country_name": "Australia",
          "location": "Melbourne"
        }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(OpenF1Session.self, from: json)

        let expected = OpenF1DateParser.parse("2026-03-15T04:30:00.123000+00:00")
        #expect(decoded.dateStart == expected)
    }

    @Test
    func parsesNonFractionalDate() throws {
        let json = """
        {
          "session_key": 101,
          "meeting_key": 201,
          "session_name": "Race",
          "date_start": "2026-03-16T06:00:00+00:00",
          "date_end": "2026-03-16T08:00:00+00:00",
          "country_name": "Australia",
          "location": "Melbourne"
        }
        """.data(using: .utf8)!

        let decoded = try JSONDecoder().decode(OpenF1Session.self, from: json)

        let expected = OpenF1DateParser.parse("2026-03-16T06:00:00+00:00")
        #expect(decoded.dateStart == expected)
    }
}
