import SwiftUI

enum Mode {
    case normal, awake, offline, failed
}

final class Status: ObservableObject {
    @Published var mode = Mode.normal
}

struct SettingsView: View {
    @ObservedObject var status: Status
    @AppStorage(Settings.requireInternetKey) private var requireInternet = true
    @AppStorage(Settings.offlineMinutesKey) private var offlineMinutes = 5
    @AppStorage(Settings.awakeWithLidClosedKey) private var awakeWithLidClosed = false
    @AppStorage(Settings.lidSoundKey) private var lidSound = true
    let text: Strings
    let hasLid: Bool
    let setAwake: (Bool) -> Void
    let changed: () -> Void
    let playSound: () -> Void

    var body: some View {
        Form {
            Section { mainSwitch }
            if status.mode != .normal {
                Section(text.optionsTitle) {
                    option("wifi.slash", .blue, text.internetTitle, text.internetDetail, $requireInternet)
                    if requireInternet { delay }
                }
                if hasLid {
                    Section {
                        option("laptopcomputer", .purple, text.lidTitle, text.lidDetail, $awakeWithLidClosed)
                        if awakeWithLidClosed {
                            sound
                            Label(text.lidWarning, systemImage: "exclamationmark.triangle.fill")
                                .font(.callout)
                                .foregroundStyle(.orange)
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .scrollDisabled(true)
        .frame(width: 500)
        .fixedSize()
        .onChange(of: requireInternet) { changed() }
        .onChange(of: awakeWithLidClosed) { changed() }
    }

    private var mainSwitch: some View {
        Toggle(isOn: Binding(get: { status.mode != .normal }, set: setAwake)) {
            HStack(spacing: 14) {
                tile(modeSymbol, modeColor, size: 52)
                VStack(alignment: .leading, spacing: 3) {
                    Text(text.awakeOption).font(.title2.bold())
                    Text(modeDetail).font(.callout).foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 6)
        }
        .toggleStyle(.switch)
    }

    private var delay: some View {
        HStack(spacing: 6) {
            Text(text.offlineTitle)
            Spacer()
            TextField(text.offlineTitle, value: minutes, format: .number)
                .labelsHidden()
                .multilineTextAlignment(.trailing)
                .textFieldStyle(.roundedBorder)
                .frame(width: 48)
            Stepper(text.offlineTitle, value: minutes, in: Settings.offlineMinutesRange).labelsHidden()
            Text(minutes.wrappedValue == 1 ? text.minute : text.minutes).foregroundStyle(.secondary)
        }
        .padding(.leading, 40)
    }

    private var sound: some View {
        Toggle(isOn: $lidSound) {
            HStack(spacing: 8) {
                Text(text.soundTitle)
                Button(action: playSound) {
                    Image(systemName: "play.circle.fill").font(.title3)
                }
                .buttonStyle(.borderless)
                .help(text.soundPreview)
                .accessibilityLabel(text.soundPreview)
            }
        }
        .toggleStyle(.switch)
        .padding(.leading, 40)
    }

    private var minutes: Binding<Int> {
        Binding(get: { Settings.clamp(offlineMinutes) }, set: { offlineMinutes = Settings.clamp($0) })
    }

    private func option(_ symbol: String, _ color: Color, _ title: String, _ detail: String, _ value: Binding<Bool>) -> some View {
        Toggle(isOn: value) {
            HStack(spacing: 12) {
                tile(symbol, color, size: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                    Text(detail).font(.callout).foregroundStyle(.secondary)
                }
            }
        }
        .toggleStyle(.switch)
    }

    private func tile(_ symbol: String, _ color: Color, size: CGFloat) -> some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.46, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(color.gradient, in: RoundedRectangle(cornerRadius: size * 0.24, style: .continuous))
            .accessibilityHidden(true)
    }

    private var modeSymbol: String {
        switch status.mode {
        case .normal: "moon.zzz.fill"
        case .awake: "cup.and.saucer.fill"
        case .offline: "wifi.slash"
        case .failed: "exclamationmark.triangle.fill"
        }
    }

    private var modeColor: Color {
        switch status.mode {
        case .normal: .indigo
        case .awake: .orange
        case .offline: .gray
        case .failed: .red
        }
    }

    private var modeDetail: String {
        switch status.mode {
        case .normal: text.normalDetail
        case .awake: text.awakeDetail
        case .offline: text.offlineDetail
        case .failed: text.failedDetail
        }
    }
}
