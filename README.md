# 🏙️ TornStatus — Rainmeter HUD & Status Bar

[![Rainmeter](https://img.shields.io/badge/Rainmeter-4.5%2B-blue.svg)](https://www.rainmeter.net/)
[![Game](https://img.shields.io/badge/Torn%20City-API%20Integrated-green.svg)](https://www.torn.com/)
[![Version](https://img.shields.io/badge/Version-0.3.0-orange.svg)](version.txt)
[![License](https://img.shields.io/badge/License-MIT-lightgrey.svg)](LICENSE)

A lightweight desktop status bar suite for [Torn City](https://www.torn.com/) players, powered by [Rainmeter](https://www.rainmeter.net/). Monitor your vitals, travel, cooldowns and faction activity directly on your desktop.

---

## ✨ Features

- **Compact**: one row, as tall as its icons. Settings ➔ Left margin ➔ Off for a bar flush with the left edge of the screen (`BarMarginLeft`). An icon only shows when it is needed, and the values are in the tooltips.
- **Vitals**: Energy and Nerve show up dimmed in the last hour before they are full, and bright once full.
- **Travel tracker**: a small direction-aware airplane with an optional contrail flies through the bar toward the countdown to landing, which sits at the right end and marks the end of the route; nothing else shows in flight (the ETA is in the tooltip). For the last three minutes of a flight the plane blinks white and red, and 30 seconds before landing a two-tone cabin chime plays (`@Resources\Sounds\chime.wav`, Settings ➔ Chime).
- **Plane look**: pick the plane in Settings (Classic or Torn, the one from Torn's travel page). To add a look, such as a Christmas sleigh, make a folder in `@Resources\Images` with `plane_0.png` (flying out, facing right), `plane_1.png` (flying back, facing left) and `style.inc` containing `PlaneAspect=(width / height)`, then set `PlaneStyle` in `UserVariables.inc` and add a button in Settings. White artwork is tinted with the theme color and the landing blink.
- **Plane widget**: only the airplane and its contrail, always on top of other windows (the bars then leave both out). Hovering over it shows the time left, and after a moment it lets clicks through to whatever is underneath. It reads the cache of a running bar, so it makes no API calls. To move it, turn on **Move plane** in Settings and drag it up or down (the position is remembered), then turn it off again to get the click-through back. Rainmeter keeps a window on one Z level, so this can't be a part of the bar itself.
- **Hospital & Jail**: countdown with a thin progress line along the bottom of the bar.
- **Cooldowns**: Booster, Medical and Drug show up dimmed in the last hour and bright when ready. A ready drug blinks red.
- **Racing**: a car icon shows while you're in Torn and not in a race: after one ends or before you join the next. During a race a light car drives from left to right along the bar as the race goes (timed by the race's start and expected end). Click either for the racing page.
- **Okay at home**: in Torn City with nothing going on the title is empty; abroad it still says where you are.
- **Cash**: shown only above $1,000,000 on hand (`CashShowAbove`).
- **Ranked war**: countdown, live score and the opponent's name in the tooltip.
- **Faction chain**: length, limit and a local countdown that turns urgent under a minute.
- **Notifications**: optional toast and sound when you land, leave hospital or jail, or a cooldown ends. Message and event icons show up while something is unread and link straight to Torn. The sync icon shows only when the data is old or failed to update.
- **Reminders** (Settings ➔ Reminders): three quick beeps (`@Resources\Sounds\alert.wav`) and a toast when you stay abroad longer than `AbroadAlertMinutes` (default 5), or hold more than `CashAlertAbove` (default $20,000,000) in cash while in Torn, where you can be mugged. They repeat every 5 minutes until you fly home or bank the money.
- **Bars for every screen**:
  - **Bar**: fits the width of the monitor it sits on.
  - **Small** (510px): also shortens the title and moves war and chain into its tooltip.
  - **Plane only**: fits the monitor, enabling it hides the plane on the bars.
- **UI scaling**: independent 100%–150% scale for each bar.
- **Four themes**: Dark, Light, Mono Black and Mono White.
- **Tooltips that stay on the bar's monitor**: shown above a bar on the bottom edge and under a bar on the top edge (Rainmeter 5 picks the side automatically).
- **Clear problem states**: missing key, API errors and lost connection are shown on the bar instead of silently stale data.
- **Overview popup**: reads the local cache, so it makes no API calls.
- **Safe updates**: your settings in `UserVariables.inc` are preserved when you install a new `.rmskin`, and the Settings window tells you when a new version is out.

---

## 📸 Preview & Bar Layout

```text
┌───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┐
│ Abroad // MEXICO  $1,132,775  RW 1,420 vs 980  CH 120/250 02:31                                       🚗  🏥  💊  ⚡  🔥  ✉ │
└───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘
```

---

## 📥 Installation

### Method 1: `.rmskin` package (recommended)
1. Download the latest `TornStatus-<version>.rmskin` from [Releases](https://github.com/SorbetMango/TornStatus/releases).
2. Double-click the file and click **Install**. The Settings window opens.
3. Paste your Torn API key and press Enter.
4. Enable a bar under **Widgets**.

### Method 2: Manual installation (Git)
1. Clone this repository into your Rainmeter skins directory:
   ```bash
   git clone https://github.com/SorbetMango/TornStatus.git "%USERPROFILE%\Documents\Rainmeter\Skins\TornStatus"
   ```
2. In Rainmeter, click **Refresh All** in the Manage window.
3. Load `TornStatus\Settings\Settings.ini`, paste your API key and enable a bar.

---

## 🔑 Getting Your Torn API Key

1. Open your [API preferences](https://www.torn.com/preferences.php#tab=api).
2. Create a key with **Limited** access. Public or Minimal keys are not enough because the bar reads your cash, which needs Limited access.
3. Paste it into the Settings window.

> [!NOTE]
> **Privacy**: the key is stored locally in `@Resources\UserVariables.inc`, masked in the Settings window, and only sent over HTTPS to `api.torn.com`. The bar's latest response is cached in `%APPDATA%\Rainmeter\TornStatus.user.json`. Don't share either file.

---

## 🎮 Controls

| Action | Control | Result |
| :--- | :--- | :--- |
| **Open Settings** | Right-click bar ➔ `Open Settings` | Opens the configuration window |
| **Overview popup** | Right-click bar ➔ `Toggle Overview Popup` | Opens or closes the cached overview |
| **Force API refresh** | Right-click bar ➔ `Refresh Torn Data`, or click `↻` when it shows | Fetches your data immediately |
| **Open Torn pages** | Click any status icon or value | Opens the matching Torn page |
| **Move** | Drag the bar (when Draggable is enabled in Rainmeter) | Repositions it |
| **Keep it on Show desktop** | Right-click bar ➔ Settings ➔ Position ➔ `On desktop` | Win+D no longer hides it (`Bottom` and `Normal` are hidden by it) |

---

## 🪟 Open Links in a Chrome App

Torn can be installed as a Chrome app (Chrome menu ➔ Cast, save and share ➔ Install page as app), which gives it a window without tabs. To open the links of the bars in that window instead of your default browser:

1. Open the app's shortcut properties (Start menu ➔ *Chrome Apps*) and copy the id after `--app-id=` from the target.
2. Put it in `@Resources\UserVariables.inc`: `TornAppId=<the id>`, then refresh the skin.

Leave `TornAppId` empty to keep using the default browser. Two more optional variables: `TornAppProfile` (default `Default`, the Chrome profile the app is installed in) and `TornAppExe` (path to `chrome_proxy.exe`, Chrome's is found automatically). For an app installed in another Chromium browser, such as Helium, set `TornAppExe` to that browser's proxy, e.g. `%LOCALAPPDATA%\imput\Helium\Application\chrome_proxy.exe`. Chrome opens a new app window for every click, so close the ones you no longer need.

## 🏗️ Architecture & Development

The full guide (data flow, every API field used, timing rules, runtime variables, links, cache and a porting checklist) is in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

```text
TornStatus/
├── @Resources/
│   ├── UserVariables.inc       # User preferences. Preserved by updates. APIKey stays empty in git!
│   ├── SystemVariables.inc     # Version, URLs, fonts, cache path.
│   ├── Themes/                 # Frame and text colors of each theme.
│   ├── Include/
│   │   ├── BarBase.inc         # Window options, variables and API measures of a real bar.
│   │   ├── BarCommon.inc       # Meters shared by all bars: one row, icons placed by TornCore.
│   │   ├── PlaneRoute.inc      # Geometry of the travel route and the plane shape.
│   │   ├── PlaneMeter.inc      # Contrail and airplane, shared with the plane widget (images in @Resources\Images).
│   │   ├── TornAPI.inc         # WebParser measures.
│   │   ├── TornVars.inc        # Runtime variable defaults.
│   │   ├── DialogStyles.inc    # Look of the dialog windows.
│   │   └── Updater.inc         # Version check, used by Settings.
│   └── Lua/
│       ├── TornCore.lua        # All logic: API data in, skin variables out. No SKIN access.
│       ├── TornThemes.lua      # Status colors of every theme.
│       ├── TornParser.lua      # Status bar script: WebParser, cache, notifications.
│       ├── TornOverview.lua    # Overview popup script.
│       ├── TornPlane.lua       # Plane widget script.
│       ├── TornLinks.lua       # Links to Torn pages, and the tooltip and page of every meter.
│       ├── TornTip.lua         # Tooltips of the bars (TornTipWindow.lua runs the tip window).
│       ├── TornSettings.lua    # Settings window script.
│       └── json.lua            # rxi's JSON library.
├── StatusBar/{Auto,Small,Plane}/  # One small wrapper per bar.
├── Popups/{Overview,Tip,Toast}/
├── Settings/Settings.ini
├── Test/                       # Fixture-driven test bars and unit tests (not packaged).
├── TestController/             # Screenshot & Test Studio (not packaged).
└── tools/                      # Repository checks and the package builder.
```

### Your API key and git
`UserVariables.inc` is committed with an empty `APIKey`. Right after cloning, tell git to ignore your local copy so your key and settings can't be committed by accident:

```bash
git update-index --skip-worktree "@Resources/UserVariables.inc"
```

To change the file's defaults, run the same command with `--no-skip-worktree`, make the change and blank the key before committing. `tools/check_repo.py` and CI reject a staged key.

### File encodings
Rainmeter reads Unicode only from UTF-16 LE files, so:
- `.ini` files and `BarCommon.inc` are UTF-16 LE. Git stores them as UTF-8 (see `.gitattributes`), so diffs stay readable.
- Every other `.inc` and all `.lua` files must stay pure ASCII. In Lua, use Rainmeter character references like `'[\\x2694]'`.

### Testing
Everything below works without an API key:

| What | How |
| :--- | :--- |
| Unit tests | Load `TornStatus\Test\Unit`, or `lua Test/Unit/tests.lua` from the repository root (Lua 5.1) |
| Visual scenarios | Load `TornStatus\Test`. Test Studio opens and feeds fixtures through the real `TornCore` |
| Repository rules | `python tools/check_repo.py` |
| Package | `python tools/build_rmskin.py` builds `dist/*.rmskin` from `HEAD` only, so a local key can't be packed |

CI runs all of this. Pushing a `v*` tag also publishes the package as a release. Keep `version.txt` and `SkinVersion` in sync.

### Adding new popups
1. Create `Popups\<YourPopupName>\<YourPopupName>.ini`, including `UserVariables.inc` and `SystemVariables.inc`.
2. Copy `Overview.ini` and `TornOverview.lua`: read `#UserCacheFile#` and decode it with `json.lua`, which is safe against changes in the API's key order.
3. Open it with `[!ToggleConfig "TornStatus\Popups\<YourPopupName>" "<YourPopupName>.ini"]`.

---

## 🎁 Support & Credits

- **Author**: `Sorbeta_Mango` [`4034124`]
- **License**: [MIT](LICENSE). `json.lua` is © rxi, also MIT.
- **Donations**: if you find this skin useful, in-game tips or items sent to [Sorbeta_Mango [4034124]](https://www.torn.com/profiles.php?XID=4034124) are warmly welcomed!
