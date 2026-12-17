# SHELLX 11.3 URL 触发桥（shellx://）

## 结论（基于你上传的 com.iosdump.shellx_11.3_iphoneos-arm64e.deb 静态分析）

- 包内**没有**任何 `CFBundleURLTypes`，也没有注册自定义 URL scheme。
- 全部 `://` 字符串里与 SHELLX 有关的只有 PreferenceLoader 的设置页跳转：
  `prefs://root=shellx_full`、`prefs://root=shellx_area`、`prefs://root=shellx_instant`、
  `prefs://root=shellx_long`、`prefs://root=shellx_freeze`、`prefs://root=shellx_history`、
  `prefs://root=shellx_edit`、`prefs://root=shellx_mark`、`prefs://root=shellx_ai2`、
  `prefs://root=shellx_scan`、`prefs://root=shellx_translate`。
  这些只打开设置页，不触发截图/AI。
- SHELLX 真正的触发入口是 **Darwin 通知**（`CFNotificationCenterGetDarwinNotifyCenter` +
  `CFNotificationCenterAddObserver` + `notify_post`）。

因此：**原生不能 URL 触发；加一层 `shellx://` → Darwin 通知的桥就可以。**

## SHELLX 原生通知名（二进制里可直接读到）

| 通知名 | 推断动作 |
|---|---|
| `com.iosdump.screenshotshell.open` | 全屏套壳（当前画面） |
| `com.iosdump.screenshotshell.open.freeze` | 冻结帧套壳 |
| `com.iosdump.screenshotshell.open.instant` | 即时应答/即时套壳 |
| `com.iosdump.screenshotshell.openlast` | 打开上一张截图编辑 |
| `com.iosdump.screenshotshell.history` | 截图历史 |
| `com.iosdump.screenshotshell.close` | 关闭浮层 |
| `com.iosdump.screenshotshell.fav` | 收藏 |
| `com.iosdump.screenshotshell.media` | 媒体/相册 |
| `com.iosdump.screenshotshell.clipimg` | 剪贴板图片 |
| `com.iosdump.screenshotshell.savealbum` | 存相册 |
| `com.iosdump.screenshotshell.texthist` | 取字历史 |
| `com.iosdump.screenshotshell.watermarks` | 水印素材 |
| `com.iosdump.screenshotshell.snapper3.fullscreen` | Snapper3 兼容全屏 |

Snapper3 兼容通知（SHELLX 也监听）：

- `com.jontelang.snapper3.force.open`
- `com.jontelang.snapper3.forcefreeze.open`
- `com.jontelang.snapper3.forceinstant.open`
- `com.jontelang.snapper3.history`
- `com.jontelang.snapper3.openlast`
- `com.jontelang.snapper3.closecrop`
- `com.jontelang.snapper3.close.all`

## 桥的用法（编译安装后）

```
shellx://open        全屏套壳
shellx://freeze      冻结帧
shellx://instant     即时
shellx://last        上一张
shellx://history     历史
shellx://close       关闭
shellx://clip        剪贴板图
shellx://media       媒体
shellx://save        存相册
shellx://text        取字历史
shellx://watermark   水印
```

任意 App / 快捷指令 / 键盘里的“打开 URL”都能用。桥 App 收到 URL 后只用
`notify_post()` 发通知并退出，不显示界面。

## 限制

- Darwin 通知没有参数，**不能顺带把某张图片/文字塞给 SHELLX**；只能对“当前屏幕”或“当前剪贴板”生效。
- 若要“URL + 指定图片 → AI”，需要 SHELLX 自身支持带参 URL 或插件接口；11.3 没有。
- `shellx://` 的打开会短暂启动一个无界面 App；iOS 可能闪一下黑屏，属正常。

## 工程文件

- `Makefile`：Theos application，rootless 布局（/var/jb/Applications）
- `control`
- `ShellXURL/main.m`
- `Resources/Info.plist`（CFBundleURLTypes = shellx）

编译：

```sh
sh /var/minis/skills/dylix-theos-build/scripts/build.sh /var/minis/shared/shellx-url-bridge
```

roothide 环境需要 roothide 版 Theos module 才能产出对应 deb；否则用 rootless 包并手动放进
`/var/jb/Applications/ShellXURL.app` 后 `uicache -a`。