#!/bin/bash
# Makes the new installer for released apps with the shared build step and pictures it in Finder.
set -uo pipefail
P="$GITHUB_WORKSPACE/preview"; O="$P/out"; T="$RUNNER_TEMP/t"; mkdir -p "$O" "$T"
sw_vers | head -2
swiftc -O "$P/winid.swift" -o "$T/winid" &
for a in $APPS; do curl -fsSL -o "$T/$a-old.dmg" "https://github.com/iant4093/$a/releases/latest/download/$([ $a = TruongCleaner ] && echo $a || echo $a-macOS).dmg" & done; wait
[ "$THEME" = dark ] && osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to true'
killall Finder; sleep 3
for a in $APPS; do
  m=$(hdiutil attach -nobrowse -noautoopen "$T/$a-old.dmg" | grep -o '/Volumes/.*' | tail -1)
  mkdir -p "$T/$a"; ditto "$m/$a.app" "$T/$a/$a.app"; hdiutil detach "$m" -force >/dev/null
  "$MAKE_DMG" "$T/$a/$a.app" "$T/$a.dmg" && echo "CHECK $a ok $(stat -f %z "$T/$a-old.dmg") -> $(stat -f %z "$T/$a.dmg")" || { echo "CHECK $a FAILED"; continue; }
  m=$(hdiutil attach -noautoopen "$T/$a.dmg" | grep -o '/Volumes/.*' | tail -1); open "$m"; sleep 3
  id=$("$T/winid" "$a"); screencapture -x -o -l "$id" "$O/$a-$THEME$TAG.png"
  osascript -e 'tell application "Finder" to close every window'; hdiutil detach "$m" -force >/dev/null
done
