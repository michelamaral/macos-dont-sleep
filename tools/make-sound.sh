#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

voice="${VOICE:-Samantha}"
pace="${PACE:-125}"
pitch="${PITCH:-1.45}"
output="${1:-build/LidClosed.m4a}"

mkdir -p build
swiftc -O tools/make-sound.swift -o build/make-sound
if ! say -v "$voice" -r "$pace" -o build/voice.aiff "Don't sleep!" 2>/dev/null; then
  echo "Voice \"$voice\" is not available, using the system voice." >&2
  say -r "$pace" -o build/voice.aiff "Don't sleep!"
fi
rm -f "$output"
build/make-sound build/voice.aiff "$output" "$pitch"
echo "Sound written to $output"
