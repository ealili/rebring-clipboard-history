#!/bin/bash
set -euo pipefail

APP_NAME="ReBring"
BUNDLE_DIR="dist/${APP_NAME}.app"
DMG_NAME="${APP_NAME}.dmg"
DMG_DIR="dist"
DMG_FINAL="${DMG_DIR}/${DMG_NAME}"

if [ ! -d "$BUNDLE_DIR" ]; then
    echo "Error: App bundle not found at $BUNDLE_DIR"
    echo "Run Scripts/bundle.sh first."
    exit 1
fi

echo "Creating modern DMG..."
rm -f "$DMG_FINAL"

create-dmg \
    --volname "$APP_NAME" \
    --volicon "Resources/AppIcon.icns" \
    --background "Resources/dmg_background.png" \
    --window-pos 200 120 \
    --window-size 660 400 \
    --icon-size 96 \
    --icon "$APP_NAME.app" 170 180 \
    --app-drop-link 490 180 \
    --hide-extension "$APP_NAME.app" \
    --no-internet-enable \
    "$DMG_FINAL" \
    "$BUNDLE_DIR"

# Set the custom icon on the .dmg file itself in Finder
echo "Setting DMG file icon..."
swift Scripts/set_dmg_icon.swift "$DMG_FINAL" "Resources/AppIcon.icns"

echo ""
echo "DMG created at: $DMG_FINAL"
ls -lh "$DMG_FINAL"
