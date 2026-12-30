#!/bin/bash
set -euo pipefail

label="local.michel.modo-repouso"
launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
pkill -x ModoRepouso || true
rm -f "$HOME/Library/LaunchAgents/$label.plist"
rm -rf "$HOME/Applications/Modo Repouso.app"
defaults delete "$label" 2>/dev/null || true
echo "Removido."
