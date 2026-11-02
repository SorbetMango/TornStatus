; ============================================================
;  TornStatus - look of the dialog windows (DialogStyles.inc)
;  Solid colors: never affected by the BgAlpha of the widgets.
; ============================================================

[Variables]
DlgBg=20,22,28,252
DlgBorder=255,255,255,30
DlgLine=255,255,255,20
DlgText=240,245,255,255
DlgTextDim=148,163,184,255
DlgLabel=100,116,139,255
DlgBtnBg=36,40,48,255
DlgBtnBorder=255,255,255,25
DlgBtnActiveBg=34,197,94,35
DlgBtnActiveBorder=34,197,94,150
DlgBtnActiveText=74,222,128,255
DlgBtnOffBg=239,68,68,30
DlgBtnOffBorder=239,68,68,120
DlgBtnOffText=248,113,113,255

[StyleSection]
X=20
FontFace=#FontSans#
FontSize=9
StringStyle=Bold
FontColor=#DlgLabel#
AntiAlias=1

[StyleRowLabel]
X=20
FontFace=#FontSans#
FontSize=9
FontColor=#DlgText#
AntiAlias=1

[StyleSeparator]
X=15
Shape=Line 0,0,320,0 | StrokeWidth 1 | Stroke Color #DlgLine#

; A button is a Shape plus a label on top. The label has no mouse action, so
; clicks fall through to the Shape. Look can be replaced with !SetOption.
[StyleBtn]
Look=Fill Color #DlgBtnBg# | StrokeWidth 1 | Stroke Color #DlgBtnBorder#
DynamicVariables=1

[StyleBtnOn]
Look=Fill Color #DlgBtnActiveBg# | StrokeWidth 1 | Stroke Color #DlgBtnActiveBorder#

[StyleBtnOff]
Look=Fill Color #DlgBtnOffBg# | StrokeWidth 1 | Stroke Color #DlgBtnOffBorder#

[StyleBtnText]
StringAlign=Center
FontFace=#FontSans#
FontSize=9
StringStyle=Bold
FontColor=#DlgText#
AntiAlias=1
DynamicVariables=1

[StyleBtnTextOn]
FontColor=#DlgBtnActiveText#

[StyleBtnTextOff]
FontColor=#DlgBtnOffText#
