#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

sources=()
for file in Sources/*.swift; do
  [ "$file" = Sources/main.swift ] || sources+=("$file")
done

mkdir -p build
swiftc "${sources[@]}" tools/screenshots/main.swift -o build/make-screenshots
build/make-screenshots
tools/make-site.py
