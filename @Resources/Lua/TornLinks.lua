-- ============================================================
--  TornStatus - links to Torn pages
--  Builds the Rainmeter action that opens a page: in the default browser, or
--  in an installed Chrome app (a window without tabs) when TornAppId is set.
--  No SKIN access, so it runs under plain lua for unit tests.
--  Keep this file ASCII: Rainmeter reads non-BOM scripts as ANSI.
-- ============================================================
local M = {}

M.BASE = 'https://www.torn.com/'

M.pages = {
    events = 'events.php',
    messages = 'messages.php',
    crimes = 'crimes.php',
    gym = 'gym.php',
    item = 'item.php',
    armory = 'factions.php?step=your#/tab=armory',
    travel = 'page.php?sid=travel',
    stocks = 'stockexchange.php',
    war = 'factions.php?step=your#/war/rank',
    chain = 'factions.php?step=your#/war/chain',
    racing = 'page.php?sid=racing',
}

-- Mouse actions of the bar meters (StyleLink in BarCommon.inc): the variable with
-- the tooltip text and the page to open. linkVar: a variable naming the page.
local TRAVEL = { tip = 'TravelTooltip', link = 'travel' }
local WAR = { tip = 'RwTooltip', link = 'war' }
local CHAIN = { tip = 'ChainTooltip', link = 'chain' }
M.meters = {
    MeterSyncIcon = { tip = 'SyncTooltip' },
    MeterEventsIcon = { tip = 'EventsTooltip', link = 'events' },
    MeterMessages = { tip = 'MessagesTooltip', link = 'messages' },
    MeterStatusNerveIcon = { tip = 'NerveTooltip', link = 'crimes' },
    MeterStatusEnergyIcon = { tip = 'EnergyTooltip', link = 'gym' },
    MeterStatusDrugIcon = { tip = 'DrugTooltip', linkVar = 'DrugLink' },
    MeterStatusMedIcon = { tip = 'MedTooltip', link = 'item' },
    MeterStatusBoostIcon = { tip = 'BoostTooltip', link = 'armory' },
    MeterRaceIcon = { tip = 'RaceTooltip', link = 'racing' },
    MeterRaceCar = { tip = 'RaceTooltip', link = 'racing' },
    MeterStatusTitle = TRAVEL,
    MeterTravelTrail = TRAVEL,
    MeterTravelIcon = TRAVEL,
    MeterFlightTime = TRAVEL,
    MeterCashVal = { tip = 'StocksTooltip', link = 'stocks' },
    MeterRWIcon = WAR,
    MeterRWText = WAR,
    MeterChainIcon = CHAIN,
    MeterChainText = CHAIN,
}

-- The page a meter opens, or nil. getVariable: function(name) -> value.
function M.meterPage(meter, getVariable)
    local entry = M.meters[meter]
    if not entry then return nil end
    if entry.linkVar then return getVariable(entry.linkVar) end
    return entry.link
end

-- A key from M.pages, or a path on torn.com.
function M.url(key)
    return M.BASE .. (M.pages[key] or key)
end

local CHROME_PROXY = '\\Google\\Chrome\\Application\\chrome_proxy.exe'

-- The proxy sits under the user profile for per-user installs, under Program Files otherwise.
function M.findExe(exists, env)
    local roots = { env('LOCALAPPDATA'), env('PROGRAMFILES'), env('PROGRAMFILES(X86)') }
    for _, root in ipairs(roots) do
        if root and root ~= '' and exists(root .. CHROME_PROXY) then
            return root .. CHROME_PROXY
        end
    end
    return nil
end

-- opts: appId, exe (optional override), profile (default 'Default'), exists(path), env(name)
function M.command(key, opts)
    local url = M.url(key)
    local plain = '["' .. url .. '"]'
    local appId = opts.appId or ''
    if not string.find(appId, '%S') then return plain end

    local exe = opts.exe
    if not exe or exe == '' then exe = M.findExe(opts.exists, opts.env) end
    if not exe then return plain end

    local profile = opts.profile
    if not profile or profile == '' then profile = 'Default' end
    local profileArg = '--profile-directory=' .. profile
    if string.find(profile, '%s') then profileArg = '"' .. profileArg .. '"' end
    -- Rainmeter hands everything after the quoted program to it unchanged, so the
    -- arguments must not be wrapped in one more pair of quotes.
    return '["' .. exe .. '" ' .. profileArg .. ' --app-id=' .. appId
        .. ' --app-launch-url-for-shortcuts-menu-item=' .. url .. ']'
end

-- getVariable: function(name) -> value or nil, normally SKIN:GetVariable.
function M.options(getVariable)
    return {
        appId = getVariable('TornAppId') or '',
        exe = getVariable('TornAppExe') or '',
        profile = getVariable('TornAppProfile') or '',
        exists = function(path)
            local file = io.open(path, 'rb')
            if file then file:close() end
            return file ~= nil
        end,
        env = os.getenv,
    }
end

return M
