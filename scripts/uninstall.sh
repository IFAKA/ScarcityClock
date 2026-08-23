#!/usr/bin/env bash
#
# uninstall.sh — fully remove ScarcityClock (app + persisted settings)
#
# Usage:
#   ./scripts/uninstall.sh
#
# This removes:
#   - /Applications/ScarcityClock.app
#   - UserDefaults / caches / saved state for com.ifka.scarcityclock

set -euo pipefail

APP_NAME="ScarcityClock"
BUNDLE_ID="com.ifka.scarcityclock"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# Also accept a custom bundle path as $1 (e.g. ~/Applications/ScarcityClock.app)
if [ "${1:-}" != "" ]; then
  APP_BUNDLE="$1"
else
  APP_BUNDLE="/Applications/$APP_NAME.app"
fi

echo "Removing $APP_BUNDLE..."
if [ -d "$APP_BUNDLE" ]; then
  rm -rf "$APP_BUNDLE"
  echo "   Removed app bundle."
else
  echo "   (not found, skipping)"
fi

echo "Clearing settings for $BUNDLE_ID..."
if command -v defaults >/dev/null 2>&1; then
  defaults delete "$BUNDLE_ID"
  # Remove saved window state and other per-app containers if present.
  for dir in \
    "$HOME/Library/Preferences/$BUNDLE_ID.plist" \
    "$HOME/Library/Application Support/$BUNDLE_ID" \
    "$HOME/Library/Caches/$BUNDLE_ID" \
    "$HOME/Library/Containers/$BUNDLE_ID" \
    "$HOME/Library/Saved Application State/$BUNDLE_ID.savedState"; do
    rm -rf "$dir"
  done
  echo "   Settings cleared."
else
  echo "   (defaults not available, skipping)"
fi

echo ""
echo "✅ ScarcityClock has been uninstalled."
