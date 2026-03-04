import Foundation

enum TimeFormatting {
    private static func makeLocalDateFormatter() -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.setLocalizedDateFormatFromTemplate("EEE MMM d h:mm a")
        return formatter
    }

    private static func makeUpdatedAtFormatter() -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        return formatter
    }

    static func localDateTime(_ date: Date) -> String {
        let localDateFormatter = makeLocalDateFormatter()
        return localDateFormatter.string(from: date)
    }

    static func lastUpdated(_ date: Date) -> String {
        let updatedAtFormatter = makeUpdatedAtFormatter()
        return updatedAtFormatter.string(from: date)
    }
}
