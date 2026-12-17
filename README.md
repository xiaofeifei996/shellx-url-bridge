# SHELLX URL Bridge

`shellx://` → SHELLX 的 Darwin 通知桥。无界面 helper app，收到 URL 后发通知并退出。

仓库：https://github.com/xiaofeifei996/shellx-url-bridge
CI 产物：Releases 里每个 `build-*` 标签都附带两个 deb。

## 安装

- roothide 环境：`com.dsh.shellxurl_1.0_iphoneos-arm64e.deb`（payload 直接是 `Applications/ShellXURL.app`）
- rootless 环境：`com.dsh.shellxurl_1.0_iphoneos-arm64.deb`（payload 是 `var/jb/Applications/ShellXURL.app`）

装完执行一次：

```sh
uicache -a
```

（Sileo 里也可以直接 Respring 一次）

## URL

```
shellx://open        全屏套壳（当前画面）
shellx://freeze      冻结帧
shellx://instant     即时
shellx://last        上一张截图
shellx://history     历史
shellx://close       关闭浮层
shellx://fav         收藏
shellx://media       媒体
shellx://clip        剪贴板图片
shellx://save        存相册
shellx://text        取字历史
shellx://watermark   水印
shellx://snapper     Snapper3 兼容全屏
```

在快捷指令里用「打开 URL」动作，或在任意 App 里调用 `openURL:` 都能触发。
Safari 地址栏对自定义 scheme 有时不跳转，用快捷指令验证最稳。

## 底层通知

原生 SHELLX 没有 URL Scheme，监听的是 Darwin 通知：

| URL | 通知 |
|---|---|
| open / full | `com.iosdump.screenshotshell.open` |
| freeze | `com.iosdump.screenshotshell.open.freeze` |
| instant | `com.iosdump.screenshotshell.open.instant` |
| last / openlast | `com.iosdump.screenshotshell.openlast` |
| history | `com.iosdump.screenshotshell.history` |
| close | `com.iosdump.screenshotshell.close` |
| fav | `com.iosdump.screenshotshell.fav` |
| media | `com.iosdump.screenshotshell.media` |
| clip / clipimg | `com.iosdump.screenshotshell.clipimg` |
| save | `com.iosdump.screenshotshell.savealbum` |
| text | `com.iosdump.screenshotshell.texthist` |
| watermark | `com.iosdump.screenshotshell.watermarks` |
| snapper | `com.iosdump.screenshotshell.snapper3.fullscreen` |

Snapper3 兼容通知也能用：`com.jontelang.snapper3.force.open`、`forcefreeze.open`、
`forceinstant.open`、`history`、`openlast`、`closecrop`、`close.all`。

## 限制

- Darwin 通知没有参数，URL 带不了图片或文字；只能作用于当前屏幕/当前剪贴板。
- 打开时会短暂启动一个无界面 App，可能闪一下。

## 编译

CI 在 `macos-26-intel` 上装 Theos + iPhoneOS16.5 SDK，用预编译 ldid 签名，
`make package FINALPACKAGE=1` 出 rootless 包，再重打包出 roothide 布局。