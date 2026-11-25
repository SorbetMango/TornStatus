-- ============================================================
--  TornStatus - tooltips of the bars, bar side
--  Windows puts a tooltip under the cursor, which lands on the monitor below a
--  bar on the bottom edge. So the bars show their own tooltip window
--  (Popups\Tip) instead: above the bar when PlaneUp=1, under it otherwise.
--  Keep this file ASCII: Rainmeter reads non-BOM scripts as ANSI.
-- ============================================================
local M = {}

M.CONFIG = 'TornStatus\\Popups\\Tip'

local current, lastText

-- Loads the tip window, hidden. Call from Initialize of a bar script.
function M.init()
    current, lastText = nil, nil
    SKIN:Bang('!ActivateConfig', M.CONFIG, 'Tip.ini')
end

local function Send(force)
    local text = SKIN:GetVariable(current.var) or ''
    text = string.gsub(text, '#CRLF#', '\n')
    if text == '' then
        SKIN:Bang('!CommandMeasure', 'MeasureTip', 'Hide()', M.CONFIG)
        lastText = nil
        return
    end
    if not force and text == lastText then
        SKIN:Bang('!CommandMeasure', 'MeasureTip', 'Keep()', M.CONFIG)
        return
    end
    lastText = text

    local meter = SKIN:GetMeter(current.meter)
    if not meter then return end
    local top, height = SKIN:GetY(), SKIN:GetH()
    local x = SKIN:GetX() + meter:GetX() + meter:GetW() / 2

    -- Work area of the monitor the bar is on (Rainmeter 5). The tip goes to the side
    -- with more room, so a bar on the bottom edge gets it above, and it never leaves
    -- that monitor. Without these variables (Rainmeter 4) PlaneUp decides.
    local area = {}
    for _, key in ipairs({ 'X', 'Y', 'W', 'H' }) do
        area[key] = tonumber(SKIN:ReplaceVariables('[$DisplayWorkArea' .. key .. ']'))
    end
    local up
    if area.Y and area.H and area.H > 0 then
        up = (top + height / 2) > (area.Y + area.H / 2)
    else
        up = SKIN:GetVariable('PlaneUp') == '1'
        area = {}
    end
    local y = up and top or (top + height)
    SKIN:Bang('!SetOption', 'MeterText', 'Text', text, M.CONFIG)
    SKIN:Bang('!CommandMeasure', 'MeasureTip', string.format('Show(%d, %d, %d, %d, %d)',
        math.floor(x), math.floor(y), up and 1 or 0,
        math.floor(area.X or -1e6), math.floor((area.X and area.W) and (area.X + area.W) or 1e6)), M.CONFIG)
end

-- var: a skin variable holding the text, meter: the meter under the mouse.
function M.show(var, meter)
    current = { var = var, meter = meter }
    Send(true)
end

function M.hide()
    current, lastText = nil, nil
    SKIN:Bang('!CommandMeasure', 'MeasureTip', 'Hide()', M.CONFIG)
end

-- Call every update: keeps countdowns in the tip live and the tip alive.
function M.update()
    if current then Send(false) end
end

return M
