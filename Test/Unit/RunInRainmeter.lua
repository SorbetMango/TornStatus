-- ============================================================
--  TornStatus - runs tests.lua inside Rainmeter's embedded Lua 5.1
-- ============================================================
local finished = false

function Update()
    if finished then return 0 end
    finished = true
    local here = SKIN:GetVariable('CURRENTPATH')
    local run = dofile(here .. 'tests.lua')
    local paths = { lua = SKIN:GetVariable('@') .. 'Lua\\', fixtures = here .. '..\\fixtures\\' }
    local passed, failures = run(paths, function(line) print('TornStatus test: ' .. line) end)
    local summary = passed .. ' passed, ' .. #failures .. ' failed'
    print('TornStatus test: ' .. summary)
    SKIN:Bang('!SetVariable', 'UnitResult', summary)
    return 0
end
