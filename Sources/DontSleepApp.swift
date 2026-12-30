import Cocoa
import IOKit.pwr_mgt
import Network

final class DontSleepApp: NSObject, NSApplicationDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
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
        item.menu = makeMenu()
        item.button?.performClick(nil)
        item.menu = nil
    }

    func makeMenu() -> NSMenu {
        let text = Language.current.text
        let menu = NSMenu()
        add(text.normalOption, #selector(useDefault), to: menu, checked: !awake)
        add(text.awakeOption, #selector(useAwake), to: menu, checked: awake)
        menu.addItem(.separator())
        let languages = NSMenu()
        add("\(text.systemLanguage) (\(Language.system.name))", #selector(chooseLanguage), to: languages, checked: Language.chosen == nil)
        languages.addItem(.separator())
        for language in Language.allCases {
            add(language.name, #selector(chooseLanguage), to: languages, checked: Language.chosen == language, value: language.rawValue)
        }
        menu.addItem(withTitle: text.language, action: nil, keyEquivalent: "").submenu = languages
        menu.addItem(.separator())
        add(text.quit, #selector(quitApp), to: menu)
        return menu
    }

    private func add(_ title: String, _ action: Selector, to menu: NSMenu, checked: Bool = false, value: String? = nil) {
        let entry = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
        entry.target = self
        entry.state = checked ? .on : .off
        entry.representedObject = value
    }

    @objc func chooseLanguage(_ sender: NSMenuItem) {
        Language.chosen = (sender.representedObject as? String).flatMap(Language.init)
        refresh()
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
                "Dont Sleep" as CFString, &assertion)
            if result != kIOReturnSuccess { assertion = 0 }
        } else if !hold && assertion != 0 {
            IOPMAssertionRelease(assertion)
            assertion = 0
        }
        let text = Language.current.text
        let label: String
        let symbol: String
        if assertion != 0 {
            (label, symbol) = (text.awake, "cup.and.saucer.fill")
        } else if awake && !online {
            (label, symbol) = (text.offline, "wifi.slash")
        } else if awake {
            (label, symbol) = (text.failed, "exclamationmark.triangle")
        } else {
            (label, symbol) = (text.normal, "moon.zzz")
        }
        item.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: label)
        item.button?.imagePosition = .imageLeading
        item.button?.title = " " + label
        item.button?.toolTip = text.hint
    }
}
