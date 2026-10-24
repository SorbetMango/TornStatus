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
ThemeMode=Mono

; Kolory tla i tekstu (konfigurowane dynamicznie z poziomu okna Settings)
BgColor=220,224,230,#BgAlpha#
SurfaceCard=232,235,240,#BgAlpha#
SurfaceElevated=220,224,230,#BgAlpha#
SurfaceBorder=0,0,0,(#BgAlpha#*35/255)
Hairline=0,0,0,(#BgAlpha#*20/255)
TextWhite=0,0,0,255
TextDim=100,100,100,255
TextMuted=160,160,160,255

; Kolory akcentow i elementow w paskach
CashColor=0,0,0,255
TravelBarBgColor=0,0,0,30
RwEnemyColor=128,128,128,255
RwOurColor=0,0,0,255
