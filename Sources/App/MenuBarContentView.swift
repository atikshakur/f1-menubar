import AppKit
import SwiftUI

struct MenuBarContentView: View {
    @ObservedObject var store: SessionStore
    @ObservedObject var launchAtLoginManager: LaunchAtLoginManager

    var body: some View {
        Group {
            content
            Divider()
            Toggle(
                "Start at Login",
                isOn: Binding(
                    get: { launchAtLoginManager.isEnabled },
                    set: { launchAtLoginManager.setEnabled($0) }
                )
            )
            if launchAtLoginManager.requiresApproval {
                Button("Open Login Items Settings") {
                    launchAtLoginManager.openLoginItemsSettings()
                }
            }
            Divider()
            Button("Quit") {
                NSApp.terminate(nil)
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch store.state {
        case .loading:
            Text("Loading next F1 session...")

        case let .live(snapshot, lastUpdated):
            sessionBlock(
                title: "Live now: \(snapshot.primary.grandPrixName) \(snapshot.primary.displaySessionName)",
                session: snapshot.primary,
                countdownLabel: "Ends in \(store.countdownText(until: snapshot.primary.dateEnd))",
                lastUpdated: lastUpdated,
                status: nil
            )
            if let next = snapshot.secondary {
                Divider()
                sessionBlock(
                    title: "Next: \(next.grandPrixName) \(next.displaySessionName)",
                    session: next,
                    countdownLabel: "Starts in \(store.countdownText(until: next.dateStart))",
                    lastUpdated: nil,
                    status: nil
                )
            }

        case let .upcoming(snapshot, lastUpdated):
            sessionBlock(
                title: "Next: \(snapshot.primary.grandPrixName) \(snapshot.primary.displaySessionName)",
                session: snapshot.primary,
                countdownLabel: "Starts in \(store.countdownText(until: snapshot.primary.dateStart))",
                lastUpdated: lastUpdated,
                status: nil
            )

        case let .noUpcoming(lastUpdated):
            Text("No upcoming sessions found")
            if let lastUpdated {
                Text("Last updated: \(store.lastUpdatedText(lastUpdated))")
            }

        case let .stale(snapshot, message, lastUpdated):
            sessionBlock(
                title: snapshot.isLive
                    ? "Live now: \(snapshot.primary.grandPrixName) \(snapshot.primary.displaySessionName)"
                    : "Next: \(snapshot.primary.grandPrixName) \(snapshot.primary.displaySessionName)",
                session: snapshot.primary,
                countdownLabel: snapshot.isLive
                    ? "Ends in \(store.countdownText(until: snapshot.primary.dateEnd))"
                    : "Starts in \(store.countdownText(until: snapshot.primary.dateStart))",
                lastUpdated: lastUpdated,
                status: "Stale data: \(message)"
            )

        case let .error(message, lastUpdated):
            Text("Unable to load sessions")
            Text(message)
            if let lastUpdated {
                Text("Last updated: \(store.lastUpdatedText(lastUpdated))")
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
        Text(store.localDateTimeText(session.dateStart))
        Text(countdownLabel)
        if let location = session.locationSummary {
            Text(location)
        }
        if let status {
            Text(status)
        }
        if let lastUpdated {
            Text("Last updated: \(store.lastUpdatedText(lastUpdated))")
        }
    }
}
