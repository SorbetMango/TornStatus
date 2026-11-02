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
ScaleSmall=1.15
ScaleLarge=1.0

; Aktywny motyw: Dark | Light | Mono
ThemeMode=MonoWhite

; Kolory tla i tekstu (konfigurowane dynamicznie z poziomu okna Settings)
BgColor=15,17,21,#BgAlpha#
SurfaceCard=20,22,28,#BgAlpha#
SurfaceElevated=30,34,42,#BgAlpha#
SurfaceBorder=255,255,255,(#BgAlpha#*35/255)
Hairline=255,255,255,(#BgAlpha#*20/255)
TextWhite=255,255,255,255
TextDim=180,180,180,255
TextMuted=140,140,140,255

; Kolory akcentow i elementow w paskach
CashColor=255,255,255,255
TravelBarBgColor=255,255,255,30
RwEnemyColor=160,160,160,255
RwOurColor=255,255,255,255
