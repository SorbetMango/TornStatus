; ============================================================
;  TornStatus - update check (Updater.inc)
;  Used by the Settings window only, so bars never poll GitHub.
;  Expects MeterVersion to exist in the including skin.
; ============================================================

[MeasureCheckUpdate]
Measure=Plugin
Plugin=WebParser
Url=#UpdateURL#
; The empty alternative always matches, so an error page (a 404 while the repository
; is private) gives an empty version instead of a RegExp error in the log.
RegExp=(?si)^\s*(\d+\.\d+\.\d+|)
StringIndex=1
UpdateRate=3600
FinishAction=[!EnableMeasure MeasureCompareVersion][!UpdateMeasure MeasureCompareVersion]

[MeasureCompareVersion]
Measure=String
String=[MeasureCheckUpdate]
DynamicVariables=1
Disabled=1
IfMatch=^$|^#SkinVersion#$
IfNotMatchAction=[!SetOption MeterVersion Text "Update available: v[MeasureCheckUpdate]"][!SetOption MeterVersion FontColor "#DlgBtnActiveText#"][!SetOption MeterVersion LeftMouseUpAction """["#ReleasesURL#"]"""][!UpdateMeter MeterVersion][!Redraw]
