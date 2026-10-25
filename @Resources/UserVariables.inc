[Variables]
; ============================================================
;  TornStatus — User Variables (UserVariables.inc)
;  Ten plik zawiera wylacznie ustawienia konfigurowane przez uzytkownika.
;  Jest chroniony przed nadpisaniem podczas aktualizacji pakietu .rmskin.
; ============================================================

; Klucz Torn API (wymagane uprawnienia: Public/Minimal)
APIKey=Jxh9H8O94M9Y5X2F

; Przezroczystosc tla (0 = calkowicie przezroczyste, 255 = pelny kolor)
BgAlpha=0

; Skala interfejsu (UI Scale): 1.0 = 100%, 1.15 = 115%, 1.25 = 125%, 1.35 = 135%, 1.5 = 150%
; Powieksza czcionki, ikony i odstepy z zachowaniem proporcji (idealne pod ekrany laptopow 13-14 cali)
ScaleMedium=1.0
ScaleSmall=1.0
ScaleLarge=1.0

; Aktywny motyw: Dark | Light | Mono
ThemeMode=Dark

; Kolory tla i tekstu (konfigurowane dynamicznie z poziomu okna Settings)
BgColor=9,10,12,#BgAlpha#
SurfaceCard=19,20,24,#BgAlpha#
SurfaceElevated=24,26,31,#BgAlpha#
SurfaceBorder=255,255,255,(#BgAlpha#*20/255)
Hairline=255,255,255,(#BgAlpha#*10/255)
TextWhite=240,245,255,255
TextDim=100,116,139,255
TextMuted=71,85,105,255

; Kolory akcentow i elementow w paskach
CashColor=124,179,66,255
TravelBarBgColor=255,255,255,10
RwEnemyColor=239,68,68,255
RwOurColor=74,222,128,255
