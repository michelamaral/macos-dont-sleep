<p align="center"><img src="Resources/icon.png" width="160" alt="Dont Sleep icon: a wide-awake coffee cup under the moon"></p>

# Dont Sleep

**English** | [Português (Brasil)](README.pt-BR.md)

A macOS menu bar app that keeps your Mac awake while it is online.

It is meant for a Mac you need to reach remotely. When the internet goes down, staying awake only drains the battery, so the app lets the Mac sleep.

## Usage

Click the menu bar icon to switch modes. Right-click it to open the menu.

| In the menu bar | Meaning | Does the Mac sleep? |
|---|---|---|
| **Default** | The mode is off | Yes, as usual |
| **Never sleeps** | The mode is on and the Mac is online | No; only the display turns off |
| **No internet** | The mode is on, but the connection is down | Yes, until the connection returns |

The app opens when you log in and remembers the last mode.

### Language

The app is available in English and Brazilian Portuguese. By default it follows the macOS language: Portuguese if the system is in Portuguese, English otherwise. To pick another one, right-click the icon and open **Language**.

## Installation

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
| `./uninstall.sh` | Removes the app, the login item and the saved preferences |

The scripts print their messages in Portuguese.

## Limitations

- Closing the lid still puts the Mac to sleep.
- If the Mac falls asleep while offline, it does not wake up when the connection returns.
- The mode also applies on battery power.

## How it works

The app holds a macOS power assertion (`PreventUserIdleSystemSleep`), which blocks idle sleep. To check whether it is active:

```bash
pmset -g assertions | grep "Dont Sleep"
```

While the mode is on, the app requests `captive.apple.com` every 60 seconds and on every network change:

1. After about 5 minutes without a response, it allows sleep. This delay ignores short drops.
2. When the connection returns, it blocks sleep again.

## Development

The code is in `Sources/`: `DontSleepApp.swift` holds the app, and `Language.swift` holds the text for each language.

The icon is drawn in code, in `tools/make-icon.swift`. After changing it, generate the files with `./tools/make-icon.sh` and run `./install.sh`.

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
