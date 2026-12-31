import AVFoundation

enum SoundMaker {
    private static let rate = 44100.0

    private enum Message: CaseIterable {
        case lidClosed, lowBattery

        var phrase: String { self == .lidClosed ? "Don't sleep!" : "Low battery!" }
        func url(_ sound: LidSound) -> URL { self == .lidClosed ? sound.url : sound.batteryURL }
    }

    private struct Tune {
        let intro: [Int]
        let backing: [Int]
        let ending: [Int]
        let introStep: Double
        let beat: Double

        static let all = [
            "happy": Tune(intro: [79, 84, 88, 91, 96], backing: [60, 67, 64, 67], ending: [91, 96], introStep: 0.1, beat: 0.17),
            "spooky": Tune(intro: [76, 75, 72, 68, 64], backing: [52, 55, 58, 55], ending: [63, 57], introStep: 0.15, beat: 0.28),
            "space": Tune(intro: [72, 78, 74, 80, 86], backing: [60, 66, 62, 68], ending: [90, 78], introStep: 0.09, beat: 0.13),
            "heavy": Tune(intro: [55, 55, 60, 63, 67], backing: [43, 43, 50, 46], ending: [55, 48], introStep: 0.13, beat: 0.24),
            "waltz": Tune(intro: [72, 76, 79, 84, 88], backing: [48, 64, 67], ending: [83, 84], introStep: 0.13, beat: 0.22)
        ]
    }

    private struct Recipe {
        let voice: String
        let pace: Int
        let pitch: Double
        let tune: String
    }

    private static let recipes: [LidSound: Recipe] = [
        .clown: Recipe(voice: "Jester", pace: 175, pitch: 1, tune: "happy"),
        .squirrel: Recipe(voice: "Samantha", pace: 125, pitch: 1.45, tune: "happy"),
        .robot: Recipe(voice: "Zarvox", pace: 175, pitch: 1, tune: "space"),
        .monster: Recipe(voice: "Fred", pace: 175, pitch: 1.3, tune: "heavy"),
        .ghost: Recipe(voice: "Whisper", pace: 130, pitch: 0.9, tune: "spooky"),
        .aliens: Recipe(voice: "Trinoids", pace: 150, pitch: 1.1, tune: "space"),
        .bubbles: Recipe(voice: "Bubbles", pace: 150, pitch: 1, tune: "waltz"),
        .giant: Recipe(voice: "Ralph", pace: 150, pitch: 0.72, tune: "heavy"),
        .grandma: Recipe(voice: "Grandma (English (US))", pace: 150, pitch: 1.05, tune: "waltz"),
        .choir: Recipe(voice: "Good News", pace: 150, pitch: 1, tune: "waltz")
    ]

    static func makeMissing() {
        let missing = Message.allCases.flatMap { message in LidSound.allCases.map { ($0, message) } }
            .filter { !FileManager.default.fileExists(atPath: $1.url($0).path) }
        guard !missing.isEmpty else { return }
        DispatchQueue.global(qos: .utility).async {
            for (sound, message) in missing {
                do {
                    try make(sound, message)
                } catch {
                    NSLog("Could not make the sound %@: %@", sound.rawValue, String(describing: error))
                }
            }
        }
    }

    private static func make(_ sound: LidSound, _ message: Message) throws {
        let files = FileManager.default
        let work = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try files.createDirectory(at: work, withIntermediateDirectories: true)
        defer { try? files.removeItem(at: work) }
        let recipe = recipes[sound]!
        let spoken = work.appendingPathComponent("voice.aiff")
        if try !say(message.phrase, recipe, voice: recipe.voice, to: spoken) { _ = try say(message.phrase, recipe, voice: nil, to: spoken) }
        let mixed = work.appendingPathComponent("sound.m4a")
        try mix(loadVoice(spoken), recipe, falling: message == .lowBattery, to: mixed)
        let url = message.url(sound)
        try files.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? files.removeItem(at: url)
        try files.moveItem(at: mixed, to: url)
    }

    private static func say(_ phrase: String, _ recipe: Recipe, voice: String?, to url: URL) throws -> Bool {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/say")
        process.arguments = (voice.map { ["-v", $0] } ?? []) + ["-r", String(recipe.pace), "-o", url.path, phrase]
        process.standardError = FileHandle.nullDevice
        try process.run()
        process.waitUntilExit()
        return process.terminationStatus == 0
    }

    private static func mix(_ voice: [Float], _ recipe: Recipe, falling: Bool, to url: URL) throws {
        let tune = Tune.all[recipe.tune]!
        let intro = falling ? tune.intro.reversed() : tune.intro
        let ending = falling ? tune.ending.reversed() : tune.ending
        var mix: [Float] = []
        func add(_ samples: [Float], at time: Double, gain: Float) {
            let start = Int(time * rate)
            if mix.count < start + samples.count { mix += [Float](repeating: 0, count: start + samples.count - mix.count) }
            for (index, sample) in samples.enumerated() { mix[start + index] += sample * gain }
        }

        for (index, note) in intro.enumerated() { add(marimba(note, length: 0.8), at: Double(index) * tune.introStep, gain: 0.5) }

        let phrases = [stretch(voice, by: recipe.pitch), stretch(voice, by: recipe.pitch * 1.14)]
        var time = Double(tune.intro.count) * tune.introStep + 0.45
        let voiceStart = time
        for phrase in phrases {
            add(phrase, at: time, gain: 0.95)
            add(phrase, at: time + 0.085, gain: 0.2)
            time += Double(phrase.count) / rate + 0.22
        }
        var beat = voiceStart
        var step = 0
        while beat < time - 0.1 {
            add(marimba(tune.backing[step % tune.backing.count], length: 0.35), at: beat, gain: 0.2)
            beat += tune.beat
            step += 1
        }
        for (index, note) in ending.enumerated() { add(marimba(note, length: 0.8), at: time + Double(index) * 0.12, gain: 0.5) }

        let format = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 1)!
        let output = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(mix.count))!
        output.frameLength = AVAudioFrameCount(mix.count)
        for (index, sample) in mix.enumerated() { output.floatChannelData![0][index] = tanh(sample * 1.1) * 0.95 }
        let settings: [String: Any] = [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: rate, AVNumberOfChannelsKey: 1]
        try AVAudioFile(forWriting: url, settings: settings).write(from: output)
    }

    private static func loadVoice(_ url: URL) throws -> [Float] {
        let file = try AVAudioFile(forReading: url)
        let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: AVAudioFrameCount(file.length))!
        try file.read(into: buffer)
        let raw = Array(UnsafeBufferPointer(start: buffer.floatChannelData![0], count: Int(buffer.frameLength)))
        let peak = raw.map(abs).max() ?? 0
        guard peak > 0.001 else { throw CocoaError(.fileReadCorruptFile) }
        let first = raw.firstIndex { abs($0) > peak * 0.02 }!
        let last = raw.lastIndex { abs($0) > peak * 0.02 }!
        return stretch(raw[first...last].map { $0 / peak }, by: file.processingFormat.sampleRate / rate)
    }

    private static func stretch(_ samples: [Float], by step: Double) -> [Float] {
        (0..<Int(Double(samples.count - 1) / step)).map { index in
            let position = Double(index) * step
            let whole = Int(position)
            let part = Float(position - Double(whole))
            return samples[whole] * (1 - part) + samples[whole + 1] * part
        }
    }

    private static func marimba(_ note: Int, length: Double) -> [Float] {
        let frequency = 440 * pow(2, Double(note - 69) / 12)
        return (0..<Int(length * rate)).map { index in
            let time = Double(index) / rate
            let attack = min(time / 0.004, 1)
            let body = sin(2 * .pi * frequency * time) * exp(-time * 7)
            let knock = sin(2 * .pi * frequency * 4 * time) * exp(-time * 28) * 0.45
            return Float((body + knock) * attack)
        }
    }
}
