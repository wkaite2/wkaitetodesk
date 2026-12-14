# wkaitedesk 发布仓库

本仓库包含 wkaitedesk Linux x86_64 的可下载安装包和对应源码。安装包已经过实际双机远程控制验证。

## Linux 安装包

```text
github-release/linux/wkaitedesk_1.5.5-4_amd64.deb
github-release/linux/wkaitedesk_1.5.5-4_amd64.deb.sha256
```

安装：

```bash
cd github-release/linux
sha256sum -c wkaitedesk_1.5.5-4_amd64.deb.sha256
sudo apt install ./wkaitedesk_1.5.5-4_amd64.deb
sudo systemctl enable --now wkaitedesk
wkaitedesk --version
```

## 服务器配置与更换

服务器地址和公钥不编译进客户端。安装后配置位于：

```text
/etc/wkaitedesk/server.toml
```

示例：

```toml
server = '新服务器地址:21116'
key = '新服务器公钥'
api = ''
```

修改后执行：

```bash
sudo systemctl restart wkaitedesk
```

无需重新编译、无需重新安装客户端，也不会影响鼠标键盘、画面和文件传输功能。

## 当前正式服务器

```text
server = 220.154.11.66:21116
relay  = 220.154.11.66:21117
key    = Bs0Kogt1I6aQfDvZFyqu3ZF7ZdRDW0evNRGO0DPX3hQ=
```

该公钥是服务器公开验证密钥，不是私钥。私钥不要提交到 GitHub。

## 已完成的 Linux 验证

- Debian 安装、卸载和覆盖升级
- systemd 开机自启
- 私服 UDP/TCP 连接和 NAT 响应
- X11 鼠标移动、左右键、滚轮
- 键盘字符、回车、退格、方向键
- 随包输入库和视频运行库
- 外部服务器配置切换

## 其他平台

Windows、macOS、Android 版本尚未完成构建和双机验证，本发布目录暂不提供未经验证的安装包。

## 许可证

上游项目的 AGPL-3.0 许可证和版权义务继续有效，详见仓库 `LICENCE`。
