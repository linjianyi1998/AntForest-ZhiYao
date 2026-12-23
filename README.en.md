[中文](README.md) | **English**

# AntForest TrollFools Port (ZhiYao Edition)

An automated energy-collection and task-helper iOS tweak for Alipay Ant Forest, built for **TrollStore + TrollFools**. It does not depend on MobileSubstrate, Theos, or CaptainHook; it uses pure Objective-C Runtime hooking and compiles into a universal `arm64 + arm64e` dylib.

## Credits & Attribution

This project is based on [qsirwyk/AntForestOneCollect](https://github.com/qsirwyk/AntForestOneCollect) and retains the original MIT license and copyright notice. Thanks to the original author qsirwyk for the open-source contribution.

> Please evaluate your own account, service-rule, and device-security risks. This project does not provide features to bypass risk control or security mechanisms.

## Screenshots

| Log Panel (v3.4.1) | Settings (Top) | Settings (Middle) | Settings (Bottom) |
| :---: | :---: | :---: | :---: |
| ![Log Panel](docs/ui-preview.jpg) | ![Settings Top](docs/ui-settings-1.jpg) | ![Settings Middle](docs/ui-settings-2.jpg) | ![Settings Bottom](docs/ui-settings-3.jpg) |

## Download

Pre-built dylibs are available directly from [Releases (v3.5.1)](https://github.com/linjianyi1998/AntForest-ZhiYao/releases/tag/v3.5.1):

- **iPhone 14 Pro / A12+ (iOS 15+)**: `AntForestPort-v3.5.1-ZhiYao-arm64e.dylib` (ad-hoc signed)
- **Universal (`arm64 + arm64e`)**: `AntForestPort-v3.5.1-ZhiYao-universal.dylib` (ad-hoc signed) or `AntForestPort-v3.5.1.dylib`
- **iOS 14**: Use the standalone `AntForestPort-v3.5.1-iOS14.dylib` build (replaces iOS 15-only sheet detents with standard PageSheet).

## Highlights

- **Floating Leaf Button**: Shown on the Ant Forest home page; shrinks to the edge after ~2 seconds idle; draggable with saved position. Long-press (~1s) toggles silent-audio background keep-alive (indicated by a green dot).
- **Quick Control Bar**: Four top toggles for Friend Collect (`偷取能量`), Daily Tasks Master Switch (`任务总闸`), Scheduled Global Shutdown (`定时关闭`, default `23:00`), and Background Loop (`后台循环`). Both Friend Collect and Background Loop default to **OFF**.
- **Collapsible Common Switches**: Keeps non-duplicated options only — Self Collect (`收取自己能量`), Auto Energy Rain (`自动能量雨`), and Background Loop Interval (`后台循环间隔`, 1–60 min).
- **Quiet Windows**: Built-in energy-priority quiet windows (`00:00–00:30` and `07:00–07:30`, customizable up to 3 windows) that pause daily tasks during peak collection times.
- **Automated Modules (Background RPC from Forest Home)**:
  - Energy Rain (with friend-gift whitelist) & Earn Energy (Whac-A-Mole)
  - Friend Watering (10g / 18g / 33g / 66g, optional chat reminder) & Auto-Revive Expired Energy
  - Ant Ocean (cleanup, puzzles, quiz, welcome-back, limited challenges)
  - Rewards, Treasure Hunt & Oasis Paradise (check-in, ladder awards, 1v1 PvP reward claim)
  - AI Fish (`AI摸鱼`: tasks, auto-touch, rescue, like-for-energy)
  - Ant Dodo (`神奇物种`: daily free draws, V2 scratch cards, tasks)
  - Baba Farm (`芭芭农场`), Ant Manor (`蚂蚁庄园`: feeding, recall, drive-away, ordered friend hiring, draw tasks), Ant Village (`蚂蚁新村`: stall reopen at previous friend's village), New Reserve (`新版保护地`), Eco Life (`光盘行动` & green check-in)
  - Step Simulation
- **Stability & Diagnostics**: Serialized RPC request queue with 250ms deduplication, progress-based scan watchdog, rolling file log (`Documents/AntForestPort.log`, 4 MB), dynamic bridge class scanning, and an in-app H5 RPC capture toggle (up to 600 records).

## What's New in v3.5.1 (2026-12-23)

- **Keep-Alive Auto-Off Duration**: Added a 4-option segmented selector (`Unlimited` / `30 min` / `1 hour` / `2 hours`) in **Settings → Keep-Alive & Status**. Every time keep-alive starts (including via leaf long-press), it counts down and shuts off automatically when elapsed; changing the duration while active recalculates the remaining time immediately.

## What's New in v3.5.0 (2026-12-22)

Merged 6 core fixes from upstream `walt-chenp/AntForestTrollFools` `v3.3.3` while preserving all ZhiYao-exclusive features and UI:

- **Decoupled Friend Collect**: Turning off Friend Collect no longer blocks Self Collect or background daily task response handling.
- **AI Fish Anti-Hijack & Full Run**: Stopped `alipay.antaifish.h5.homepage` containing `inTeam` from being hijacked by Baba Farm; raised single-round touch cap to 60 and added rescue-state detection plus a 10s reconnect watchdog.
- **Daily Energy Sign Fix**: Stopped `energyContinuousSign` from clearing `SIGN_TODAY` and stopped sending empty-`entityId` sign requests, eliminating repeated false "not signed → signed" logs.
- **Manor Priority & Sleep Protection**: `isManorResponse:` now prioritizes Manor-specific structures over `lotteryPlusInfo`; avoids repeated feeding when the chicken is asleep with leftover food in the bowl (30m backoff).
- **Treasure Hunt Anti-Hijack**: Prevented Farm draw heuristics from hijacking `ANTFOREST` `drawActivity` responses.

## What's New in v3.4.5 (2026-12-22)

- **Auto Update Check API**: Queries the GitHub Releases API (`linjianyi1998/AntForest-ZhiYao`) automatically every 6 hours when opening the panel (with option to ignore a release), plus a manual **Check for Updates** button in Settings.

## What's New in v3.4.4 (2026-12-22)

- **Persisted Daily Progress**: Stored per-module progress (`done/total` and completion markers) by date in `NSUserDefaults` so restarting Alipay or upgrading the dylib preserves today's progress and resets automatically the next day.
- **Completed-Task Cache Fallback**: When a module hasn't returned a fresh list yet, counts matching entries from persisted `gDailyCompletedTasks` and displays `已完N` instead of `待跑`.

## What's New in v3.4.3 (2026-12-22)

- **Daily Task Status Keyword Fixes**: Updated log-matching keywords for Energy Rain, Earn Energy, Eco Life, Golden Bean, and Ant Village (middle-dot `·` separator) so completed modules display `✓` accurately instead of staying `待跑`.
- **Deduplicated Task List Query**: When both Ant Ocean and AI Fish are enabled, `ANTAIFISH_RESCUE_AND_RESTORE` is queried only once by AI Fish instead of by both modules.

## What's New in v3.4.2 (2026-12-22)

- **Daily Task Status Sheet**: Added a `日常任务 <status>` button at the top-right of the main panel. Tap or long-press to open a half-sheet showing live progress for 12 task modules in a 3-column pill grid (`✓` done / `x/y` progress / `待跑` pending / `关闭` off), 4 energy toggle pills, scheduled collection times, and a one-tap Copy button.
- **6-Button Top Toolbar**: Moved the global automation power button into the same horizontal row as the other 5 tool buttons (`32×32` uniform circles), giving the left Today/Total stats card room so numbers no longer truncate.

## What's New in v3.4.1 (2026-12-21)

- **AI Fish Routing Fix**: Fixed `urlForSceneCode:bridge:` and `effectiveUrlForSceneCode:` fallback ordering so background RPCs use the proper AI Fish H5 URL even before opening the AI Fish page; `finish` branch now reuses `aiFishBridge`.
- **Mini-Game Timing**: Extended `apply → finish` delay to `3.2s` and receive wait to `5.0s+` for mini-game tasks (`appId` starting with `2021` / `206017`) to avoid 1-second premature submissions.
- **Unified AI Fish Labeling**: `ANTAIFISH_RESCUE_AND_RESTORE` is now prioritized under AI Fish (bridge selection, URL fallback, and log labels) instead of being mislabeled as Ocean, while keeping the server-verified `source=ANT_OCEAN`.
- **Removed Duplicate Switches**: Removed the duplicate Auto Collect row and Background Loop switch from the collapsible Common Switches card; kept Self Collect, Auto Energy Rain, and Loop Interval.

## Installation & Usage

1. Inject `AntForestPort-v3.5.1-ZhiYao-arm64e.dylib` (A12+) or `AntForestPort-v3.5.1-ZhiYao-universal.dylib` into Alipay using **TrollFools**.
2. Remove any older version of the dylib first to avoid duplicate hooks.
3. Force-close and relaunch Alipay, then open Ant Forest.
4. Tap the floating leaf button to open the panel and configure your desired switches.

When loaded successfully, the device console logs:

```text
[AntForestPort] installed: view=1 appearance=1 response=1
```

## Compatibility

| Item | Status |
| --- | --- |
| CPU | `arm64` (A11 and older) / `arm64e` (A12+) |
| iOS | Standard build: iOS 15+; standalone compatibility build: iOS 14 |
| Verified Device | iPhone 14 Pro, iOS 16.4.1, TrollStore + TrollFools |
| Build Environment | macOS / Xcode via [GitHub Actions](.github/workflows/build.yml) |

## Build from Source

Requires Xcode on macOS:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer make
```

Outputs are generated at `build/AntForestPort-v3.5.1.dylib` and `build/AntForestPort-v3.5.1-iOS14.dylib`.

## Feedback

Please open an issue in [Issues](https://github.com/linjianyi1998/AntForest-ZhiYao/issues) with your device model, iOS version, Alipay version, and sanitized `[AntForestPort]` logs.
