-- ============================================================
--  TornStatus - core logic
--  Pure Lua 5.1 with no SKIN access: API data goes in, a table of
--  skin variables comes out. Runs under plain lua for unit tests.
--  Keep this file ASCII: Rainmeter reads non-BOM scripts as ANSI.
-- ============================================================
local M = {}

-- Rainmeter character references, resolved by the String meter.
-- Backslash must stay escaped: Lua 5.1 would turn \x into a plain x.
local ICON_WAR = '[\\x2694]'
local ICON_CHAIN = '[\\x26D3]'

local LINK_ITEMS = 'https://www.torn.com/item.php'
local LINK_ARMORY = 'https://www.torn.com/factions.php?step=your#/tab=armory'

local WAR_COUNTDOWN_WINDOW = 259200
local BOOSTER_CD = 86400
local MEDICAL_CD = 21600
local RESYNC_DELAY = 3
local LANDING_BLINK_WINDOW = 180
local CAPTAIN_WINDOW = 60
-- Drugs can't be used before the cooldown hits zero, so the icon only starts
-- glowing (halfway) for the last hour and glows fully once it is ready.
-- Booster and medical can be used while cooling down: they glow from half way.
local DRUG_MID_BELOW = 3600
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
        happy = data.happy or {},
        life = data.life or {},
        travel = data.travel or {},
        cooldowns = data.cooldowns or {},
        notifications = data.notifications or {},
        state = (data.status and data.status.state) or 'Okay',
        stateDesc = (data.status and data.status.description) or '',
        stateUntil = (data.status and tonumber(data.status['until'])) or 0,
        money = tonumber(data.money_onhand) or 0,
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

local function renderStat(vars, prefix, stat, elapsed, full, mid, idle)
    local cur = tonumber(stat.current) or 0
    local max = tonumber(stat.maximum) or 0
    local left = secondsLeft(stat.fulltime, elapsed)
    local color = idle
    if cur >= max then
        color = full
    elseif cur > max / 2 then
        color = mid
    end
    local range = M.formatNumber(cur) .. ' / ' .. M.formatNumber(max)
    vars[prefix .. 'StatusColor'] = color
    vars[prefix .. 'Text'] = M.formatNumber(cur) .. '/' .. M.formatNumber(max)
    if cur >= max or left <= 0 then
        vars[prefix .. 'Tooltip'] = range
    else
        vars[prefix .. 'Tooltip'] = range .. '#CRLF#Full in ' .. M.formatHM(left)
    end
end

local function renderCooldown(vars, prefix, label, left, ready, mid, midBelow, idle, text)
    local color = idle
    if left <= 0 then
        color = ready
    elseif mid and left < midBelow then
        color = mid
    end
    vars[prefix .. 'StatusColor'] = color
    if left <= 0 then
        vars[prefix .. 'Time'] = 'READY'
        vars[prefix .. 'ValColor'] = color
        vars[prefix .. 'Tooltip'] = label .. ': Ready'
    else
        vars[prefix .. 'Time'] = M.formatHMS(left)
        vars[prefix .. 'ValColor'] = text
        vars[prefix .. 'Tooltip'] = label .. ' CD#CRLF#' .. M.formatHMS(left)
    end
end

local function hideProgress(vars)
    vars.HideTravel = '1'
    vars.HideTravelIcon = '1'
    vars.HideTravelBg = '1'
    vars.HideTravelTrail = '1'
    vars.TravelPct = 0
    vars.TravelIsReturning = 0
    vars.TravelTooltip = 'Travel'
end

local function setTitle(vars, text, color, weight, size)
    vars.StatusTitleText = text
    vars.StatusTitleColor = color
    vars.StatusTitleWeight = weight or '400'
    vars.StatusFontSize = size or '9'
end

local function showCountdown(vars, title, color, pct)
    setTitle(vars, title, color, '700', '11')
    vars.HideTravel = '0'
    vars.HideTravelIcon = '1'
    vars.HideTravelBg = '0'
    vars.HideTravelTrail = '1'
    vars.TravelPct = pct
    vars.TravelIsReturning = 0
    vars.TravelColor = color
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
    vars.RwIcon = text ~= '' and ICON_WAR or ''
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
    vars.ChainIcon = ICON_CHAIN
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

    hideProgress(vars)

    if travelLeft > 0 then
        local total = (tonumber(u.travel.timestamp) or 1) - (tonumber(u.travel.departed) or 0)
        if total <= 0 then total = 1 end
        local timeStr = M.formatHMS(travelLeft)
        local eta = os.date('%H:%M', (opts.clock or os.time()) + travelLeft)
        local title = 'To ' .. dest .. '  ' .. timeStr
        if not opts.compact then title = 'Traveling to ' .. dest .. '  ' .. timeStr .. ' (ETA: ' .. eta .. ')' end
        setTitle(vars, title, pal.travel, '700')
        vars.HideTravelIcon = opts.hidePlane and '1' or '0'
        vars.HideTravelTrail = opts.hideTrail and '1' or '0'
        vars.TravelPct = math.min(100, math.max(0, ((total - travelLeft) / total) * 100))
        vars.TravelIsReturning = (dest == 'Torn' or dest == 'Torn City') and 1 or 0
        vars.TravelColor = planeColor(travelLeft, serverNow, pal.travel)
        local rgb = string.match(pal.travel, '^(%d+,%d+,%d+)')
        vars.TrailColorStart = rgb .. ',0'
        vars.TrailColorEnd = rgb .. ',255'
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
        if state == 'OKAY' then
            setTitle(vars, 'Okay // ' .. string.upper(place or 'Torn City'), pal.okay)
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
    }, dest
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
    if messages > 0 then
        vars.MessagesColor = pal.notify
        vars.MessagesTooltip = 'Messages: ' .. messages .. ' unread'
    else
        vars.MessagesColor = pal.idle
        vars.MessagesTooltip = 'Messages: None'
    end
    if events > 0 then
        vars.EventsCircleColor = pal.notify
        vars.EventsExclColor = pal.eventsExclOn
        vars.EventsTooltip = 'Events: ' .. events .. ' unread'
    else
        vars.EventsCircleColor = pal.eventsCircleOff
        vars.EventsExclColor = pal.eventsExclOff
        vars.EventsTooltip = 'Events: None'
    end
end

-- ------------------------------------------------------------
--  Main view: state + clock -> skin variables
--  opts: palette, text (value color), compact, hideTrail, hidePlane, syncWarnAfter, clock
-- ------------------------------------------------------------

function M.view(s, now, opts)
    local pal = opts.palette
    local vars = {}
    local info = { events = {}, forceSync = false, factionFast = false, approach = false }

    if not s.user then
        hideProgress(vars)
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

    if s.offline or s.error or elapsed > warnAfter then
        vars.SyncIconColor = pal.syncWarn
        local reason = s.offline and 'Connection error' or (s.error and 'API error' or 'Sync warning')
        vars.SyncTooltip = reason .. ': last update ' .. M.formatAgo(elapsed) .. ' ago#CRLF#Click to force sync API'
    else
        vars.SyncIconColor = pal.syncOk
        vars.SyncTooltip = 'Synced ' .. M.formatAgo(elapsed) .. ' ago#CRLF#Click to force sync API'
    end

    vars.CashOnHand = M.formatNumber(u.money)

    local warLive = renderWar(s, vars, serverNow)
    local chainLive = renderChain(s, vars, now, pal)
    info.factionFast = warLive or chainLive

    local timers, dest = renderStatus(s, vars, serverNow, elapsed, pal, opts)

    if s.error then
        -- Data below is stale but still useful; the title must say so.
        hideProgress(vars)
        setTitle(vars, 'API ERROR: ' .. s.error, pal.error, '700')
    end

    if opts.compact then compactExtras(vars) end

    renderStat(vars, 'Energy', u.energy, elapsed, pal.energyFull, pal.energyMid, pal.idle)
    renderStat(vars, 'Nerve', u.nerve, elapsed, pal.nerveFull, pal.nerveMid, pal.idle)
    renderStat(vars, 'Life', u.life, elapsed, pal.lifeFull, pal.lifeMid, pal.idle)
    renderStat(vars, 'Happy', u.happy, elapsed, pal.happyFull, pal.happyMid, pal.idle)

    renderNotifications(vars, u.notifications, pal)

    local text = opts.text or '255,255,255,255'
    local drugLeft = secondsLeft(u.cooldowns.drug, elapsed)
    local boostLeft = secondsLeft(u.cooldowns.booster, elapsed)
    local medLeft = secondsLeft(u.cooldowns.medical, elapsed)
    local boostMax = boostLeft > BOOSTER_CD and BOOSTER_CD * 2 or BOOSTER_CD
    renderCooldown(vars, 'Drug', 'Drug', drugLeft, pal.drugReady, pal.drugMid, DRUG_MID_BELOW, pal.idle, text)
    renderCooldown(vars, 'Boost', 'Booster', boostLeft, pal.boostReady, pal.boostMid, boostMax / 2, pal.idle, text)
    renderCooldown(vars, 'Med', 'Medical', medLeft, pal.medReady, pal.medMid, MEDICAL_CD / 2, pal.idle, text)

    timers.drug, timers.booster, timers.medical = drugLeft, boostLeft, medLeft
    -- True once per flight, on the view that crosses into the captain's window.
    local prevTravel = s.prevTimers and s.prevTimers.travel or 0
    info.approach = prevTravel > CAPTAIN_WINDOW and timers.travel > 0 and timers.travel <= CAPTAIN_WINDOW
    info.events = detectEvents(s, timers, now, dest)

    if s.resyncAt and now >= s.resyncAt then
        s.resyncAt = nil
        info.forceSync = true
    end

    return vars, info
end

-- ------------------------------------------------------------
--  Plane widget: cached user.json -> skin variables
-- ------------------------------------------------------------

function M.planeView(data, now, pal)
    local travel = data.travel or {}
    local arrival = tonumber(travel.timestamp) or 0
    local departed = tonumber(travel.departed) or 0
    local dest = travel.destination or 'UNKNOWN'
    if arrival <= now or arrival <= departed then
        return { HideTravelIcon = '1' }
    end
    local total = arrival - departed
    return {
        HideTravelIcon = '0',
        TravelPct = math.min(100, math.max(0, ((total - (arrival - now)) / total) * 100)),
        TravelIsReturning = (dest == 'Torn' or dest == 'Torn City') and 1 or 0,
        TravelColor = planeColor(arrival - now, now, pal.travel),
        TravelTooltip = travelTooltip(dest, arrival - now, os.date('%H:%M', arrival)),
    }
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
