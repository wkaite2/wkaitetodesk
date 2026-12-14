#!/usr/bin/env bash
set -euo pipefail
# 写入 wkaitedesk 的私有服务器参数。
# 用法: ./scripts/configure-private.sh <服务器地址:端口> <中继公钥> [API地址]
SERVER="${1:-${WKAITEDESK_SERVER:-220.154.11.66:21116}}"
KEY="${2:-${WKAITEDESK_KEY:-Bs0Kogt1I6aQfDvZFyqu3ZF7ZdRDW0evNRGO0DPX3hQ=}}"
API="${3:-${WKAITEDESK_API:-}}"
if [[ -z "$SERVER" || -z "$KEY" ]]; then
  echo "用法: $0 <服务器地址:端口> <中继公钥> [API地址]" >&2
  echo "例如: $0 desk.example.cn:21116 '公钥内容' https://desk.example.cn" >&2
  exit 2
fi
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/wkaitedesk"
mkdir -p "$CONFIG_DIR"
if [[ -d /etc/wkaitedesk ]]; then
  sudo tee /etc/wkaitedesk/server.toml >/dev/null <<EOF
server = '$SERVER'
key = '$KEY'
api = '$API'
EOF
  sudo chmod 644 /etc/wkaitedesk/server.toml
fi
cat > "$CONFIG_DIR/wkaitedesk2.toml" <<EOF
rendezvous_server = '$SERVER'
nat_type = 0
serial = 0
unlock_pin = ''

[options]
custom-rendezvous-server = '$SERVER'
key = '$KEY'
api-server = '$API'
EOF
chmod 600 "$CONFIG_DIR/wkaitedesk2.toml"
echo "已写入私有服务器配置：/etc/wkaitedesk/server.toml 和 $CONFIG_DIR/wkaitedesk2.toml"
echo "启动 wkaitedesk 后请验证连接、鼠标、键盘。"
