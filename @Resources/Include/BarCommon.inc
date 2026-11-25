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
MeterStyle=StyleIcon
X=(#Width# - Round(#XSync# * #Scale#))
FontColor=#SyncIconColor#
Text=↻
LeftMouseUpAction=[!CommandMeasure MeasureTornAPI "Update"]
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('SyncTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]

; --- NOTIFICATIONS & MESSAGES ---
[MeterEventsIcon]
Meter=Shape
X=(#Width# - Round(#XEvents# * #Scale#))
Y=(Round(4 * #Scale#) + #TextY#)
W=(Round(13 * #Scale#))
H=(Round(13 * #Scale#))
Shape=Ellipse (6.5 * #Scale#),(6.5 * #Scale#),(6.5 * #Scale#) | Fill Color #EventsCircleColor# | StrokeWidth 0
Shape2=Rectangle (5.75 * #Scale#),(2.2 * #Scale#),(1.5 * #Scale#),(5 * #Scale#),(0.75 * #Scale#) | Fill Color #EventsExclColor# | StrokeWidth 0
Shape3=Ellipse (6.5 * #Scale#),(9.5 * #Scale#),(0.85 * #Scale#) | Fill Color #EventsExclColor# | StrokeWidth 0
DynamicVariables=1
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('events')"]
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('EventsTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]

[MeterMessages]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XMessages# * #Scale#))
FontColor=#MessagesColor#
Text=✉
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('messages')"]
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('MessagesTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]

; --- STATS (NERVE & ENERGY) ---
[MeterStatusNerveIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XNerve# * #Scale#))
Y=(Round(3 * #Scale#) + #TextY#)
FontSize=(Round(7.5 * #Scale#))
FontColor=#NerveStatusColor#
Text=🔥
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('NerveTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('crimes')"]

[MeterStatusEnergyIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XEnergy# * #Scale#))
FontColor=#EnergyStatusColor#
Text=⚡
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('EnergyTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('gym')"]

; --- COOLDOWNS (DRUG, MEDICAL, BOOSTER) ---
[MeterStatusDrugIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XDrug# * #Scale#))
FontColor=#DrugStatusColor#
Text=💊
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('DrugTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('#DrugLink#')"]

[MeterStatusMedIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XMed# * #Scale#))
FontColor=#MedStatusColor#
Text=🏥
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('MedTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('item')"]

[MeterStatusBoostIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XBoost# * #Scale#))
FontColor=#BoostStatusColor#
Text=🚀
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('BoostTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('armory')"]

; --- STATUS TITLE, CASH, WAR, CHAIN (flow left to right) ---
[MeterStatusTitle]
Meter=String
MeterStyle=StyleLeftText
X=(Round(20 * #Scale#))
FontSize=(Round(#StatusFontSize# * #Scale#))
FontColor=#StatusTitleColor#
Text=#StatusTitleText#
InlineSetting=Weight | #StatusTitleWeight#
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('travel')"]
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('TravelTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]

[MeterCashVal]
Meter=String
MeterStyle=StyleLeftText
X=(Round(15 * #Scale#))R
FontSize=(Round(#StatusFontSize# * #Scale#))
FontColor=#CashColor#
Text=$#CashOnHand#
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('stocks')"]
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('StocksTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]

[MeterRWIcon]
Meter=String
MeterStyle=StyleLeftIcon
FontColor=#TextDim#
Text=#RwIcon#
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('war')"]
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('RwTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]

[MeterRWText]
Meter=String
MeterStyle=StyleLeftText
FontSize=(Round(8 * #Scale#))
FontColor=#TextDim#
Text=#RwText#
InlineSetting2=Color | #RwEnemyColor#
InlinePattern2=([\d,]+)(?= vs)
InlineSetting3=Color | #RwOurColor#
InlinePattern3=(?<=vs )([\d,]+)
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('war')"]
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('RwTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]

[MeterChainIcon]
Meter=String
MeterStyle=StyleLeftIcon
FontColor=#ChainColor#
Text=#ChainIcon#
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('chain')"]
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('ChainTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]

[MeterChainText]
Meter=String
MeterStyle=StyleLeftText
FontSize=(Round(8 * #Scale#))
FontColor=#ChainColor#
Text=#ChainText#
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('chain')"]
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('ChainTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]

; --- HOSPITAL / JAIL PROGRESS BAR ---
[MeterTravelBarBg]
Meter=Shape
X=#BarX#
Y=(#RouteY# - #TrackH# / 2)
Shape=Rectangle 0,0,#BarW#,#TrackH# | Fill Color #TravelBarBgColor# | StrokeWidth 0
Hidden=#HideTravelBg#
DynamicVariables=1

[MeterTravelBarFill]
Meter=Shape
X=#BarX#
Y=(#RouteY# - #TrackH# / 2)
Shape=Rectangle 0,0,(Max(#BarW# * Min(#TravelPct#,100) / 100, 0.1)),#TrackH# | Fill Color #TravelColor# | StrokeWidth 0
Hidden=#HideTravel#
DynamicVariables=1

; --- TRAVEL CONTRAIL: ends exactly at the center of the plane ---
[MeterTravelTrail]
Meter=Shape
X=(#BarX# + (#TravelIsReturning# = 1 ? (#BarW# - #PlaneW# / 2 - (#BarW# - #PlaneW#) * Min(#TravelPct#,100) / 100) : 0))
Y=(#RouteY# - #TrackH# / 2)
Shape=Rectangle 0,0,(#PlaneW# / 2 + (#BarW# - #PlaneW#) * Min(#TravelPct#,100) / 100),#TrackH# | Fill LinearGradient TrailGrad | StrokeWidth 0
TrailGrad=(#TravelIsReturning# = 1 ? 0 : 180) | #TrailColorStart# ; 0.0 | #TrailColorEnd# ; 1.0
Hidden=#HideTravelTrail#
DynamicVariables=1
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('TravelTooltip', '#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Open('travel')"]

; --- TRAVEL AIRPLANE ICON: the include sits last so the plane covers the trail ---
[PlaneMeterHost]
@IncludePlaneMeter=#@#Include\PlaneMeter.inc
