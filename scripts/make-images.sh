#!/bin/bash
# Regenerates Resources/AppIcon.icns and the images in docs/. Needed only when the artwork changes.
set -euo pipefail
cd "$(dirname "$0")/.."

mkdir -p build Resources docs
xcrun swiftc -swift-version 5 -module-cache-path build/ModuleCache \
  scripts/images/main.swift Sources/CursorIcon.swift -o build/make-images
build/make-images Resources/AppIcon.icns docs
echo "Updated Resources/AppIcon.icns and docs/"
