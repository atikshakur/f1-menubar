import Foundation
import ServiceManagement

@MainActor
final class LaunchAtLoginManager: ObservableObject {
    @Published private(set) var isEnabled = false
    @Published private(set) var requiresApproval = false
    @Published private(set) var statusMessage: String?

    private let userDefaults: UserDefaults
    private let configuredKey = "f1.menu.launchAtLogin.configured.v1"

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        refreshStatus()
    }

    func configureOnFirstLaunch() {
        guard !userDefaults.bool(forKey: configuredKey) else {
            refreshStatus()
            return
        }

        userDefaults.set(true, forKey: configuredKey)

        if !isEnabled {
            do {
                try SMAppService.mainApp.register()
            } catch {
                statusMessage = "Launch at Login could not be enabled automatically: \(error.localizedDescription)"
            }
        }

        refreshStatus()
    }

    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            statusMessage = nil
        } catch {
            statusMessage = "Launch at Login update failed: \(error.localizedDescription)"
        }

        refreshStatus()
    }

    func openLoginItemsSettings() {
        SMAppService.openSystemSettingsLoginItems()
    }

    func refreshStatus() {
        switch SMAppService.mainApp.status {
        case .enabled:
            isEnabled = true
            requiresApproval = false
            statusMessage = nil

        case .requiresApproval:
            isEnabled = true
            requiresApproval = true
            statusMessage = "Needs approval in System Settings > Login Items."

        case .notRegistered:
            isEnabled = false
            requiresApproval = false
            let hasActionableError =
                statusMessage?.hasPrefix("Launch at Login update failed:") == true ||
                statusMessage?.hasPrefix("Launch at Login could not be enabled automatically:") == true
            if !hasActionableError {
                statusMessage = nil
            }

        case .notFound:
            isEnabled = false
            requiresApproval = false
            statusMessage = "Launch at Login is unavailable for this app build."

        @unknown default:
            isEnabled = false
            requiresApproval = false
            statusMessage = "Unknown Launch at Login status."
        }
    }
}
