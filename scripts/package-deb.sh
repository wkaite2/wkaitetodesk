#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSION="${VERSION:-$(sed -n 's/^version:[[:space:]]*//p' "$ROOT/flutter/pubspec.yaml" | head -n1 | cut -d+ -f1)}"
BUNDLE="${BUNDLE:-$ROOT/flutter/build/linux/x64/release/bundle}"
OUT="${OUT:-$ROOT/dist}"
ARCH="${ARCH:-amd64}"
PKG="$(mktemp -d)"
trap 'rm -rf "$PKG"' EXIT

[[ -d "$BUNDLE" ]] || { echo "缺少 Flutter Linux bundle: $BUNDLE" >&2; exit 1; }
mkdir -p "$OUT"

install -d "$PKG/DEBIAN" "$PKG/usr/bin" "$PKG/usr/lib/wkaitedesk" \
  "$PKG/usr/share/wkaitedesk" "$PKG/usr/share/applications" \
  "$PKG/usr/share/icons/hicolor/256x256/apps" \
  "$PKG/usr/share/icons/hicolor/scalable/apps"

cp -a "$BUNDLE/." "$PKG/usr/share/wkaitedesk/"
install -m 0755 "$ROOT/res/wkaitedesk-launcher" "$PKG/usr/bin/wkaitedesk"

# 随包动态库，避免目标系统版本差异导致核心库或输入库缺失。
for lib in libaom.so.3 libopus.so.0 libvpx.so.7 libxdo.so.3 libyuv.so.0; do
  src="$(readlink -f "/usr/lib/x86_64-linux-gnu/$lib")"
  [[ -f "$src" ]] || { echo "缺少随包库: $lib" >&2; exit 1; }
  install -m 0644 "$src" "$PKG/usr/lib/wkaitedesk/$lib"
done

install -d "$PKG/usr/share/wkaitedesk/files/systemd"
install -m 0644 "$ROOT/res/wkaitedesk.desktop" "$PKG/usr/share/applications/wkaitedesk.desktop"
install -m 0644 "$ROOT/res/wkaitedesk-link.desktop" "$PKG/usr/share/applications/wkaitedesk-link.desktop"
install -m 0644 "$ROOT/res/branding/wkaitedesk-256.png" "$PKG/usr/share/icons/hicolor/256x256/apps/wkaitedesk.png"
install -m 0644 "$ROOT/res/branding/wkaitedesk.svg" "$PKG/usr/share/icons/hicolor/scalable/apps/wkaitedesk.svg"
install -m 0644 "$ROOT/res/wkaitedesk.service" "$PKG/usr/share/wkaitedesk/files/systemd/wkaitedesk.service"
# 发布包不写入真实服务器密钥；首次安装后由用户填写 /etc/wkaitedesk/server.toml。
install -m 0644 "$ROOT/部署配置.example.toml" "$PKG/usr/share/wkaitedesk/files/server.toml"

for s in preinst postinst prerm postrm; do
  install -m 0755 "$ROOT/res/DEBIAN/$s" "$PKG/DEBIAN/$s"
done

cat > "$PKG/DEBIAN/control" <<CONTROL
Package: wkaitedesk
Version: $VERSION
Section: net
Priority: optional
Architecture: $ARCH
Maintainer: wkaite
Depends: libgtk-3-0 | libgtk-3-0t64, libxcb-randr0, libxfixes3, libxcb-shape0, libxcb-xfixes0, libasound2 | libasound2t64, libsystemd0, curl, libva2, libva-drm2, libva-x11-2, libgstreamer-plugins-base1.0-0, gstreamer1.0-pipewire
Recommends: libayatana-appindicator3-1, libdrm2 (>= 2.4.101), libegl1, libgles2
Description: wkaitedesk 私有远程控制软件
 基于独立源码构建的 wkaitedesk Linux 远程控制客户端，带独立外部服务器配置。
CONTROL

dpkg-deb --root-owner-group --build "$PKG" "$OUT/wkaitedesk-$VERSION-linux-x86_64.deb"
echo "deb: $OUT/wkaitedesk-$VERSION-linux-x86_64.deb"
