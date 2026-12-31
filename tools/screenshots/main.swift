import Cocoa
import SwiftUI

final class ActiveWindow: NSWindow {
    override var isKeyWindow: Bool { true }
    override var isMainWindow: Bool { true }
    override var canBecomeKey: Bool { true }
    @objc(hasKeyAppearance) var keyLook: Bool { true }
    @objc(_hasKeyAppearance) var keyLook2: Bool { true }
    @objc(_hasMainAppearance) var mainLook: Bool { true }
    @objc(hasMainAppearance) var mainLook2: Bool { true }
    @objc(_hasActiveAppearance) var activeLook: Bool { true }
    @objc(_hasActiveControls) var activeControls: Bool { true }
}

let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
app.appearance = NSAppearance(named: .aqua)
Settings.registerDefaults()
UserDefaults.standard.register(defaults: [Settings.awakeWithLidClosedKey: true, Settings.offlineMinutesKey: 30, Settings.lidSoundVolumeKey: 55])

func draw(_ text: Strings, to path: String) throws {
    let status = Status()
    status.mode = .awake
    let host = NSHostingController(rootView: SettingsView(status: status, text: text, hasLid: true, hasBattery: true, setAwake: { _ in }, changed: {}, playSound: {}, playLowBattery: {}, chooseFile: {})
        .environment(\.controlActiveState, .key))
    let window = ActiveWindow(contentViewController: host)
    window.styleMask = [.titled, .closable]
    window.title = "Dont Sleep: \(text.settings)"
    window.setContentSize(host.view.fittingSize)
    RunLoop.main.run(until: Date() + 0.8)
    window.makeFirstResponder(nil)
    let frame = window.contentView!.superview!
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(frame.bounds.width * 2), pixelsHigh: Int(frame.bounds.height * 2), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = frame.bounds.size
    frame.cacheDisplay(in: frame.bounds, to: rep)

    let size = frame.bounds.size, side: CGFloat = 56, top: CGFloat = 38, bottom: CGFloat = 74
    let canvas = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int((size.width + side * 2) * 2), pixelsHigh: Int((size.height + top + bottom) * 2), bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    canvas.size = NSSize(width: size.width + side * 2, height: size.height + top + bottom)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: canvas)
    let rect = NSRect(x: side, y: bottom, width: size.width, height: size.height)
    let shape = NSBezierPath(roundedRect: rect, xRadius: 16, yRadius: 16)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor.black.withAlphaComponent(0.36)
    shadow.shadowBlurRadius = 48
    shadow.shadowOffset = NSSize(width: 0, height: -20)
    shadow.set()
    NSColor.white.setFill()
    shape.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGraphicsContext.saveGraphicsState()
    shape.addClip()
    rep.draw(in: rect)
    NSGraphicsContext.restoreGraphicsState()
    NSColor.black.withAlphaComponent(0.25).setStroke()
    shape.lineWidth = 0.5
    shape.stroke()
    NSGraphicsContext.restoreGraphicsState()
    try canvas.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
    print("Screenshot written to \(path)")
}

try draw(.english, to: "Resources/settings.png")
try draw(.portuguese, to: "Resources/settings.pt-BR.png")
