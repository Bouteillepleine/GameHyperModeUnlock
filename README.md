# Game HyperMode Unlock for OnePlus

**English** | [简体中文](README_zh.md)

[![Build](https://github.com/Bouteillepleine/GameHyperModeUnlock/actions/workflows/build.yml/badge.svg)](https://github.com/Bouteillepleine/GameHyperModeUnlock/actions/workflows/build.yml)

Unlocks OnePlus's hidden **AI Boost** (HyperMode) page, plus a few gaming extras from the Chinese ROM.

For OnePlus phones on **ColorOS / OxygenOS 16 and 17**, rooted with KernelSU, KernelSU Next, SukiSU, Magisk or APatch.

## What you get

- Games open faster.
- While you play, the CPU and memory get a speed floor you set with two sliders.
- Extras in the Games app panel: bypass charging, gamepad support, colour enhancement.
- Bypass charging in Battery > Charging settings (needs a SUPERVOOC charger).
- Game intros play at 2× on cold start.
- Game memory: keeps a few chosen games alive and spares them from the app killer.

AI Boost is in **Settings > Accessibility & convenience > System management**.

## Screenshots

| **Settings › System management** | **AI Boost sliders** | **Game memory** |
|:---:|:---:|:---:|
| <img src="screenshots/where.png" width="240"> | <img src="screenshots/aiboost.png" width="240"> | <img src="screenshots/game-memory.png" width="240"> |
| **Bypass charging** | **Web page: Status** | **Web page: Flags** |
| <img src="screenshots/bypass.png" width="240"> | <img src="screenshots/webui-status.png" width="240"> | <img src="screenshots/webui-flags.png" width="240"> |

## Install

1. Download the zip from [Releases](../../releases/latest).
2. In your root manager: **Modules → Install from storage**, pick the zip.
3. Reboot.

The slider steps are read from your phone's own CPU and memory tables at install, so each phone gets its own values.

## Flags

Edit `flags.conf` in the module folder (`#` = off) and reboot, or use the module's web page. Your choices are kept on update.

| Flag | On | What it does |
|---|---|---|
| `oplus.software.gamehyper` | always | AI Boost page and its sliders |
| `com.oplus.plc_charge.support` | ✅ | Bypass charging in the Games panel |
| `com.oplus.fullscene_plc_charge.support` | ✅ | Bypass charging in Battery > Charging settings |
| `joystick.game_joystick_support` | ✅ | Gamepad support |
| `joystick.game_betop_joystick_support` | ✅ | BETOP gamepads |
| `display.game_color_enhance_1.0` | ✅ | Game colour enhancement (per game) |
| `game.cold.start.speedup.enable` | ✅ | Settings switch for the intro speed-up |
| `coldstart:2.0:8000` | ✅ | Intro video at 2× for the first 8 s |
| `game_bounce_support` | ✅ | Keep 2–6 chosen games alive and preloaded |
| `feature.super_alive_game.support` | ✅ | The app killer spares those games |
| `sgame2_*_vibration`, `yuanshenvibration` | – | CN game builds only |
| `cooperative_games_manager` | – | WeChat Pay for CN games |

## Mounting

| Setup | How the files get in |
|---|---|
| [NoMount Suite](https://github.com/Bouteillepleine/NoMount-Suite) | Injected by NoMount |
| [SUSFS](https://github.com/sidex15/susfs4ksu-module) | Bind mounts, hidden by SUSFS |
| Neither | Bind mounts (visible to root detectors) |

If the phone fails to boot twice in a row, the module turns its changes off on the next boot.

## License

GPL-2.0 · by XxxY
