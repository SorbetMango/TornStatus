[Variables]
; ============================================================
;  TornStatus - User Variables (UserVariables.inc)
;  Only user preferences live here. Values are preserved by .rmskin updates.
;  Never commit a real key: see "Development" in README.md.
; ============================================================

; Torn API key (Limited access or higher: the money selection requires it)
APIKey=

; Background opacity (0 = fully transparent, 255 = solid)
BgAlpha=192

; UI scale per bar: 1.0 = 100%, 1.15, 1.25, 1.35, 1.5
ScaleAuto=1.0
ScaleMedium=1.0
ScaleSmall=1.0
ScaleLarge=1.0
ScalePlane=1.0

; Travel: contrail on the bars, plane on the bars (off while the plane widget is used)
ShowTravelTrail=1
ShowBarPlane=1

; Plane widget: 1 = drag it up and down (it has no click-through then)
PlaneMove=0

; Plane above the text, for a bar on the bottom edge of the screen: 1 = up, 0 = down
PlaneUp=0

; Plane look: a folder name in @Resources\Images (classic | torn)
PlaneStyle=torn

; Notifications when a timer ends: 1 = on, 0 = off
NotifyToast=1
NotifySound=0

; Captain's announcement three minutes before landing: 1 = on, 0 = off
NotifyCaptain=1

; Open Torn links in an installed Chrome app instead of the default browser.
; Copy the id from the app's shortcut (--app-id=...). Leave empty for the default browser.
TornAppId=

; Active theme: Dark | Light | Mono | MonoWhite
ThemeMode=Dark

; Theme colors, written by the Settings window
BgColor=9,10,12,#BgAlpha#
SurfaceCard=19,20,24,#BgAlpha#
SurfaceElevated=24,26,31,#BgAlpha#
SurfaceBorder=255,255,255,(#BgAlpha#*20/255)
Hairline=255,255,255,(#BgAlpha#*10/255)
TextWhite=240,245,255,255
TextDim=100,116,139,255
TextMuted=71,85,105,255
CashColor=124,179,66,255
TravelBarBgColor=255,255,255,10
RwEnemyColor=239,68,68,255
RwOurColor=74,222,128,255
