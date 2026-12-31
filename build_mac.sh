#!/bin/zsh
# Jdive for macOS — build the native app bundle + the installer
#
#   ./build_mac.sh                 # dist/Jdive.app + dist/Jdive-5.0.0.dmg
#
# Output:
#   dist/Jdive.app                 native macOS app (own WKWebView window, icon,
#                                  ad-hoc signed, TCC usage strings in Info.plist)
#   dist/Jdive-5.0.0.dmg           installer: drag Jdive to Applications
#
# The bundle runs `jdive_launcher.py` → `app.main()`.  While frozen the app is
# windowed (console=False): stdout/stderr go to ~/Library/Logs/Jdive/jdive.log.
set -e
cd "$(dirname "$0")"

VERSION="5.0.1"
APP="dist/Jdive.app"
BIN="$APP/Contents/MacOS/Jdive"
DMG="dist/Jdive-${VERSION}.dmg"
LOG="$HOME/Library/Logs/Jdive/jdive.log"

echo "── 1/5  selftest (source)"
python3 app.py --selftest > /tmp/jdive_build_selftest.log 2>&1 || { tail -20 /tmp/jdive_build_selftest.log; exit 1; }
tail -1 /tmp/jdive_build_selftest.log

echo "── 2/5  PyInstaller → $APP"
rm -rf build dist
python3 -m PyInstaller --noconfirm --clean Jdive.spec > /tmp/jdive_build.log 2>&1 || { tail -30 /tmp/jdive_build.log; exit 1; }
du -sh "$APP"

echo "── 3/5  check the bundle"
test -x "$BIN" || { echo "  ✗ no executable at $BIN"; exit 1; }
file "$BIN"
plutil -lint "$APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" \
                        -c "Print :CFBundleShortVersionString" \
                        -c "Print :CFBundleIconFile" \
                        -c "Print :NSMicrophoneUsageDescription" \
                        -c "Print :LSMinimumSystemVersion" \
                        "$APP/Contents/Info.plist"
codesign --verify --deep --strict "$APP" && echo "    codesign: valid (ad-hoc)"

echo "── 4/5  selftest INSIDE the frozen bundle (real HTTP, real files)"
# the windowed bundle has no stdout: the launcher writes to $LOG, so the exit
# code is the verdict — and we show the tail of the log for the record.
: > "$LOG"
set +e
"$BIN" --selftest
rc=$?
set -e
grep -E "^\[[0-9]+\]|selftest complete|Traceback|AssertionError" "$LOG" | tail -24
if [ $rc -ne 0 ]; then
  echo "  ✗ frozen selftest FAILED (exit $rc) — see $LOG"
  tail -25 "$LOG"
  exit 1
fi
echo "    frozen selftest: exit 0 — every section passed inside the .app"

echo "── 5/5  installer → $DMG"
STAGE=$(mktemp -d /tmp/jdive_dmg.XXXXXX)
cp -R "$APP" "$STAGE/"
ln -s /Applications "$STAGE/Applications"
cat > "$STAGE/Read Me.txt" <<EOF
Jdive ${VERSION} — AI Agent Automation Harness
==============================================

Install
  Drag  Jdive  into the  Applications  folder on the right, then
  open it from Launchpad / Applications (or double-click it).

First launch
  Jdive opens in its own window — no Terminal, no browser tab.
  macOS may ask for Accessibility / Screen Recording / Microphone the
  first time a feature needs them.  Grant them in
  System Settings ▸ Privacy & Security.
  Your data lives in  ~/.jmak5  and is not touched by reinstalling.

Note
  The app is ad-hoc signed (built on this Mac, not notarised by Apple).
  If you copy it through AirDrop / a download and macOS says it
  "cannot be opened", right-click the app ▸ Open once, or run:
      xattr -dr com.apple.quarantine /Applications/Jdive.app
EOF
hdiutil create -volname "Jdive ${VERSION}" -srcfolder "$STAGE" -ov -format UDZO "$DMG" > /tmp/jdive_dmg.log 2>&1 \
  || { tail -10 /tmp/jdive_dmg.log; rm -rf "$STAGE"; exit 1; }
rm -rf "$STAGE"
hdiutil verify "$DMG" > /tmp/jdive_dmg_verify.log 2>&1 && echo "    dmg: verified"
du -sh "$DMG"
echo
echo "done — $APP"
echo "       $DMG"
