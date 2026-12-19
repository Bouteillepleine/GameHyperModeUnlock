# Game HyperMode Unlock for OnePlus

[English](README.md) | **简体中文**

[![Build](https://github.com/Bouteillepleine/GameHyperModeUnlock/actions/workflows/build.yml/badge.svg)](https://github.com/Bouteillepleine/GameHyperModeUnlock/actions/workflows/build.yml)

解锁一加隐藏的 **AI Boost**（HyperMode）页面，并带来国行 ROM 的几项游戏功能。

适用于 **ColorOS / OxygenOS 16 和 17** 的一加手机，需使用 KernelSU、KernelSU Next、SukiSU、Magisk 或 APatch 获取 root。

## 功能

- 游戏启动更快。
- 游戏时 CPU 和内存保持最低频率，可用两个滑块自行设置。
- 游戏助手面板新增：旁路充电、手柄支持、画面色彩增强。
- 电池 > 充电设置中的旁路充电（需要 SUPERVOOC 充电器）。
- 游戏冷启动时片头动画 2 倍速播放。
- 游戏内存：让几款选定的游戏常驻后台，不被应用清理。

AI Boost 位于 **设置 > 辅助功能与便捷工具 > 系统管理**。

## 截图

| **设置 › 系统管理** | **AI Boost 滑块** | **游戏专属内存** |
|:---:|:---:|:---:|
| <img src="screenshots/where.png" width="240"> | <img src="screenshots/aiboost.png" width="240"> | <img src="screenshots/game-memory.png" width="240"> |
| **旁路充电** | **网页界面：状态** | **网页界面：开关** |
| <img src="screenshots/bypass.png" width="240"> | <img src="screenshots/webui-status.png" width="240"> | <img src="screenshots/webui-flags.png" width="240"> |

## 安装

1. 从 [Releases](../../releases/latest) 下载 zip。
2. 在 root 管理器中：**模块 → 从本地安装**，选择该 zip。
3. 重启。

安装时会读取手机自身的 CPU 和内存频率表来生成滑块档位，因此每台手机的数值各不相同。

## 开关

编辑模块目录中的 `flags.conf`（行首加 `#` 即关闭）后重启，或使用模块的网页界面。更新模块时会保留你的选择。

| 开关 | 默认 | 作用 |
|---|---|---|
| `oplus.software.gamehyper` | 始终开启 | AI Boost 页面及滑块 |
| `com.oplus.plc_charge.support` | ✅ | 游戏助手中的旁路充电 |
| `com.oplus.fullscene_plc_charge.support` | ✅ | 电池 > 充电设置中的旁路充电 |
| `joystick.game_joystick_support` | ✅ | 手柄支持 |
| `joystick.game_betop_joystick_support` | ✅ | 北通（BETOP）手柄 |
| `display.game_color_enhance_1.0` | ✅ | 游戏画面色彩增强（按游戏开启） |
| `game.cold.start.speedup.enable` | ✅ | 设置中的片头加速开关 |
| `coldstart:2.0:8000` | ✅ | 前 8 秒片头 2 倍速 |
| `game_bounce_support` | ✅ | 让 2–6 款选定游戏常驻并预加载 |
| `feature.super_alive_game.support` | ✅ | 应用清理时保留这些游戏 |
| `sgame2_*_vibration`、`yuanshenvibration` | – | 仅限国服游戏 |
| `cooperative_games_manager` | – | 国服游戏的微信支付 |

## 挂载方式

| 环境 | 文件如何生效 |
|---|---|
| [NoMount Suite](https://github.com/Bouteillepleine/NoMount-Suite) | 由 NoMount 注入 |
| [SUSFS](https://github.com/sidex15/susfs4ksu-module) | bind 挂载，由 SUSFS 隐藏 |
| 都没有 | bind 挂载（root 检测可见） |

如果手机连续两次无法开机，模块会在下次开机时自动停用其修改。

## 许可证

GPL-2.0 · by XxxY
