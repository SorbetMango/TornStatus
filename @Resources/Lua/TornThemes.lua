-- ============================================================
--  TornStatus - theme data (single source of truth for colors)
--  surface: values written to UserVariables.inc by the Settings window
--  palette: status colors used by TornCore when rendering the bars
--  Keep this file ASCII: Rainmeter reads non-BOM scripts as ANSI.
-- ============================================================
local M = {}

local function colored(overrides)
    local palette = {
        travel = '209,180,74,255',
        hospital = '239,68,68,255',
        jail = '102,128,20,255',
        okay = '100,116,139,255',
        error = '239,68,68,255',
        chain = '209,180,74,255',
        syncOk = '71,85,105,255',
        syncWarn = '248,113,113,220',
        idle = '180,180,180,100',
        energyFull = '132,204,22,255',
        energyMid = '132,204,22,130',
        nerveFull = '234,88,12,255',
        nerveMid = '234,88,12,130',
        lifeFull = '108,153,214,255',
        lifeMid = '108,153,214,130',
        happyFull = '209,180,74,255',
        happyMid = '209,180,74,130',
        drugReady = '239,68,68,255',
        drugMid = '239,68,68,130',
        boostReady = '255,145,0,255',
        boostMid = '255,145,0,130',
        medReady = '56,189,248,255',
        medMid = '56,189,248,130',
        notify = '150,180,62,255',
        eventsExclOn = '24,26,31,255',
        eventsCircleOff = '100,116,139,90',
        eventsExclOff = '180,180,180,180',
    }
    for k, v in pairs(overrides or {}) do palette[k] = v end
    return palette
end

local function mono(full, mid, idle, muted, inverse)
    return {
        travel = full,
        hospital = full,
        jail = full,
        okay = full,
        error = full,
        chain = full,
        syncOk = idle,
        syncWarn = full,
        idle = idle,
        energyFull = full,
        energyMid = mid,
        nerveFull = full,
        nerveMid = mid,
        lifeFull = full,
        lifeMid = mid,
        happyFull = full,
        happyMid = mid,
        drugReady = full,
        drugMid = mid,
        boostReady = full,
        boostMid = mid,
        medReady = full,
        medMid = mid,
        notify = full,
        eventsExclOn = inverse,
        eventsCircleOff = idle,
        eventsExclOff = muted,
    }
end

M.palettes = {
    dark = colored(),
    light = colored({
        travel = '150,115,10,255',
        chain = '150,115,10,255',
        happyFull = '150,115,10,255',
        syncOk = '120,130,145,255',
        idle = '90,100,115,130',
    }),
    mono = mono('0,0,0,255', '128,128,128,255', '0,0,0,80', '0,0,0,0', '255,255,255,255'),
    monowhite = mono('255,255,255,255', '190,190,190,255', '255,255,255,80', '0,0,0,0', '0,0,0,255'),
}

-- Literal #*Var*# survives SKIN:Bang and lands in the file as #Var#.
local ALPHA = '#*BgAlpha*#'

M.surfaces = {
    Dark = {
        BgColor = '9,10,12,' .. ALPHA,
        SurfaceCard = '19,20,24,' .. ALPHA,
        SurfaceElevated = '24,26,31,' .. ALPHA,
        SurfaceBorder = '255,255,255,(' .. ALPHA .. '*20/255)',
        Hairline = '255,255,255,(' .. ALPHA .. '*10/255)',
        TextWhite = '240,245,255,255',
        TextDim = '100,116,139,255',
        TextMuted = '71,85,105,255',
        CashColor = '124,179,66,255',
        TravelBarBgColor = '255,255,255,10',
        RwEnemyColor = '239,68,68,255',
        RwOurColor = '74,222,128,255',
    },
    Light = {
        BgColor = '240,240,240,' .. ALPHA,
        SurfaceCard = '255,255,255,' .. ALPHA,
        SurfaceElevated = '245,245,245,' .. ALPHA,
        SurfaceBorder = '0,0,0,(' .. ALPHA .. '*20/255)',
        Hairline = '0,0,0,(' .. ALPHA .. '*10/255)',
        TextWhite = '15,20,25,255',
        TextDim = '70,80,95,255',
        TextMuted = '120,130,145,255',
        CashColor = '34,139,34,255',
        TravelBarBgColor = '0,0,0,20',
        RwEnemyColor = '239,68,68,255',
        RwOurColor = '74,222,128,255',
    },
    Mono = {
        BgColor = '220,224,230,' .. ALPHA,
        SurfaceCard = '232,235,240,' .. ALPHA,
        SurfaceElevated = '220,224,230,' .. ALPHA,
        SurfaceBorder = '0,0,0,(' .. ALPHA .. '*35/255)',
        Hairline = '0,0,0,(' .. ALPHA .. '*20/255)',
        TextWhite = '0,0,0,255',
        TextDim = '100,100,100,255',
        TextMuted = '160,160,160,255',
        CashColor = '0,0,0,255',
        TravelBarBgColor = '0,0,0,30',
        RwEnemyColor = '128,128,128,255',
        RwOurColor = '0,0,0,255',
    },
    MonoWhite = {
        BgColor = '15,17,21,' .. ALPHA,
        SurfaceCard = '20,22,28,' .. ALPHA,
        SurfaceElevated = '30,34,42,' .. ALPHA,
        SurfaceBorder = '255,255,255,(' .. ALPHA .. '*35/255)',
        Hairline = '255,255,255,(' .. ALPHA .. '*20/255)',
        TextWhite = '255,255,255,255',
        TextDim = '180,180,180,255',
        TextMuted = '140,140,140,255',
        CashColor = '255,255,255,255',
        TravelBarBgColor = '255,255,255,30',
        RwEnemyColor = '160,160,160,255',
        RwOurColor = '255,255,255,255',
    },
}

function M.normalize(mode)
    local name = string.lower(mode or 'dark')
    if name == 'mono' or name == 'monochrome' then return 'mono' end
    if name == 'monowhite' or name == 'white' then return 'monowhite' end
    if name == 'light' then return 'light' end
    return 'dark'
end

function M.palette(mode)
    return M.palettes[M.normalize(mode)]
end

return M
