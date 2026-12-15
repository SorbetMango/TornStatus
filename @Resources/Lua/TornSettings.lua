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
local BARS = { 'Auto', 'Small', 'Plane' }

-- Configs that are loaded, from Rainmeter.ini (UTF-16, read as bytes: the
-- names are ASCII, so dropping the zero bytes is enough).
local function ActiveConfigs()
    local active = {}
    local file = io.open(SKIN:GetVariable('SETTINGSPATH') .. 'Rainmeter.ini', 'rb')
    if not file then return active end
    local text = string.gsub(file:read('*a'), '%z', '')
    file:close()
    local section
    for line in string.gmatch(text, '[^\r\n]+') do
        section = string.match(line, '^%[(.+)%]$') or section
        if section and line == 'Active=1' then active[section] = true end
    end
    return active
end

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
    SetOption('ThemeMode', name)
end

local function Highlight(meter)
    SKIN:Bang('!SetOption', meter, 'Look',
        'Fill Color #DlgBtnActiveBg# | StrokeWidth 1 | Stroke Color #DlgBtnActiveBorder#')
    SKIN:Bang('!SetOption', meter .. 'Text', 'FontColor', '#DlgBtnActiveText#')
end

local function HighlightCurrent()
    local mode = themes.normalize(SKIN:GetVariable('ThemeMode'))
    for _, name in ipairs(themes.names) do
        if themes.normalize(name) == mode then Highlight('BtnTheme' .. name) end
    end

    local alpha = SKIN:GetVariable('BgAlpha')
    for _, value in ipairs(ALPHAS) do
        if value == alpha then Highlight('BtnAlpha' .. value) end
    end

    local active = ActiveConfigs()
    for _, bar in ipairs(BARS) do
        local on = active['TornStatus\\StatusBar\\' .. bar]
        Highlight('BtnWidget' .. bar .. (on and 'On' or 'Off'))
        local scale = tonumber(SKIN:GetVariable('Scale' .. bar))
        for suffix, value in pairs(SCALES) do
            if scale == value then Highlight('BtnScale' .. bar .. suffix) end
        end
    end

    local style = SKIN:GetVariable('PlaneStyle')
    Highlight('BtnPlaneStyle' .. (style == 'classic' and 'Classic' or 'Torn'))


    if SKIN:GetVariable('PlaneMove') == '1' then Highlight('BtnPlaneMove') end

    Highlight('BtnToast' .. (SKIN:GetVariable('NotifyToast') == '1' and 'On' or 'Off'))
    Highlight('BtnSound' .. (SKIN:GetVariable('NotifySound') == '1' and 'On' or 'Off'))
    Highlight('BtnTrail' .. (SKIN:GetVariable('ShowTravelTrail') == '0' and 'Off' or 'On'))
    Highlight('BtnChime' .. (SKIN:GetVariable('NotifyChime') == '0' and 'Off' or 'On'))
    Highlight('BtnMargin' .. (SKIN:GetVariable('BarMarginLeft') == '0' and 'Off' or 'On'))
    Highlight('BtnRemind' .. (SKIN:GetVariable('NotifyReminders') == '0' and 'Off' or 'On'))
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
