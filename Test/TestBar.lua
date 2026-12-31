-- ============================================================
--  TornStatus - Screenshot & Test Studio bar
--  Feeds fixture data through the same TornCore.view() as the real bars,
--  so what is tested here is the code users actually run. No API calls.
--  Keep this file ASCII: Rainmeter reads non-BOM scripts as ANSI.
-- ============================================================
local json, core, themes, links, linkOpts, tip
local state, opts, base, baseFaction
local toggles = {}
local scenario = 'showcase'

local function ReadJson(name)
    local file = assert(io.open(SKIN:GetVariable('CURRENTPATH') .. 'fixtures\\' .. name, 'r'))
    local raw = file:read('*a')
    file:close()
    return json.decode(raw)
end

local function Copy(value)
    if type(value) ~= 'table' then return value end
    local out = {}
    for k, v in pairs(value) do out[k] = Copy(v) end
    return out
end

local function SetStatus(user, stateName, desc, untilOffset)
    user.status = { state = stateName, description = desc, ['until'] = user.server_time + (untilOffset or 0) }
end

local function SetTravel(user, dest, left, total)
    user.travel = {
        destination = dest,
        time_left = left,
        timestamp = user.server_time + left,
        departed = user.server_time + left - total,
    }
end

local scenarios = {
    okay = function() end,
    flying = function(user)
        SetTravel(user, 'Switzerland', 4460, 11880)
        SetStatus(user, 'Traveling', 'Traveling to Switzerland')
    end,
    returning = function(user)
        SetTravel(user, 'Torn', 4460, 11880)
        SetStatus(user, 'Traveling', 'Returning to Torn from Switzerland')
    end,
    approach = function(user)
        -- Already blinking, eight seconds before the landing chime.
        SetTravel(user, 'Switzerland', 38, 11880)
        SetStatus(user, 'Traveling', 'Traveling to Switzerland')
    end,
    landing = function(user)
        SetStatus(user, 'Traveling', 'Traveling from Torn to China')
    end,
    abroad = function(user)
        SetStatus(user, 'Abroad', 'In China')
    end,
    hospital = function(user)
        SetStatus(user, 'Hospital', 'In hospital for 32 mins', 1935)
    end,
    jail = function(user)
        SetStatus(user, 'Jail', 'In jail for 18 mins', 1122)
    end,
    racing = function(user)
        -- A third of the way through a race (see Rebuild for its times).
        user.icons.icon18 = 'Racing - Currently racing'
    end,
    showcase = function(user)
        SetTravel(user, 'Switzerland', 4460, 11880)
        SetStatus(user, 'Traveling', 'Traveling to Switzerland')
        user.energy.current = 150
        user.nerve.current = 45
        user.cooldowns.drug = 0
        user.notifications = { messages = 3, events = 5 }
    end,
}

local function Rebuild()
    local now = os.time()
    local user = Copy(base)
    local faction = {}
    scenarios[scenario](user)
    if toggles.drugReady then user.cooldowns.drug = 0 end
    if toggles.energyFull then user.energy.current = user.energy.maximum end
    if toggles.nerveFull then user.nerve.current = user.nerve.maximum end
    if toggles.notifications then user.notifications = { messages = 3, events = 5 } end
    if toggles.war or scenario == 'showcase' then faction.wars = baseFaction.wars end
    if toggles.chain or scenario == 'showcase' then faction.chain = baseFaction.chain end

    state = core.newState()
    core.applyUser(state, user, now)
    core.applyFaction(state, faction, now)
    if scenario == 'racing' then
        local t = user.server_time
        core.applyRace(state, { races = { { id = 1, title = 'Docks', laps = 10, status = 'in_progress',
            schedule = { start = t - 200, ['end'] = t + 400 } } } }, now)
    end
    if toggles.staleSync then state.fetchTime = now - 300 end
    if toggles.offline then state.offline = true end
    if toggles.apiError then state.error = 'Incorrect key' end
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
    base = ReadJson('user.json')
    baseFaction = ReadJson('faction.json')
    opts = {
        palette = themes.palette(SKIN:GetVariable('ThemeMode')),
        compact = SKIN:GetVariable('CompactTitle') == '1',
        hideTrail = SKIN:GetVariable('ShowTravelTrail') == '0',
        cashShowAbove = tonumber(SKIN:GetVariable('CashShowAbove')),
    }
    if SKIN:GetVariable('NotifyReminders') ~= '0' then
        opts.abroadAfter = (tonumber(SKIN:GetVariable('AbroadAlertMinutes')) or 0) * 60
        opts.cashAbove = tonumber(SKIN:GetVariable('CashAlertAbove')) or 0
    end
    Rebuild()
end

local function GetVariable(name) return SKIN:GetVariable(name) end

-- Mouse actions of the bar meters (StyleLink): see TornLinks.meters and TornTip.lua.
function Click(meter)
    local page = links.meterPage(meter, GetVariable)
    if page then SKIN:Bang(links.command(page, linkOpts)) end
end

function ShowTip(meter)
    local entry = links.meters[meter]
    if entry then tip.show(entry.tip, meter) end
end
function HideTip() tip.hide() end

function Scenario(name)
    if scenarios[name] then
        scenario = name
        toggles = {}
        Rebuild()
    end
end

function Toggle(name)
    toggles[name] = not toggles[name]
    Rebuild()
end

function Update()
    local vars, info = core.view(state, os.time(), opts)
    for var, val in pairs(vars) do
        SKIN:Bang('!SetVariable', var, tostring(val))
    end
    tip.update()
    if info.approach and SKIN:GetVariable('NotifyChime') ~= '0' then
        SKIN:Bang('[Play "' .. SKIN:GetVariable('@') .. 'Sounds\\chime.wav"]')
    end
    return 0
end
