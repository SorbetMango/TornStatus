[Variables]
; ============================================================
;  TornStatus - System Variables (SystemVariables.inc)
;  Internal skin constants. ALWAYS overwritten by a .rmskin update.
; ============================================================

SkinVersion=0.3.0
UpdateURL=https://raw.githubusercontent.com/SorbetMango/TornStatus/main/version.txt
ReleasesURL=https://github.com/SorbetMango/TornStatus/releases

; Written by the status bars, read by the popups. Kept outside the skin folder
; so frequent writes never hit a cloud-synced Documents directory.
UserCacheFile=#SETTINGSPATH#TornStatus.user.json

; FontFace takes exactly one family name, fallback lists are not supported
FontMono=Consolas
FontSans=Segoe UI

; Popup accent colors
ColorEnergy=124,179,66,255
ColorNerve=208,101,66,255
ColorLife=108,153,214,255
ColorHappy=209,180,74,255
