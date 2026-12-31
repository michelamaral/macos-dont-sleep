import Cocoa
import IOKit
import IOKit.pwr_mgt

final class LidControl {
    private(set) var isHeld = false
    private var timer: Timer?
    private var wakeObserver: NSObjectProtocol?

    static var hasLid: Bool {
        let root = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"))
        defer { IOObjectRelease(root) }
        return IORegistryEntryCreateCFProperty(root, "AppleClamshellState" as CFString, kCFAllocatorDefault, 0) != nil
    }

    init() {
        wakeObserver = NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didWakeNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self, self.isHeld else { return }
            _ = self.send(true)
        }
        if UserDefaults.standard.bool(forKey: "lidHeld") {
            isHeld = true
            hold(false)
        }
    }

    func hold(_ wanted: Bool) {
        guard wanted != isHeld else { return }
        guard send(wanted) else { return }
        isHeld = wanted
        UserDefaults.standard.set(wanted, forKey: "lidHeld")
        timer?.invalidate()
        timer = nil
        guard wanted else { return }
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in _ = self?.send(true) }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func send(_ disableLidSleep: Bool) -> Bool {
        let root = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"))
        defer { IOObjectRelease(root) }
        var connection: io_connect_t = 0
        guard IOServiceOpen(root, mach_task_self_, 0, &connection) == kIOReturnSuccess else { return false }
        defer { IOServiceClose(connection) }
        var value: UInt64 = disableLidSleep ? 1 : 0
        return IOConnectCallScalarMethod(connection, UInt32(kPMSetClamshellSleepState), &value, 1, nil, nil) == kIOReturnSuccess
    }
}
