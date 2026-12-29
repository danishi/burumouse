#!/bin/bash
# Builds BuruMouse, copies it to /Applications and starts it.
set -euo pipefail
cd "$(dirname "$0")/.."

./scripts/build.sh
pkill -x BuruMouse && sleep 1 || true
rm -rf /Applications/BuruMouse.app
cp -R build/BuruMouse.app /Applications/
open /Applications/BuruMouse.app
echo "Installed /Applications/BuruMouse.app"
