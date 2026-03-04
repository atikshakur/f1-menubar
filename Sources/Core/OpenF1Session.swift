import Foundation

struct OpenF1Session: Codable, Equatable {
    let sessionKey: Int
    let meetingKey: Int
    let meetingName: String?
    let sessionName: String
    let sessionType: String?
    let dateStart: Date
    let dateEnd: Date
    let countryName: String?
    let location: String?

    enum CodingKeys: String, CodingKey {
        case sessionKey = "session_key"
        case meetingKey = "meeting_key"
        case meetingName = "meeting_name"
        case sessionName = "session_name"
        case sessionType = "session_type"
        case dateStart = "date_start"
        case dateEnd = "date_end"
        case countryName = "country_name"
        case location
    }

    init(
        sessionKey: Int,
        meetingKey: Int,
        meetingName: String? = nil,
        sessionName: String,
        sessionType: String?,
        dateStart: Date,
        dateEnd: Date,
        countryName: String?,
        location: String?
    ) {
        self.sessionKey = sessionKey
        self.meetingKey = meetingKey
        self.meetingName = meetingName
        self.sessionName = sessionName
        self.sessionType = sessionType
        self.dateStart = dateStart
        self.dateEnd = dateEnd
        self.countryName = countryName
        self.location = location
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        sessionKey = try container.decode(Int.self, forKey: .sessionKey)
        meetingKey = try container.decode(Int.self, forKey: .meetingKey)
        meetingName = try container.decodeIfPresent(String.self, forKey: .meetingName)
        sessionName = try container.decode(String.self, forKey: .sessionName)
        sessionType = try container.decodeIfPresent(String.self, forKey: .sessionType)

        let startString = try container.decode(String.self, forKey: .dateStart)
        let endString = try container.decode(String.self, forKey: .dateEnd)

        guard let parsedStart = OpenF1DateParser.parse(startString),
              let parsedEnd = OpenF1DateParser.parse(endString) else {
            throw DecodingError.dataCorrupted(
                .init(codingPath: container.codingPath, debugDescription: "Invalid date format")
            )
        }

        dateStart = parsedStart
        dateEnd = parsedEnd
        countryName = try container.decodeIfPresent(String.self, forKey: .countryName)
        location = try container.decodeIfPresent(String.self, forKey: .location)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(sessionKey, forKey: .sessionKey)
        try container.encode(meetingKey, forKey: .meetingKey)
        try container.encodeIfPresent(meetingName, forKey: .meetingName)
        try container.encode(sessionName, forKey: .sessionName)
        try container.encodeIfPresent(sessionType, forKey: .sessionType)
        try container.encode(OpenF1DateParser.string(from: dateStart), forKey: .dateStart)
        try container.encode(OpenF1DateParser.string(from: dateEnd), forKey: .dateEnd)
        try container.encodeIfPresent(countryName, forKey: .countryName)
        try container.encodeIfPresent(location, forKey: .location)
    }

    func isLive(at now: Date) -> Bool {
        dateStart <= now && now < dateEnd
    }

    var locationSummary: String? {
        switch (location, countryName) {
        case let (location?, country?) where !location.isEmpty && !country.isEmpty:
            return "\(location), \(country)"
        case let (location?, _) where !location.isEmpty:
            return location
        case let (_, country?) where !country.isEmpty:
            return country
        default:
            return nil
        }
    }

    var grandPrixName: String {
        if let meetingName, !meetingName.isEmpty {
            return meetingName
        }
        if let countryName, !countryName.isEmpty {
            return "\(countryName) GP"
        }
        if let location, !location.isEmpty {
            return "\(location) GP"
        }
        return "F1 GP"
    }

    var displaySessionName: String {
        switch sessionName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "practice 1", "free practice 1":
            return "FP1"
        case "practice 2", "free practice 2":
            return "FP2"
        case "practice 3", "free practice 3":
            return "FP3"
        case "sprint qualifying":
            return "SQ"
        case "sprint":
            return "Sprint"
        case "qualifying":
            return "Qualifying"
        case "race":
            return "Race"
        default:
            return sessionName
        }
    }
}

enum OpenF1DateParser {
    private static func makeFractionalFormatter() -> ISO8601DateFormatter {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }

    private static func makeStandardFormatter() -> ISO8601DateFormatter {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }

    static func parse(_ raw: String) -> Date? {
        let fractionalFormatter = makeFractionalFormatter()
        if let date = fractionalFormatter.date(from: raw) {
            return date
        }
        let standardFormatter = makeStandardFormatter()
        return standardFormatter.date(from: raw)
    }

    static func string(from date: Date) -> String {
        let fractionalFormatter = makeFractionalFormatter()
        return fractionalFormatter.string(from: date)
    }
}
