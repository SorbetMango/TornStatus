-- ============================================================
--  TornStatus - plane widget script
--  Reads the JSON cached by a running status bar: no API calls of its own.
--  Keep this file ASCII: Rainmeter reads non-BOM scripts as ANSI.
-- ============================================================
local json, core, themes
local palette, hideTrail
local data
local nextRead = 0
local READ_INTERVAL = 5
local moveMode = false
local lockedX

function Initialize()
    local lua = SKIN:GetVariable('@') .. 'Lua\\'
    json = dofile(lua .. 'json.lua')
    core = dofile(lua .. 'TornCore.lua')
    themes = dofile(lua .. 'TornThemes.lua')
    palette = themes.palette(SKIN:GetVariable('ThemeMode'))
    hideTrail = SKIN:GetVariable('ShowTravelTrail') == '0'

    -- Move mode: a Rainmeter window with mouse actions can't be dragged, so drop them.
    moveMode = SKIN:GetVariable('PlaneMove') == '1'
    if moveMode then
        SKIN:Bang('!SetVariable', 'PlaneHoverAction', '')
        SKIN:Bang('!SetVariable', 'PlanePressAction', '')
        lockedX = tonumber(SKIN:GetX())
    end
end

local function ReadCache()
    local file = io.open(SKIN:ReplaceVariables('#UserCacheFile#'), 'r')
    if not file then return end
    local raw = file:read('*a')
    file:close()
    -- A half-written file simply fails here and is retried on the next read.
    local ok, decoded = pcall(json.decode, raw)
    if ok and type(decoded) == 'table' then data = decoded end
end

function Update()
    -- Only up and down: a drop on another monitor goes back to the original column.
    if moveMode and lockedX then
        local x = tonumber(SKIN:GetX())
        if x and x ~= lockedX then SKIN:Bang('!Move', tostring(lockedX), tostring(SKIN:GetY())) end
    end

    local now = os.time()
    if now >= nextRead then
        nextRead = now + READ_INTERVAL
        ReadCache()
    end
    local vars = core.planeView(data or {}, now, palette, hideTrail)
    for var, val in pairs(vars) do
        SKIN:Bang('!SetVariable', var, tostring(val))
    end
    -- No tip window here: the plane lets clicks through, so it keeps a Windows tooltip.
    SKIN:Bang('!SetVariable', 'PlaneToolTip', tostring(vars.TravelTooltip or ''))
    return 0
end
