#!/bin/bash
# Checks each released installer: window, version, signature, and that updates carry the same app.
set -uo pipefail
P="$GITHUB_WORKSPACE/preview"; O="$P/out"; T="$RUNNER_TEMP/t"; mkdir -p "$O" "$T"
swiftc -O "$P/winid.swift" -o "$T/winid"
osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to true'; killall Finder; sleep 3
for a in $APPS; do (
  u="https://github.com/iant4093/$a/releases/latest/download"; d="$T/$a"; mkdir -p "$d/upd" "$d/mnt"; cd "$d"
  dmg="$a-macOS.dmg"; arc="$a-macOS.app.tar.gz"; [ "$a" = TruongCleaner ] && { dmg="$a.dmg"; arc="$a.zip"; }
  curl -fsSL -o i.dmg "$u/$dmg" || { echo "CHECK $a: no installer"; exit; }
  curl -fsSL -o SHA256SUMS "$u/SHA256SUMS"; grep -E "[ *]$dmg\$" SHA256SUMS | awk '{print $1"  i.dmg"}' | shasum -a 256 -c >/dev/null && echo "CHECK $a checksum ok"
  hdiutil attach -nobrowse -readonly -noautoopen -quiet -mountpoint "$d/mnt" i.dmg && ditto "$d/mnt/$a.app" "$d/got/$a.app"
  [ -f mnt/.DS_Store ] && ls mnt/.background* >/dev/null 2>&1 && echo "CHECK $a window layout ok"
  hdiutil detach -quiet -force "$d/mnt"
  codesign --verify --deep --strict "got/$a.app" && echo "CHECK $a signature ok"
  v=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "got/$a.app/Contents/Info.plist"); echo "CHECK $a version $v"
  if [ "$a" != TruongRoom ]; then
    curl -fsSL -o arc "$u/$arc"; case $arc in *.zip) ditto -x -k arc upd;; *) tar -xzf arc -C upd;; esac
    diff -r "got/$a.app" "upd/$a.app" >/dev/null && echo "CHECK $a update archive holds the same app"
    if [ "$a" != TruongCleaner ]; then
      curl -fsSL -o latest.json "$u/latest.json"; echo "CHECK $a update feed $(jq -r '.version' latest.json)"
      l=$(jq -r '.platforms["darwin-aarch64"].url' latest.json); echo "CHECK $a update link $(curl -sIL -o /dev/null -w '%{http_code}' "$l")"
    fi
  fi
  m=$(hdiutil attach -noautoopen i.dmg | grep -o '/Volumes/.*' | tail -1); open "$m"; sleep 3
  screencapture -x -o -l "$("$T/winid" "$a")" "$O/$a.png" && echo "CHECK $a pictured"
  osascript -e 'tell application "Finder" to close every window'; hdiutil detach "$m" -force >/dev/null
); done
