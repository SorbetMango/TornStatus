-- ============================================================
--  TornStatus - status colors of the themes, used by TornCore when rendering
--  the bars. Frame and text colors are in @Resources\Themes\<name>.inc.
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
        syncOk = '120,130,145,255',
        idle = '90,100,115,130',
    }),
    mono = mono('0,0,0,255', '128,128,128,255', '0,0,0,80', '0,0,0,0', '255,255,255,255'),
    monowhite = mono('255,255,255,255', '190,190,190,255', '255,255,255,80', '0,0,0,0', '0,0,0,255'),
}

-- Theme names, as in ThemeMode and the files in @Resources\Themes (frame and text colors)
M.names = { 'Dark', 'Light', 'Mono', 'MonoWhite' }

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
