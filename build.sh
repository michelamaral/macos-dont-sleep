#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

app="build/Dont Sleep.app"
rm -rf build
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Resources/Info.plist "$app/Contents/Info.plist"
cp Resources/AppIcon.icns "$app/Contents/Resources/AppIcon.icns"
swiftc -O Sources/main.swift -o "$app/Contents/MacOS/DontSleep"
codesign --force -s - "$app"
codesign --verify "$app"
echo "Compilado em $PWD/$app"
