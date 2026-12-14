#!/usr/bin/env bash
set -euo pipefail
# 在 Linux 被控端执行：检查输入注入依赖和当前会话。
echo "会话类型: ${XDG_SESSION_TYPE:-未知}"
echo "显示: ${DISPLAY:-未设置}"
echo "Wayland 显示: ${WAYLAND_DISPLAY:-未设置}"
for cmd in wkaitedesk xdotool; do
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "已找到: $(command -v "$cmd")"
  else
    echo "未找到: $cmd"
  fi
done
xdo_libs="$(ldconfig -p 2>/dev/null | grep 'libxdo.so' || true)"
if [[ -n "$xdo_libs" ]]; then
  echo "X11 输入库 libxdo: 已找到"
else
  echo "错误: 未找到 libxdo；X11 鼠标键盘将无法工作。"
  exit 1
fi
if [[ -e /dev/uinput ]]; then
  ls -l /dev/uinput
  if [[ -r /dev/uinput && -w /dev/uinput ]]; then
    echo "uinput 权限: 当前用户可读写"
  else
    echo "注意: /dev/uinput 存在，但当前用户不可读写；Wayland 输入可能失败。"
  fi
else
  echo "警告: /dev/uinput 不存在；Wayland 输入将不可用。"
fi
if [[ "${XDG_SESSION_TYPE:-}" == "wayland" ]]; then
  echo "Wayland 模式：使用 uinput 输入通道。"
else
  echo "X11 模式：使用 libxdo/X11 输入通道。"
fi
echo
echo "建议实际验证：鼠标移动、左/右键、滚轮、普通字符、回车、退格、方向键、组合键。"
echo "中文输入：Unicode keysym 可以被发送；最终是否上屏取决于被控端输入法状态。"
