#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

version="$(plutil -extract CFBundleShortVersionString raw Resources/Info.plist)"
notes="$(awk -v version="$version" '/^## /{found = ($2 == version); next} found' CHANGELOG.md | sed '/./,$!d')"

if [ -z "$notes" ]; then
  echo "CHANGELOG.md has no section for version $version" >&2
  exit 1
fi
if git fetch -q --depth 1 origin tag "v$version" 2>/dev/null &&
  ! git diff --quiet "v$version" -- Sources Resources/AppIcon.icns Resources/Info.plist; then
  echo "Version $version is already published and the app changed: raise it in Resources/Info.plist and add it to CHANGELOG.md" >&2
  exit 1
fi
echo "$notes"
