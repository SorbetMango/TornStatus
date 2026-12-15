; ============================================================
;  TornStatus - frame of the test bars (TestBase.inc)
;  Same variables and meters as a real bar, fixture data instead of the API.
; ============================================================

[Rainmeter]
Update=1000
BackgroundMode=2
SolidColor=0,0,0,1
SkinWidth=#Width#
SkinHeight=#BarHeight#
ContextTitle=Open Screenshot Studio
ContextAction=[!ActivateConfig "TornStatus\TestController" "TestController.ini"]
ContextTitle2=Close Test Bar
ContextAction2=[!DeactivateConfig]
OnRefreshAction=[!ActivateConfig "TornStatus\TestController" "TestController.ini"]

[Variables]
CashShowAbove=1000000
BarMarginLeft=1
@IncludeUserVars=#@#UserVariables.inc
@IncludeTheme=#@#Themes\#ThemeMode#.inc
@IncludeSysVars=#@#SystemVariables.inc
@IncludeRuntimeVars=#@#Include\TornVars.inc
LinkMeasure=MeasureMock

[MeasureMock]
Measure=Script
ScriptFile=#CURRENTPATH#TestBar.lua
