#!/usr/bin/env bash
set -euo pipefail
# 开发工作区内的可重复 Linux release 构建。
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TOOLS="${WKAITE_TOOLS:-/home/lingxin/wkaite/.tools}"
export PATH="$TOOLS/flutter-3.24.5/bin:$HOME/.cargo/bin:$PATH"
export CARGO_HOME="${CARGO_HOME:-$TOOLS/cargo-home}"
export CARGO_TARGET_DIR="${CARGO_TARGET_DIR:-$TOOLS/target}"
export PKG_CONFIG_PATH="$TOOLS/deps/usr/lib/x86_64-linux-gnu/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
export LD_LIBRARY_PATH="$TOOLS/deps/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
cd "$ROOT"
cargo build --locked --lib --release --features flutter,linux-pkg-config
mkdir -p target/release
cp "$CARGO_TARGET_DIR/release/liblibrustdesk.so" target/release/liblibrustdesk.so
cd flutter
flutter build linux --release
echo "构建完成: $ROOT/flutter/build/linux/x64/release/bundle/wkaitedesk"
