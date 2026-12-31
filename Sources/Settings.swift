import SwiftUI

enum Settings {
    static let requireInternetKey = "requireInternet"
    static let awakeWithLidClosedKey = "awakeWithLidClosed"
    static let lidSoundKey = "lidSound"
    static let lidSoundChoiceKey = "lidSoundChoice"
    static let lidSoundVolumeKey = "lidSoundVolume"
    static let lidSoundVolumeRange = 5...100
    static let customSoundFileKey = "customSoundFile"
    static let customSoundNameKey = "customSoundName"
    static let offlineMinutesKey = "offlineMinutes"
    static let offlineMinutesRange = 1...120

    static let lowBatteryKey = "lowBattery"
    static let lowBatteryPercentKey = "lowBatteryPercent"
    static let lowBatteryRange = 5...50

    static func registerDefaults() {
        UserDefaults.standard.register(defaults: [requireInternetKey: true, awakeWithLidClosedKey: false, lidSoundKey: true, lidSoundChoiceKey: LidSound.clown.rawValue, lidSoundVolumeKey: 50, offlineMinutesKey: 5, lowBatteryKey: true, lowBatteryPercentKey: 10])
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

    static func clampBattery(_ percent: Int) -> Int {
        min(max(percent, lowBatteryRange.lowerBound), lowBatteryRange.upperBound)
    }

    static var lowBattery: Bool { UserDefaults.standard.bool(forKey: lowBatteryKey) }
    static var lowBatteryPercent: Int { clampBattery(UserDefaults.standard.integer(forKey: lowBatteryPercentKey)) }
    static var lidSoundChoice: String { UserDefaults.standard.string(forKey: lidSoundChoiceKey) ?? LidSound.clown.rawValue }
    static var lidSoundVolume: Float {
        let percent = UserDefaults.standard.integer(forKey: lidSoundVolumeKey)
        return Float(min(max(percent, lidSoundVolumeRange.lowerBound), lidSoundVolumeRange.upperBound)) / 100
    }
    static var lidSound: Bool { UserDefaults.standard.bool(forKey: lidSoundKey) }
    static var awakeWithLidClosed: Bool { UserDefaults.standard.bool(forKey: awakeWithLidClosedKey) }
}
