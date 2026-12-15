# wkaitedesk 私人远程控制

wkaitedesk 是基于开源远程控制项目进行私有部署、品牌化与中文化改造的独立版本。项目代码保存在本仓库，下载和发布通过你自己的 GitHub 仓库进行。

## 重要说明

- 本项目是独立私有部署版本，不提供也不主动连接任何公共中继服务器、公共地址簿、官方更新服务或第三方 STUN 服务。
- 首次使用前必须在被控端和控制端填写你自己的私有 RustDesk Server（OSS）服务器地址及中继公钥。
- 原项目的 AGPL-3.0 许可证、版权和源码开放义务继续有效；本仓库保留 `LICENCE`，不删除、不伪造许可证。
- 远程控制只能用于你拥有或获得明确授权的设备。

## 已完成的改造

- 应用显示名称、窗口名、Linux 可执行文件名统一为 `wkaitedesk`。
- 使用 `品牌资源/封面原件.png` 作为项目封面和图标来源。
- 默认界面语言固定为简体中文。
- 移除了官方下载、官网、隐私声明、定价页面和更新提示等对外入口。
- 默认公共中继列表为空，默认 ICE/STUN 列表为空，启动更新检查不联网。
- Linux 鼠标键盘输入链路保留并编译验证；X11 使用系统输入注入路径，Wayland 使用 uinput 路径。

## 私有服务器配置

服务器地址和公钥不编译进客户端。安装包会提供默认配置：

```text
/etc/wkaitedesk/server.toml
```

以后更换服务器时，只需修改这个文件：

```toml
server = '新服务器地址:21116'
key = '新服务器公钥'
api = ''
```

然后重启客户端服务：

```bash
sudo systemctl restart wkaitedesk
```

不需要重新编译或重新安装客户端。也可以执行：

```bash
./scripts/configure-private.sh '新服务器地址:21116' '新服务器公钥' ''
```

该命令会同时更新系统配置和当前用户配置。`api` 留空表示当前 OSS 服务器不启用地址簿 API。

没有配置服务器时，wkaitedesk 不会回退到公共服务器。

## Linux 构建

本项目构建使用 Flutter 3.24.5、Rust 1.75。Linux 当前系统需要 GTK3、X11、PulseAudio、xdo、libyuv、libvpx、aom、opus 等开发依赖。

在当前工作区已经配置好构建环境的情况下：

```bash
cd /home/lingxin/wkaite/rustdesk-wkaite
./scripts/build-linux.sh
```

构建产物位于：

```text
flutter/build/linux/x64/release/bundle/
```

运行：

```bash
./flutter/build/linux/x64/release/bundle/wkaitedesk
```

## 多平台构建与发布

`.github/workflows/build-all.yml` 是自定义的多平台流水线，不依赖上游发布流程：

1. `bridge`：在 Linux 上安装固定版本的 `flutter_rust_bridge_codegen 1.80.1`，生成 Rust/Dart/C 桥接文件和 Freezed 代码，同时提供给 macOS 和 iOS；这些生成物作为后续任务的唯一来源。
2. 并行构建：`build-linux`、`build-windows`、`build-macos`、`build-android`，以及 `build-ios`（在 macOS runner 上生成未签名 `.ipa`）。
3. `release`：即使部分平台失败也会运行，但只下载并发布构建成功的产物；全部失败时不创建 Release。

Windows/macOS/iOS/Android 启用 `hwcodec`，会按 `vcpkg.json` 从固定 vcpkg 提交编译静态依赖（含 ffmpeg），首次运行较慢，之后复用 vcpkg 二进制缓存。Linux 使用系统 `pkg-config` 依赖。

触发方式：

- 推送 `v*` 标签：自动构建并把产物附加到同名 Release。
- 手动 `workflow_dispatch`：可填写 `tag_name`，留空则使用 `v<pubspec 版本>`。

Android 签名可选配置以下仓库 Secrets；未配置时会生成一次性密钥，APK 可以安装，但不同次构建之间不能覆盖升级：

```text
ANDROID_KEYSTORE_BASE64
ANDROID_KEYSTORE_PASSWORD
ANDROID_KEY_ALIAS
ANDROID_KEY_PASSWORD
```

当前产物命名：

```text
wkaitedesk-<版本>-windows-x64.msi              # Windows 推荐
wkaitedesk-<版本>-windows-x64-install.exe     # Windows 便携安装器
wkaitedesk-<版本>-windows-x64.zip             # Windows 绿色版
wkaitedesk-<版本>-linux-x86_64.deb            # Debian/Ubuntu 推荐
wkaitedesk-<版本>-linux-x86_64.rpm            # Fedora/RHEL 推荐
wkaitedesk-<版本>-linux-x86_64.AppImage       # 任意 Linux 单文件
wkaitedesk-<版本>-linux-x86_64.tar.gz         # Linux 便携
wkaitedesk-<版本>-macos-arm64.dmg             # macOS 推荐
wkaitedesk-<版本>-macos-arm64.pkg             # macOS 部署
wkaitedesk-<版本>-macos-arm64.zip             # macOS 便携
wkaitedesk-<版本>-android-universal.apk       # Android 推荐
wkaitedesk-<版本>-android-arm64-v8a.apk
wkaitedesk-<版本>-android-armeabi-v7a.apk
wkaitedesk-<版本>-android.aab                 # Android 商店
wkaitedesk-<版本>-ios-unsigned.ipa            # 需自行签名
```

deb 包按主机安装版布局生成：`/usr/bin/wkaitedesk` 启动壳、`/usr/lib/wkaitedesk` 随包动态库、`/usr/share/wkaitedesk` Flutter 包、desktop/icon/systemd 服务和 `/etc/wkaitedesk/server.toml` 配置。发布包中的 `server.toml` 使用占位模板，不包含任何私有服务器密钥；首次安装后填写即可。Windows MSI 使用 WiX 构建，安装目录、服务、开始菜单和卸载入口均为 wkaitedesk。

iOS 包未签名，必须自行签名后才能安装。Windows 的可执行文件和安装器、macOS 的 `wkaitedesk.app`、Android/iOS 的显示名称和图标均已统一为 wkaitedesk。AppImage 依赖系统 GTK/GStreamer；目标系统缺少这些库时请优先使用 deb/rpm。

## 输入链路验证

在被控端执行：

```bash
./scripts/verify-input.sh
```

验证清单：

1. X11 会话中测试鼠标移动、左/右键点击和滚轮。
2. 测试普通字符、回车、退格、方向键和组合键。
3. Wayland 会话中确认 `/dev/uinput` 存在且有输入权限，并测试相同项目。
4. 连接断开后确认按键释放，不出现“按键卡住”。

## 目录

- `src/`：Rust 核心、远程会话、鼠标键盘输入等服务端实现
- `libs/enigo/`：跨平台输入注入
- `src/server/uinput.rs`：Wayland uinput 键盘鼠标注入
- `flutter/`：Flutter 桌面/移动界面
- `品牌资源/`：封面与图标源文件
- `scripts/`：配置、构建与输入验证脚本
- `部署配置.example.toml`：私有服务器配置模板

## 许可证

本项目保留上游许可证文本与版权归属。分发或部署修改后的版本时，请遵守 AGPL-3.0 的源码提供义务。
