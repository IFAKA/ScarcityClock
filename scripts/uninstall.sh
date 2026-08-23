#!/usr/bin/env bash
#
# uninstall.sh — fully remove ScarcityClock with zero traces.
#
# Removes:
#   - /Applications/ScarcityClock.app
#   - all settings plists (both bundle-id and app-name domains)
#   - caches, application support, containers, saved window state
#
# Usage:
#   ./scripts/uninstall.sh
#   ./scripts/uninstall.sh /path/to/ScarcityClock.app   # custom bundle path

set -euo pipefail

APP_NAME="ScarcityClock"
BUNDLE_ID="com.ifka.scarcityclock"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Bundle path: arg $1, else /Applications, else the built one in artifacts/
if [ "${1:-}" != "" ]; then
  APP_BUNDLE="$1"
elif [ -d "/Applications/$APP_NAME.app" ]; then
  APP_BUNDLE="/Applications/$APP_NAME.app"
else
  APP_BUNDLE="$ROOT_DIR/artifacts/$APP_NAME.app"
fi

# All domains the app might store settings under
DOMAINS=("$BUNDLE_ID" "$APP_NAME")

# All folders that might hold traces
FOLDERS=(
  "$HOME/Library/Application Support"
  "$HOME/Library/Caches"
  "$HOME/Library/Containers"
  "$HOME/Library/Saved Application State"
)

echo "Removing $APP_BUNDLE..."
if [ -d "$APP_BUNDLE" ]; then
  rm -rf "$APP_BUNDLE"
  echo "   Removed app bundle."
else
  echo "   (not found, skipping)"
fi

if command -v defaults >/dev/null 2>&1; then
  for d in "${DOMAINS[@]}"; do
    defaults delete "$d" 2>/dev/null || true
    rm -f "$HOME/Library/Preferences/$d.plist"
  done
  echo "   Settings cleared."
else
  echo "   (defaults not available, skipping)"
fi

for folder in "${FOLDERS[@]}"; do
  for d in "${DOMAINS[@]}"; do
    rm -rf "$folder/$d" "$folder/${d}.container"
  done
done
echo "   Caches and containers cleared."

echo ""
echo "✅ ScarcityClock has been fully uninstalled — no traces left."
