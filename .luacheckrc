std = "lua51"
max_line_length = false
exclude_files = { "@Resources/Lua/json.lua" }
read_globals = { "SKIN" }
-- Entry points that Rainmeter calls by name (Update, Initialize and !CommandMeasure).
globals = {
    "Initialize", "Update", "OnFetchError", "Click", "ShowTip", "HideTip",
    "SetOption", "ApplyTheme", "TogglePlaneMove", "Show", "Keep", "Hide", "Scenario", "Toggle",
}
