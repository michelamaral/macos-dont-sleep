import Cocoa
import IOKit.pwr_mgt
import Network

final class SleepModeApp: NSObject, NSApplicationDelegate {
    private let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private var assertion = IOPMAssertionID(0)
    private var signalSource: DispatchSourceSignal?
    private var awake = false
    private var online = true
    private var offlineSince: Date?
    private var timer: Timer?
    private let monitor = NWPathMonitor()
    private let session = URLSession(configuration: .ephemeral)
    private let probeURL = URL(string: UserDefaults.standard.string(forKey: "probeURL") ?? "https://captive.apple.com/hotspot-detect.html")!
    private let grace = UserDefaults.standard.object(forKey: "graceSeconds") == nil ? 300 : UserDefaults.standard.double(forKey: "graceSeconds")
    private let interval = UserDefaults.standard.object(forKey: "probeInterval") == nil ? 60 : UserDefaults.standard.double(forKey: "probeInterval")

    func applicationDidFinishLaunching(_ notification: Notification) {
        item.button?.target = self
        item.button?.action = #selector(clicked)
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        signal(SIGUSR1, SIG_IGN)
        signalSource = DispatchSource.makeSignalSource(signal: SIGUSR1, queue: .main)
        signalSource?.setEventHandler { [weak self] in self?.toggle() }
        signalSource?.resume()
        awake = UserDefaults.standard.bool(forKey: "awake")
        refresh()
        monitor.pathUpdateHandler = { [weak self] _ in self?.probe() }
        monitor.start(queue: .main)
        let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in self?.probe() }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func probe() {
        guard awake else { return }
        var request = URLRequest(url: probeURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
        request.httpMethod = "GET"
        session.dataTask(with: request) { [weak self] data, response, _ in
            let reached = (response as? HTTPURLResponse)?.statusCode == 200
                && String(decoding: data ?? Data(), as: UTF8.self).contains("Success")
            DispatchQueue.main.async { self?.connectionChecked(reached) }
        }.resume()
    }

    private func connectionChecked(_ reached: Bool) {
        if reached {
            offlineSince = nil
            online = true
        } else {
            let since = offlineSince ?? Date()
            offlineSince = since
            if Date().timeIntervalSince(since) >= grace { online = false }
        }
        refresh()
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        if event?.type == .rightMouseUp || event?.modifierFlags.contains(.control) == true {
            showMenu()
        } else {
            toggle()
        }
    }

    private func showMenu() {
        let menu = NSMenu()
        let normal = menu.addItem(withTitle: "Padrão (dorme normalmente)", action: #selector(useDefault), keyEquivalent: "")
        let never = menu.addItem(withTitle: "Nunca dormir (enquanto houver internet)", action: #selector(useAwake), keyEquivalent: "")
        normal.state = awake ? .off : .on
        never.state = awake ? .on : .off
        menu.addItem(.separator())
        let quit = menu.addItem(withTitle: "Sair (volta ao padrão)", action: #selector(quitApp), keyEquivalent: "")
        for entry in [normal, never, quit] { entry.target = self }
        item.menu = menu
        item.button?.performClick(nil)
        item.menu = nil
    }

    @objc private func useDefault() { setAwake(false) }
    @objc private func useAwake() { setAwake(true) }
    @objc private func quitApp() { NSApp.terminate(nil) }
    private func toggle() { setAwake(!awake) }

    private func setAwake(_ wanted: Bool) {
        awake = wanted
        online = true
        offlineSince = nil
        UserDefaults.standard.set(wanted, forKey: "awake")
        refresh()
        probe()
    }

    private func refresh() {
        let hold = awake && online
        if hold && assertion == 0 {
            let result = IOPMAssertionCreateWithName(
                kIOPMAssertionTypePreventUserIdleSystemSleep as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                "Modo Repouso: nunca dormir" as CFString, &assertion)
            if result != kIOReturnSuccess { assertion = 0 }
        } else if !hold && assertion != 0 {
            IOPMAssertionRelease(assertion)
            assertion = 0
        }
        let label: String
        let symbol: String
        if assertion != 0 {
            (label, symbol) = ("Nunca dorme", "cup.and.saucer.fill")
        } else if awake && !online {
            (label, symbol) = ("Sem internet", "wifi.slash")
        } else if awake {
            (label, symbol) = ("Erro", "exclamationmark.triangle")
        } else {
            (label, symbol) = ("Padrão", "moon.zzz")
        }
        item.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: label)
        item.button?.imagePosition = .imageLeading
        item.button?.title = " " + label
        item.button?.toolTip = "Clique para alternar. Clique direito para o menu."
    }
}

let app = NSApplication.shared
let delegate = SleepModeApp()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
