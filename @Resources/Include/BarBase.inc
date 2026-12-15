; ============================================================
;  TornStatus - shared status bar frame (BarBase.inc)
;  Window options, variables and API measures of every real bar.
; ============================================================

[Rainmeter]
Update=1000
Group=TornStatus
BackgroundMode=2
SolidColor=0,0,0,1
SkinWidth=#Width#
SkinHeight=#BarHeight#
ContextTitle=Open Settings
ContextAction=[!ActivateConfig "TornStatus\Settings" "Settings.ini"]
ContextTitle2=Toggle Overview Popup
ContextAction2=[!ToggleConfig "TornStatus\Popups\Overview" "Overview.ini"]
ContextTitle3=Refresh Torn Data
ContextAction3=[!CommandMeasure MeasureTornAPI "Update"]

[Variables]
; Defaults for settings files older than these options
CashShowAbove=1000000
BarMarginLeft=1
NotifyReminders=1
AbroadAlertMinutes=5
CashAlertAbove=20000000
@IncludeUserVars=#@#UserVariables.inc
@IncludeTheme=#@#Themes\#ThemeMode#.inc
@IncludeSysVars=#@#SystemVariables.inc
@IncludeRuntimeVars=#@#Include\TornVars.inc
@IncludeAPI=#@#Include\TornAPI.inc
