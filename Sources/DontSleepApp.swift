import Cocoa
import IOKit.pwr_mgt
import Network
import SwiftUI
import UniformTypeIdentifiers

final class DontSleepApp: NSObject, NSApplicationDelegate {
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private var assertion = IOPMAssertionID(0)
    private var signalSources: [DispatchSourceSignal] = []
    private var settingsWindow: NSWindow?
    private var aboutWindow: NSWindow?
    let status = Status()
    private(set) var lid: LidControl!
    private(set) var lidWatcher: LidWatcher!
    let sounds = LidSoundPlayer()
    private var awake = false
    private var online = true
    private var offlineSince: Date?
    private var timer: Timer?
    private var battery: Battery!
    private var batteryLow = false
    private var warningBattery = false
    private let monitor = NWPathMonitor()
    private let session = URLSession(configuration: .ephemeral)
    private let probeURL = URL(string: UserDefaults.standard.string(forKey: "probeURL") ?? "https://captive.apple.com/hotspot-detect.html")!
    private let interval = UserDefaults.standard.object(forKey: "probeInterval") == nil ? 60 : UserDefaults.standard.double(forKey: "probeInterval")

    func applicationDidFinishLaunching(_ notification: Notification) {
        item.button?.target = self
        item.button?.action = #selector(clicked)
        item.button?.sendAction(on: [.leftMouseUp, .rightMouseUp])
        handle(SIGUSR1) { [weak self] in self?.toggle() }
        handle(SIGTERM) { NSApp.terminate(nil) }
        let firstLaunch = UserDefaults.standard.object(forKey: "awake") == nil
        Settings.registerDefaults()
        SoundMaker.makeMissing()
        LoginItem.enableOnFirstLaunch()
        lid = LidControl()
        lidWatcher = LidWatcher(onClose: { [weak self] in self?.lidClosed() }, onOpen: { [weak self] in self?.sounds.stop() })
        _ = lidWatcher.start()
        awake = UserDefaults.standard.bool(forKey: "awake")
        battery = Battery(onChange: { [weak self] in self?.checkBattery() })
        battery.start()
        checkBattery()
        monitor.pathUpdateHandler = { [weak self] _ in self?.probe() }
        monitor.start(queue: .main)
        let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in self?.probe() }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        if firstLaunch { showSettings() }
    }

    func applicationWillTerminate(_ notification: Notification) {
        sounds.stop()
        lid.hold(false)
    }

    private func lidClosed() {
        guard lid.isHeld, Settings.lidSound, !warningBattery else { return }
        sounds.play()
    }

    func checkBattery(fresh: Bool = false) {
        guard !warningBattery else { return }
        let low = Settings.lowBattery && Battery.isLow(Battery.read(), limit: Settings.lowBatteryPercent, wasLow: batteryLow && !fresh)
        if low && !batteryLow && assertion != 0 {
            warningBattery = true
            sounds.playLowBattery { [weak self] in self?.batteryWarned() }
        } else {
            batteryLow = low
            refresh()
        }
    }

    private func batteryWarned() {
        warningBattery = false
        batteryLow = Settings.lowBattery && Battery.isLow(Battery.read(), limit: Settings.lowBatteryPercent, wasLow: false)
        refresh()
    }

    private func chooseSoundFile() {
        guard let window = settingsWindow else { return }
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.audio]
        panel.message = Language.current.text.chooseFileMessage
        panel.beginSheetModal(for: window) { [weak self] response in
            guard let self, response == .OK, let url = panel.url else { return }
            do {
                try self.sounds.useCustom(url)
                self.sounds.play()
            } catch {
                let alert = NSAlert()
                alert.messageText = Language.current.text.badFile
                alert.informativeText = error.localizedDescription
                DispatchQueue.main.async { alert.beginSheetModal(for: window) }
            }
        }
    }

    private func handle(_ number: Int32, _ action: @escaping () -> Void) {
        signal(number, SIG_IGN)
        let source = DispatchSource.makeSignalSource(signal: number, queue: .main)
        source.setEventHandler(handler: action)
        source.resume()
        signalSources.append(source)
    }

    private func probe() {
        guard awake, Settings.requireInternet else { return }
        var request = URLRequest(url: probeURL, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
        request.httpMethod = "GET"
        session.dataTask(with: request) { [weak self] data, response, _ in
            let reached = (response as? HTTPURLResponse)?.statusCode == 200
                && String(decoding: data ?? Data(), as: UTF8.self).contains("Success")
            DispatchQueue.main.async { self?.connectionChecked(reached) }
        }.resume()
    }

    private func connectionChecked(_ reached: Bool) {
        guard Settings.requireInternet else { return }
        if reached {
            offlineSince = nil
            online = true
        } else {
            let since = offlineSince ?? Date()
            offlineSince = since
            online = Date().timeIntervalSince(since) < Settings.offlineSeconds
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
        add(Settings.requireInternet ? text.awakeOnlineOption : text.awakeOption, #selector(useAwake), to: menu, checked: awake)
        menu.addItem(.separator())
        add(text.settings + "…", #selector(showSettings), to: menu).keyEquivalent = ","
        let languages = NSMenu()
        add("\(text.systemLanguage) (\(Language.system.name))", #selector(chooseLanguage), to: languages, checked: Language.chosen == nil)
        languages.addItem(.separator())
        for language in Language.allCases {
            add(language.name, #selector(chooseLanguage), to: languages, checked: Language.chosen == language, value: language.rawValue)
        }
        menu.addItem(withTitle: text.language, action: nil, keyEquivalent: "").submenu = languages
        add(text.openAtLogin, #selector(toggleLoginItem), to: menu, checked: LoginItem.isOn)
        menu.addItem(.separator())
        add(text.about, #selector(showAbout), to: menu)
        add(text.quit, #selector(quitApp), to: menu)
        return menu
    }

    @discardableResult
    private func add(_ title: String, _ action: Selector, to menu: NSMenu, checked: Bool = false, value: String? = nil) -> NSMenuItem {
        let entry = menu.addItem(withTitle: title, action: action, keyEquivalent: "")
        entry.target = self
        entry.state = checked ? .on : .off
        entry.representedObject = value
        return entry
    }

    @objc func chooseLanguage(_ sender: NSMenuItem) {
        Language.chosen = (sender.representedObject as? String).flatMap(Language.init)
        fillSettingsWindow()
        fillAboutWindow()
        refresh()
    }

    @objc func showSettings() {
        if settingsWindow == nil {
            settingsWindow = makeWindow()
            fillSettingsWindow()
            settingsWindow?.center()
        }
        show(settingsWindow)
    }

    @objc func showAbout() {
        if aboutWindow == nil {
            aboutWindow = makeWindow()
            fillAboutWindow()
            aboutWindow?.center()
        }
        show(aboutWindow)
    }

    private func makeWindow() -> NSWindow {
        let window = NSWindow(contentRect: .zero, styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        return window
    }

    private func show(_ window: NSWindow?) {
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
    }

    private func fillAboutWindow() {
        let language = Language.current
        aboutWindow?.title = language.text.about
        aboutWindow?.contentViewController = NSHostingController(
            rootView: AboutView(text: language.text, websitePath: language == .portuguese ? "pt-BR/" : ""))
    }

    private func fillSettingsWindow() {
        let text = Language.current.text
        settingsWindow?.title = "Dont Sleep: \(text.settings)"
        settingsWindow?.contentViewController = NSHostingController(
            rootView: SettingsView(
                status: status, text: text, hasLid: LidControl.hasLid, hasBattery: Battery.read() != nil,
                setAwake: { [weak self] in self?.setAwake($0) },
                changed: { [weak self] in self?.settingsChanged() },
                playSound: { [weak self] in self?.sounds.play() },
                playLowBattery: { [weak self] in self?.sounds.playLowBattery() },
                chooseFile: { [weak self] in self?.chooseSoundFile() }))
    }

    func settingsChanged() {
        online = true
        offlineSince = nil
        checkBattery(fresh: true)
        probe()
    }

    @objc private func useDefault() { setAwake(false) }
    @objc private func useAwake() { setAwake(true) }
    @objc private func toggleLoginItem() { LoginItem.set(!LoginItem.isOn) }
    @objc private func quitApp() { NSApp.terminate(nil) }
    private func toggle() { setAwake(!awake) }

    func setAwake(_ wanted: Bool) {
        awake = wanted
        online = true
        offlineSince = nil
        UserDefaults.standard.set(wanted, forKey: "awake")
        refresh()
        probe()
    }

    private func refresh() {
        let hold = awake && online && !batteryLow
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
        lid.hold(assertion != 0 && Settings.awakeWithLidClosed)
        let text = Language.current.text
        let mode: Mode
        let label: String
        let symbol: String
        if assertion != 0 {
            (mode, label, symbol) = (.awake, text.awake, "cup.and.saucer.fill")
        } else if awake && batteryLow {
            (mode, label, symbol) = (.lowBattery, text.lowBattery, "battery.25percent")
        } else if awake && !online {
            (mode, label, symbol) = (.offline, text.offline, "wifi.slash")
        } else if awake {
            (mode, label, symbol) = (.failed, text.failed, "exclamationmark.triangle")
        } else {
            (mode, label, symbol) = (.normal, text.normal, "moon.zzz")
        }
        if status.mode != mode { status.mode = mode }
        item.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: label)
        item.button?.imagePosition = .imageLeading
        item.button?.title = " " + label
        item.button?.toolTip = text.hint
    }
}
