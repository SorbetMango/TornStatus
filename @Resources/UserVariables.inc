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
ScaleSmall=1.0
ScalePlane=1.0

; Travel: contrail on/off; 0 in ShowBarPlane = the plane widget draws the plane and contrail
ShowTravelTrail=1
ShowBarPlane=1

; Plane widget: 1 = drag it up and down (it has no click-through then)
PlaneMove=0

; Bar: cash shows only above this much on hand (0 = always)
CashShowAbove=1000000
; Left margin of the bar: 1 = yes, 0 = none (for a bar flush with the left edge of the screen)
BarMarginLeft=1

; Plane look: a folder name in @Resources\Images (classic | torn)
PlaneStyle=torn

; Notifications when a timer ends: 1 = on, 0 = off
NotifyToast=1
NotifySound=0

; Chime 30 seconds before landing: 1 = on, 0 = off
NotifyChime=1

; Reminders, with a sound and a toast: 1 = on, 0 = off
; AbroadAlertMinutes: minutes abroad before the first reminder (then every 5 minutes, 0 = off)
; CashAlertAbove: cash on hand in Torn worth a reminder every 5 minutes (0 = off)
NotifyReminders=1
AbroadAlertMinutes=5
CashAlertAbove=20000000

; Open Torn links in an installed Chrome app instead of the default browser.
; Copy the id from the app's shortcut (--app-id=...). Leave empty for the default browser.
TornAppId=
; Browser that hosts the app: chrome_proxy.exe of Chrome, Helium or another Chromium browser.
; Empty: Chrome's is found automatically.
TornAppExe=

; Theme: Dark | Light | Mono | MonoWhite (colors in @Resources\Themes)
ThemeMode=Dark
