import SwiftUI

enum Settings {
    static let requireInternetKey = "requireInternet"
    static let awakeWithLidClosedKey = "awakeWithLidClosed"
    static let offlineMinutesKey = "offlineMinutes"
    static let offlineMinutesRange = 1...120

    static func registerDefaults() {
        UserDefaults.standard.register(defaults: [requireInternetKey: true, awakeWithLidClosedKey: false, offlineMinutesKey: 5])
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

    static var awakeWithLidClosed: Bool { UserDefaults.standard.bool(forKey: awakeWithLidClosedKey) }
}

struct SettingsView: View {
    @AppStorage(Settings.requireInternetKey) private var requireInternet = true
    @AppStorage(Settings.awakeWithLidClosedKey) private var awakeWithLidClosed = false
    @AppStorage(Settings.offlineMinutesKey) private var offlineMinutes = 5
    let text: Strings
    let hasLid: Bool
    let changed: () -> Void

    var body: some View {
        Form {
            Section {
                option(text.internetTitle, text.internetDetail, $requireInternet)
                if requireInternet {
                    LabeledContent(text.offlineTitle) {
                        HStack(spacing: 6) {
                            TextField(text.offlineTitle, value: minutes, format: .number)
                                .labelsHidden()
                                .multilineTextAlignment(.trailing)
                                .textFieldStyle(.roundedBorder)
                                .frame(width: 52)
                            Text(text.minutes)
                            Stepper(text.offlineTitle, value: minutes, in: Settings.offlineMinutesRange)
                                .labelsHidden()
                        }
                    }
                }
                if hasLid {
                    option(text.lidTitle, text.lidDetail, $awakeWithLidClosed)
                    if awakeWithLidClosed {
                        Label(text.lidWarning, systemImage: "exclamationmark.triangle.fill")
                            .font(.callout)
                            .foregroundStyle(.orange)
                    }
                }
            } footer: {
                Text(text.settingsNote).font(.callout).foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .fixedSize()
        .onChange(of: requireInternet) { changed() }
        .onChange(of: awakeWithLidClosed) { changed() }
    }

    private var minutes: Binding<Int> {
        Binding(get: { Settings.clamp(offlineMinutes) }, set: { offlineMinutes = Settings.clamp($0) })
    }

    private func option(_ title: String, _ detail: String, _ value: Binding<Bool>) -> some View {
        Toggle(isOn: value) {
            Text(title)
            Text(detail)
        }
        .toggleStyle(.switch)
    }
}
