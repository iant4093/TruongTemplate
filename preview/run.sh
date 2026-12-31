#!/bin/bash
# Pictures of today's and the new disk image window in Finder, light and dark.
set -uo pipefail
P="$GITHUB_WORKSPACE/preview"; O="$P/out"; T="$RUNNER_TEMP/dmg"; mkdir -p "$O" "$T"
sw_vers; system_profiler SPDisplaysDataType | grep -iE 'resolution|display'
swiftc -O "$P/background.swift" -o "$T/bg" &
swiftc -O "$P/winid.swift" -o "$T/winid" &
for a in $APPS; do curl -fsSL -o "$T/$a-old.dmg" "https://github.com/iant4093/$a/releases/latest/download/$([ $a = TruongCleaner ] && echo $a || echo $a-macOS).dmg" & done
wait
shot() { # dmg name out
  local m id
  m=$(hdiutil attach -noautoopen "$1" | grep -o '/Volumes/.*' | tail -1); echo "mounted $m"; ls -A "$m" | tr "\n" " "
  open "$m"; sleep 3
  id=$("$T/winid" "$(basename "$m")"); echo "window $id"
  if [ -n "$id" ]; then screencapture -x -o -l "$id" "$O/$2$TAG.png"; else screencapture -x "$O/$2$TAG-full.png"; fi
  osascript -e 'tell application "Finder" to close every window' || true
  hdiutil detach "$m" -force >/dev/null
}
theme() {
  if [ "$1" = dark ]; then osascript -e 'tell application "System Events" to tell appearance preferences to set dark mode to true'; else true; fi
  killall Finder; sleep 4; echo "style: $(defaults read -g AppleInterfaceStyle 2>&1 | head -1)"
}
W=760 H=520 Y=254 S=160 LX=208 RX=552
for a in $APPS; do
  m=$(hdiutil attach -nobrowse -noautoopen "$T/$a-old.dmg" | grep -o '/Volumes/.*' | tail -1)
  ditto "$m/$a.app" "$T/$a/$a.app"; hdiutil detach "$m" -force >/dev/null
  ic=$(ls "$T/$a/$a.app/Contents/Resources/"*.icns | head -1); ls "$T/$a/$a.app/Contents/Resources" | head
  for st in dark light; do
    "$T/bg" "$a" $st "$T/$a-$st.tiff" $W $H $Y $S $LX $RX
    python3 -m dmgbuild -s "$P/settings.py" -D app="$T/$a/$a.app" -D icon="$ic" -D bg="$T/$a-$st.tiff" -D w=$W -D h=$H -D s=$S -D y=$Y -D lx=$LX -D rx=$RX "$a" "$T/$a-$st.dmg" | tail -1
  done
done
# The app inside must be unchanged, and TruongLauncher's way of opening an image must still work.
for a in $APPS; do
  tiffutil -info "$T/$a-dark.tiff" | grep -iE 'x|width|resolution' | head -8
  codesign --verify --deep --strict "$T/$a/$a.app" && echo "CHECK $a signature before: ok"
  mkdir -p "$T/mnt-$a" "$T/got-$a"
  hdiutil attach -nobrowse -readonly -noautoopen -quiet -mountpoint "$T/mnt-$a" "$T/$a-dark.dmg" && ditto "$T/mnt-$a/$a.app" "$T/got-$a/$a.app"
  diff -r "$T/$a/$a.app" "$T/got-$a/$a.app" >/dev/null && echo "CHECK $a app files: same"
  codesign --verify --deep --strict "$T/got-$a/$a.app" && echo "CHECK $a signature after: ok"
  hdiutil detach -quiet -force "$T/mnt-$a"; hdiutil verify -quiet "$T/$a-dark.dmg" && echo "CHECK $a image: ok"
  ls -l "$T/$a-old.dmg" "$T/$a-dark.dmg" | awk '{print "SIZE",$5}'
done
for th in $THEME; do
  theme $th
  for a in $APPS; do
    shot "$T/$a-old.dmg" "$a-today-$th"
    shot "$T/$a-dark.dmg" "$a-A-$th"
    shot "$T/$a-light.dmg" "$a-B-$th"
  done
done
ls -la "$O"
