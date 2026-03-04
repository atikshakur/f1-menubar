import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApplication.shared.setActivationPolicy(.accessory)
    }
}

@main
struct F1MenuBarApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @StateObject private var store: SessionStore
    @StateObject private var launchAtLoginManager: LaunchAtLoginManager

    init() {
        let store = SessionStore(client: OpenF1Client())
        let launchAtLoginManager = LaunchAtLoginManager()
        _store = StateObject(wrappedValue: store)
        _launchAtLoginManager = StateObject(wrappedValue: launchAtLoginManager)
        store.start()
        launchAtLoginManager.configureOnFirstLaunch()
    }

    var body: some Scene {
        MenuBarExtra {
            MenuBarContentView(
                store: store,
                launchAtLoginManager: launchAtLoginManager
            )
        } label: {
            Text(store.menuBarTitle)
                .lineLimit(1)
        }
        .menuBarExtraStyle(.menu)
    }
}
