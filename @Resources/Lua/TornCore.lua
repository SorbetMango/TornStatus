-- ============================================================
--  TornStatus - core logic
--  Pure Lua 5.1 with no SKIN access: API data goes in, a table of
--  skin variables comes out. Runs under plain lua for unit tests.
--  Keep this file ASCII: Rainmeter reads non-BOM scripts as ANSI.
-- ============================================================
local M = {}

-- Labels of the war and chain, in the bar's own font (emoji came out smaller).
local LABEL_WAR = 'RW'
local LABEL_CHAIN = 'CH'

-- Keys of TornLinks.pages
local LINK_ITEMS = 'item'
local LINK_ARMORY = 'armory'

local WAR_COUNTDOWN_WINDOW = 259200
local RESYNC_DELAY = 3
local LANDING_BLINK_WINDOW = 180
-- The landing chime plays this many seconds before landing
local CHIME_WINDOW = 30
-- Icons are hidden until needed: a cooldown, or energy and nerve filling up,
-- shows a dimmed icon for its last hour and a bright one once it is ready.
local SOON = 3600
-- Icons on the right of the bar, from the right edge to the left. Each one gets
-- Hide<name> and Slot<name> (its place among the visible icons, 0 = rightmost).
M.ICONS = { 'Sync', 'Events', 'Messages', 'Nerve', 'Energy', 'Drug', 'Med', 'Boost', 'Race' }
-- Cash shows only above this much on hand
M.CASH_SHOW_ABOVE = 1000000
-- Reminders (abroad too long, much cash on hand in Torn) repeat this often
local REMIND_EVERY = 300
local BLINK_WHITE = '255,255,255,255'
local BLINK_RED = '239,68,68,255'

M.SYNC_WARN_AFTER = 90

-- ------------------------------------------------------------
--  Formatting
-- ------------------------------------------------------------

function M.formatNumber(amount)
    local formatted = string.format('%.0f', tonumber(amount) or 0)
    local count
    repeat
        formatted, count = string.gsub(formatted, '^(-?%d+)(%d%d%d)', '%1,%2')
    until count == 0
    return formatted
end

function M.formatHMS(seconds)
    if seconds <= 0 then return '00:00:00' end
    return string.format('%02d:%02d:%02d',
        math.floor(seconds / 3600), math.floor((seconds % 3600) / 60), seconds % 60)
end

function M.formatDHMS(seconds)
    if seconds <= 0 then return '00:00' end
    local d = math.floor(seconds / 86400)
    local h = math.floor((seconds % 86400) / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local s = seconds % 60
    if d > 0 then return string.format('%dd %02dh %02dm', d, h, m) end
    if h > 0 then return string.format('%02d:%02d:%02d', h, m, s) end
    return string.format('%02d:%02d', m, s)
end

function M.formatHM(seconds)
    if seconds <= 0 then return '0m' end
    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    if h > 0 then return h .. 'h ' .. m .. 'm' end
    return m .. 'm'
end

function M.formatAgo(seconds)
    if seconds < 120 then return seconds .. 's' end
    return M.formatHM(seconds)
end

-- ------------------------------------------------------------
--  State
-- ------------------------------------------------------------

function M.newState()
    return { fetchTime = 0, factionFetch = 0, maxHospital = 0, maxJail = 0, lastState = '' }
end

local function errorText(err)
    return tostring(err.error or ('code ' .. tostring(err.code)))
end

-- Returns false when the payload carries an API error.
function M.applyUser(s, data, now)
    if data.error then
        s.error = errorText(data.error)
        return false
    end
    s.error = nil
    s.offline = false
    s.fetchTime = now
    s.factionId = data.faction and tonumber(data.faction.faction_id) or s.factionId
    s.user = {
        serverTime = tonumber(data.server_time) or 0,
        energy = data.energy or {},
        nerve = data.nerve or {},
        travel = data.travel or {},
        cooldowns = data.cooldowns or {},
        notifications = data.notifications or {},
        state = (data.status and data.status.state) or 'Okay',
        stateDesc = (data.status and data.status.description) or '',
        stateUntil = (data.status and tonumber(data.status['until'])) or 0,
        money = tonumber(data.money_onhand) or 0,
        icons = type(data.icons) == 'table' and data.icons or {},
    }
    return true
end

-- The latest race from /v2/user/races (limit=1, newest first): its schedule
-- times the car that drives along the bar during a race.
function M.applyRace(s, data, now)
    s.raceFetch = now
    if data.error or type(data.races) ~= 'table' then return false end
    local race = data.races[1]
    if type(race) ~= 'table' or type(race.schedule) ~= 'table' then
        s.race = nil
        return true
    end
    s.race = {
        id = race.id,
        title = tostring(race.title or 'Race'),
        laps = tonumber(race.laps) or 0,
        status = tostring(race.status or ''),
        start = tonumber(race.schedule.start) or 0,
        finish = tonumber(race.schedule['end']) or 0,
    }
    return true
end

-- Faction errors never touch the status line: a player without a
-- faction still has a perfectly good bar.
function M.applyFaction(s, data, now)
    if data.error then
        s.factionError = errorText(data.error)
        return false
    end
    s.factionError = nil
    s.factionFetch = now
    s.war = data.wars and data.wars.ranked or nil
    s.chain = data.chain
    return true
end

-- ------------------------------------------------------------
--  View helpers
-- ------------------------------------------------------------

local function secondsLeft(value, elapsed)
    return math.max(0, (tonumber(value) or 0) - elapsed)
end

-- Bright when ready, dimmed for the last hour (SOON), hidden before that.
local function readiness(vars, prefix, ready, left, bright, dim)
    if ready then
        vars['Hide' .. prefix] = '0'
        vars[prefix .. 'StatusColor'] = bright
    elseif left <= SOON then
        vars['Hide' .. prefix] = '0'
        vars[prefix .. 'StatusColor'] = dim
    else
        vars['Hide' .. prefix] = '1'
        vars[prefix .. 'StatusColor'] = dim
    end
end

local function renderStat(vars, prefix, stat, elapsed, full, mid)
    local cur = tonumber(stat.current) or 0
    local max = tonumber(stat.maximum) or 0
    local left = secondsLeft(stat.fulltime, elapsed)
    local isFull = max > 0 and cur >= max
    readiness(vars, prefix, isFull, isFull and 0 or (left > 0 and left or math.huge), full, mid)
    local range = M.formatNumber(cur) .. ' / ' .. M.formatNumber(max)
    if isFull or left <= 0 then
        vars[prefix .. 'Tooltip'] = range
    else
        vars[prefix .. 'Tooltip'] = range .. '#CRLF#Full in ' .. M.formatHM(left)
    end
end

local function renderCooldown(vars, prefix, label, left, ready, mid)
    readiness(vars, prefix, left <= 0, left, ready, mid)
    if left <= 0 then
        vars[prefix .. 'Tooltip'] = label .. ': Ready'
    else
        vars[prefix .. 'Tooltip'] = label .. ' CD#CRLF#' .. M.formatHMS(left)
    end
end

-- A ready drug blinks red every other second; between the red beats it takes
-- the theme's ready color, or its dimmed one when that is red already.
local function drugBlink(now, pal)
    if now % 2 == 0 then return BLINK_RED end
    return pal.drugReady == BLINK_RED and pal.drugMid or pal.drugReady
end

-- Racing, from the profile icons: the one whose text starts with "Racing".
-- The car shows in Torn while no race is running: after one ends, or before
-- you join the next one.
-- During a race the car drives along the bar instead (RacePct, HideRaceCar),
-- timed by the race's schedule. Returns true when the race data is needed.
local function renderRace(s, vars, u, inTorn, pal, serverNow)
    local text
    for _, value in pairs(u.icons) do
        if type(value) == 'string' and string.find(value, '^Racing') then text = value end
    end
    local lower = text and string.lower(text) or ''
    local finished = string.find(lower, 'finish')
    local racing = string.find(lower, 'currently racing') ~= nil
    local idle = inTorn and (text == nil or finished)
    vars.HideRace = idle and '0' or '1'
    vars.RaceColor = pal.race
    vars.HideRaceCar = '1'
    vars.RacePct = 0
    if finished then
        vars.RaceTooltip = text .. '#CRLF#Click to start a new race'
    else
        vars.RaceTooltip = 'Not racing#CRLF#Click to start a race'
    end
    if not racing then return false end

    local race = s.race
    local timed = race and race.start > 0 and race.finish > race.start
        and race.start <= serverNow and race.status ~= 'finished'
    if timed then
        local pct = (serverNow - race.start) / (race.finish - race.start) * 100
        vars.HideRaceCar = '0'
        vars.RacePct = string.format('%.2f', math.max(0, math.min(pct, 100)))
        local left = math.max(0, race.finish - serverNow)
        vars.RaceTooltip = race.title .. ' (' .. race.laps .. ' laps)#CRLF#'
            .. (left > 0 and ('Ends in about ' .. M.formatHMS(left)) or 'Finishing...')
    else
        vars.RaceTooltip = 'Currently racing#CRLF#Click to open the race'
    end
    return not timed
end

-- Places the visible icons next to each other from the right edge.
local function placeIcons(vars)
    local slot = 0
    for _, name in ipairs(M.ICONS) do
        vars['Slot' .. name] = slot
        if vars['Hide' .. name] ~= '1' then slot = slot + 1 end
    end
    vars.IconCount = slot
end

-- Hides the hospital/jail progress bar and the plane with its contrail, and
-- shows the row (title, cash, war, chain, icons) that the plane replaces.
local function hideRoute(vars)
    vars.HideProgress = '1'
    vars.HideTravelIcon = '1'
    vars.HideTravelTrail = '1'
    vars.HideRow = '0'
    vars.HideFlightTime = '1'
    vars.FlightTime = ''
    vars.TravelPct = 0
    vars.TravelIsReturning = 0
    vars.TravelTooltip = 'Travel'
end

local function setTitle(vars, text, color, weight)
    vars.StatusTitleText = text
    vars.StatusTitleColor = color
    vars.StatusTitleWeight = weight or '400'
end

local function showCountdown(vars, title, color, pct)
    setTitle(vars, title, color, '700')
    vars.HideProgress = '0'
    vars.ProgressPct = pct
    vars.ProgressColor = color
    vars.TravelTooltip = title
end

local function renderWar(s, vars, serverNow)
    local text, tooltip, link, live = '', '', LINK_ITEMS, false
    local war = s.war
    if type(war) == 'table' then
        local start = tonumber(war.start) or 0
        local finish = tonumber(war['end']) or 0
        if start > 0 and (finish == 0 or finish > serverNow) then
            local ourScore, theirScore, enemy = 0, 0, 'enemy'
            for _, faction in ipairs(war.factions or {}) do
                if tonumber(faction.id) == s.factionId then
                    ourScore = tonumber(faction.score) or 0
                else
                    theirScore = tonumber(faction.score) or 0
                    enemy = tostring(faction.name or enemy)
                end
            end
            local left = start - serverNow
            if left <= 0 then
                live = true
                text = M.formatNumber(theirScore) .. ' vs ' .. M.formatNumber(ourScore)
                tooltip = 'Ranked war vs ' .. enemy
                link = LINK_ARMORY
            elseif left <= WAR_COUNTDOWN_WINDOW then
                text = M.formatDHMS(left)
                tooltip = 'Ranked war vs ' .. enemy .. ' starts in ' .. M.formatDHMS(left)
                link = LINK_ARMORY
            end
        end
    end
    vars.RwIcon = text ~= '' and LABEL_WAR or ''
    vars.RwText = text
    vars.RwTooltip = tooltip
    vars.DrugLink = link
    return live
end

local function renderChain(s, vars, now, pal)
    local chain = s.chain
    local current = type(chain) == 'table' and tonumber(chain.current) or 0
    local left = 0
    if current > 0 then
        left = secondsLeft(chain.timeout, now - s.factionFetch)
    end
    if left <= 0 then
        vars.ChainIcon = ''
        vars.ChainText = ''
        vars.ChainTooltip = ''
        vars.ChainColor = pal.chain
        return false
    end
    local max = tonumber(chain.max) or 0
    vars.ChainIcon = LABEL_CHAIN
    vars.ChainText = M.formatNumber(current) .. '/' .. M.formatNumber(max) .. ' ' .. M.formatDHMS(left)
    vars.ChainTooltip = 'Faction chain#CRLF#Breaks in ' .. M.formatDHMS(left)
    vars.ChainColor = left < 60 and pal.error or pal.chain
    return true
end

-- The small bar has no room for war and chain text: they move to the title tooltip.
local function compactExtras(vars)
    for _, key in ipairs({ 'RwTooltip', 'ChainTooltip' }) do
        if vars[key] ~= '' then
            vars.TravelTooltip = vars.TravelTooltip .. '#CRLF#' .. vars[key]
        end
    end
    vars.RwIcon = ''
    vars.RwText = ''
    vars.ChainIcon = ''
    vars.ChainText = ''
end

-- Close to landing the plane alternates colors every second to draw attention.
local function planeColor(left, now, normal)
    if left > LANDING_BLINK_WINDOW then return normal end
    return now % 2 == 0 and BLINK_WHITE or BLINK_RED
end

-- The contrail fades from transparent to the plane's theme color.
local function trailColors(vars, pal)
    local rgb = string.match(pal.travel, '^(%d+,%d+,%d+)')
    vars.TrailColorStart = rgb .. ',0'
    vars.TrailColorEnd = rgb .. ',255'
end

local function travelTooltip(dest, left, eta)
    return 'Traveling to ' .. dest .. '#CRLF#' .. M.formatHMS(left) .. ' left, ETA ' .. eta
end

local function titleCase(word)
    return string.upper(string.sub(word, 1, 1)) .. string.lower(string.sub(word, 2))
end

local function renderStatus(s, vars, serverNow, elapsed, pal, opts)
    local u = s.user
    local travelLeft = secondsLeft(u.travel.time_left, elapsed)
    local state = string.upper(u.state)
    local stateLeft = math.max(0, u.stateUntil - serverNow)
    local dest = u.travel.destination or 'UNKNOWN'

    if state ~= s.lastState then
        s.maxHospital = state == 'HOSPITAL' and stateLeft or 0
        s.maxJail = state == 'JAIL' and stateLeft or 0
        s.lastState = state
    end
    if state == 'HOSPITAL' then s.maxHospital = math.max(s.maxHospital, stateLeft) end
    if state == 'JAIL' then s.maxJail = math.max(s.maxJail, stateLeft) end

    hideRoute(vars)

    if travelLeft > 0 then
        local total = (tonumber(u.travel.timestamp) or 1) - (tonumber(u.travel.departed) or 0)
        if total <= 0 then total = 1 end
        local timeStr = M.formatHMS(travelLeft)
        local eta = os.date('%H:%M', (opts.clock or os.time()) + travelLeft)
        local title = 'To ' .. dest .. '  ' .. timeStr
        if not opts.compact then title = 'Traveling to ' .. dest .. '  ' .. timeStr .. ' (ETA: ' .. eta .. ')' end
        setTitle(vars, title, pal.travel, '700')
        -- In flight the row is the plane's, with only the countdown on its left edge,
        -- drawn over the contrail and the plane.
        -- hidePlane: the plane widget is on, and draws the plane and the contrail itself;
        -- the bar then keeps its normal row.
        local plane = not opts.hidePlane
        vars.HideTravelIcon = plane and '0' or '1'
        vars.HideTravelTrail = (plane and not opts.hideTrail) and '0' or '1'
        vars.HideRow = plane and '1' or '0'
        vars.HideFlightTime = plane and '0' or '1'
        vars.FlightTime = timeStr
        vars.TravelPct = math.min(100, math.max(0, ((total - travelLeft) / total) * 100))
        vars.TravelIsReturning = (dest == 'Torn' or dest == 'Torn City') and 1 or 0
        vars.TravelColor = planeColor(travelLeft, serverNow, pal.travel)
        trailColors(vars, pal)
        vars.TravelTooltip = travelTooltip(dest, travelLeft, eta)
    elseif state == 'HOSPITAL' and stateLeft > 0 then
        local pct = s.maxHospital > 0 and (stateLeft / s.maxHospital) * 100 or 0
        local prefix = opts.compact and '+ Hospital ' or '+ In hospital for '
        showCountdown(vars, prefix .. M.formatHMS(stateLeft), pal.hospital, pct)
    elseif state == 'JAIL' and stateLeft > 0 then
        local pct = s.maxJail > 0 and (stateLeft / s.maxJail) * 100 or 0
        local prefix = opts.compact and 'Jail ' or 'In jail for '
        showCountdown(vars, prefix .. M.formatHMS(stateLeft), pal.jail, pct)
    elseif state == 'TRAVELING' then
        -- Timer ran out on stale data: a resync is already on its way.
        setTitle(vars, 'Landing...', pal.travel, '700')
    elseif state == 'HOSPITAL' then
        setTitle(vars, 'Leaving hospital...', pal.hospital, '700')
    elseif state == 'JAIL' then
        setTitle(vars, 'Leaving jail...', pal.jail, '700')
    else
        local desc = u.stateDesc
        local place = string.match(desc, '^In (.+)$')
        if state == 'OKAY' and (place == nil or place == 'Torn' or place == 'Torn City') then
            -- Okay at home is the normal state: nothing to say.
            setTitle(vars, '', pal.okay)
        elseif state == 'OKAY' then
            setTitle(vars, 'Okay // ' .. string.upper(place), pal.okay)
        elseif place then
            setTitle(vars, titleCase(u.state) .. ' // ' .. string.upper(place), pal.okay)
        elseif desc ~= '' then
            setTitle(vars, titleCase(u.state) .. ' // ' .. string.upper(desc), pal.okay)
        else
            setTitle(vars, titleCase(u.state), pal.okay)
        end
    end

    return {
        travel = travelLeft,
        hospital = state == 'HOSPITAL' and stateLeft or 0,
        jail = state == 'JAIL' and stateLeft or 0,
    }, dest, state == 'OKAY' and travelLeft <= 0
end

local function detectEvents(s, timers, now, dest)
    local events = {}
    local prev = s.prevTimers
    if prev then
        local function ended(key) return (prev[key] or 0) > 0 and (timers[key] or 0) <= 0 end
        if ended('travel') then
            local place = s.prevDest or dest
            local home = place == 'Torn' or place == 'Torn City'
            events[#events + 1] = home and 'Back in Torn City' or ('Landed in ' .. place)
        end
        if ended('hospital') then events[#events + 1] = 'Out of hospital' end
        if ended('jail') then events[#events + 1] = 'Out of jail' end
        if ended('drug') then events[#events + 1] = 'Drug cooldown is over' end
        if ended('medical') then events[#events + 1] = 'Medical cooldown is over' end
        if ended('booster') then events[#events + 1] = 'Booster cooldown is over' end
        if ended('travel') or ended('hospital') or ended('jail') then
            s.resyncAt = now + RESYNC_DELAY
        end
    end
    s.prevTimers = timers
    s.prevDest = dest
    return events
end

local function renderNotifications(vars, notifications, pal)
    local messages = tonumber(notifications.messages) or 0
    local events = tonumber(notifications.events) or 0
    -- Shown only while something is unread.
    vars.HideMessages = messages > 0 and '0' or '1'
    vars.MessagesColor = pal.notify
    vars.MessagesTooltip = 'Messages: ' .. messages .. ' unread'
    vars.HideEvents = events > 0 and '0' or '1'
    vars.EventsCircleColor = pal.notify
    vars.EventsExclColor = pal.eventsExclOn
    vars.EventsTooltip = 'Events: ' .. events .. ' unread'
end

-- A reminder is due after `after` seconds of its condition, then every
-- REMIND_EVERY seconds while it lasts. Returns the seconds it has lasted when
-- due, nil otherwise. s.remind keeps, per key, when the condition started.
local function reminderDue(s, key, active, now, after)
    s.remind = s.remind or {}
    local r = s.remind[key]
    if not active then
        s.remind[key] = nil
        return nil
    end
    if not r then
        r = { since = now, next = now + after }
        s.remind[key] = r
    end
    if now < r.next then return nil end
    r.next = now + REMIND_EVERY
    return now - r.since
end

-- opts.abroadAfter: seconds abroad before the first reminder (0 or nil = off).
-- opts.cashAbove: cash on hand in Torn that is worth a reminder (0 or nil = off).
local function reminders(s, u, travelLeft, now, opts)
    local list = {}
    local state = string.upper(u.state)
    local after = tonumber(opts.abroadAfter) or 0
    local lasted = reminderDue(s, 'abroad', after > 0 and state == 'ABROAD' and travelLeft <= 0, now, after)
    if lasted then
        local place = string.match(u.stateDesc, '^In (.+)$') or 'abroad'
        list[#list + 1] = 'Still in ' .. place .. ' after ' .. M.formatHM(lasted)
    end
    local limit = tonumber(opts.cashAbove) or 0
    local rich = limit > 0 and state == 'OKAY' and travelLeft <= 0 and u.money > limit
    if reminderDue(s, 'cash', rich, now, 0) then
        list[#list + 1] = '$' .. M.formatNumber(u.money) .. ' on hand in Torn'
    end
    return list
end

local function hideIcons(vars)
    for _, name in ipairs(M.ICONS) do vars['Hide' .. name] = '1' end
end

-- ------------------------------------------------------------
--  Main view: state + clock -> skin variables
--  opts: palette, compact, hideTrail, hidePlane, syncWarnAfter, clock,
--        abroadAfter, cashAbove, cashShowAbove
-- ------------------------------------------------------------

function M.view(s, now, opts)
    local pal = opts.palette
    local vars = {}
    local info = { events = {}, reminders = {}, forceSync = false, factionFast = false, approach = false, raceFetch = false }

    if not s.user then
        hideRoute(vars)
        hideIcons(vars)
        placeIcons(vars)
        vars.HideCash = '1'
        if s.noKey then
            local hint = opts.compact and 'No API key: see Settings' or 'No API key - right-click > Open Settings'
            setTitle(vars, hint, pal.error, '700')
        elseif s.error then
            setTitle(vars, 'API ERROR: ' .. s.error, pal.error, '700')
        elseif s.offline then
            setTitle(vars, 'Offline - retrying...', pal.error, '700')
        else
            setTitle(vars, 'Connecting to Torn...', pal.okay)
        end
        return vars, info
    end

    local u = s.user
    local elapsed = math.max(0, now - s.fetchTime)
    local serverNow = u.serverTime > 0 and (u.serverTime + elapsed) or now
    local warnAfter = opts.syncWarnAfter or M.SYNC_WARN_AFTER

    -- The sync icon shows only when the data is old or failed to update.
    if s.offline or s.error or elapsed > warnAfter then
        vars.HideSync = '0'
        vars.SyncIconColor = pal.syncWarn
        local reason = s.offline and 'Connection error' or (s.error and 'API error' or 'Sync warning')
        vars.SyncTooltip = reason .. ': last update ' .. M.formatAgo(elapsed) .. ' ago#CRLF#Click to force sync API'
    else
        vars.HideSync = '1'
        vars.SyncIconColor = pal.syncOk
        vars.SyncTooltip = 'Synced ' .. M.formatAgo(elapsed) .. ' ago#CRLF#Click to force sync API'
    end

    vars.CashOnHand = M.formatNumber(u.money)
    local cashShowAbove = tonumber(opts.cashShowAbove) or M.CASH_SHOW_ABOVE
    vars.HideCash = u.money > cashShowAbove and '0' or '1'
    vars.CashText = '$' .. vars.CashOnHand

    local warLive = renderWar(s, vars, serverNow)
    local chainLive = renderChain(s, vars, now, pal)
    info.factionFast = warLive or chainLive

    local timers, dest, inTorn = renderStatus(s, vars, serverNow, elapsed, pal, opts)

    if s.error then
        -- Data below is stale but still useful; the title must say so.
        hideRoute(vars)
        setTitle(vars, 'API ERROR: ' .. s.error, pal.error, '700')
    end

    if opts.compact then compactExtras(vars) end

    renderStat(vars, 'Energy', u.energy, elapsed, pal.energyFull, pal.energyMid)
    renderStat(vars, 'Nerve', u.nerve, elapsed, pal.nerveFull, pal.nerveMid)

    renderNotifications(vars, u.notifications, pal)

    local drugLeft = secondsLeft(u.cooldowns.drug, elapsed)
    local boostLeft = secondsLeft(u.cooldowns.booster, elapsed)
    local medLeft = secondsLeft(u.cooldowns.medical, elapsed)
    renderCooldown(vars, 'Drug', 'Drug', drugLeft, pal.drugReady, pal.drugMid)
    if drugLeft <= 0 then vars.DrugStatusColor = drugBlink(now, pal) end
    renderCooldown(vars, 'Boost', 'Booster', boostLeft, pal.boostReady, pal.boostMid)
    renderCooldown(vars, 'Med', 'Medical', medLeft, pal.medReady, pal.medMid)
    info.raceFetch = renderRace(s, vars, u, inTorn and not s.error, pal, serverNow)

    -- In flight the plane has the row to itself (and the countdown).
    if vars.HideRow == '1' then
        hideIcons(vars)
        vars.HideCash = '1'
        vars.HideRaceCar = '1'
    end
    placeIcons(vars)
    -- Hidden cash has no text, so war and chain move up next to the title.
    if vars.HideCash == '1' then vars.CashText = '' end

    timers.drug, timers.booster, timers.medical = drugLeft, boostLeft, medLeft
    -- True once per flight, on the view that crosses into the chime's window.
    local prevTravel = s.prevTimers and s.prevTimers.travel or 0
    info.approach = prevTravel > CHIME_WINDOW and timers.travel > 0 and timers.travel <= CHIME_WINDOW
    info.events = detectEvents(s, timers, now, dest)
    if not s.error then info.reminders = reminders(s, u, timers.travel, now, opts) end

    if s.resyncAt and now >= s.resyncAt then
        s.resyncAt = nil
        info.forceSync = true
    end

    return vars, info
end

-- ------------------------------------------------------------
--  Plane widget: cached user.json -> skin variables
-- ------------------------------------------------------------

-- hideTrail: ShowTravelTrail=0, the plane flies without its contrail.
function M.planeView(data, now, pal, hideTrail)
    local travel = data.travel or {}
    local arrival = tonumber(travel.timestamp) or 0
    local departed = tonumber(travel.departed) or 0
    local dest = travel.destination or 'UNKNOWN'
    if arrival <= now or arrival <= departed then
        return { HideTravelIcon = '1', HideTravelTrail = '1' }
    end
    local total = arrival - departed
    local vars = {
        HideTravelIcon = '0',
        HideTravelTrail = hideTrail and '1' or '0',
        TravelPct = math.min(100, math.max(0, ((total - (arrival - now)) / total) * 100)),
        TravelIsReturning = (dest == 'Torn' or dest == 'Torn City') and 1 or 0,
        TravelColor = planeColor(arrival - now, now, pal.travel),
        TravelTooltip = travelTooltip(dest, arrival - now, os.date('%H:%M', arrival)),
    }
    trailColors(vars, pal)
    return vars
end

-- ------------------------------------------------------------
--  Overview popup: cached user.json -> skin variables
-- ------------------------------------------------------------

function M.popupView(data, now)
    local function range(stat)
        stat = stat or {}
        return M.formatNumber(stat.current) .. ' / ' .. M.formatNumber(stat.maximum)
    end
    local status = data.status or {}
    local age = math.max(0, now - (tonumber(data.server_time) or now))
    return {
        PopupName = tostring(data.name or '?') .. ' (Lv. ' .. tostring(data.level or '?') .. ')',
        PopupStatus = 'Status: ' .. tostring(status.description or status.state or '?'),
        PopupEnergy = range(data.energy),
        PopupNerve = range(data.nerve),
        PopupLife = range(data.life),
        PopupHappy = range(data.happy),
        PopupNotice = 'Local cache, no API calls. Updated ' .. M.formatAgo(age) .. ' ago.',
    }
end

return M
