#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

app="build/Dont Sleep.app"
rm -rf build
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Resources/Info.plist "$app/Contents/Info.plist"
cp Resources/AppIcon.icns "$app/Contents/Resources/AppIcon.icns"
binaries=()
for arch in ${ARCHS:-$(uname -m)}; do
  swiftc -O -target "$arch-apple-macos14.0" Sources/*.swift -o "build/DontSleep-$arch"
  binaries+=("build/DontSleep-$arch")
done
lipo -create "${binaries[@]}" -output "$app/Contents/MacOS/DontSleep"
codesign --force -s - "$app"
codesign --verify "$app"
echo "Built $PWD/$app"
