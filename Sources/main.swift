import Cocoa

let app = NSApplication.shared
let delegate = DontSleepApp()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
