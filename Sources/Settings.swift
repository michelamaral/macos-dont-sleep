import SwiftUI

enum Settings {
    static let requireInternetKey = "requireInternet"
    static let awakeWithLidClosedKey = "awakeWithLidClosed"

    static func registerDefaults() {
        UserDefaults.standard.register(defaults: [requireInternetKey: true, awakeWithLidClosedKey: false])
    }

    static var requireInternet: Bool { UserDefaults.standard.bool(forKey: requireInternetKey) }
    static var awakeWithLidClosed: Bool { UserDefaults.standard.bool(forKey: awakeWithLidClosedKey) }
}

struct SettingsView: View {
    @AppStorage(Settings.requireInternetKey) private var requireInternet = true
    @AppStorage(Settings.awakeWithLidClosedKey) private var awakeWithLidClosed = false
    let text: Strings
    let hasLid: Bool
    let changed: () -> Void

    var body: some View {
        Form {
            Section {
                option(text.internetTitle, text.internetDetail, $requireInternet)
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

    private func option(_ title: String, _ detail: String, _ value: Binding<Bool>) -> some View {
        Toggle(isOn: value) {
            Text(title)
            Text(detail)
        }
        .toggleStyle(.switch)
    }
}
