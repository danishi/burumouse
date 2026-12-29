#!/bin/bash
# Builds BuruMouse, copies it to /Applications and starts it.
set -euo pipefail
cd "$(dirname "$0")/.."

./scripts/build.sh
pkill -x BuruMouse && sleep 1 || true

# macOS ties the permission to the exact build. After an update the old entry still looks
# switched on but no longer works, so clear it and let the app ask again.
build_id() { codesign -d -vvv "$1" 2>&1 | grep '^CDHash=' || true; }
if [ "$(build_id /Applications/BuruMouse.app)" != "$(build_id build/BuruMouse.app)" ]; then
  tccutil reset Accessibility io.github.danishi.burumouse >/dev/null || true
fi

rm -rf /Applications/BuruMouse.app
cp -R build/BuruMouse.app /Applications/
open /Applications/BuruMouse.app
echo "Installed /Applications/BuruMouse.app"
