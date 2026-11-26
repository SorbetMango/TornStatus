; ============================================================
;  TornStatus - meters shared by all bars (BarCommon.inc)
;  Needs Width, Scale and the X* layout variables from BarIcons.
;  UTF-16 LE: this file contains emoji.
; ============================================================

[Variables]
; PlaneUp=1 (UserVariables.inc): the plane flies above the text, for a bar on the
; bottom edge of the screen. TextY moves every text and icon meter down.
BarPlaneUp=#PlaneUp#
TextY=(#PlaneUp# = 1 ? Round(18 * #Scale#) : 0)
@IncludeRoute=#@#Include\PlaneRoute.inc
; Left row: text shares a bottom edge so different sizes keep one baseline.
; Emoji use another font with taller lines, so they get meters of their own.
RowBottom=(Round(17 * #Scale#) + #TextY#)
RowMiddle=(Round(10 * #Scale#) + #TextY#)

; Tooltip and link of a meter: TornLinks.meters maps the meter's name to both.
; A meter's own action (the sync icon's click) replaces the one from the style.
[StyleLink]
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Click('#CURRENTSECTION#')"]

[StyleIcon]
Y=(Round(2 * #Scale#) + #TextY#)
StringAlign=Center
FontFace=Segoe UI Emoji
FontSize=(Round(9 * #Scale#))
AntiAlias=1
SolidColor=0,0,0,1
DynamicVariables=1

[StyleLeftIcon]
X=(Round(15 * #Scale#))R
Y=#RowMiddle#
StringAlign=LeftCenter
FontFace=Segoe UI Emoji
FontSize=(Round(9 * #Scale#))
AntiAlias=1
SolidColor=0,0,0,1
DynamicVariables=1

[StyleLeftText]
X=(Round(4 * #Scale#))R
Y=#RowBottom#
StringAlign=LeftBottom
FontFace=#FontMono#
InlineSetting=Weight | 600
AntiAlias=1
SolidColor=0,0,0,1
DynamicVariables=1

; --- BORDER & BACKGROUND ---
[MeterBorder]
Meter=Shape
Shape=Rectangle 1,1,(#Width#-2),(#BarHeight#-2),(Round(4 * #Scale#)) | Fill Color #SurfaceCard# | StrokeWidth 1 | Stroke Color #SurfaceBorder#

; --- SYNC ICON ---
[MeterSyncIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round(#XSync# * #Scale#))
FontColor=#SyncIconColor#
Text=↻
LeftMouseUpAction=[!CommandMeasure MeasureTornAPI "Update"]

; --- NOTIFICATIONS & MESSAGES ---
[MeterEventsIcon]
Meter=Shape
MeterStyle=StyleLink
X=(#Width# - Round(#XEvents# * #Scale#))
Y=(Round(4 * #Scale#) + #TextY#)
W=(Round(13 * #Scale#))
H=(Round(13 * #Scale#))
Shape=Ellipse (6.5 * #Scale#),(6.5 * #Scale#),(6.5 * #Scale#) | Fill Color #EventsCircleColor# | StrokeWidth 0
Shape2=Rectangle (5.75 * #Scale#),(2.2 * #Scale#),(1.5 * #Scale#),(5 * #Scale#),(0.75 * #Scale#) | Fill Color #EventsExclColor# | StrokeWidth 0
Shape3=Ellipse (6.5 * #Scale#),(9.5 * #Scale#),(0.85 * #Scale#) | Fill Color #EventsExclColor# | StrokeWidth 0
DynamicVariables=1

[MeterMessages]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round(#XMessages# * #Scale#))
FontColor=#MessagesColor#
Text=✉

; --- STATS (NERVE & ENERGY) ---
[MeterStatusNerveIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round(#XNerve# * #Scale#))
Y=(Round(3 * #Scale#) + #TextY#)
FontSize=(Round(7.5 * #Scale#))
FontColor=#NerveStatusColor#
Text=🔥

[MeterStatusEnergyIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round(#XEnergy# * #Scale#))
FontColor=#EnergyStatusColor#
Text=⚡

; --- COOLDOWNS (DRUG, MEDICAL, BOOSTER) ---
[MeterStatusDrugIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round(#XDrug# * #Scale#))
FontColor=#DrugStatusColor#
Text=💊

[MeterStatusMedIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round(#XMed# * #Scale#))
FontColor=#MedStatusColor#
Text=🏥

[MeterStatusBoostIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round(#XBoost# * #Scale#))
FontColor=#BoostStatusColor#
Text=🚀

; --- STATUS TITLE, CASH, WAR, CHAIN (flow left to right) ---
[MeterStatusTitle]
Meter=String
MeterStyle=StyleLeftText | StyleLink
X=(Round(20 * #Scale#))
FontSize=(Round(#StatusFontSize# * #Scale#))
FontColor=#StatusTitleColor#
Text=#StatusTitleText#
InlineSetting=Weight | #StatusTitleWeight#

[MeterCashVal]
Meter=String
MeterStyle=StyleLeftText | StyleLink
X=(Round(15 * #Scale#))R
FontSize=(Round(#StatusFontSize# * #Scale#))
FontColor=#CashColor#
Text=$#CashOnHand#

[MeterRWIcon]
Meter=String
MeterStyle=StyleLeftIcon | StyleLink
FontColor=#TextDim#
Text=#RwIcon#

[MeterRWText]
Meter=String
MeterStyle=StyleLeftText | StyleLink
FontSize=(Round(8 * #Scale#))
FontColor=#TextDim#
Text=#RwText#
InlineSetting2=Color | #RwEnemyColor#
InlinePattern2=([\d,]+)(?= vs)
InlineSetting3=Color | #RwOurColor#
InlinePattern3=(?<=vs )([\d,]+)

[MeterChainIcon]
Meter=String
MeterStyle=StyleLeftIcon | StyleLink
FontColor=#ChainColor#
Text=#ChainIcon#

[MeterChainText]
Meter=String
MeterStyle=StyleLeftText | StyleLink
FontSize=(Round(8 * #Scale#))
FontColor=#ChainColor#
Text=#ChainText#

; --- HOSPITAL / JAIL PROGRESS BAR ---
[MeterProgressBg]
Meter=Shape
X=#BarX#
Y=(#RouteY# - #TrackH# / 2)
Shape=Rectangle 0,0,#BarW#,#TrackH# | Fill Color #ProgressBgColor# | StrokeWidth 0
Hidden=#HideProgress#
DynamicVariables=1

[MeterProgressFill]
Meter=Shape
X=#BarX#
Y=(#RouteY# - #TrackH# / 2)
Shape=Rectangle 0,0,(Max(#BarW# * Min(#ProgressPct#,100) / 100, 0.1)),#TrackH# | Fill Color #ProgressColor# | StrokeWidth 0
Hidden=#HideProgress#
DynamicVariables=1

; --- TRAVEL: contrail and airplane, shared with the plane widget ---
[PlaneMeterHost]
@IncludePlaneMeter=#@#Include\PlaneMeter.inc
