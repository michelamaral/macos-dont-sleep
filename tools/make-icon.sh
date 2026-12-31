#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p build
swiftc tools/make-icon.swift -o build/make-icon
rm -rf build/AppIcon.iconset
build/make-icon build/AppIcon.iconset
iconutil -c icns build/AppIcon.iconset -o Resources/AppIcon.icns
cp build/AppIcon.iconset/icon_256x256@2x.png Resources/icon.png
echo "Icon written to Resources/"
