#!/bin/bash
# Builds build/BuruMouse.app. Needs only the Xcode Command Line Tools.
set -euo pipefail
cd "$(dirname "$0")/.."

APP=build/BuruMouse.app
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp Info.plist "$APP/Contents/Info.plist"
cp Resources/AppIcon.icns "$APP/Contents/Resources/"

xcrun swiftc -O -swift-version 5 -target "$(uname -m)-apple-macosx13.0" \
  -module-cache-path build/ModuleCache \
  Sources/*.swift -o "$APP/Contents/MacOS/BuruMouse"

# The hardened runtime stops other code from being injected to borrow the Accessibility permission.
codesign --force --options runtime --sign - "$APP"
echo "Built $APP"
