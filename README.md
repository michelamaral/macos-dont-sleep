<p align="center"><img src="Resources/icon.png" width="160" alt="Dont Sleep icon: a wide-awake coffee cup under the moon"></p>

# Dont Sleep

**English** | [Português (Brasil)](README.pt-BR.md)

A macOS menu bar app that keeps your Mac awake while it is online.

**[Download for Mac](https://github.com/michelamaral/macos-dont-sleep/releases/latest/download/Dont-Sleep.dmg)** · [Website](https://michelamaral.github.io/macos-dont-sleep/)

It is meant for a Mac you need to reach remotely. When the internet goes down, staying awake only drains the battery, so the app lets the Mac sleep.

## Usage

Click the menu bar icon to switch modes. Right-click it to open the menu.

| In the menu bar | Meaning | Does the Mac sleep? |
|---|---|---|
| **Default** | The mode is off | Yes, as usual |
| **Never sleeps** | The mode is on and the Mac is online | No; only the display turns off |
| **No internet** | The mode is on, but the connection is down | Yes, until the connection returns |
| **Low battery** | The mode is on, but the battery is running low | Yes, until you plug in the charger |

The app opens when you log in and remembers the last mode. To see which version you have, right-click the icon and open **About Dont Sleep**. The [changelog](CHANGELOG.md) lists what changed in each one.

### Settings

Right-click the icon and open **Settings…**. The main switch, **Never sleep**, changes the mode. The options below appear only while it is on.

<p align="center"><img src="Resources/settings.png" width="500" alt="The Dont Sleep settings window, with the internet, lid, sound and battery options"></p>

| Option | Default | What it does |
|---|---|---|
| **Sleep when there is no internet** | On | When the connection drops, the Mac sleeps as usual. Turn it off to stay awake even while offline |
| **Sleep after how long without internet?** | 5 min | How long to wait before allowing sleep, from 1 to 120 minutes |
| **Stay awake with the lid closed** | Off | Keeps the Mac running with the lid closed. For MacBooks only |
| **Play a sound when the lid closes** | On | Plays a warning when the lid closes. Only shown while the lid option is on |
| **Which sound?** | Clown | 10 sounds to choose from, or an audio file of your own. The play button lets you hear it |
| **At what volume?** | 50% | How loud the sound plays, from 5% to 100% |
| **Sleep when the battery is running low** | On | Plays a warning, then lets the Mac sleep. Only shown on Macs with a battery |
| **Warn at what battery level?** | 10% | The battery level that triggers the warning, from 5% to 50% |

With both lid options on, closing the lid plays a sound, so you know the Mac is still awake. The built-in ones are a short tune and a funny voice saying "Don't sleep! Don't sleep!": clown, squirrel, robot, little monster, ghost, aliens, underwater, giant, grandma and choir.

Your own file can be in any audio format macOS plays, such as MP3, M4A, WAV or AIFF. The app keeps a copy, so you can move or delete the original. The sound plays for up to 30 seconds and stops when you open the lid.

The sound always plays at the volume you chose, even if the Mac is muted or its volume is higher or lower. When it ends, the app puts the volume and the mute state back. If you change the volume while the sound plays, your change stays.

When the battery runs low, a short tune plays and the voice you chose for the lid says "Low battery! Low battery!", at the same volume. With an audio file of your own, the clown says it. The app stops holding the Mac awake only after the warning ends, so the Mac can sleep before the battery is empty. When you plug in the charger, **Never sleep** works again by itself.

Do not put the Mac in a bag while the lid option is in use: it can overheat and drain the battery.

### Language

The app is available in English and Brazilian Portuguese. By default it follows the macOS language: Portuguese if the system is in Portuguese, English otherwise. To pick another one, right-click the icon and open **Language**.

## Installation

You need macOS 14 or later, on an Apple or Intel Mac.

1. Download [Dont-Sleep.dmg](https://github.com/michelamaral/macos-dont-sleep/releases/latest/download/Dont-Sleep.dmg), open it and drag **Dont Sleep** to **Applications**.
2. Open the app. The first time, macOS blocks it because it is not registered with Apple. Close the warning, open **System Settings → Privacy & Security**, scroll down and click **Open Anyway**.
3. In the settings window that opens, turn on **Never sleep**.

The app opens at login. To change that, right-click the icon and use **Open at login**.

To remove it, turn off **Open at login**, quit the app and drag it from **Applications** to the Trash.

### Build it yourself

You need the Xcode Command Line Tools:

```bash
xcode-select --install
```

Then, in the project folder:

```bash
./install.sh
```

| Script | What it does |
|---|---|
| `./install.sh` | Builds the app, installs it in `~/Applications` and opens it at login. Run it again to update |
| `./build.sh` | Only builds, into `build/` |
| `./package.sh` | Builds for Apple and Intel Macs and creates `build/Dont-Sleep.dmg` |
| `./uninstall.sh` | Removes the app, the login item and the saved preferences |

## Limitations

- Closing the lid puts the Mac to sleep, unless the lid option is on.
- If the Mac falls asleep while offline, it does not wake up when the connection returns.
- The mode also applies on battery power, until the battery reaches the level you chose.
- If the Mac fell asleep because of a low battery, you may need to wake it after plugging in the charger.

## How it works

The app holds a macOS power assertion (`PreventUserIdleSystemSleep`), which blocks idle sleep. To check whether it is active:

```bash
pmset -g assertions | grep "Dont Sleep"
```

The lid option uses `kPMSetClamshellSleepState`, a macOS power management call that needs no administrator password. macOS clears it when the Mac wakes up, so the app sends it again every second. The app restores the normal behavior when it quits.

While the mode is on and the internet option is enabled, the app requests `captive.apple.com` every 60 seconds and on every network change:

1. After the configured time without a response, it allows sleep. The delay ignores short drops. It can take up to 1 extra minute, because of the interval between checks.
2. When the connection returns, it blocks sleep again.

## Development

The code is in `Sources/`: `DontSleepApp.swift` holds the app, `SettingsView.swift` the settings window, `AboutView.swift` the About window, `Settings.swift` the saved options, `LidControl.swift` the lid option, `LidWatcher.swift` the lid sensor, `Battery.swift` the battery level, `LidSound.swift` plays the sounds, `SoundMaker.swift` creates them, `LoginItem.swift` opens the app at login, and `Language.swift` the text for each language.

The icon is drawn in code, in `tools/make-icon.swift`. After changing it, generate the files with `./tools/make-icon.sh` and run `./install.sh`.

The settings screenshots are drawn from the app itself. After changing the window, run `./tools/make-screenshots.sh` to update them in both languages, here and on the website.

The website is made from `site/` by `./tools/make-site.py`, which writes to `docs/`. GitHub Pages serves that folder.

Every change to the app on `main` makes GitHub build it and publish the download. The version comes from `Resources/Info.plist`, and the release notes from `CHANGELOG.md`. GitHub refuses to publish a changed app under a version that is already out.

The built-in sounds are made on your Mac, the first time the app opens, by `SoundMaker.swift`, with voices that come with macOS. Each recipe sets the voice, the pace, the pitch and the tune.

To switch modes from the terminal:

```bash
kill -USR1 $(pgrep -x DontSleep)
```

To simulate an outage without turning Wi-Fi off, serve a file containing the word `Success`:

```bash
mkdir -p build/www && echo Success > build/www/ok
python3 -m http.server 18765 --bind 127.0.0.1 -d build/www
```

In another terminal, open the app with shorter times:

```bash
"build/Dont Sleep.app/Contents/MacOS/DontSleep" -awake YES -probeURL http://127.0.0.1:18765/ok -graceSeconds 6 -probeInterval 1
```

To test another language, add `-language en` or `-language pt-BR`.

Stop the server: within seconds the app shows **No internet**. Start it again, and it returns to **Never sleeps**.

## License

[MIT](LICENSE)
