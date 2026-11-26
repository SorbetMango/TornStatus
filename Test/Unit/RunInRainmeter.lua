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
    local lines = {}
    local passed, failures = run(paths, function(line)
        lines[#lines + 1] = line
        print('TornStatus test: ' .. line)
    end)
    local summary = passed .. ' passed, ' .. #failures .. ' failed'
    print('TornStatus test: ' .. summary)
    -- Also in a file: Rainmeter 5 keeps its log in the Debug window.
    lines[#lines + 1] = summary
    local file = io.open(SKIN:GetVariable('SETTINGSPATH') .. 'TornStatus.tests.txt', 'w')
    if file then
        file:write(table.concat(lines, '\n') .. '\n')
        file:close()
    end
    SKIN:Bang('!SetVariable', 'UnitResult', summary)
    return 0
end
