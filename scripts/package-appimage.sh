#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${VERSION:-1.5.5}"
DEB="${DEB:-$ROOT/dist/wkaitedesk-$VERSION-linux-x86_64.deb}"
OUT="${OUT:-$ROOT/dist}"
APPDIR="$(mktemp -d)"
trap 'rm -rf "$APPDIR"' EXIT

[[ -f "$DEB" ]] || { echo "缺少 deb: $DEB" >&2; exit 1; }
mkdir -p "$OUT"

dpkg-deb -x "$DEB" "$APPDIR"
install -d "$APPDIR/usr/share/applications" "$APPDIR/usr/share/icons/hicolor/256x256/apps"
cp "$APPDIR/usr/share/applications/wkaitedesk.desktop" "$APPDIR/wkaitedesk.desktop"
cp "$APPDIR/usr/share/icons/hicolor/256x256/apps/wkaitedesk.png" "$APPDIR/wkaitedesk.png"
sed -i 's|^Exec=.*|Exec=AppRun %u|; s|^Icon=.*|Icon=wkaitedesk|' "$APPDIR/wkaitedesk.desktop"

cat > "$APPDIR/AppRun" <<'APPRUN'
#!/bin/sh
HERE="${APPDIR:-$(dirname "$(readlink -f "$0")")}"
export LD_LIBRARY_PATH="$HERE/usr/share/wkaitedesk/lib:$HERE/usr/lib/wkaitedesk${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
cd "$HERE/usr/share/wkaitedesk" || exit 1
exec "$HERE/usr/share/wkaitedesk/wkaitedesk" "$@"
APPRUN
chmod 0755 "$APPDIR/AppRun"

TOOL="${APPIMAGETOOL:-/tmp/appimagetool-x86_64.AppImage}"
if [[ ! -x "$TOOL" ]]; then
  curl -fL --retry 5 --retry-connrefused -o "$TOOL" \
    "https://github.com/AppImage/AppImageKit/releases/download/13/appimagetool-x86_64.AppImage"
  chmod +x "$TOOL"
fi

ARCH=x86_64 "$TOOL" --appimage-extract-and-run "$APPDIR" \
  "$OUT/wkaitedesk-$VERSION-linux-x86_64.AppImage"
echo "AppImage: $OUT/wkaitedesk-$VERSION-linux-x86_64.AppImage"
