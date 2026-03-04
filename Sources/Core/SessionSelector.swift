import Foundation

enum SessionSelection: Equatable {
    case live(current: OpenF1Session, next: OpenF1Session?)
    case upcoming(OpenF1Session)
    case none
}

enum SessionSelector {
    static func select(from sessions: [OpenF1Session], now: Date) -> SessionSelection {
        let sorted = sessions.sorted { lhs, rhs in
            lhs.dateStart < rhs.dateStart
        }

        let liveSession = sorted.first { $0.isLive(at: now) }
        let nextUpcoming = sorted.first { $0.dateStart > now }

        if let liveSession {
            return .live(current: liveSession, next: nextUpcoming)
        }

        if let nextUpcoming {
            return .upcoming(nextUpcoming)
        }

        return .none
    }
}
