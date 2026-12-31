#!/bin/bash
# make-dmg.sh <App.app> <out.dmg>: the Mac installer window. Needs the tools action.yml sets up.
set -euo pipefail
app="${1%/}" out="$2"
here="$(cd "$(dirname "$0")" && pwd)"
tools="$RUNNER_TEMP/mac-dmg"
name="$(basename "$app" .app)"
icon="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIconFile' "$app/Contents/Info.plist" 2>/dev/null || true)"
icon="$app/Contents/Resources/${icon%.icns}.icns"
[ -f "$icon" ] || { echo "No .icns icon in $app" >&2; exit 1; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
"$tools/background" "$name" "$work/background.tiff"
"$tools/bin/dmgbuild" -s "$here/settings.py" -D app="$app" -D icon="$icon" \
  -D background="$work/background.tiff" "$name" "$work/$name.dmg" >/dev/null

# The app inside must be exactly the one that was signed, and the layout must be there.
mkdir "$work/mount"
hdiutil attach -quiet -nobrowse -readonly -noautoopen -mountpoint "$work/mount" "$work/$name.dmg"
ok=0
{ diff -r "$app" "$work/mount/$name.app" && codesign --verify --deep --strict "$work/mount/$name.app" &&
  [ -f "$work/mount/.DS_Store" ] && [ -L "$work/mount/Applications" ]; } || ok=1
hdiutil detach -quiet -force "$work/mount"
[ "$ok" = 0 ] || { echo "The installer for $name did not check out" >&2; exit 1; }
mv -f "$work/$name.dmg" "$out"
echo "Installer window ready: $out"
