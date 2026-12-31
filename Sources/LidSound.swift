import AVFoundation

enum LidSound: String, CaseIterable {
    case clown, squirrel, robot, monster, ghost, aliens, bubbles, giant, grandma, choir

    static let custom = "custom"

    var url: URL? { Bundle.main.url(forResource: rawValue, withExtension: "m4a", subdirectory: "Sounds") }
}

final class LidSoundPlayer: NSObject, AVAudioPlayerDelegate {
    static let longestPlay: TimeInterval = 30
    var volume: Float = 1
    private(set) var player: AVAudioPlayer?
    private var stopTimer: Timer?
    private let output = OutputVolume()

    private static var folder: URL {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(Bundle.main.bundleIdentifier ?? "local.michel.dont-sleep")
    }

    private static var customURL: URL? {
        guard let file = UserDefaults.standard.string(forKey: Settings.customSoundFileKey) else { return nil }
        let url = folder.appendingPathComponent(file)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    static var selectedURL: URL? {
        let choice = Settings.lidSoundChoice
        if choice == LidSound.custom, let customURL { return customURL }
        return (LidSound(rawValue: choice) ?? .clown).url
    }

    func play(alwaysAudible: Bool = false) {
        stop()
        guard let url = Self.selectedURL,
              let player = (try? AVAudioPlayer(contentsOf: url)) ?? LidSound.clown.url.flatMap({ try? AVAudioPlayer(contentsOf: $0) })
        else { return }
        player.volume = volume
        player.delegate = self
        if alwaysAudible { output.makeAudible() }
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
