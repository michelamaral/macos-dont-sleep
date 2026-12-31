#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

ARCHS="arm64 x86_64" ./build.sh
mkdir -p build/disk
cp -R "build/Dont Sleep.app" build/disk/
ln -s /Applications build/disk/Applications
hdiutil create -quiet -volname "Dont Sleep" -srcfolder build/disk -format UDZO -ov build/Dont-Sleep.dmg
echo "Packaged $PWD/build/Dont-Sleep.dmg"
