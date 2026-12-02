#!/usr/bin/env bash
# Builds a drag-and-drop installer: GoodbyeDPI-Turkey-Cloudflare.app (a small
# AppleScript menu with macos/ bundled inside) on a DMG next to an
# Applications shortcut. Run ./macos/build.sh first.
#
# Usage: ./macos/build_dmg.sh [output.dmg]

set -euo pipefail

MACOS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DMG="${1:-$MACOS_DIR/GoodbyeDPI-Turkey-Cloudflare.dmg}"
APP_NAME="GoodbyeDPI-Turkey-Cloudflare.app"
VOLNAME="GoodbyeDPI Turkey Cloudflare"

[[ -x "$MACOS_DIR/bin/ciadpi" ]] || { echo "ciadpi missing: run ./macos/build.sh first" >&2; exit 1; }

WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/dmg/$APP_NAME"
RES="$APP/Contents/Resources/macos"
mkdir -p "$WORK/dmg"

osacompile -o "$APP" "$MACOS_DIR/app/GoodbyeDPI-Turkey-Cloudflare.applescript"

mkdir -p "$RES/bin" "$RES/launchd"
ditto "$MACOS_DIR/bin/ciadpi" "$RES/bin/ciadpi"
ditto "$MACOS_DIR/scripts" "$RES/scripts"
cp "$MACOS_DIR/launchd/com.cagritaskn.goodbyedpi-turkey.plist.template" "$RES/launchd/"
cp "$MACOS_DIR/split-tunnel-domains.txt" "$RES/"
chmod 755 "$RES/bin/ciadpi" "$RES/scripts/"*.sh

# Every script the menu offers must exist in the bundle.
grep -o 'service_[a-z0-9_]*\.sh' "$MACOS_DIR/app/GoodbyeDPI-Turkey-Cloudflare.applescript" | sort -u |
    while read -r s; do [[ -f "$RES/scripts/$s" ]] || { echo "menu script missing: $s" >&2; exit 1; }; done

# Turkish text must survive osacompile (it misreads non-UTF-8 sources).
osadecompile "$APP" | grep -q "Kaldır (ayarları geri al)" || { echo "applet text encoding broken" >&2; exit 1; }

# Adding files broke the applet's signature; ad-hoc re-sign the whole bundle.
codesign --force --sign - "$APP"
codesign --verify --strict --verbose=2 "$APP"

ln -s /Applications "$WORK/dmg/Applications"
rm -f "$OUT_DMG"
hdiutil create -quiet -volname "$VOLNAME" -srcfolder "$WORK/dmg" -fs HFS+ -format UDZO "$OUT_DMG"
hdiutil verify -quiet "$OUT_DMG"
echo "Built $OUT_DMG"
