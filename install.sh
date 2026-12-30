#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

label="local.michel.modo-repouso"
app="$HOME/Applications/Modo Repouso.app"
agent="$HOME/Library/LaunchAgents/$label.plist"
domain="gui/$(id -u)"

./build.sh

launchctl bootout "$domain/$label" 2>/dev/null || true
pkill -x ModoRepouso || true
mkdir -p "$HOME/Applications" "$HOME/Library/LaunchAgents"
rm -rf "$app"
cp -R "build/Modo Repouso.app" "$app"
sed "s#__APP_PATH__#$app#" Resources/LaunchAgent.plist > "$agent"
plutil -lint "$agent" >/dev/null

for attempt in 1 2 3 4 5; do
  launchctl bootstrap "$domain" "$agent" 2>/dev/null && break
  [ "$attempt" = 5 ] && { echo "Não consegui ativar o item de início de sessão." >&2; exit 1; }
  sleep 1
done
echo "Instalado em $app"
