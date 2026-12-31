-- ============================================================
--  TornStatus - status bar script
--  Author : Sorbeta_Mango [4034124]
--  Glue between WebParser, TornCore and the skin. Logic lives in TornCore.
--  Keep this file ASCII: Rainmeter reads non-BOM scripts as ANSI.
-- ============================================================
local json, core, themes, links, linkOpts, tip
local userMeasure, factionMeasure, raceMeasure
local state, opts
local lastUserJson, lastFactionJson, lastRaceJson = '', '', ''
local lastFactionPoll, lastRacePoll = 0, 0
local notifyToast, notifySound, notifyChime = false, false, false
local toastConfig = 'TornStatus\\Popups\\Toast'
local pendingToast
local sent = {}

local FACTION_FAST_INTERVAL = 60
-- While racing without the race's times, ask for them this often (seconds).
local RACE_POLL_INTERVAL = 60

-- !SetVariable is parsed on every call, so only send real changes.
local function Send(var, val)
    local text = tostring(val)
    if sent[var] ~= text then
        sent[var] = text
        SKIN:Bang('!SetVariable', var, text)
    end
end

function Initialize()
    local lua = SKIN:GetVariable('@') .. 'Lua\\'
    json = dofile(lua .. 'json.lua')
    themes = dofile(lua .. 'TornThemes.lua')
    core = dofile(lua .. 'TornCore.lua')
    links = dofile(lua .. 'TornLinks.lua')
    linkOpts = links.options(function(name) return SKIN:GetVariable(name) end)
    tip = dofile(lua .. 'TornTip.lua')
    tip.init()

    userMeasure = SKIN:GetMeasure('MeasureTornAPI')
    factionMeasure = SKIN:GetMeasure('MeasureFactionAPI')
    raceMeasure = SKIN:GetMeasure('MeasureRaceAPI')
    state = core.newState()
    opts = {
        palette = themes.palette(SKIN:GetVariable('ThemeMode')),
        compact = SKIN:GetVariable('CompactTitle') == '1',
        hideTrail = SKIN:GetVariable('ShowTravelTrail') == '0',
        cashShowAbove = tonumber(SKIN:GetVariable('CashShowAbove')),
        hidePlane = SKIN:GetVariable('ShowBarPlane') == '0',
    }
    -- Reminders: abroad for too long, much cash on hand in Torn (NotifyReminders)
    if SKIN:GetVariable('NotifyReminders') ~= '0' then
        opts.abroadAfter = (tonumber(SKIN:GetVariable('AbroadAlertMinutes')) or 0) * 60
        opts.cashAbove = tonumber(SKIN:GetVariable('CashAlertAbove')) or 0
    end
    notifyToast = SKIN:GetVariable('NotifyToast') == '1'
    notifySound = SKIN:GetVariable('NotifySound') == '1'
    notifyChime = SKIN:GetVariable('NotifyChime') ~= '0'

    local key = SKIN:GetVariable('APIKey') or ''
    if not string.find(key, '%S') then
        state.noKey = true
        SKIN:Bang('!DisableMeasure', 'MeasureTornAPI')
        SKIN:Bang('!DisableMeasure', 'MeasureFactionAPI')
        SKIN:Bang('!DisableMeasure', 'MeasureRaceAPI')
    end
end

local function Decode(raw, label)
    local ok, data = pcall(json.decode, raw)
    if ok and type(data) == 'table' then return data end
    print('TornStatus: invalid ' .. label .. ' JSON (' .. #raw .. ' bytes)')
    return nil
end

local function WriteCache(content)
    local file = io.open(SKIN:ReplaceVariables('#UserCacheFile#'), 'w')
    if file then
        file:write(content)
        file:close()
    end
end

local function PollUser(now)
    local raw = userMeasure:GetStringValue()
    if raw == nil or raw == '' or raw == lastUserJson then return end
    lastUserJson = raw
    local data = Decode(raw, 'user')
    if data and core.applyUser(state, data, now) then
        WriteCache(raw)
    end
end

local function PollFaction(now)
    local raw = factionMeasure:GetStringValue()
    if raw == nil or raw == '' or raw == lastFactionJson then return end
    lastFactionJson = raw
    local data = Decode(raw, 'faction')
    if data and not core.applyFaction(state, data, now) then
        print('TornStatus: faction data unavailable: ' .. tostring(state.factionError))
    end
end

local function PollRace(now)
    local raw = raceMeasure and raceMeasure:GetStringValue()
    if raw == nil or raw == '' or raw == lastRaceJson then return end
    lastRaceJson = raw
    local data = Decode(raw, 'race')
    if data then core.applyRace(state, data, now) end
end

-- Messages go to the toast (NotifyToast); sound: a .wav to play, or nil.
local function Notify(messages, sound)
    if #messages == 0 then return end
    if notifyToast then
        pendingToast = table.concat(messages, ' / ')
        SKIN:Bang('!ActivateConfig', toastConfig, 'Toast.ini')
    end
    if sound then SKIN:Bang('[Play "' .. sound .. '"]') end
end

local function GetVariable(name) return SKIN:GetVariable(name) end

-- Mouse actions of the bar meters (StyleLink, see LinkMeasure): the meter's name
-- picks its tooltip and page in TornLinks.meters. Tooltips: see TornTip.lua.
function Click(meter)
    local page = links.meterPage(meter, GetVariable)
    if page then SKIN:Bang(links.command(page, linkOpts)) end
end

function ShowTip(meter)
    local entry = links.meters[meter]
    if entry then tip.show(entry.tip, meter) end
end
function HideTip() tip.hide() end

function Update()
    if state == nil then return 0 end
    local now = os.time()

    if not state.noKey then
        PollUser(now)
        PollFaction(now)
        PollRace(now)
    end

    -- The toast window needs one cycle to exist before it can receive text.
    if pendingToast then
        SKIN:Bang('!SetVariable', 'ToastText', pendingToast, toastConfig)
        pendingToast = nil
    end

    local vars, info = core.view(state, now, opts)
    for var, val in pairs(vars) do Send(var, val) end
    tip.update()
    Notify(info.events, notifySound and ((os.getenv('WINDIR') or 'C:\\Windows') .. '\\Media\\notify.wav'))
    Notify(info.reminders, SKIN:GetVariable('@') .. 'Sounds\\alert.wav')
    if info.approach and notifyChime then
        SKIN:Bang('[Play "' .. SKIN:GetVariable('@') .. 'Sounds\\chime.wav"]')
    end

    if info.forceSync then
        SKIN:Bang('!CommandMeasure', 'MeasureTornAPI', 'Update')
    end
    if info.factionFast and now - math.max(state.factionFetch, lastFactionPoll) >= FACTION_FAST_INTERVAL then
        lastFactionPoll = now
        SKIN:Bang('!CommandMeasure', 'MeasureFactionAPI', 'Update')
    end
    if info.raceFetch and now - lastRacePoll >= RACE_POLL_INTERVAL then
        lastRacePoll = now
        SKIN:Bang('!CommandMeasure', 'MeasureRaceAPI', 'Update')
    end
    return 0
end

-- Called by the OnConnectError/OnRegExpError actions of the user measure.
function OnFetchError()
    if state then state.offline = true end
end
