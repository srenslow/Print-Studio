#!/bin/bash
# Builds Renslow Print Studio and installs it to ~/Applications/Renslow Print Studio.app
# The build folder lives in ~/Library/Caches so it never gets synced or committed.
set -euo pipefail
cd "$(dirname "$0")"

SCRATCH="$HOME/Library/Caches/PrintStudio-build"
APP="$HOME/Applications/Renslow Print Studio.app"

# The native build system works with just the Xcode Command Line Tools.
echo "Building (the first build compiles the color engine, give it a minute)..."
swift build -c release --build-system native --scratch-path "$SCRATCH"
BIN="$(swift build -c release --build-system native --scratch-path "$SCRATCH" --show-bin-path)/PrintStudio"

mkdir -p "$HOME/Applications"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/PrintStudio"
cp Info.plist "$APP/Contents/Info.plist"
cp AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
codesign --force --deep --sign - "$APP"

echo ""
echo "Installed: $APP"
if [ "${1:-}" = "--open" ]; then open "$APP"; fi
