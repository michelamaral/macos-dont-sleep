#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."

output="${1:-build/Sounds}"
work="build/voices"
rm -rf "$output" "$work"
mkdir -p "$output" "$work"
swiftc -O tools/make-sound.swift -o build/make-sound

make_sound() {
  local name="$1" voice="$2" pace="$3" pitch="$4" tune="$5"
  if ! say -v "$voice" -r "$pace" -o "$work/$name.aiff" "Don't sleep!" 2>/dev/null; then
    echo "Voice \"$voice\" is not available, using the system voice for \"$name\"." >&2
    say -r "$pace" -o "$work/$name.aiff" "Don't sleep!"
  fi
  build/make-sound "$work/$name.aiff" "$output/$name.m4a" "$pitch" "$tune"
}

make_sound clown    Jester                 175 1    happy
make_sound squirrel Samantha               125 1.45 happy
make_sound robot    Zarvox                 175 1    space
make_sound monster  Fred                   175 1.3  heavy
make_sound ghost    Whisper                130 0.9  spooky
make_sound aliens   Trinoids               150 1.1  space
make_sound bubbles  Bubbles                150 1    waltz
make_sound giant    Ralph                  150 0.72 heavy
make_sound grandma  "Grandma (English (US))" 150 1.05 waltz
make_sound choir    "Good News"            150 1    waltz

echo "Sounds written to $output"
