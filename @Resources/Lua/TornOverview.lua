-- ============================================================
--  TornStatus - overview popup script
--  Reads the JSON cached by the status bar, so it makes no API calls.
--  Keep this file ASCII: Rainmeter reads non-BOM scripts as ANSI.
-- ============================================================
local json, core

function Initialize()
    local lua = SKIN:GetVariable('@') .. 'Lua\\'
    json = dofile(lua .. 'json.lua')
    core = dofile(lua .. 'TornCore.lua')
end

function Update()
    local file = io.open(SKIN:ReplaceVariables('#UserCacheFile#'), 'r')
    if not file then
        SKIN:Bang('!SetVariable', 'PopupNotice', 'No cached data yet: load a status bar first.')
        return 0
    end
    local raw = file:read('*a')
    file:close()

    -- A half-written file simply fails here and is retried on the next update.
    local ok, data = pcall(json.decode, raw)
    if ok and type(data) == 'table' then
        for var, val in pairs(core.popupView(data, os.time())) do
            SKIN:Bang('!SetVariable', var, val)
        end
    end
    return 0
end
