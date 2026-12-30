#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

app="build/Modo Repouso.app"
rm -rf build
mkdir -p "$app/Contents/MacOS"
cp Resources/Info.plist "$app/Contents/Info.plist"
swiftc -O Sources/main.swift -o "$app/Contents/MacOS/ModoRepouso"
codesign --force -s - "$app"
codesign --verify "$app"
echo "Compilado em $PWD/$app"
