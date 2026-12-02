#!/usr/bin/env bash
# Builds Groove Tycoon for Windows, Linux and macOS in one go.
#
# Usage (from anywhere):
#   GODOT=/path/to/Godot_v4.7 ./godot/tools/build_all.sh
# On a Mac the Godot binary is usually:
#   /Applications/Godot.app/Contents/MacOS/Godot
#
# Needs the Godot 4.7 export templates (Editor > Manage Export Templates > Download).
# Builds land in godot/export/<platform>/ (ignored by git).
set -euo pipefail
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")/.."
mkdir -p export/windows export/linux export/macos
"$GODOT" --headless --path . --import >/dev/null 2>&1 || true
for preset in "Windows Desktop" "Linux" "macOS"; do
  echo "Building $preset..."
  "$GODOT" --headless --path . --export-release "$preset"
done
echo
echo "Done:"
ls -la export/windows export/linux export/macos
