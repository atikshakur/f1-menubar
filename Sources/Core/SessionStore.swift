import Combine
import Foundation

struct SessionSnapshot: Codable, Equatable {
    let primary: OpenF1Session
    let secondary: OpenF1Session?
    let isLive: Bool
}

enum SessionDisplayState: Equatable {
    case loading
    case live(snapshot: SessionSnapshot, lastUpdated: Date?)
    case upcoming(snapshot: SessionSnapshot, lastUpdated: Date?)
    case noUpcoming(lastUpdated: Date?)
    case stale(snapshot: SessionSnapshot, message: String, lastUpdated: Date?)
    case error(message: String, lastUpdated: Date?)
}

@MainActor
final class SessionStore: ObservableObject {
    @Published private(set) var state: SessionDisplayState = .loading

    private enum Freshness {
        case loading
        case fresh
        case stale(String)
        case error(String)
    }

    private struct CachePayload: Codable {
        let sessions: [OpenF1Session]
        let lastSuccessfulFetch: Date
    }

    private let client: OpenF1Fetching
    private let userDefaults: UserDefaults
    private let nowProvider: () -> Date
    private let refreshInterval: TimeInterval
    private let countdownInterval: TimeInterval
    private let enableTimers: Bool

    private let cacheKey = "f1.menu.sessions.cache.v1"

    private var refreshTimer: Timer?
    private var countdownTimer: Timer?
    private var started = false

    private var sessions: [OpenF1Session] = []
    private var lastSuccessfulFetch: Date?
    private var freshness: Freshness = .loading

    private var now: Date {
        nowProvider()
    }

    init(
        client: OpenF1Fetching,
        userDefaults: UserDefaults = .standard,
        nowProvider: @escaping () -> Date = Date.init,
        refreshInterval: TimeInterval = 15 * 60,
        countdownInterval: TimeInterval = 60,
        enableTimers: Bool = true
    ) {
        self.client = client
        self.userDefaults = userDefaults
        self.nowProvider = nowProvider
        self.refreshInterval = refreshInterval
        self.countdownInterval = countdownInterval
        self.enableTimers = enableTimers
    }

    func start() {
        guard !started else { return }
        started = true

        loadCache()
        if enableTimers {
            startTimers()
        }

        Task {
            await fetchAndUpdate()
        }
    }

    func refreshNow() {
        Task {
            await fetchAndUpdate()
        }
    }

    var menuBarTitle: String {
        switch state {
        case .loading:
            return "F1 | Loading..."

        case let .live(snapshot, _):
            let session = snapshot.primary
            let countdown = CountdownFormatter.menuBar(until: session.dateEnd, now: now)
            return "\(session.grandPrixName) | \(session.displaySessionName) | LIVE (\(countdown) left) | \(localDateTimeText(session.dateStart))"

        case let .upcoming(snapshot, _):
            let session = snapshot.primary
            let countdown = CountdownFormatter.menuBar(until: session.dateStart, now: now)
            return "\(session.grandPrixName) | \(session.displaySessionName) | in \(countdown) | \(localDateTimeText(session.dateStart))"

        case let .stale(snapshot, _, _):
            let session = snapshot.primary
            if snapshot.isLive {
                let countdown = CountdownFormatter.menuBar(until: session.dateEnd, now: now)
                return "\(session.grandPrixName) | \(session.displaySessionName) | LIVE (\(countdown) left) | \(localDateTimeText(session.dateStart))"
            }
            let countdown = CountdownFormatter.menuBar(until: session.dateStart, now: now)
            return "\(session.grandPrixName) | \(session.displaySessionName) | in \(countdown) | \(localDateTimeText(session.dateStart))"

        case .noUpcoming, .error:
            return "F1 | No session"
        }
    }

    func localDateTimeText(_ date: Date) -> String {
        TimeFormatting.localDateTime(date)
    }

    func countdownText(until date: Date) -> String {
        CountdownFormatter.detailed(until: date, now: now)
    }

    func lastUpdatedText(_ date: Date) -> String {
        TimeFormatting.lastUpdated(date)
    }

    private func startTimers() {
        countdownTimer = Timer.scheduledTimer(withTimeInterval: countdownInterval, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                self.recomputeState()
            }
        }

        refreshTimer = Timer.scheduledTimer(withTimeInterval: refreshInterval, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                await self.fetchAndUpdate()
            }
        }
    }

    private func fetchAndUpdate() async {
        let fetchTime = now

        do {
            let fetched = try await client.fetchSessions(now: fetchTime)
            sessions = fetched
            freshness = .fresh
            lastSuccessfulFetch = fetchTime
            persistCache()
            recomputeState()
        } catch {
            let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            if sessions.isEmpty {
                freshness = .error(message)
            } else {
                freshness = .stale(message)
            }
            recomputeState()
        }
    }

    private func recomputeState() {
        let selection = SessionSelector.select(from: sessions, now: now)

        switch freshness {
        case .loading:
            if sessions.isEmpty {
                state = .loading
            } else {
                state = mapFreshState(from: selection)
            }

        case .fresh:
            state = mapFreshState(from: selection)

        case let .stale(message):
            if let snapshot = snapshot(from: selection) {
                state = .stale(snapshot: snapshot, message: message, lastUpdated: lastSuccessfulFetch)
            } else {
                state = .error(message: message, lastUpdated: lastSuccessfulFetch)
            }

        case let .error(message):
            state = .error(message: message, lastUpdated: lastSuccessfulFetch)
        }
    }

    private func mapFreshState(from selection: SessionSelection) -> SessionDisplayState {
        switch selection {
        case let .live(current, next):
            let snapshot = SessionSnapshot(primary: current, secondary: next, isLive: true)
            return .live(snapshot: snapshot, lastUpdated: lastSuccessfulFetch)

        case let .upcoming(upcoming):
            let snapshot = SessionSnapshot(primary: upcoming, secondary: nil, isLive: false)
            return .upcoming(snapshot: snapshot, lastUpdated: lastSuccessfulFetch)

        case .none:
            return .noUpcoming(lastUpdated: lastSuccessfulFetch)
        }
    }

    private func snapshot(from selection: SessionSelection) -> SessionSnapshot? {
        switch selection {
        case let .live(current, next):
            return SessionSnapshot(primary: current, secondary: next, isLive: true)
        case let .upcoming(upcoming):
            return SessionSnapshot(primary: upcoming, secondary: nil, isLive: false)
        case .none:
            return nil
        }
    }

    private func loadCache() {
        guard let data = userDefaults.data(forKey: cacheKey) else {
            return
        }

        do {
            let payload = try JSONDecoder().decode(CachePayload.self, from: data)
            sessions = payload.sessions
            lastSuccessfulFetch = payload.lastSuccessfulFetch
            freshness = .fresh
            recomputeState()
        } catch {
            freshness = .loading
        }
    }

    private func persistCache() {
        guard let lastSuccessfulFetch else { return }

        do {
            let payload = CachePayload(sessions: sessions, lastSuccessfulFetch: lastSuccessfulFetch)
            let data = try JSONEncoder().encode(payload)
            userDefaults.set(data, forKey: cacheKey)
        } catch {
            // Best-effort cache write.
        }
    }
}
