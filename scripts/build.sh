#!/usr/bin/env bash
#
# build.sh — build ScarcityClock into a self-signed .app and package it as a .dmg
#
# Usage:
#   ./scripts/build.sh
#
# Requires:
#   - Swift toolchain (swift)
#   - Xcode Command Line Tools (provides `codesign`): run `xcode-select --install`
#
# You do NOT need an Apple Developer account. This script self-signs the app,
# so end users will see macOS's "downloaded from the Internet" prompt and can
# click Open. Full notarization requires a paid Developer ID.

set -euo pipefail

# ---------------------------------------------------------------------------
# Config
# ---------------------------------------------------------------------------
APP_NAME="ScarcityClock"
BUNDLE_ID="com.ifka.scarcityclock"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

VERSION="0.1.0"
if [ -f "$ROOT_DIR/VERSION" ]; then
  VERSION="$(tr -d '[:space:]' < "$ROOT_DIR/VERSION")"
else
  TAG="$(git tag --points-at HEAD 2>/dev/null | head -n1)"
  if [ -n "$TAG" ]; then
    VERSION="$(echo "$TAG" | sed 's/^v//')"
  fi
fi

BUILD_DIR="$ROOT_DIR/.build/release"
ARTIFACTS_DIR="$ROOT_DIR/artifacts"
APP_BUNDLE="$ARTIFACTS_DIR/$APP_NAME.app"
DMG_NAME="$APP_NAME-$VERSION.dmg"
DMG_PATH="$ARTIFACTS_DIR/$DMG_NAME"

# ---------------------------------------------------------------------------
# Sanity checks
# ---------------------------------------------------------------------------
if ! command -v swift >/dev/null 2>&1; then
  echo "❌ Swift not found. Install the Swift toolchain first." >&2
  exit 1
fi

if ! command -v codesign >/dev/null 2>&1; then
  echo "❌ codesign not found. Install Xcode Command Line Tools:" >&2
  echo "   xcode-select --install" >&2
  exit 1
fi

# ---------------------------------------------------------------------------
# Build
# ---------------------------------------------------------------------------
echo "🔨 Building $APP_NAME (release)…"
cd "$ROOT_DIR"
swift build -c release

# ---------------------------------------------------------------------------
# Assemble the .app bundle
# ---------------------------------------------------------------------------
echo "📦 Assembling $APP_NAME.app…"
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# Copy the compiled executable
cp "$BUILD_DIR/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

# Write Info.plist
cat > "$APP_BUNDLE/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleDisplayName</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleVersion</key>
    <string>$VERSION</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIconFile</key>
    <string>Icon</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2024 IFKA. MIT License.</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.utilities</string>
    <key>LSUIElement</key>
    <true/>
</dict>
</plist>
EOF

# ---------------------------------------------------------------------------
# Self-sign
# ---------------------------------------------------------------------------
echo "🔏 Self-signing bundle…"
codesign --force --sign - --timestamp=none --deep "$APP_BUNDLE"

# ---------------------------------------------------------------------------
# Create the .dmg
# ---------------------------------------------------------------------------
echo "Creating $DMG_NAME..."
mkdir -p "$ARTIFACTS_DIR"
rm -f "$DMG_PATH"

# Build the dmg's visual layout: the app + a link to Applications
LAYOUT_DIR="$ARTIFACTS_DIR/.layout"
rm -rf "$LAYOUT_DIR"
mkdir -p "$LAYOUT_DIR"
cp -R "$APP_BUNDLE" "$LAYOUT_DIR/"
ln -s /Applications "$LAYOUT_DIR/Applications"

# Create the read-only (zlib) dmg from the layout
hdiutil create \
  -volname "$APP_NAME" \
  -srcfolder "$LAYOUT_DIR" \
  -ov -format UDZO \
  "$DMG_PATH"

rm -rf "$LAYOUT_DIR"

echo ""
echo "✅ Done! Artifact:"
echo "   $DMG_PATH"
echo ""
echo "To distribute: upload $DMG_NAME to a GitHub Release."
echo "Users will need to click Open once in System Settings (or right-click → Open)."
