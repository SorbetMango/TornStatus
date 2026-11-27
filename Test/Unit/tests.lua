-- ============================================================
--  TornStatus - unit tests for TornCore
--  Plain lua5.1:  lua Test/Unit/tests.lua   (from the repository root)
--  Rainmeter:     load the TornStatus\Test\Unit config
--  Keep this file ASCII.
-- ============================================================

local function run(paths, log)
    local json = dofile(paths.lua .. 'json.lua')
    local core = dofile(paths.lua .. 'TornCore.lua')
    local themes = dofile(paths.lua .. 'TornThemes.lua')
    local links = dofile(paths.lua .. 'TornLinks.lua')

    local passed, failures = 0, {}
    local NOW = 1800000000

    local function test(name, fn)
        local ok, err = pcall(fn)
        if ok then
            passed = passed + 1
        else
            failures[#failures + 1] = name
            log('FAIL ' .. name .. ': ' .. tostring(err))
        end
    end

    local function eq(actual, expected)
        if actual ~= expected then
            error('expected [' .. tostring(expected) .. '] got [' .. tostring(actual) .. ']', 2)
        end
    end

    local function fixture(name)
        local file = assert(io.open(paths.fixtures .. name, 'r'))
        local raw = file:read('*a')
        file:close()
        return json.decode(raw)
    end

    local function opts(theme, extra)
        local o = { palette = themes.palette(theme or 'Dark'), clock = NOW }
        for k, v in pairs(extra or {}) do o[k] = v end
        return o
    end

    local function stateWith(patch)
        local user = fixture('user.json')
        if patch then patch(user) end
        local s = core.newState()
        core.applyUser(s, user, NOW)
        return s
    end

    local function title(s, offset, o)
        local vars = core.view(s, NOW + (offset or 0), o or opts())
        return vars.StatusTitleText, vars
    end

    -- Formatting ------------------------------------------------
    test('formatNumber groups thousands', function()
        eq(core.formatNumber(1132775), '1,132,775')
        eq(core.formatNumber(0), '0')
        eq(core.formatNumber(999), '999')
        eq(core.formatNumber(-1500), '-1,500')
    end)
    test('formatNumber never uses scientific notation', function()
        eq(core.formatNumber(123456789012345678), '123,456,789,012,345,680')
    end)
    test('formatHMS', function()
        eq(core.formatHMS(0), '00:00:00')
        eq(core.formatHMS(3661), '01:01:01')
        eq(core.formatHMS(90170), '25:02:50')
    end)
    test('formatDHMS', function()
        eq(core.formatDHMS(59), '00:59')
        eq(core.formatDHMS(3661), '01:01:01')
        eq(core.formatDHMS(90061), '1d 01h 01m')
    end)
    test('formatAgo', function()
        eq(core.formatAgo(45), '45s')
        eq(core.formatAgo(3840), '1h 4m')
    end)

    -- Status line -----------------------------------------------
    test('okay in Torn City', function()
        eq(title(stateWith()), 'Okay // TORN CITY')
    end)
    test('abroad is not labelled okay', function()
        local s = stateWith(function(u) u.status = { state = 'Abroad', description = 'In China', ['until'] = 0 } end)
        eq(title(s), 'Abroad // CHINA')
    end)
    test('other states keep their own name', function()
        local s = stateWith(function(u) u.status = { state = 'Federal', description = 'In federal jail for 3 days', ['until'] = 0 } end)
        eq(title(s), 'Federal // FEDERAL JAIL FOR 3 DAYS')
    end)
    test('hospital counts down from local clock', function()
        local s = stateWith(function(u)
            u.status = { state = 'Hospital', description = 'In hospital for 2 mins', ['until'] = u.server_time + 120 }
        end)
        eq(title(s), '+ In hospital for 00:02:00')
        eq(title(s, 20), '+ In hospital for 00:01:40')
    end)
    test('expired hospital never shows okay or stale description', function()
        local s = stateWith(function(u)
            u.status = { state = 'Hospital', description = 'In hospital for 2 mins', ['until'] = u.server_time + 120 }
        end)
        title(s)
        eq(title(s, 125), 'Leaving hospital...')
    end)
    test('expired jail never shows okay', function()
        local s = stateWith(function(u)
            u.status = { state = 'Jail', description = 'In jail for 1 min', ['until'] = u.server_time + 60 }
        end)
        title(s)
        eq(title(s, 61), 'Leaving jail...')
    end)
    test('landed but not synced shows landing', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'China', time_left = 30, timestamp = NOW + 30, departed = NOW - 970 }
            u.status = { state = 'Traveling', description = 'Traveling from Torn to China', ['until'] = 0 }
        end)
        eq(string.sub(title(s), 1, 20), 'Traveling to China  ')
        eq(title(s, 31), 'Landing...')
    end)

    -- Travel ----------------------------------------------------
    test('travel shows contrail and plane, not the fill', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'China', time_left = 500, timestamp = NOW + 500, departed = NOW - 500 }
        end)
        local _, vars = title(s)
        eq(vars.HideTravelTrail, '0')
        eq(vars.HideTravelIcon, '0')
        eq(vars.HideProgress, '1')
        eq(vars.TravelPct, 50)
        eq(vars.TravelIsReturning, 0)
    end)
    test('plane keeps the theme color until three minutes before landing', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'China', time_left = 181, timestamp = NOW + 181, departed = NOW - 500 }
        end)
        local _, vars = title(s)
        eq(vars.TravelColor, themes.palette('Dark').travel)
    end)
    test('plane alternates white and red close to landing', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'China', time_left = 180, timestamp = NOW + 180, departed = NOW - 500 }
        end)
        local _, first = title(s)
        local _, second = title(s, 1)
        local _, third = title(s, 2)
        eq(first.TravelColor, '255,255,255,255')
        eq(second.TravelColor, '239,68,68,255')
        eq(third.TravelColor, '255,255,255,255')
    end)
    test('plane widget blinks close to landing', function()
        local pal = themes.palette('Dark')
        local travel = { destination = 'China', timestamp = NOW + 120, departed = NOW - 500 }
        eq(core.planeView({ travel = travel }, NOW, pal).TravelColor, '255,255,255,255')
        eq(core.planeView({ travel = travel }, NOW + 1, pal).TravelColor, '239,68,68,255')
        travel.timestamp = NOW + 181
        eq(core.planeView({ travel = travel }, NOW, pal).TravelColor, pal.travel)
    end)
    test('landing chime fires once, 30 seconds before landing', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'China', time_left = 80, timestamp = NOW + 80, departed = NOW - 500 }
        end)
        local function approach(offset)
            local _, info = core.view(s, NOW + offset, opts())
            return info.approach
        end
        eq(approach(0), false)
        eq(approach(49), false)
        eq(approach(50), true)
        eq(approach(51), false)
        eq(approach(100), false)
    end)
    test('no announcement when the bar starts inside the window or for short flights', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'China', time_left = 20, timestamp = NOW + 20, departed = NOW - 500 }
        end)
        local _, first = core.view(s, NOW, opts())
        local _, second = core.view(s, NOW + 1, opts())
        eq(first.approach, false)
        eq(second.approach, false)
    end)
    test('trail can be switched off, plane stays', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'China', time_left = 500, timestamp = NOW + 500, departed = NOW - 500 }
        end)
        local _, vars = title(s, 0, opts('Dark', { hideTrail = true }))
        eq(vars.HideTravelTrail, '1')
        eq(vars.HideTravelIcon, '0')
    end)
    test('the plane widget takes the plane and the contrail off the bar', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'China', time_left = 500, timestamp = NOW + 500, departed = NOW - 500 }
        end)
        local _, vars = title(s, 0, opts('Dark', { hidePlane = true }))
        eq(vars.HideTravelIcon, '1')
        eq(vars.HideTravelTrail, '1')
    end)
    test('return trip flips direction', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'Torn', time_left = 500, timestamp = NOW + 500, departed = NOW - 500 }
        end)
        local _, vars = title(s)
        eq(vars.TravelIsReturning, 1)
    end)
    test('compact title drops the ETA', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'China', time_left = 500, timestamp = NOW + 500, departed = NOW - 500 }
        end)
        eq(title(s, 0, opts('Dark', { compact = true })), 'To China  00:08:20')
    end)
    test('compact countdown titles are short', function()
        local s = stateWith(function(u)
            u.status = { state = 'Hospital', description = 'x', ['until'] = u.server_time + 120 }
        end)
        eq(title(s, 0, opts('Dark', { compact = true })), '+ Hospital 00:02:00')
    end)
    test('compact bar moves war and chain to the tooltip', function()
        local s = stateWith()
        core.applyFaction(s, fixture('faction.json'), NOW)
        local _, vars = title(s, 0, opts('Dark', { compact = true }))
        eq(vars.RwIcon, '')
        eq(vars.RwText, '')
        eq(vars.ChainIcon, '')
        eq(vars.ChainText, '')
        eq(vars.TravelTooltip, 'Travel#CRLF#Ranked war vs Enemy Faction#CRLF#Faction chain#CRLF#Breaks in 03:20')
    end)
    test('travel tooltip is filled in', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'China', time_left = 500, timestamp = NOW + 500, departed = NOW - 500 }
        end)
        local _, vars = title(s)
        eq(string.sub(vars.TravelTooltip, 1, 18), 'Traveling to China')
    end)
    test('hospital uses the fill, not the contrail', function()
        local s = stateWith(function(u)
            u.status = { state = 'Hospital', description = 'x', ['until'] = u.server_time + 100 }
        end)
        local _, vars = title(s)
        eq(vars.HideProgress, '0')
        eq(vars.HideTravelTrail, '1')
        eq(vars.HideTravelIcon, '1')
        eq(vars.ProgressPct, 100)
        eq(vars.ProgressColor, themes.palette('Dark').hospital)
    end)

    -- Errors ----------------------------------------------------
    test('API error stays visible after data was received', function()
        local s = stateWith()
        title(s)
        eq(core.applyUser(s, { error = { code = 2, error = 'Incorrect key' } }, NOW + 30), false)
        eq(title(s, 31), 'API ERROR: Incorrect key')
        eq(title(s, 90), 'API ERROR: Incorrect key')
    end)
    test('next good payload clears the API error', function()
        local s = stateWith()
        core.applyUser(s, { error = { code = 5, error = 'Too many requests' } }, NOW)
        core.applyUser(s, fixture('user.json'), NOW)
        eq(title(s), 'Okay // TORN CITY')
    end)
    test('error before any data is shown', function()
        local s = core.newState()
        core.applyUser(s, { error = { code = 2, error = 'Incorrect key' } }, NOW)
        eq(title(s), 'API ERROR: Incorrect key')
    end)
    test('missing key asks for setup', function()
        local s = core.newState()
        s.noKey = true
        eq(title(s), 'No API key - right-click > Open Settings')
    end)
    test('offline before any data is shown', function()
        local s = core.newState()
        s.offline = true
        eq(title(s), 'Offline - retrying...')
    end)
    test('offline with data keeps status and flags the sync icon', function()
        local s = stateWith()
        s.offline = true
        local text, vars = title(s, 10)
        eq(text, 'Okay // TORN CITY')
        eq(vars.SyncIconColor, themes.palette('Dark').syncWarn)
        eq(string.sub(vars.SyncTooltip, 1, 16), 'Connection error')
    end)
    test('faction error leaves the status line alone', function()
        local s = stateWith()
        eq(core.applyFaction(s, { error = { code = 6, error = 'Incorrect ID-entity relation' } }, NOW), false)
        eq(title(s), 'Okay // TORN CITY')
    end)

    -- Sync ------------------------------------------------------
    test('sync warning has margin over the polling interval', function()
        local s = stateWith()
        local pal = themes.palette('Dark')
        local _, fresh = title(s, 31)
        eq(fresh.SyncIconColor, pal.syncOk)
        local _, stale = title(s, 91)
        eq(stale.SyncIconColor, pal.syncWarn)
    end)

    -- Ranked war and chain ---------------------------------------
    local function warState(offset)
        local s = stateWith()
        local faction = fixture('faction.json')
        if offset then faction.wars.ranked.start = NOW + offset end
        core.applyFaction(s, faction, NOW)
        return s
    end
    test('war icon is an escaped Rainmeter character reference', function()
        local _, vars = title(warState())
        eq(vars.RwIcon, '[\\x2694]')
        eq(vars.RwText, '13,400 vs 15,200')
    end)
    test('war tooltip names the opponent', function()
        local _, vars = title(warState())
        eq(vars.RwTooltip, 'Ranked war vs Enemy Faction')
    end)
    test('upcoming war counts down', function()
        local _, vars = title(warState(3600))
        eq(vars.RwIcon, '[\\x2694]')
        eq(vars.RwText, '01:00:00')
    end)
    test('far future war stays hidden', function()
        local _, vars = title(warState(300000))
        eq(vars.RwIcon, '')
        eq(vars.RwText, '')
    end)
    test('no war hides the text and restores the item link', function()
        local s = stateWith()
        core.applyFaction(s, { wars = { ranked = nil } }, NOW)
        local _, vars = title(s)
        eq(vars.RwText, '')
        eq(vars.DrugLink, 'item')
    end)
    test('finished war is hidden', function()
        local s = stateWith()
        local faction = fixture('faction.json')
        faction.wars.ranked['end'] = NOW - 10
        core.applyFaction(s, faction, NOW)
        local _, vars = title(s)
        eq(vars.RwText, '')
    end)
    test('chain counts down locally', function()
        local s = warState()
        local _, vars = title(s, 50)
        eq(vars.ChainIcon, '[\\x26D3]')
        eq(vars.ChainText, '120/250 02:30')
    end)
    test('chain turns urgent under a minute', function()
        local s = warState()
        local _, vars = title(s, 150)
        eq(vars.ChainColor, themes.palette('Dark').error)
    end)
    test('expired chain disappears', function()
        local s = warState()
        local _, vars = title(s, 201)
        eq(vars.ChainIcon, '')
        eq(vars.ChainText, '')
    end)
    test('live war asks for fast faction polling', function()
        local _, info = core.view(warState(), NOW, opts())
        eq(info.factionFast, true)
    end)
    test('quiet faction stays on the slow poll', function()
        local _, info = core.view(stateWith(), NOW, opts())
        eq(info.factionFast, false)
    end)

    -- Stats and cooldowns ----------------------------------------
    test('stat tooltip', function()
        local _, vars = title(stateWith())
        eq(vars.EnergyTooltip, '120 / 150#CRLF#Full in 30m')
    end)
    test('cooldown ready says Ready', function()
        local s = stateWith(function(u) u.cooldowns.drug = 0 end)
        local _, vars = title(s)
        eq(vars.DrugTooltip, 'Drug: Ready')
        eq(vars.DrugStatusColor, themes.palette('Dark').drugReady)
    end)
    local function cooldownColor(key, prefix, left)
        local s = stateWith(function(u)
            u.cooldowns = { drug = 90000, booster = 90000, medical = 90000 }
            u.cooldowns[key] = left
        end)
        local _, vars = title(s)
        return vars[prefix .. 'StatusColor']
    end
    test('drug icon glows halfway only in the last hour and fully when ready', function()
        local pal = themes.palette('Dark')
        local function color(left) return cooldownColor('drug', 'Drug', left) end
        eq(color(40000), pal.idle)
        eq(color(14757), pal.idle)
        eq(color(3600), pal.idle)
        eq(color(3599), pal.drugMid)
        eq(color(1), pal.drugMid)
        eq(color(0), pal.drugReady)
    end)
    test('booster and medical keep glowing from half way, since they can be used meanwhile', function()
        local pal = themes.palette('Dark')
        eq(cooldownColor('booster', 'Boost', 80000), pal.idle)
        eq(cooldownColor('booster', 'Boost', 43199), pal.boostMid)
        eq(cooldownColor('booster', 'Boost', 11555), pal.boostMid)
        eq(cooldownColor('booster', 'Boost', 0), pal.boostReady)
        eq(cooldownColor('medical', 'Med', 20000), pal.idle)
        eq(cooldownColor('medical', 'Med', 10799), pal.medMid)
        eq(cooldownColor('medical', 'Med', 8228), pal.medMid)
        eq(cooldownColor('medical', 'Med', 0), pal.medReady)
    end)
    test('running cooldown shows the time left in the tooltip', function()
        local _, vars = title(stateWith())
        eq(vars.DrugTooltip, 'Drug CD#CRLF#02:45:10')
    end)

    -- Themes ----------------------------------------------------
    test('MonoWhite is monochrome everywhere', function()
        local s = stateWith(function(u)
            u.energy.current = u.energy.maximum
            u.nerve.current = u.nerve.maximum
            u.cooldowns = { drug = 0, medical = 0, booster = 0 }
            u.notifications = { messages = 1, events = 1 }
        end)
        local _, vars = title(s, 0, opts('MonoWhite'))
        local white = '255,255,255,255'
        for _, key in ipairs({ 'EnergyStatusColor', 'NerveStatusColor', 'DrugStatusColor', 'BoostStatusColor',
                'MedStatusColor', 'MessagesColor', 'EventsCircleColor', 'StatusTitleColor' }) do
            eq(vars[key], white)
        end
    end)
    test('theme names normalize', function()
        eq(themes.normalize('MonoWhite'), 'monowhite')
        eq(themes.normalize('Mono'), 'mono')
        eq(themes.normalize('LIGHT'), 'light')
        eq(themes.normalize(nil), 'dark')
        eq(themes.normalize('nonsense'), 'dark')
    end)
    test('every palette defines every color', function()
        for name, palette in pairs(themes.palettes) do
            for key in pairs(themes.palettes.dark) do
                if palette[key] == nil then error(name .. ' misses ' .. key) end
            end
        end
    end)
    test('every theme file defines every variable', function()
        local function keys(name)
            local file = assert(io.open(paths.lua .. '../Themes/' .. name .. '.inc', 'r'))
            local found = {}
            for line in file:lines() do
                local key = string.match(line, '^(%w+)=')
                if key then found[key] = true end
            end
            file:close()
            return found
        end
        local dark = keys('Dark')
        for _, name in ipairs(themes.names) do
            local own = keys(name)
            for key in pairs(dark) do
                if not own[key] then error(name .. ' misses ' .. key) end
            end
            eq(themes.normalize(name), string.lower(name))
        end
    end)

    -- Notifications ----------------------------------------------
    local function eventsAt(s, offset)
        local _, info = core.view(s, NOW + offset, opts())
        return info
    end
    test('no notifications on the first view', function()
        local s = stateWith(function(u) u.cooldowns.drug = 0 end)
        eq(#eventsAt(s, 0).events, 0)
    end)
    test('cooldown end notifies once', function()
        local s = stateWith(function(u) u.cooldowns.drug = 10 end)
        eq(#eventsAt(s, 0).events, 0)
        eq(eventsAt(s, 11).events[1], 'Drug cooldown is over')
        eq(#eventsAt(s, 12).events, 0)
    end)
    test('landing notifies and schedules a resync', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'China', time_left = 10, timestamp = NOW + 10, departed = NOW - 990 }
        end)
        eventsAt(s, 0)
        local info = eventsAt(s, 11)
        eq(info.events[1], 'Landed in China')
        eq(info.forceSync, false)
        eq(eventsAt(s, 14).forceSync, true)
        eq(eventsAt(s, 15).forceSync, false)
    end)
    test('coming home has its own message', function()
        local s = stateWith(function(u)
            u.travel = { destination = 'Torn', time_left = 10, timestamp = NOW + 10, departed = NOW - 990 }
        end)
        eventsAt(s, 0)
        eq(eventsAt(s, 11).events[1], 'Back in Torn City')
    end)

    -- Reminders -------------------------------------------------
    local function remindersAt(s, offset, o)
        local _, info = core.view(s, NOW + offset, o or opts('Dark', { abroadAfter = 300, cashAbove = 20000000 }))
        return info.reminders
    end
    test('abroad reminder after five minutes, then every five minutes', function()
        local s = stateWith(function(u) u.status = { state = 'Abroad', description = 'In China', ['until'] = 0 } end)
        eq(#remindersAt(s, 0), 0)
        eq(#remindersAt(s, 299), 0)
        eq(remindersAt(s, 300)[1], 'Still in China after 5m')
        eq(#remindersAt(s, 301), 0)
        eq(remindersAt(s, 600)[1], 'Still in China after 10m')
    end)
    test('abroad reminder is off at 0 and stops when flying home', function()
        local s = stateWith(function(u) u.status = { state = 'Abroad', description = 'In China', ['until'] = 0 } end)
        eq(#remindersAt(s, 0, opts('Dark', { abroadAfter = 0 })), 0)
        eq(#remindersAt(s, 400, opts('Dark', { abroadAfter = 0 })), 0)
        local flying = stateWith(function(u)
            u.status = { state = 'Traveling', description = 'Returning to Torn from China', ['until'] = 0 }
            u.travel = { destination = 'Torn', time_left = 900, timestamp = NOW + 900, departed = NOW - 100 }
        end)
        eq(#remindersAt(flying, 0), 0)
        eq(#remindersAt(flying, 400), 0)
    end)
    test('cash reminder in Torn above the limit, repeating', function()
        local s = stateWith(function(u) u.money_onhand = 25000000 end)
        eq(remindersAt(s, 0)[1], '$25,000,000 on hand in Torn')
        eq(#remindersAt(s, 1), 0)
        eq(#remindersAt(s, 299), 0)
        eq(#remindersAt(s, 300), 1)
    end)
    test('no cash reminder below the limit, abroad or in flight', function()
        local poor = stateWith(function(u) u.money_onhand = 20000000 end)
        eq(#remindersAt(poor, 0), 0)
        local abroad = stateWith(function(u)
            u.money_onhand = 25000000
            u.status = { state = 'Abroad', description = 'In China', ['until'] = 0 }
        end)
        eq(#remindersAt(abroad, 0, opts('Dark', { cashAbove = 20000000 })), 0)
        local flying = stateWith(function(u)
            u.money_onhand = 25000000
            u.status = { state = 'Traveling', description = 'Traveling to China', ['until'] = 0 }
            u.travel = { destination = 'China', time_left = 900, timestamp = NOW + 900, departed = NOW - 100 }
        end)
        eq(#remindersAt(flying, 0), 0)
        -- Off at 0
        local rich = stateWith(function(u) u.money_onhand = 25000000 end)
        eq(#remindersAt(rich, 0, opts('Dark', { cashAbove = 0 })), 0)
    end)

    -- Plane widget ----------------------------------------------
    test('plane widget tracks progress from absolute times', function()
        local pal = themes.palette('Dark')
        local vars = core.planeView({ travel = { destination = 'China', timestamp = NOW + 500, departed = NOW - 500 } }, NOW, pal)
        eq(vars.HideTravelIcon, '0')
        eq(vars.TravelPct, 50)
        eq(vars.TravelIsReturning, 0)
        eq(vars.TravelColor, pal.travel)
        eq(string.sub(vars.TravelTooltip, 1, 43), 'Traveling to China#CRLF#00:08:20 left, ETA ')
        eq(vars.HideTravelTrail, '0')
        eq(vars.TrailColorEnd, '209,180,74,255')
    end)
    test('plane widget draws the contrail unless it is switched off', function()
        local travel = { destination = 'China', timestamp = NOW + 500, departed = NOW - 500 }
        eq(core.planeView({ travel = travel }, NOW, themes.palette('Dark'), true).HideTravelTrail, '1')
        eq(core.planeView({}, NOW, themes.palette('Dark')).HideTravelTrail, '1')
    end)
    test('plane widget flies back on the way home', function()
        local vars = core.planeView({ travel = { destination = 'Torn', timestamp = NOW + 500, departed = NOW - 500 } }, NOW, themes.palette('Dark'))
        eq(vars.TravelIsReturning, 1)
    end)
    test('plane widget hides after landing and without data', function()
        local pal = themes.palette('Dark')
        eq(core.planeView({ travel = { destination = 'China', timestamp = NOW - 1, departed = NOW - 500 } }, NOW, pal).HideTravelIcon, '1')
        eq(core.planeView({}, NOW, pal).HideTravelIcon, '1')
    end)

    -- Popup -----------------------------------------------------
    test('popup view reads the real JSON key order', function()
        local vars = core.popupView(fixture('user.json'), NOW + 5)
        eq(vars.PopupName, 'Test_Player (Lv. 42)')
        eq(vars.PopupStatus, 'Status: Okay')
        eq(vars.PopupEnergy, '120 / 150')
        eq(vars.PopupNerve, '30 / 45')
        eq(vars.PopupNotice, 'Local cache, no API calls. Updated 5s ago.')
    end)
    test('popup view survives missing sections', function()
        local vars = core.popupView({}, NOW)
        eq(vars.PopupName, '? (Lv. ?)')
        eq(vars.PopupEnergy, '0 / 0')
    end)

    -- Links -----------------------------------------------------
    test('links open in the default browser without an app id', function()
        eq(links.command('gym', { appId = '' }), '["https://www.torn.com/gym.php"]')
        eq(links.command('gym', {}), '["https://www.torn.com/gym.php"]')
        eq(links.command('gym', { appId = '   ' }), '["https://www.torn.com/gym.php"]')
    end)
    test('links open in the Chrome app when an id is set', function()
        local command = links.command('events', { appId = 'abc123', exe = 'C:\\chrome_proxy.exe' })
        eq(command, '["C:\\chrome_proxy.exe" --profile-directory=Default --app-id=abc123'
            .. ' --app-launch-url-for-shortcuts-menu-item=https://www.torn.com/events.php]')
    end)
    test('links keep page fragments and accept a profile and plain paths', function()
        eq(links.url('armory'), 'https://www.torn.com/factions.php?step=your#/tab=armory')
        eq(links.url('robots.txt'), 'https://www.torn.com/robots.txt')
        local command = links.command('travel', { appId = 'x', exe = 'e.exe', profile = 'Profile 1' })
        eq(string.find(command, '"--profile-directory=Profile 1" --app-id=x', 1, true) ~= nil, true)
    end)
    test('the Chrome proxy is searched in the user profile first', function()
        local env = function(name) return ({ LOCALAPPDATA = 'C:\\L', PROGRAMFILES = 'C:\\P' })[name] end
        local both = function() return true end
        local onlyProgramFiles = function(path) return string.sub(path, 1, 4) == 'C:\\P' end
        eq(links.findExe(both, env), 'C:\\L\\Google\\Chrome\\Application\\chrome_proxy.exe')
        eq(links.findExe(onlyProgramFiles, env), 'C:\\P\\Google\\Chrome\\Application\\chrome_proxy.exe')
        eq(links.findExe(function() return false end, env), nil)
    end)
    test('every bar meter has a tooltip, and its page exists', function()
        for meter, entry in pairs(links.meters) do
            if not entry.tip then error(meter .. ' has no tooltip') end
            local page = links.meterPage(meter, function() return 'item' end)
            if entry.link and not links.pages[page] then error(meter .. ' opens ' .. tostring(page)) end
        end
        eq(links.meterPage('MeterStatusDrugIcon', function(name) return name == 'DrugLink' and 'armory' or nil end), 'armory')
        eq(links.meterPage('MeterSyncIcon', function() end), nil)
        eq(links.meterPage('Nothing', function() end), nil)
    end)
    test('links fall back to the browser when Chrome cannot be found', function()
        local opts = { appId = 'abc', exists = function() return false end, env = function() return nil end }
        eq(links.command('gym', opts), '["https://www.torn.com/gym.php"]')
    end)

    return passed, failures
end

-- Standalone run: "lua Test/Unit/tests.lua" from the repository root.
if arg then
    local paths = { lua = '@Resources/Lua/', fixtures = 'Test/fixtures/' }
    local passed, failures = run(paths, print)
    print(passed .. ' passed, ' .. #failures .. ' failed')
    os.exit(#failures == 0 and 0 or 1)
end

return run
