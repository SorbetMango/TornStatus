# TornStatus — architecture and data guide

A reference for anyone (human or agent) who needs to know where things live, how the
skin works and exactly what it takes from the Torn API. It is written so that the same
data and logic can be rebuilt in another host, for example a panel module in a different
desktop app. Everything here is checked against the code at the time of writing; when in
doubt, the files named in each section are the source of truth.

---

## 1. What the project is

TornStatus is a [Rainmeter](https://www.rainmeter.net/) skin for Windows that shows a Torn
City player's live status on the desktop: energy, nerve, travel, hospital/jail, cooldowns,
cash, ranked war, faction chain, unread messages/events, racing. It is one row as tall as
its icons, and an icon only shows when it is needed. Every element links to the matching
Torn page.

It runs as several Rainmeter "configs" (windows):

| Config | File | What it is |
| :--- | :--- | :--- |
| Status bars | `StatusBar/{Auto,Small}/*.ini` | The main bar: Auto fits the monitor it sits on. The only windows that call the API. |
| Plane widget | `StatusBar/Plane/StatusBarPlane.ini` | Only the travel plane and its contrail, always on top. Reads the cache. |
| Overview popup | `Popups/Overview/Overview.ini` | Name, level, status, energy/nerve/life/happy. Reads the cache. |
| Toast | `Popups/Toast/Toast.ini` | Short notification window, opened by the bar script. |
| Settings | `Settings/Settings.ini` | API key, widgets, theme, scale, notifications, plane look. Checks GitHub for updates. |
| Test bars / Test Studio | `Test/`, `TestController/` | Fixture-driven bars and unit tests. Not packaged. |

---

## 2. Repository map

```text
TornStatus/
├── @Resources/
│   ├── UserVariables.inc       # User preferences + API key. Preserved by .rmskin updates.
│   ├── SystemVariables.inc     # Version, update URL, fonts, cache file path.
│   ├── Images/<style>/         # Plane looks: plane_0.png (out), plane_1.png (back), style.inc
│   ├── Sounds/chime.wav        # Cabin chime 30 seconds before landing
│   ├── Sounds/alert.wav        # Reminder: abroad too long, much cash in Torn
│   ├── Themes/<name>.inc       # Frame and text colors of each theme (ThemeMode picks one)
│   ├── Include/
│   │   ├── BarBase.inc         # [Rainmeter] options + includes of every real bar
│   │   ├── TornAPI.inc         # The two WebParser measures (the API calls) + script measure
│   │   ├── TornVars.inc        # Default values of every runtime variable
│   │   ├── BarCommon.inc       # All meters of the bar, one row (UTF-16 LE)
│   │   ├── PlaneRoute.inc      # Route geometry, plane style include (the includer sets RouteY, PlaneH)
│   │   ├── PlaneMeter.inc      # Contrail and plane meters (shared by bars and the plane widget)
│   │   ├── DialogStyles.inc    # Look of Settings and the tip window
│   │   └── Updater.inc         # Version check (Settings only)
│   └── Lua/
│       ├── TornCore.lua        # ALL logic. Pure Lua 5.1, no Rainmeter access. Start here.
│       ├── TornParser.lua      # Bar script: reads WebParser, writes cache, sets variables
│       ├── TornThemes.lua      # Status colors of every theme
│       ├── TornLinks.lua       # Torn page URLs, how they open, tooltip and page of every meter
│       ├── TornTip.lua         # Tooltips of the bars, bar side
│       ├── TornTipWindow.lua   # Tooltip window script (Popups/Tip)
│       ├── TornPlane.lua       # Plane widget script
│       ├── TornOverview.lua    # Overview popup script
│       ├── TornSettings.lua    # Settings window script
│       └── json.lua            # rxi/json.lua
├── StatusBar/…, Popups/…, Settings/   # Thin .ini wrappers (UTF-16 LE)
├── Test/fixtures/{user,faction}.json  # Sample API responses
├── Test/Unit/tests.lua                # Unit tests for TornCore/TornLinks/TornThemes
├── tools/check_repo.py, build_rmskin.py
└── .github/workflows/ci.yml           # luacheck, unit tests, repo rules, package, release
```

How a bar is assembled, for example `StatusBarAuto.ini`:

```text
StatusBarAuto.ini
 └─ BarBase.inc ─ UserVariables.inc, Themes/<ThemeMode>.inc, SystemVariables.inc, TornVars.inc, TornAPI.inc
 └─ BarCommon.inc ─ PlaneRoute.inc ─ Images/<PlaneStyle>/style.inc
                 └─ PlaneMeter.inc
```

`BarCommon.inc` sets the bar's height (`BarHeight`, 20 px times the scale), the row's center
(`RowY`), the left margin (`LeftPad`, from `BarMarginLeft`), the room for the countdown right
of the route (`RouteEnd`) and a small plane (`PlaneH`) that flies through the middle of the row. The plane
widget sets its own, larger `PlaneH`.

A bar wrapper only sets `Scale`, `Width` and, for the Small bar, `CompactTitle=1`.

---

## 3. Runtime flow

```text
 api.torn.com ──HTTPS──> WebParser measures (TornAPI.inc)
                              │ raw JSON string
                              ▼
                     TornParser.lua  (every 1 s, Update=1000)
                       ├─ json.decode
                       ├─ TornCore.applyUser / applyFaction  -> state table
                       ├─ write raw user JSON to the cache file
                       ├─ TornCore.view(state, now, opts)    -> { variable = value }, info
                       ├─ !SetVariable for changed values only
                       ├─ toast / sound / landing chime from info
                       └─ force refreshes from info
                              │
                              ▼
                    Meters in BarCommon.inc read #Variables# (DynamicVariables=1)

 cache file ──read──> TornPlane.lua (every 5 s)  -> TornCore.planeView
            ──read──> TornOverview.lua (every few s) -> TornCore.popupView
```

Key design rule: **TornCore.lua never touches Rainmeter.** API data goes in, a flat table
of display strings/colors comes out. That is what makes it unit-testable and is the part to
port (or reuse as is, if the target host runs Lua) for another front end.

---

## 4. Torn API usage

### 4.1 Requests

Both requests are defined in `@Resources/Include/TornAPI.inc`. The whole response body is
captured as one string (`RegExp=(?siU)^(.*)$`) and parsed in Lua.

| Measure | URL | Default interval |
| :--- | :--- | :--- |
| `MeasureTornAPI` | `https://api.torn.com/user/?selections=bars,travel,cooldowns,profile,money,notifications,icons&comment=TornStatus&key=<APIKey>` (API **v1**) | 30 s |
| `MeasureFactionAPI` | `https://api.torn.com/v2/faction/?selections=wars,chain&comment=TornStatus&key=<APIKey>` (API **v2**) | 300 s |

- **Key**: `APIKey` in `UserVariables.inc`. It needs **Limited** access, because the
  `money` selection is not available to Public/Minimal keys. If the key is empty, the
  script disables both measures and the bar says "No API key".
- `comment=TornStatus` labels the calls in the player's API log.
- Extra refreshes:
  - Clicking `↻` on the bar fetches the user data immediately.
  - 3 s after travel, hospital or jail ends, the user data is fetched again (`RESYNC_DELAY`),
    so the bar shows the new state quickly.
  - While a ranked war is live or a chain is running, the faction data is fetched every
    60 s instead of 300 s (`FACTION_FAST_INTERVAL` in `TornParser.lua`).
- Worst case is about 3 calls per minute per running bar, well within Torn's limit of
  100 calls per minute per key. Several bars running at once each make their own calls.
- The plane widget, the popup and the toast never call the API.
- The Settings window separately fetches `version.txt` from GitHub once an hour
  (`Updater.inc`) to show "Update available".

### 4.2 User response: fields that are used

Sample: `Test/fixtures/user.json`. Read in `TornCore.applyUser`, `planeView` and
`popupView`.

| Field | Selection | Used for |
| :--- | :--- | :--- |
| `server_time` | (always) | Server clock; all countdowns are anchored to it |
| `energy.current`, `.maximum`, `.fulltime` | bars | Energy icon: shown and its color, tooltip ("Full in …") |
| `nerve.current`, `.maximum`, `.fulltime` | bars | Nerve icon: shown and its color, tooltip |
| `life.current`, `.maximum` | bars | Popup only |
| `happy.current`, `.maximum` | bars | Popup only |
| `travel.destination` | travel | Title, direction of the plane (`Torn`/`Torn City` = flying home) |
| `travel.timestamp` | travel | Arrival time (unix) |
| `travel.departed` | travel | Departure time; `timestamp - departed` = total flight time |
| `travel.time_left` | travel | Seconds to landing at fetch time |
| `cooldowns.drug`, `.booster`, `.medical` | cooldowns | Seconds left on each cooldown |
| `status.state` | profile | `Okay`, `Traveling`, `Hospital`, `Jail`, `Abroad`, … |
| `status.description` | profile | e.g. `In Mexico`, used in the title when not okay/traveling |
| `status.until` | profile | Unix time hospital/jail ends |
| `faction.faction_id` | profile | Which side of a ranked war is ours |
| `name`, `level` | profile | Popup only |
| `money_onhand` | money | Cash shown on the bar (above `CashShowAbove`) |
| `notifications.messages`, `.events` | notifications | Unread counts for the ✉ and events icons |
| `icons` | icons | Racing: the value starting with `Racing` (e.g. `Racing - Currently racing`) |
| `error.code`, `error.error` | (on failure) | Shown as `API ERROR: <text>` |

`MeasureRaceAPI` reads `/v2/user/races?limit=1&sort=DESC` (`core.applyRace`): the newest
race's `schedule.start` and `schedule.end` time the car during a race. The script asks for
it (`info.raceFetch`, at most once a minute) while the icon says `Currently racing` and the
stored race is missing or finished; otherwise it refreshes hourly. `RacePct` is
`(now - start) / (end - start)`, clamped to 0-100; the car (`MeterRaceCar`) runs from the left
margin to the visible icons (`IconCount`). It is the Segoe UI Symbol glyph, so it takes
`RaceColor`, mirrored with `TransformationMatrix` to face right. Its X is written out in
the meter, since `[Variables]` are expanded once at load and cannot follow `RacePct`.

### 4.3 Faction response (v2): fields that are used

Sample: `Test/fixtures/faction.json`. Read in `TornCore.applyFaction`.

| Field | Used for |
| :--- | :--- |
| `wars.ranked.start` | War start (unix). Countdown is shown when it is under 3 days away |
| `wars.ranked.end` | `0`/`null` or in the future = war still on |
| `wars.ranked.factions[].id` / `.name` / `.score` | Our score vs. the enemy's, enemy name |
| `chain.current`, `chain.max` | Chain length and next bonus target |
| `chain.timeout` | Seconds until the chain breaks, at fetch time |
| `error` | Logged only. A player without a faction still gets a working bar |

### 4.4 Time handling (important when porting)

The API is polled every 30 s, but the bar ticks every second. Between fetches every
countdown is computed locally:

```text
elapsed   = now - fetchTime                  (local clock, seconds since last good fetch)
serverNow = server_time + elapsed
left      = max(0, value_at_fetch - elapsed) (travel.time_left, fulltime, cooldowns)
stateLeft = max(0, status.until - serverNow) (hospital / jail)
chainLeft = max(0, chain.timeout - (now - factionFetchTime))
```

- Travel progress: `pct = (total - left) / total * 100` with `total = timestamp - departed`.
- Hospital/jail progress has no total in the API, so the longest `stateLeft` seen since
  entering that state is remembered and used as 100 %.
- If the last good fetch is older than 90 s (`SYNC_WARN_AFTER`), the `↻` icon shows, in red,
  with "Sync warning". A connection error or API error does the same with its own text.

---

## 5. What is shown and the rules behind it

All of this lives in `TornCore.view` and its helpers.

**Title (left side)**, by priority:
1. No user data yet: `No API key…`, `API ERROR: …`, `Offline - retrying...` or `Connecting to Torn...`.
2. Traveling with time left: `Traveling to <dest>  HH:MM:SS (ETA: HH:MM)`, taking turns with
   the plane (see below). Small bar: `To <dest>  HH:MM:SS`.
3. Hospital: `+ In hospital for HH:MM:SS` + a red countdown line along the bottom of the bar.
4. Jail: `In jail for HH:MM:SS` + a countdown line.
5. Timer ran out but the API still says so: `Landing...`, `Leaving hospital...`, `Leaving jail...`.
6. Otherwise nothing when Okay in Torn City (the normal state), `Okay // <PLACE>` elsewhere, or `<State> // <PLACE>` (e.g. `Abroad // MEXICO`).
7. An API error after data was received keeps the old values but replaces the title.

**Right-hand icons** (icons only; values are in tooltips). An icon is hidden until it is
needed (`Hide<name>`). The visible ones sit next to each other from the right edge:
`Slot<name>` is their place, 0 = rightmost, in the order of `TornCore.ICONS`.

| Icon | Variable prefix | Shown when |
| :--- | :--- | :--- |
| ↻ Sync | `Sync*` | stale data (over 90 s) or an error, in red; click = refresh |
| Events (circle with `!`, drawn as shapes) | `Events*` | unread > 0 |
| ✉ Messages | `Messages*` | unread > 0 |
| 🔥 Nerve | `Nerve*` | dimmed in the last hour before full, bright when full |
| ⚡ Energy | `Energy*` | same as nerve |
| 💊 Drug | `Drug*` | dimmed in the last hour of the cooldown; when ready it blinks red every other second (between beats the theme's ready color, or its dimmed one if that is red) |
| 🏥 Medical | `Med*` | same as drug |
| 🚀 Booster | `Boost*` | same as drug |
| 🚗 Racing | `Race*` | in Torn (`Okay`, not flying) while no race runs: no `Racing` icon, or one saying the race finished |

**Middle**: cash `$1,234,567` only above `CashShowAbove` (default 1,000,000; hidden, it has
no text, so the war moves up); ranked war `RW <their score> vs <our score>` (or the
countdown to its start); chain `CH current/max time-left`, red in the last minute. On the
Small bar the war and chain text move into the title tooltip.

**Travel plane**: moves along the bar from left to right when flying out and from right to
left when flying home. In flight the row is the plane's: `HideRow=1` hides the title, cash,
war, chain and every icon, and the countdown to landing (`FlightTime`, `MeterFlightTime`)
sits at the right end of the bar, where the route ends (`RouteEnd`). In
the last 3 minutes it blinks white/red every second. At 30 s
before landing `chime.wav` is played once (if `NotifyChime=1`). With the plane widget on,
the widget draws the plane and the contrail and the bars hide both (`ShowBarPlane=0`), so
the two can't drift apart.

**Notifications** (`detectEvents`): when a timer goes from > 0 to 0, an event is raised:
`Landed in <place>` / `Back in Torn City`, `Out of hospital`, `Out of jail`,
`Drug/Medical/Booster cooldown is over`. They open the toast (`NotifyToast`, closes itself after about 8 s; several events are joined with ` / `) and play
`%WINDIR%\Media\notify.wav` (`NotifySound`).

**Reminders** (`reminders` in `TornCore`, `info.reminders`): while the state is `Abroad`
(after `AbroadAlertMinutes`), and while the state is `Okay` in Torn, not flying, with more
cash on hand than `CashAlertAbove` (right away). Then every 5 minutes while it lasts. They
open the toast and play `@Resources\Sounds\alert.wav`. `NotifyReminders=0` turns both off,
0 in either value turns off that one.

**Tooltips**: the bars don't use `ToolTipText`, because Windows puts a tooltip under the
cursor, on the monitor below a bar on the bottom edge. Each meter uses `StyleLink`, whose
actions call `ShowTip`, `HideTip` and `Click` on `#LinkMeasure#` with the meter's name
(`#CURRENTSECTION#`); `TornLinks.meters` maps the name to its tooltip variable and page. `TornTip.lua` (bar side) sends the text and position to the hidden
`Popups\Tip` window (`TornTipWindow.lua`), which sizes itself to the text, goes above the bar
when the bar is in the lower half of its monitor (`[$DisplayWorkArea...]`, Rainmeter 5; on
Rainmeter 4 under the bar) and stays inside the monitor's work area. The bar resends the
text every update, so countdowns stay live, and the tip hides itself when that stops. The
plane widget keeps a Windows tooltip (`PlaneToolTip`), because it lets clicks through.

### 5.1 Runtime variables (output of `TornCore.view`)

Defaults are in `TornVars.inc`. Colors are `R,G,B,A` strings; `#CRLF#` is a line break in
tooltips.

| Group | Variables |
| :--- | :--- |
| Title | `StatusTitleText`, `StatusTitleColor`, `StatusTitleWeight` |
| Travel | `HideTravelIcon`, `HideTravelTrail`, `HideRow`, `HideFlightTime`, `FlightTime`, `TravelPct`, `TravelIsReturning`, `TravelColor`, `TravelTooltip` (also the title's tooltip), `TrailColorStart`, `TrailColorEnd` |
| Hospital / jail bar | `HideProgress`, `ProgressPct`, `ProgressColor` |
| Icons | `Hide<name>`, `Slot<name>` for every name in `TornCore.ICONS` |
| Sync | `SyncIconColor`, `SyncTooltip` |
| Cash | `CashOnHand`, `CashText`, `HideCash` |
| War | `RwIcon`, `RwText`, `RwTooltip`, `DrugLink` |
| Chain | `ChainIcon`, `ChainText`, `ChainTooltip`, `ChainColor` |
| Energy / Nerve | `EnergyStatusColor`, `EnergyTooltip`, same with `Nerve` |
| Cooldowns | `DrugStatusColor`, `DrugTooltip`, same with `Med`, `Boost` |
| Unread | `MessagesColor`, `MessagesTooltip`, `EventsCircleColor`, `EventsExclColor`, `EventsTooltip` |
| Racing | `RaceColor`, `RaceTooltip`, `HideRaceCar`, `RacePct`, `IconCount` |

The second return value of `view` is `info = { events, forceSync, factionFast, approach }`.

---

## 6. Links

`TornLinks.lua` maps keys to pages under `https://www.torn.com/`:

| Key | Page | Clicked from |
| :--- | :--- | :--- |
| `travel` | `page.php?sid=travel` | Title, plane, contrail |
| `stocks` | `stockexchange.php` | Cash |
| `war` | `factions.php?step=your#/war/rank` | War icon/text |
| `chain` | `factions.php?step=your#/war/chain` | Chain icon/text |
| `gym` | `gym.php` | Energy |
| `crimes` | `crimes.php` | Nerve |
| `item` | `item.php` | Medical; Drug outside of wars |
| `armory` | `factions.php?step=your#/tab=armory` | Booster; Drug during or right before a war |
| `messages` | `messages.php` | ✉ |
| `events` | `events.php` | Events icon |
| `racing` | `page.php?sid=racing` | 🚗 |

Pages open in the default browser, or in an installed Chrome app when `TornAppId` is set
(`chrome_proxy.exe --app-id=… --app-launch-url-for-shortcuts-menu-item=<url>`).

---

## 7. Local cache (reuse without extra API calls)

After every new, valid user response the bar writes the **raw JSON** of that response to

```text
%APPDATA%\Rainmeter\TornStatus.user.json      (#SETTINGSPATH#TornStatus.user.json)
```

- It has exactly the shape of section 4.2 (`Test/fixtures/user.json`).
- It is rewritten at most every 30 s, plus on forced refreshes. Readers must tolerate a
  half-written file: parse in a try/catch and keep the previous data on failure.
- Freshness: compare `server_time` with the current time.
- The faction data is **not** cached.
- It contains personal data (cash, status), so it must not be shared.

Another program on the same PC (for example a panel in a different app) can read this file
instead of calling the API itself, as long as one TornStatus bar is running. To work
without Rainmeter, call the endpoints from section 4.1 directly.

---

## 8. Configuration (`@Resources/UserVariables.inc`)

| Variable | Meaning |
| :--- | :--- |
| `APIKey` | Torn API key (Limited). Stays empty in git |
| `BgAlpha` | Background opacity 0–255 |
| `ScaleAuto`, `ScaleSmall`, `ScalePlane` | Per-window UI scale (1.0–1.5) |
| `ShowTravelTrail`, `ShowBarPlane` | Contrail on/off; 0 = the plane widget draws the plane and contrail instead of the bars |
| `PlaneMove` | 1 = plane widget can be dragged (no click-through) |
| `CashShowAbove` | Cash on hand shown on the bar only above this (default 1,000,000, 0 = always) |
| `BarMarginLeft` | 1 = margin left of the text and route, 0 = none (bar flush with the left edge of the screen) |
| `PlaneStyle` | Folder in `@Resources/Images` (`classic`, `torn`) |
| `NotifyToast`, `NotifySound`, `NotifyChime` | Notification switches |
| `NotifyReminders`, `AbroadAlertMinutes`, `CashAlertAbove` | Reminders on/off; minutes abroad (default 5) and cash in Torn (default 20,000,000) worth a reminder, 0 = off |
| `TornAppId` (+ optional `TornAppProfile`, `TornAppExe`) | Open links in a Chrome app |
| `ThemeMode` | `Dark`, `Light`, `Mono`, `MonoWhite`: the file in `@Resources/Themes` with the frame and text colors |

Status colors (energy, travel, cooldowns, …) are not in this file: they come from
`TornThemes.palettes` and are applied by `TornCore`.

---

## 9. Conventions and pitfalls

- **Encodings**: `.ini` files and `BarCommon.inc` are UTF-16 LE (Rainmeter needs that for
  emoji); git stores them as UTF-8 via `.gitattributes`. Every other `.inc` and all `.lua`
  files must be pure ASCII. In Lua, write characters as Rainmeter references, e.g. `'[\\x2694]'`.
- **Lua 5.1**: Rainmeter's Lua is 5.1. Keep `TornCore`, `TornLinks`, `TornThemes` free of
  `SKIN` so they run under plain `lua`.
- **API key safety**: `UserVariables.inc` is committed with an empty key and marked
  `--skip-worktree` locally. `tools/check_repo.py` and CI refuse a staged key, and
  `build_rmskin.py` packs from `HEAD` only.
- **Only send changed variables**: `!SetVariable` is costly, `TornParser.Send` skips
  unchanged values.
- **Version**: keep `version.txt` and `SkinVersion` in `SystemVariables.inc` in sync.

## 10. Testing

| What | How |
| :--- | :--- |
| Unit tests | `lua Test/Unit/tests.lua` (Lua 5.1), or load `TornStatus\Test\Unit` in Rainmeter |
| Visual scenarios | Load `TornStatus\Test`: Test Studio feeds fixtures through the real `TornCore` |
| Lint | `luacheck "@Resources/Lua" Test` |
| Repository rules | `python tools/check_repo.py` |
| Package | `python tools/build_rmskin.py` → `dist/*.rmskin` |

---

## 11. Porting checklist (building the same panel elsewhere)

1. **Data**: either read the cache file (section 7) or call the two endpoints (4.1) with a
   Limited key, user every ~30 s, faction every 5 min (1 min during war/chain).
2. **Clock**: store `fetchTime` with each response and count down locally every second (4.4).
3. **Logic**: port `TornCore.lua`: `applyUser`, `applyFaction`, `view`. It is about 500
   lines of plain Lua with no dependencies; the unit tests in `Test/Unit/tests.lua` describe
   its expected behavior and can be translated as acceptance tests.
4. **Colors**: copy the palettes from `TornThemes.lua` and `@Resources/Themes`.
5. **Links**: copy the table in section 6.
6. **Events**: compare timers between ticks to raise "landed / out of hospital / cooldown
   over" notifications, and refresh the data 3 s after travel/hospital/jail ends.
7. **Errors**: handle missing key, `error` objects in the JSON, connection failures and
   stale data (> 90 s) visibly instead of showing old numbers silently.
