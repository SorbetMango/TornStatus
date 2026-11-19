-- ============================================================
--  TornStatus - Settings window script
--  One function per kind of button, plus highlighting of the active option.
--  Keep this file ASCII: Rainmeter reads non-BOM scripts as ANSI.
-- ============================================================
local themes
local userFile
local highlighted = false

local SCALES = { ['100'] = 1.0, ['115'] = 1.15, ['125'] = 1.25, ['135'] = 1.35, ['150'] = 1.5 }
local ALPHAS = { '0', '64', '128', '192', '255' }

function Initialize()
    themes = dofile(SKIN:GetVariable('@') .. 'Lua\\TornThemes.lua')
    userFile = SKIN:GetVariable('@') .. 'UserVariables.inc'
end

local function Write(key, value)
    SKIN:Bang('!WriteKeyValue', 'Variables', key, value, userFile)
end

function SetOption(key, value)
    Write(key, value)
    SKIN:Bang('!RefreshGroup', 'TornStatus')
end

function TogglePlaneMove()
    SetOption('PlaneMove', SKIN:GetVariable('PlaneMove') == '1' and '0' or '1')
end

function ApplyTheme(name)
    local surface = themes.surfaces[name]
    if not surface then return end
    Write('ThemeMode', name)
    for key, value in pairs(surface) do Write(key, value) end
    SKIN:Bang('!RefreshGroup', 'TornStatus')
end

local function Highlight(meter)
    SKIN:Bang('!SetOption', meter, 'Look',
        'Fill Color #DlgBtnActiveBg# | StrokeWidth 1 | Stroke Color #DlgBtnActiveBorder#')
    SKIN:Bang('!SetOption', meter .. 'Text', 'FontColor', '#DlgBtnActiveText#')
end

local function HighlightCurrent()
    local mode = themes.normalize(SKIN:GetVariable('ThemeMode'))
    for name in pairs(themes.surfaces) do
        if themes.normalize(name) == mode then Highlight('BtnTheme' .. name) end
    end

    local alpha = SKIN:GetVariable('BgAlpha')
    for _, value in ipairs(ALPHAS) do
        if value == alpha then Highlight('BtnAlpha' .. value) end
    end

    for _, bar in ipairs({ 'Auto', 'Medium', 'Large', 'Small', 'Plane' }) do
        local scale = tonumber(SKIN:GetVariable('Scale' .. bar))
        for suffix, value in pairs(SCALES) do
            if scale == value then Highlight('BtnScale' .. bar .. suffix) end
        end
    end

    local style = SKIN:GetVariable('PlaneStyle')
    Highlight('BtnPlaneStyle' .. (style == 'classic' and 'Classic' or 'Torn'))

    Highlight(SKIN:GetVariable('PlaneUp') == '1' and 'BtnPlaneUp' or 'BtnPlaneDown')

    if SKIN:GetVariable('PlaneMove') == '1' then Highlight('BtnPlaneMove') end

    Highlight('BtnToast' .. (SKIN:GetVariable('NotifyToast') == '1' and 'On' or 'Off'))
    Highlight('BtnSound' .. (SKIN:GetVariable('NotifySound') == '1' and 'On' or 'Off'))
    Highlight('BtnTrail' .. (SKIN:GetVariable('ShowTravelTrail') == '0' and 'Off' or 'On'))
    Highlight('BtnCaptain' .. (SKIN:GetVariable('NotifyCaptain') == '0' and 'Off' or 'On'))
end

function Update()
    if not highlighted then
        highlighted = true
        HighlightCurrent()
        SKIN:Bang('!UpdateMeter', '*')
        SKIN:Bang('!Redraw')
    end
    return 0
end
