-- ============================================================
--  TornStatus - plane widget script
--  Reads the JSON cached by a running status bar: no API calls of its own.
--  Keep this file ASCII: Rainmeter reads non-BOM scripts as ANSI.
-- ============================================================
local json, core, themes
local palette
local data
local nextRead = 0
local READ_INTERVAL = 5

function Initialize()
    local lua = SKIN:GetVariable('@') .. 'Lua\\'
    json = dofile(lua .. 'json.lua')
    core = dofile(lua .. 'TornCore.lua')
    themes = dofile(lua .. 'TornThemes.lua')
    palette = themes.palette(SKIN:GetVariable('ThemeMode'))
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
    local now = os.time()
    if now >= nextRead then
        nextRead = now + READ_INTERVAL
        ReadCache()
    end
    for var, val in pairs(core.planeView(data or {}, now, palette)) do
        SKIN:Bang('!SetVariable', var, tostring(val))
    end
    return 0
end
