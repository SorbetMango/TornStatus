; ============================================================
;  TornStatus - Torn API measures (TornAPI.inc)
;  Rates are update cycles: with Update=1000 that means seconds.
;  The script speeds the faction poll up during a war or a chain.
; ============================================================

[MeasureTornAPI]
Measure=Plugin
Plugin=WebParser
Url=https://api.torn.com/user/?selections=bars,travel,cooldowns,profile,money,notifications,icons&comment=TornStatus&key=#APIKey#
RegExp=(?siU)^(.*)$
StringIndex=1
UpdateRate=30
OnConnectErrorAction=[!CommandMeasure MeasureLuaParser "OnFetchError()"]
OnRegExpErrorAction=[!CommandMeasure MeasureLuaParser "OnFetchError()"]

[MeasureFactionAPI]
Measure=Plugin
Plugin=WebParser
Url=https://api.torn.com/v2/faction/?selections=wars,chain&comment=TornStatus&key=#APIKey#
RegExp=(?siU)^(.*)$
StringIndex=1
UpdateRate=300

; The latest race, for the car that drives along the bar during a race. The
; script asks for it when the racing icon says you are racing.
[MeasureRaceAPI]
Measure=Plugin
Plugin=WebParser
Url=https://api.torn.com/v2/user/races?limit=1&sort=DESC&comment=TornStatus&key=#APIKey#
RegExp=(?siU)^(.*)$
StringIndex=1
UpdateRate=3600

[MeasureLuaParser]
Measure=Script
ScriptFile=#@#Lua\TornParser.lua
