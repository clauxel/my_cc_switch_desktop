#!/bin/bash
set -euo pipefail
mkdir -p evidence release-assets
arch="$1"
dmg=$(find source/src-tauri/target/release/bundle/dmg -name '*.dmg' -print -quit)
test -n "$dmg"
hdiutil verify "$dmg"
mount="$RUNNER_TEMP/cc-switch-dmg"
mkdir -p "$mount"
hdiutil attach "$dmg" -mountpoint "$mount" -nobrowse -readonly
app='/Applications/CC Switch.app'
test ! -e "$app"
trap 'hdiutil detach "$mount" || true' EXIT
ditto "$mount/CC Switch.app" "$app"
codesign --verify --deep --strict "$app"
file "$app/Contents/MacOS/cc-switch" | tee evidence/architecture.txt
grep -q "$arch" evidence/architecture.txt
"$app/Contents/MacOS/cc-switch" >evidence/startup.log 2>&1 &
app_pid=$!
cleanup() { kill "$app_pid" 2>/dev/null || true; hdiutil detach "$mount" || true; rm -rf "$app"; }
trap cleanup EXIT
swiftc scripts/window.swift -o "$RUNNER_TEMP/check-window"
visible=false
for i in $(seq 1 60); do
  kill -0 "$app_pid"
  if "$RUNNER_TEMP/check-window" "$app_pid"; then visible=true; break; fi
  sleep 2
done
test "$visible" = true
sleep 10
kill -0 "$app_pid"
python3 scripts/verify-database.py
screencapture -x evidence/window.png
printf '{"platform":"macos-%s","installed":true,"windowVisible":true,"running":true,"signature":"ad-hoc"}\n' "$arch" > evidence/smoke.json
cp "$dmg" "release-assets/CC-Switch-4.0.52-macOS-$arch.dmg"
