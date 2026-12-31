import Foundation
import ServiceManagement

enum LoginItem {
    private static let decidedKey = "loginItemDecided"
    private static let agent = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/LaunchAgents/local.michel.dont-sleep.plist")

    private static var hasAgent: Bool { FileManager.default.fileExists(atPath: agent.path) }
    static var isOn: Bool { hasAgent || SMAppService.mainApp.status == .enabled }

    static func enableOnFirstLaunch() {
        guard !UserDefaults.standard.bool(forKey: decidedKey), Bundle.main.bundlePath.contains("/Applications/") else { return }
        if hasAgent {
            UserDefaults.standard.set(true, forKey: decidedKey)
        } else {
            set(true)
        }
    }

    static func set(_ wanted: Bool) {
        do {
            if wanted {
                try SMAppService.mainApp.register()
            } else {
                if hasAgent { try FileManager.default.removeItem(at: agent) }
                if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
            }
            UserDefaults.standard.set(true, forKey: decidedKey)
        } catch {
            NSLog("Could not change the login item: %@", String(describing: error))
            if wanted { SMAppService.openSystemSettingsLoginItems() }
        }
    }
}
