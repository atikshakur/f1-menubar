import Foundation

struct CountdownFormatter {
    static func menuBar(until target: Date, now: Date) -> String {
        let remainingMinutes = max(0, Int((target.timeIntervalSince(now) / 60).rounded(.down)))
        return compactString(minutes: remainingMinutes)
    }

    static func detailed(until target: Date, now: Date) -> String {
        let remainingMinutes = max(0, Int((target.timeIntervalSince(now) / 60).rounded(.down)))
        return compactString(minutes: remainingMinutes)
    }

    private static func compactString(minutes totalMinutes: Int) -> String {
        let days = totalMinutes / (24 * 60)
        let hours = (totalMinutes % (24 * 60)) / 60
        let minutes = totalMinutes % 60

        if days > 0 {
            if hours > 0 {
                return "\(days)d \(hours)h"
            }
            return "\(days)d"
        }

        if hours > 0 {
            if minutes > 0 {
                return "\(hours)h \(minutes)m"
            }
            return "\(hours)h"
        }

        return "\(minutes)m"
    }
}
