#!/bin/bash
set -euo pipefail

label="local.michel.dont-sleep"
launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
pkill -x DontSleep || true
rm -f "$HOME/Library/LaunchAgents/$label.plist"
rm -rf "$HOME/Applications/Dont Sleep.app"
rm -rf "$HOME/Library/Application Support/$label"
defaults delete "$label" 2>/dev/null || true
echo "Removed."
