# OpenDente 简体中文版

这是 [OpenDente](https://github.com/killerk3emstar/OpenDente) 的非官方中文测试版，按上游 GPL-3.0 许可分发。2026-12-22 修改了菜单栏、设置、通知、时间显示、辅助程序状态、测试和构建配置。同步基线见 `.upstream`。下方保留原版说明与截图，诊断日志保留英文。

## 使用前须知

适用于 Apple 芯片 Mac，最低 macOS 14。上游仅报告在 M4 和 macOS 26 上测试过。该软件使用具有 root 权限的辅助程序写入 SMC，可能影响充放电。请勿与原版或其他电池控制工具同时运行。自动构建使用临时签名，未经 Apple 公证，系统可能拒绝运行或注册辅助程序。本地构建可在 Xcode 中为各目标选择自己的开发团队。

在菜单栏面板设置充电上限。巡航模式会等电量降到下限再恢复充电。临时需要满电时可选择“充至 100%”。辅助程序若显示“需要授权”，请在系统设置的登录项中检查 OpenDente。

## 启用自动发布

在安装了 Git、GitHub CLI 的电脑上解压源码并进入目录。登录 znlnet，确保 GitHub CLI 有创建仓库和提交工作流的权限。运行以下命令会新建公开仓库 znlnet/OpenDente-zh-Hans 并推送代码，不会创建 Fork 或覆盖已有仓库。

```bash
gh auth login --hostname github.com --scopes workflow
bash scripts/deploy.sh
```

首次推送到 main 即触发构建。也可以将包含隐藏文件的源码提交到独立仓库的 main 分支。仓库需允许 GitHub Actions 写入内容并推送 main。每次推送、手动触发及每天北京时间 03:23 检查上游 main。上游尚无正式 Release，因此跟踪源码提交。相同源码树不重复发布。

工作流对上游差异执行三方合并，在 macOS 上检查部分英文文案、运行单元测试、构建 Release 并检查签名。通过后同步源码，发布含应用压缩包、SHA-256 校验文件、许可证及对应源码的预发布版本。合并冲突、上游自动化配置变化、检查或测试失败时停止。新增文案需要人工翻译，检查脚本无法识别全部英文。可在独立分支运行 bash scripts/sync.sh，处理冲突、补充翻译并确认 .upstream 指向已合并的提交，再提交到 main。

## 本地构建

在装有 Xcode 16 或更新版本的 Apple 芯片 Mac 上，从 Git 仓库根目录运行以下命令。若直接解压源码，请先用 git init、git add . 和 git commit 创建首个提交。产物写入 dist 目录。

```bash
brew install xcodegen
bash scripts/build.sh
```

---

## 上游原文与致谢

# OpenDente

Battery charge limiter for macOS. Menu bar app - pick a target level (e.g. 80%), the system stops charging when it gets there.

Open-source alternative to AlDente, GPL-3 licensed. Built to stay out of the way: 2-second SMC poll, no animated UI in the background, no telemetry.

<p align="center">
  <img src="screenshots/popover.png" width="280" alt="Sailing mode">
  <img src="screenshots/popover-detailed.png" width="280" alt="Detailed view with full SMC and adapter info">
</p>

## Status

Beta. So far only tested on a single M4 MacBook on macOS Tahoe (26).

The SMC code paths target Apple Silicon broadly (M1 through M4) and macOS 14+, and there is detection for both the older (`CH0B`/`CH0C`) and newer (`CHTE`) charging-control key sets, but anything other than M4 + Tahoe is unverified at this point. If you run it on something else, an issue with the result would be very welcome.

The app writes to the SMC. It tries to fail safe (charging is restored on quit, on helper crash, and via watchdog), but you use it at your own risk. No warranty.

## Compared to AlDente

Core charging features overlap with what AlDente puts behind its Pro tier: charge limit, sailing mode, heat protection, force discharge, MagSafe LED control, sleep handling.

What's different here:

- Open source, GPL-3. No Pro tier, no paywalled features.
- No telemetry, no analytics, no auto-update server. The app talks to your battery and nothing else.
- Fixed 2-second polling and no animated power-flow visualization - AlDente's drain on the battery itself was the original motivation to write this.
- Smaller in scope. No calibration mode, no auto-update, English-only UI, no fancy onboarding.

## Apple's native charge limit (macOS 26.4)

In macOS 26.4, Apple shipped their own charge limit in System Settings → Battery (80% up to 100% in 5% steps). OpenDente works fine alongside it, system limit on or off.

The two are independent firmware gates - both have to be open for charging to happen, so the effective ceiling is whichever is lower. There is no fight loop and no override cycle: set the system to 90% and OpenDente to 80%, you get 80%. Turn the system limit off, OpenDente still works on its own.

OpenDente also detects when it's the system limit (rather than its own write) that's blocking charging, via `NotChargingReason` bit 24, and labels it in the popover so it's clear which gate is holding the line.

## Features

- Charge limit, 50–100%
- Sailing mode - let the battery drain to a lower threshold before topping up, instead of trickle-charging at the cap
- Force discharge while plugged in
- Heat protection - pause charging above a configurable temperature
- Sleep handling - stop charging during sleep; optionally inhibit sleep until the limit is reached
- MagSafe LED reflects actual charging state
- Per-event native notifications

## What it shows

Even if you don't care about charge limiting itself, the popover surfaces a fair amount of data read directly from the SMC and IORegistry that's otherwise awkward to get at:

- Real-time adapter power, system power draw, and battery charge/discharge wattage
- Battery temperature, cycle count, design and current capacity, health percentage
- Adapter info: manufacturer, model, serial, rated wattage, voltage, current
- Decoded `NotChargingReason` when something pauses charging - so you can tell whether it's heat, sleep, the system limit, or OpenDente itself

If you've ever wanted to see exactly how many watts your charger is delivering vs. how much your machine is actually pulling, that view is there.

## Requirements

- macOS 14 (Sonoma) or newer
- Apple Silicon Mac
- Admin password once, to install the privileged helper

## How it works

Battery state is read via IOKit (no privileges needed). Charging is controlled by writing SMC keys, which requires root, so the app ships a small XPC daemon (`com.opendente.helper`) installed via `SMAppService`. Main app handles UI and reads; the helper handles writes.

The relevant SMC keys differ between Apple Silicon generations:

- M1, M2, M3: `CH0B`, `CH0C` to gate charging; `CH0I` to force discharge
- Newer chips (≈2023+, macOS Sequoia and Tahoe): `CHTE`, `CHIE`

OpenDente probes both at startup and uses whichever set responds.

On Apple Silicon, charging is binary - there is no firmware-level "stop at 80%". Maintaining a target level requires the app to actively flip the charge gate as the battery crosses the threshold.

## Build

The Xcode project is generated by [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```
brew install xcodegen
xcodegen generate
open OpenDente.xcodeproj
```

`DEVELOPMENT_TEAM` in `project.yml` is set to my own team ID - change it to yours before building.

## Tests

```
xcodebuild -project OpenDente.xcodeproj -scheme OpenDente test
```

Unit tests cover the charging state machine, SMC value decoding (sp78/sp96 fixed-point), display logic, polling, and notification gating.

## Layout

```
OpenDente/         main app (SwiftUI menu bar)
OpenDenteHelper/   privileged XPC helper tool
Shared/            XPC protocol + shared constants
OpenDenteTests/    unit tests
project.yml        XcodeGen config
```

## Acknowledgements

This project leans on prior reverse-engineering work, in particular:

- [mhaeuser/Battery-Toolkit](https://github.com/mhaeuser/Battery-Toolkit) - XPC architecture, helper installation patterns
- [beltex/SMCKit](https://github.com/beltex/SMCKit) - SMC struct definitions and IOKit selector usage
- [actuallymentor/battery](https://github.com/actuallymentor/battery) - practical SMC key reference across Apple Silicon generations
- [charlie0129/batt](https://github.com/charlie0129/batt) - Apple Silicon charging behavior

## License

GPL-3.0. See [LICENSE](LICENSE).
