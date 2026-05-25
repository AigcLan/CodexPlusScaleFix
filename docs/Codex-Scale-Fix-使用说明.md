# Codex Scale Fix 使用说明

## 1. 使用背景

在部分 macOS Intel 机型，尤其是 Retina 屏幕的 Intel MacBook Pro 上，OpenAI Codex Desktop 可能出现界面渲染异常。常见现象包括：

- 插件页面内容横向偏移、被裁切、只显示一部分。
- 新建对话页面或对话详情页出现大块空白、模糊遮罩、布局错位。
- 普通方式从 Dock、Finder 或 Spotlight 启动 Codex 时问题复现。
- 使用 `--force-device-scale-factor=1` 能修复布局，但字体会变模糊。

这个问题与 Codex Desktop 在 Intel Mac 上的 Electron / Chromium HiDPI 缩放、GPU 合成或渲染路径有关。OpenAI 官方仓库中已有相关 issue：

- [openai/codex#18774: Codex desktop app renders incorrectly on macOS Intel (sidebar, plugin page, slash-command overlay)](https://github.com/openai/codex/issues/18774)
- [openai/codex#21865: Codex Desktop plugin marketplace layout is horizontally clipped on Intel Mac unless --force-device-scale-factor=1 is used](https://github.com/openai/codex/issues/21865)
- [openai/codex#18341: Mac app shows persistent blurred/translucent overlay below composer on Intel Mac](https://github.com/openai/codex/issues/18341)

## 2. 这个工具主要解决什么问题

`Codex Scale Fix.app` 是一个本地启动辅助工具。它不修改官方 `Codex.app` 本体，只改变 Codex 的启动参数。

经过本机 Intel Mac 验证，最终采用的稳定参数是：

```bash
--force-device-scale-factor=2
--use-angle=gl
--disable-zero-copy
--disable-gpu-memory-buffer-compositor-resources
```

这个组合的目标是：

- 保持页面样式正常，不再出现插件页、对话页错位或裁切。
- 保持 Retina 字体清晰，避免 `scale-factor=1` 带来的明显模糊。
- 相比 SwiftShader 软件渲染方案更流畅，不明显卡顿。
- 如果安装了 Codex++，也尽量保留 Codex++ 插件增强能力。

## 3. 使用前提条件

使用前请确认：

1. 电脑是 macOS Intel 机型。

   可以在终端执行：

   ```bash
   uname -m
   ```

   如果输出是 `x86_64`，就是 Intel Mac。

2. 已安装官方 OpenAI Codex Desktop。

   默认路径应为：

   ```text
   /Applications/Codex.app
   ```

3. 如果你使用 Codex++，建议路径保持为：

   ```text
   /Applications/Codex++.app
   ```

   没有安装 Codex++ 也可以使用本工具，本工具会直接启动官方 Codex。

4. 已经能正常登录 Codex。

   官方文档说明 Codex app 支持 macOS 和 Windows，并且 Intel Mac 用户应选择 Intel 构建版本。

## 4. 依赖软件下载地址

### 必需：OpenAI Codex Desktop

官方页面：

- [Codex app - OpenAI Developers](https://developers.openai.com/codex/app)

Intel Mac 直链：

- [Download for macOS Intel](https://persistent.oaistatic.com/codex-app-prod/Codex-latest-x64.dmg)

Apple Silicon 直链：

- [Download for macOS Apple Silicon](https://persistent.oaistatic.com/codex-app-prod/Codex.dmg)

注意：本工具主要面向 Intel Mac。Apple Silicon Mac 通常不需要这个 workaround。

### 可选：Codex++

如果你需要 Codex++ 的插件解锁、菜单增强、脚本注入等能力，可以安装 Codex++。

- [Codex++ GitHub](https://github.com/BigPizzaV3/CodexPlusPlus)
- [Codex++ Releases](https://github.com/BigPizzaV3/CodexPlusPlus/releases/latest)

Codex++ 是第三方项目，不属于 OpenAI 官方软件。是否安装取决于个人需求。

## 5. 安装 Codex Scale Fix

打开安装包：

```text
Codex-Scale-Fix-Intel.dmg
下载地址：https://github.com/AigcLan/CodexPlusScaleFix/releases/tag/CodexPlusScaleFix-v1.0.0-mac-x64

```

然后把：

```text
Codex Scale Fix.app
```

拖动到：

```text
Applications
```

安装完成后，推荐以后都从下面这个入口启动 Codex：

```text
/Applications/Codex Scale Fix.app
```

不要再直接双击官方的：

```text
/Applications/Codex.app
```

否则官方 Codex 会按默认参数启动，界面错乱问题可能再次出现。

## 6. 使用方式

1. 退出当前正在运行的 Codex。
2. 双击 `/Applications/Codex Scale Fix.app`。
3. 等待 Codex 启动。
4. 检查以下页面是否正常：

   - 新建对话页面
   - 对话详情页面
   - 插件页面
   - 自动化页面
   - 项目页面

如果这些页面布局正常，且字体清晰，即说明 workaround 生效。

## 7. 如何确认启动参数是否生效

在终端执行：

```bash
ps aux | grep 'Codex.app/Contents/MacOS/Codex' | grep -v grep
```

正常情况下，应该能看到类似参数：

```text
--force-device-scale-factor=2 --use-angle=gl --disable-zero-copy --disable-gpu-memory-buffer-compositor-resources
```

如果没有这些参数，说明不是通过 `Codex Scale Fix.app` 启动的。

## 8. 常见问题

### macOS 提示无法验证开发者

这是因为当前安装包是本地 ad-hoc 签名，不是 Apple Developer ID notarized 的公开分发包。

可以尝试：

1. 右键点击 `Codex Scale Fix.app`。
2. 选择“打开”。
3. 在弹窗中再次确认打开。

### 启动后还是样式错乱

请确认：

- 启动的是 `/Applications/Codex Scale Fix.app`。
- 官方 Codex 路径是 `/Applications/Codex.app`。
- 没有从 Dock 上旧的 Codex 图标直接启动。
- 进程参数里包含 `--use-angle=gl`。

### 字体模糊

旧方案 `--force-device-scale-factor=1` 会让字体发糊。本工具当前默认使用 `scale-factor=2 + OpenGL`，用于避免这个问题。

如果仍然觉得字体不清晰，请先确认进程里不是 `--force-device-scale-factor=1`。

### Codex++ 是否必须安装

不是必须。

如果安装了 Codex++，本工具会优先启动 Codex++，并通过临时 `open` 包装器给 Codex 注入修复参数。

如果没有安装 Codex++，本工具会直接启动 `/Applications/Codex.app`。

## 9. 卸载方式

删除：

```text
/Applications/Codex Scale Fix.app
```

即可。

本工具不会修改官方 Codex 本体，也不会删除 Codex 的用户数据。

## 10. 适用范围和限制

适用：

- macOS Intel Mac。
- OpenAI Codex Desktop 出现界面错乱、插件页裁切、对话页渲染异常。
- 希望保留 Retina 字体清晰度。

不保证适用：

- Apple Silicon Mac。
- 非 Codex Desktop 的其他 Electron 应用。
- 官方 Codex 后续版本已修复该问题后的新渲染路径。

如果 OpenAI 官方后续修复了该问题，建议优先使用官方新版 Codex。

## 11. 相关链接

- [Codex app 官方文档](https://developers.openai.com/codex/app)
- [OpenAI 发布 Codex app 的介绍文章](https://openai.com/index/introducing-the-codex-app/)
- [OpenAI Codex GitHub 仓库](https://github.com/openai/codex)
- [相关 issue: openai/codex#18774](https://github.com/openai/codex/issues/18774)
- [相关 issue: openai/codex#21865](https://github.com/openai/codex/issues/21865)
- [相关 issue: openai/codex#18341](https://github.com/openai/codex/issues/18341)
- [Codex++ GitHub](https://github.com/BigPizzaV3/CodexPlusPlus)
