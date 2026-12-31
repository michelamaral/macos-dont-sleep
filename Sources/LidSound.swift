import AVFoundation

enum LidSound: String, CaseIterable {
    case clown, squirrel, robot, monster, ghost, aliens, bubbles, giant, grandma, choir

    static let custom = "custom"

    var url: URL { LidSoundPlayer.folder.appendingPathComponent("Sounds/\(rawValue).m4a") }
    var batteryURL: URL { LidSoundPlayer.folder.appendingPathComponent("Sounds/\(rawValue)-battery.m4a") }
}

final class LidSoundPlayer: NSObject, AVAudioPlayerDelegate {
    static let longestPlay: TimeInterval = 30
    private static let spare = URL(fileURLWithPath: "/System/Library/Sounds/Funk.aiff")
    var volume: Float = 1
    private(set) var player: AVAudioPlayer?
    private var stopTimer: Timer?
    private var onEnd: (() -> Void)?
    private let output = OutputVolume()

    static var folder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(Bundle.main.bundleIdentifier ?? "local.michel.dont-sleep")
    }

    private static var customURL: URL? {
        guard let file = UserDefaults.standard.string(forKey: Settings.customSoundFileKey) else { return nil }
        let url = folder.appendingPathComponent(file)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    static var selectedURL: URL {
        let choice = Settings.lidSoundChoice
        if choice == LidSound.custom, let customURL { return customURL }
        return (LidSound(rawValue: choice) ?? .clown).url
    }

    func play() {
        play([Self.selectedURL, LidSound.clown.url, Self.spare])
    }

    func playLowBattery(then onEnd: (() -> Void)? = nil) {
        let voice = LidSound(rawValue: Settings.lidSoundChoice) ?? .clown
        play([voice.batteryURL, LidSound.clown.batteryURL, Self.spare], then: onEnd)
    }

    private func play(_ options: [URL], then onEnd: (() -> Void)? = nil) {
        stop()
        guard let player = options.lazy.compactMap({ try? AVAudioPlayer(contentsOf: $0) }).first else {
            onEnd?()
            return
        }
        self.onEnd = onEnd
        player.volume = volume
        player.delegate = self
        output.use(Settings.lidSoundVolume)
        player.play()
        self.player = player
        let timer = Timer(timeInterval: Self.longestPlay, repeats: false) { [weak self] _ in self?.stop() }
        RunLoop.main.add(timer, forMode: .common)
        stopTimer = timer
    }

    func stop() {
        stopTimer?.invalidate()
        stopTimer = nil
        player?.stop()
        player = nil
        output.restore()
        let ended = onEnd
        onEnd = nil
        ended?()
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            if self?.player === player { self?.stop() }
        }
    }

    func useCustom(_ source: URL) throws {
        let test = try AVAudioPlayer(contentsOf: source)
        guard test.duration > 0, test.prepareToPlay() else { throw CocoaError(.fileReadCorruptFile) }
        let files = FileManager.default
        try files.createDirectory(at: Self.folder, withIntermediateDirectories: true)
        let previous = Self.customURL
        let copy = Self.folder.appendingPathComponent("\(UUID().uuidString).\(source.pathExtension)")
        try files.copyItem(at: source, to: copy)
        let defaults = UserDefaults.standard
        defaults.set(copy.lastPathComponent, forKey: Settings.customSoundFileKey)
        defaults.set(source.deletingPathExtension().lastPathComponent, forKey: Settings.customSoundNameKey)
        defaults.set(LidSound.custom, forKey: Settings.lidSoundChoiceKey)
        if let previous { try? files.removeItem(at: previous) }
    }
}
