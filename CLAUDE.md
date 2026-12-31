# Dont Sleep

## Settings window

After any change that affects how the settings window looks (`SettingsView.swift`, its text in `Language.swift`, or default values), without being asked:

1. Run `./tools/make-screenshots.sh`. It rebuilds the website too, and redraws `Resources/settings.png` (English) and `Resources/settings.pt-BR.png` (Portuguese).
2. Look at both images.
3. Update the settings table and text in `README.md` and `README.pt-BR.md`.
4. Commit the images and READMEs together with the change.

## Website and download

- The website text is in `site/text.json`, in both languages. After editing `site/`, run `./tools/make-site.py`. Never edit `docs/` by hand. When a feature changes, check whether the website text is still true.
- Pushing a change in `Sources/` to `main` publishes a new download. First raise both version numbers in `Resources/Info.plist` (`MAJOR.MINOR.PATCH`: new feature raises MINOR, fix raises PATCH) and add a section to `CHANGELOG.md`, written for users. `./tools/check-version.sh` checks this, and GitHub refuses to publish without it.
- Do not put recordings of macOS voices in the repository or in the download. The app makes the sounds on each Mac.
- Do not run `./install.sh` while the lid is closed: it restarts the app, and the Mac falls asleep.

## Language

- Commits, scripts and script messages are in English.
- `README.md` and `README.pt-BR.md` stay in sync. Every text in the app exists in both languages.

## Testing

Never let a test copy of the app use the real `LidControl`: the lid setting is shared by the whole Mac, and a test that releases it puts a closed Mac to sleep.
