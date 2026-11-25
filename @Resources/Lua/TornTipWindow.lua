-- ============================================================
--  TornStatus - tooltip window script (Popups\Tip)
--  Sizes the box to the text and places it above or under a point on screen.
--  Hides itself when the bar stops calling Keep(), e.g. after a refresh.
--  Keep this file ASCII: Rainmeter reads non-BOM scripts as ANSI.
-- ============================================================
local PAD_X, PAD_Y, GAP = 8, 5, 4
local idle = 0
local shown = false

-- x: center of the hovered meter, y: edge of the bar, up: 1 = above it,
-- left/right: horizontal edges of the monitor's work area.
function Show(x, y, up, left, right)
    SKIN:Bang('!UpdateMeter', 'MeterText')
    local text = SKIN:GetMeter('MeterText')
    local w = math.ceil(text:GetW()) + 2 * PAD_X
    local h = math.ceil(text:GetH()) + 2 * PAD_Y
    SKIN:Bang('!SetOption', 'MeterBg', 'Shape', string.format(
        'Rectangle 0.5,0.5,%d,%d,4 | Fill Color #DlgBg# | StrokeWidth 1 | Stroke Color #DlgBorder#', w - 1, h - 1))
    SKIN:Bang('!UpdateMeter', 'MeterBg')
    SKIN:Bang('!Redraw')
    local top = (up == 1) and (y - h - GAP) or (y + GAP)
    local tipX = math.floor(x - w / 2)
    if right and tipX + w > right then tipX = right - w end
    if left and tipX < left then tipX = left end
    SKIN:Bang('!Move', tostring(tipX), tostring(top))
    if not shown then
        SKIN:Bang('!Show')
        SKIN:Bang('!ZPos', '2')
        shown = true
    end
    idle = 0
end

function Keep()
    idle = 0
end

function Hide()
    if shown then SKIN:Bang('!Hide') end
    shown = false
end

function Update()
    if shown then
        idle = idle + 1
        if idle > 3 then Hide() end
    end
    return 0
end
