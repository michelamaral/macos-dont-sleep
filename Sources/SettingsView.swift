import SwiftUI

enum Mode {
    case normal, awake, offline, lowBattery, failed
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
    @AppStorage(Settings.lidSoundChoiceKey) private var lidSoundChoice = LidSound.clown.rawValue
    @AppStorage(Settings.lidSoundVolumeKey) private var lidSoundVolume = 50
    @AppStorage(Settings.customSoundNameKey) private var customSoundName = ""
    @AppStorage(Settings.lowBatteryKey) private var lowBattery = true
    @AppStorage(Settings.lowBatteryPercentKey) private var lowBatteryPercent = 10
    let text: Strings
    let hasLid: Bool
    let hasBattery: Bool
    let setAwake: (Bool) -> Void
    let changed: () -> Void
    let playSound: () -> Void
    let playLowBattery: () -> Void
    let chooseFile: () -> Void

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
                            if lidSound {
                                soundPicker
                                volume
                            }
                            Label(text.lidWarning, systemImage: "exclamationmark.triangle.fill")
                                .font(.callout)
                                .foregroundStyle(.orange)
                        }
                    }
                }
                if hasBattery {
                    Section {
                        option("battery.25percent", .red, text.batteryTitle, text.batteryDetail, $lowBattery)
                        if lowBattery { batteryLimit }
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
        .onChange(of: lowBattery) { changed() }
        .onChange(of: lowBatteryPercent) { changed() }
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

    private var batteryLimit: some View {
        HStack(spacing: 6) {
            Text(text.batteryLimit)
            Spacer()
            TextField(text.batteryLimit, value: batteryPercent, format: .number)
                .labelsHidden()
                .multilineTextAlignment(.trailing)
                .textFieldStyle(.roundedBorder)
                .frame(width: 48)
            Stepper(text.batteryLimit, value: batteryPercent, in: Settings.lowBatteryRange, step: 5).labelsHidden()
            Text("%").foregroundStyle(.secondary)
            playButton(playLowBattery)
        }
        .padding(.leading, 40)
    }

    private var batteryPercent: Binding<Int> {
        Binding(get: { Settings.clampBattery(lowBatteryPercent) }, set: { lowBatteryPercent = Settings.clampBattery($0) })
    }

    private func playButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "play.circle.fill").font(.title2)
        }
        .buttonStyle(.borderless)
        .help(text.soundPreview)
        .accessibilityLabel(text.soundPreview)
    }

    private var sound: some View {
        Toggle(text.soundTitle, isOn: $lidSound)
            .toggleStyle(.switch)
            .padding(.leading, 40)
    }

    private var soundPicker: some View {
        HStack(spacing: 8) {
            Text(text.soundChoice)
            Spacer()
            Picker(text.soundChoice, selection: choice) {
                ForEach(LidSound.allCases, id: \.rawValue) { Text(text.soundNames[$0] ?? $0.rawValue).tag($0.rawValue) }
                Divider()
                if !customSoundName.isEmpty { Text(customSoundName.count > 24 ? customSoundName.prefix(23) + "…" : customSoundName).tag(LidSound.custom) }
                Text(text.chooseFile).tag(Self.chooseFileTag)
            }
            .labelsHidden()
            .fixedSize()
            playButton(playSound)
        }
        .padding(.leading, 40)
    }

    private var volume: some View {
        HStack(spacing: 8) {
            Text(text.soundVolume)
            Spacer()
            Image(systemName: "speaker.fill").foregroundStyle(.secondary).accessibilityHidden(true)
            Slider(value: volumeLevel, in: Double(Settings.lidSoundVolumeRange.lowerBound)...Double(Settings.lidSoundVolumeRange.upperBound)) { editing in
                if !editing { playSound() }
            }
            .labelsHidden()
            .frame(width: 130)
            .accessibilityLabel(text.soundVolume)
            Image(systemName: "speaker.wave.3.fill").foregroundStyle(.secondary).accessibilityHidden(true)
            Text("\(lidSoundVolume)%").monospacedDigit().frame(width: 42, alignment: .trailing)
        }
        .padding(.leading, 40)
    }

    private var volumeLevel: Binding<Double> {
        Binding(get: { Double(lidSoundVolume) }, set: { lidSoundVolume = Int(($0 / 5).rounded()) * 5 })
    }

    private static let chooseFileTag = "choose-file"

    private var choice: Binding<String> {
        Binding(get: { lidSoundChoice }, set: { value in
            if value == Self.chooseFileTag {
                chooseFile()
            } else {
                lidSoundChoice = value
                playSound()
            }
        })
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
        case .lowBattery: "battery.25percent"
        case .failed: "exclamationmark.triangle.fill"
        }
    }

    private var modeColor: Color {
        switch status.mode {
        case .normal: .indigo
        case .awake: .orange
        case .offline: .gray
        case .lowBattery: .red
        case .failed: .red
        }
    }

    private var modeDetail: String {
        switch status.mode {
        case .normal: text.normalDetail
        case .awake: text.awakeDetail
        case .offline: text.offlineDetail
        case .lowBattery: text.lowBatteryDetail
        case .failed: text.failedDetail
        }
    }
}
