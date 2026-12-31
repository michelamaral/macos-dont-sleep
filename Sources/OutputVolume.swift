import AudioToolbox
import Foundation

final class OutputVolume {
    static let audible: Float = 0.5
    private static let savedKey = "savedOutput"

    init() {
        restore()
    }

    func makeAudible() {
        guard UserDefaults.standard.dictionary(forKey: Self.savedKey) == nil,
              let device = Self.defaultDevice(), let id = Self.identifier(of: device) else { return }
        let volume = Self.volume(of: device)
        let muted = Self.isMuted(device)
        let tooLow = volume.map { $0 < Self.audible } ?? false
        guard tooLow || muted == true else { return }
        var saved: [String: Any] = ["device": id]
        if let volume { saved["volume"] = volume }
        if let muted { saved["muted"] = muted }
        UserDefaults.standard.set(saved, forKey: Self.savedKey)
        if tooLow { Self.setVolume(Self.audible, of: device) }
        if muted == true { Self.setMuted(false, of: device) }
        if let applied = Self.volume(of: device) {
            saved["applied"] = applied
            UserDefaults.standard.set(saved, forKey: Self.savedKey)
        }
    }

    func restore() {
        guard let saved = UserDefaults.standard.dictionary(forKey: Self.savedKey) else { return }
        UserDefaults.standard.removeObject(forKey: Self.savedKey)
        guard let id = saved["device"] as? String, let device = Self.device(with: id) else { return }
        if let applied = saved["applied"] as? Float, let now = Self.volume(of: device), abs(now - applied) > 0.02 { return }
        if saved["muted"] as? Bool == true { Self.setMuted(true, of: device) }
        if let volume = saved["volume"] as? Float { Self.setVolume(volume, of: device) }
    }

    private static func address(_ selector: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope = kAudioDevicePropertyScopeOutput) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
    }

    private static func read<Value: BitwiseCopyable>(_ object: AudioObjectID, _ address: AudioObjectPropertyAddress, into value: inout Value) -> Bool {
        var address = address
        var size = UInt32(MemoryLayout<Value>.size)
        guard AudioObjectHasProperty(object, &address) else { return false }
        return AudioObjectGetPropertyData(object, &address, 0, nil, &size, &value) == noErr
    }

    private static func write<Value: BitwiseCopyable>(_ object: AudioObjectID, _ address: AudioObjectPropertyAddress, _ value: Value) {
        var address = address
        var value = value
        var settable = DarwinBoolean(false)
        guard AudioObjectHasProperty(object, &address),
              AudioObjectIsPropertySettable(object, &address, &settable) == noErr, settable.boolValue else { return }
        AudioObjectSetPropertyData(object, &address, 0, nil, UInt32(MemoryLayout<Value>.size), &value)
    }

    static func defaultDevice() -> AudioObjectID? {
        var device = AudioObjectID(kAudioObjectUnknown)
        let found = read(AudioObjectID(kAudioObjectSystemObject), address(kAudioHardwarePropertyDefaultOutputDevice, kAudioObjectPropertyScopeGlobal), into: &device)
        return found && device != kAudioObjectUnknown ? device : nil
    }

    private static func identifier(of device: AudioObjectID) -> String? {
        var id: Unmanaged<CFString>?
        guard read(device, address(kAudioDevicePropertyDeviceUID, kAudioObjectPropertyScopeGlobal), into: &id) else { return nil }
        return id?.takeRetainedValue() as String?
    }

    private static func device(with id: String) -> AudioObjectID? {
        var list = address(kAudioHardwarePropertyDevices, kAudioObjectPropertyScopeGlobal)
        let system = AudioObjectID(kAudioObjectSystemObject)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(system, &list, 0, nil, &size) == noErr else { return nil }
        var devices = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(system, &list, 0, nil, &size, &devices) == noErr else { return nil }
        return devices.first { identifier(of: $0) == id }
    }

    static func volume(of device: AudioObjectID) -> Float? {
        var volume: Float32 = 0
        return read(device, address(kAudioHardwareServiceDeviceProperty_VirtualMainVolume), into: &volume) ? volume : nil
    }

    static func setVolume(_ volume: Float, of device: AudioObjectID) {
        write(device, address(kAudioHardwareServiceDeviceProperty_VirtualMainVolume), Float32(volume))
    }

    static func isMuted(_ device: AudioObjectID) -> Bool? {
        var muted: UInt32 = 0
        return read(device, address(kAudioDevicePropertyMute), into: &muted) ? muted != 0 : nil
    }

    static func setMuted(_ muted: Bool, of device: AudioObjectID) {
        write(device, address(kAudioDevicePropertyMute), UInt32(muted ? 1 : 0))
    }
}
