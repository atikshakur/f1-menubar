import AppKit
import SwiftUI

struct MenuBarContentView: View {
    @ObservedObject var store: SessionStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            content
            Divider()
            Button("Refresh now") {
                store.refreshNow()
            }
            Button("Open OpenF1") {
                if let url = URL(string: "https://openf1.org") {
                    NSWorkspace.shared.open(url)
                }
            }
            Divider()
            Button("Quit") {
                NSApp.terminate(nil)
            }
        }
        .padding(12)
        .frame(minWidth: 320)
    }

    @ViewBuilder
    private var content: some View {
        switch store.state {
        case .loading:
            Text("Loading next F1 session...")
                .font(.headline)

        case let .live(snapshot, lastUpdated):
            sessionBlock(
                title: "Live now: \(snapshot.primary.sessionName)",
                session: snapshot.primary,
                countdownLabel: "Ends in \(store.countdownText(until: snapshot.primary.dateEnd))",
                lastUpdated: lastUpdated,
                status: nil
            )
            if let next = snapshot.secondary {
                Divider()
                sessionBlock(
                    title: "Next: \(next.sessionName)",
                    session: next,
                    countdownLabel: "Starts in \(store.countdownText(until: next.dateStart))",
                    lastUpdated: nil,
                    status: nil
                )
            }

        case let .upcoming(snapshot, lastUpdated):
            sessionBlock(
                title: "Next: \(snapshot.primary.sessionName)",
                session: snapshot.primary,
                countdownLabel: "Starts in \(store.countdownText(until: snapshot.primary.dateStart))",
                lastUpdated: lastUpdated,
                status: nil
            )

        case let .noUpcoming(lastUpdated):
            Text("No upcoming sessions found")
                .font(.headline)
            if let lastUpdated {
                Text("Last updated: \(store.lastUpdatedText(lastUpdated))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

        case let .stale(snapshot, message, lastUpdated):
            sessionBlock(
                title: snapshot.isLive ? "Live now: \(snapshot.primary.sessionName)" : "Next: \(snapshot.primary.sessionName)",
                session: snapshot.primary,
                countdownLabel: snapshot.isLive
                    ? "Ends in \(store.countdownText(until: snapshot.primary.dateEnd))"
                    : "Starts in \(store.countdownText(until: snapshot.primary.dateStart))",
                lastUpdated: lastUpdated,
                status: "Stale data: \(message)"
            )

        case let .error(message, lastUpdated):
            Text("Unable to load sessions")
                .font(.headline)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if let lastUpdated {
                Text("Last updated: \(store.lastUpdatedText(lastUpdated))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private func sessionBlock(
        title: String,
        session: OpenF1Session,
        countdownLabel: String,
        lastUpdated: Date?,
        status: String?
    ) -> some View {
        Text(title)
            .font(.headline)
        Text(store.localDateTimeText(session.dateStart))
            .font(.subheadline)
        Text(countdownLabel)
            .font(.subheadline)
        if let location = session.locationSummary {
            Text(location)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        if let status {
            Text(status)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        if let lastUpdated {
            Text("Last updated: \(store.lastUpdatedText(lastUpdated))")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
