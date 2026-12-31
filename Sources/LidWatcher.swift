import Foundation
import IOKit
import os

final class LidWatcher {
    private static let clamshellStateChange: UInt32 = 0xE003_4100
    private let log = Logger(subsystem: "local.michel.dont-sleep", category: "lid")
    private let port = IONotificationPortCreate(kIOMainPortDefault)
    private var notifier: io_object_t = 0
    private var wasClosed = false
    private let onClose: () -> Void
    private let onOpen: () -> Void

    init(onClose: @escaping () -> Void, onOpen: @escaping () -> Void) {
        self.onClose = onClose
        self.onOpen = onOpen
    }

    func start() -> Bool {
        let root = IOServiceGetMatchingService(kIOMainPortDefault, IOServiceMatching("IOPMrootDomain"))
        defer { IOObjectRelease(root) }
        IONotificationPortSetDispatchQueue(port, .main)
        let context = Unmanaged.passUnretained(self).toOpaque()
        return IOServiceAddInterestNotification(port, root, kIOGeneralInterest, { context, _, type, argument in
            guard let context, type == LidWatcher.clamshellStateChange else { return }
            let bits = UInt(bitPattern: argument)
            Unmanaged<LidWatcher>.fromOpaque(context).takeUnretainedValue()
                .changed(closed: bits & 1 != 0, sleeps: bits & 2 != 0)
        }, context, &notifier) == kIOReturnSuccess
    }

    func changed(closed: Bool, sleeps: Bool) {
        log.notice("lid closed=\(closed, privacy: .public) causesSleep=\(sleeps, privacy: .public)")
        if closed && !wasClosed { onClose() }
        if !closed && wasClosed { onOpen() }
        wasClosed = closed
    }
}
