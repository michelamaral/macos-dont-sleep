# Dont Sleep

## Settings window

After any change that affects how the settings window looks (`SettingsView.swift`, its text in `Language.swift`, or default values), without being asked:

1. Run `./tools/make-screenshots.sh`. It redraws `Resources/settings.png` (English) and `Resources/settings.pt-BR.png` (Portuguese).
2. Look at both images.
3. Update the settings table and text in `README.md` and `README.pt-BR.md`.
4. Commit the images and READMEs together with the change.

## Language

- Commits, scripts and script messages are in English.
- `README.md` and `README.pt-BR.md` stay in sync. Every text in the app exists in both languages.

## Testing

Never let a test copy of the app use the real `LidControl`: the lid setting is shared by the whole Mac, and a test that releases it puts a closed Mac to sleep.
