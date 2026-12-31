import SwiftUI

enum Settings {
    static let requireInternetKey = "requireInternet"
    static let awakeWithLidClosedKey = "awakeWithLidClosed"
    static let lidSoundKey = "lidSound"
    static let offlineMinutesKey = "offlineMinutes"
    static let offlineMinutesRange = 1...120

    static func registerDefaults() {
        UserDefaults.standard.register(defaults: [requireInternetKey: true, awakeWithLidClosedKey: false, lidSoundKey: true, offlineMinutesKey: 5])
    }

    static var requireInternet: Bool { UserDefaults.standard.bool(forKey: requireInternetKey) }
    static var offlineSeconds: TimeInterval {
        if UserDefaults.standard.object(forKey: "graceSeconds") != nil {
            return UserDefaults.standard.double(forKey: "graceSeconds")
        }
        return TimeInterval(clamp(UserDefaults.standard.integer(forKey: offlineMinutesKey)) * 60)
    }

    static func clamp(_ minutes: Int) -> Int {
        min(max(minutes, offlineMinutesRange.lowerBound), offlineMinutesRange.upperBound)
    }

    static var lidSound: Bool { UserDefaults.standard.bool(forKey: lidSoundKey) }
    static var awakeWithLidClosed: Bool { UserDefaults.standard.bool(forKey: awakeWithLidClosedKey) }
}
