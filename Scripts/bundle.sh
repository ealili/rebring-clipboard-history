#!/bin/bash
set -euo pipefail

APP_NAME="ReBring"
BUILD_DIR=".build/release"
BUNDLE_DIR="dist/${APP_NAME}.app"

echo "Building release binary..."
swift build -c release

echo "Creating app bundle..."
rm -rf "$BUNDLE_DIR"
mkdir -p "$BUNDLE_DIR/Contents/MacOS"
mkdir -p "$BUNDLE_DIR/Contents/Resources"

cp "$BUILD_DIR/$APP_NAME" "$BUNDLE_DIR/Contents/MacOS/$APP_NAME"
cp "Resources/Info.plist" "$BUNDLE_DIR/Contents/Info.plist"
cp "Resources/AppIcon.icns" "$BUNDLE_DIR/Contents/Resources/AppIcon.icns"
echo -n "APPL????" > "$BUNDLE_DIR/Contents/PkgInfo"

echo "Signing app bundle..."
codesign --force --deep --sign - "$BUNDLE_DIR"

echo "App bundle created at: $BUNDLE_DIR"
echo "You can run it with: open $BUNDLE_DIR"
