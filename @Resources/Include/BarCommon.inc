; ============================================================
;  TornStatus - meters shared by all bars (BarCommon.inc)
;  Needs Width, Scale and the X* layout variables from BarFull/BarSmall.
;  UTF-16 LE: this file contains emoji.
; ============================================================

[Variables]
BarX=(Round(20 * #Scale#))
BarY=(Round(29 * #Scale#))
BarW=(#Width# - Round(40 * #Scale#))
BarH=(Max(2, Round(3 * #Scale#)))
; Left row: text shares a bottom edge so different sizes keep one baseline.
; Emoji use another font with taller lines, so they get meters of their own.
RowBottom=(Round(22 * #Scale#))
RowMiddle=(Round(15 * #Scale#))

[StyleIcon]
Y=(Round(7 * #Scale#))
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
Shape=Rectangle 1,1,(#Width#-2),(Round(43 * #Scale#)),(Round(4 * #Scale#)) | Fill Color #SurfaceCard# | StrokeWidth 1 | Stroke Color #SurfaceBorder#

; --- SYNC ICON ---
[MeterSyncIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XSync# * #Scale#))
FontColor=#SyncIconColor#
Text=↻
LeftMouseUpAction=[!CommandMeasure MeasureTornAPI "Update"]
ToolTipText=#SyncTooltip#

; --- NOTIFICATIONS & MESSAGES ---
[MeterEventsIcon]
Meter=Shape
X=(#Width# - Round(#XEvents# * #Scale#))
Y=(Round(9 * #Scale#))
W=(Round(13 * #Scale#))
H=(Round(13 * #Scale#))
Shape=Ellipse (6.5 * #Scale#),(6.5 * #Scale#),(6.5 * #Scale#) | Fill Color #EventsCircleColor# | StrokeWidth 0
Shape2=Rectangle (5.75 * #Scale#),(2.2 * #Scale#),(1.5 * #Scale#),(5 * #Scale#),(0.75 * #Scale#) | Fill Color #EventsExclColor# | StrokeWidth 0
Shape3=Ellipse (6.5 * #Scale#),(9.5 * #Scale#),(0.85 * #Scale#) | Fill Color #EventsExclColor# | StrokeWidth 0
DynamicVariables=1
LeftMouseUpAction=["https://www.torn.com/events.php"]
ToolTipText=#EventsTooltip#

[MeterMessages]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XMessages# * #Scale#))
FontColor=#MessagesColor#
Text=✉
LeftMouseUpAction=["https://www.torn.com/messages.php"]
ToolTipText=#MessagesTooltip#

; --- STATS (NERVE & ENERGY) ---
[MeterStatusNerveIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XNerve# * #Scale#))
Y=(Round(8 * #Scale#))
FontSize=(Round(7.5 * #Scale#))
FontColor=#NerveStatusColor#
Text=🔥
ToolTipText=#NerveTooltip#
LeftMouseUpAction=["https://www.torn.com/crimes.php"]

[MeterStatusEnergyIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XEnergy# * #Scale#))
FontColor=#EnergyStatusColor#
Text=⚡
ToolTipText=#EnergyTooltip#
LeftMouseUpAction=["https://www.torn.com/gym.php"]

; --- COOLDOWNS (DRUG, MEDICAL, BOOSTER) ---
[MeterStatusDrugIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XDrug# * #Scale#))
FontColor=#DrugStatusColor#
Text=💊
ToolTipText=#DrugTooltip#
LeftMouseUpAction=["#DrugLink#"]

[MeterStatusMedIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XMed# * #Scale#))
FontColor=#MedStatusColor#
Text=🏥
ToolTipText=#MedTooltip#
LeftMouseUpAction=["https://www.torn.com/item.php"]

[MeterStatusBoostIcon]
Meter=String
MeterStyle=StyleIcon
X=(#Width# - Round(#XBoost# * #Scale#))
FontColor=#BoostStatusColor#
Text=🚀
ToolTipText=#BoostTooltip#
LeftMouseUpAction=["https://www.torn.com/factions.php?step=your#/tab=armory"]

; --- STATUS TITLE, CASH, WAR, CHAIN (flow left to right) ---
[MeterStatusTitle]
Meter=String
MeterStyle=StyleLeftText
X=(Round(20 * #Scale#))
FontSize=(Round(#StatusFontSize# * #Scale#))
FontColor=#StatusTitleColor#
Text=#StatusTitleText#
InlineSetting=Weight | #StatusTitleWeight#
LeftMouseUpAction=["https://www.torn.com/page.php?sid=travel"]
ToolTipText=#TravelTooltip#

[MeterCashIcon]
Meter=String
MeterStyle=StyleLeftIcon
FontColor=#CashColor#
Text=💵
LeftMouseUpAction=["https://www.torn.com/stockexchange.php"]
ToolTipText=Go to Stock Market

[MeterCashVal]
Meter=String
MeterStyle=StyleLeftText
FontSize=(Round(#StatusFontSize# * #Scale#))
FontColor=#CashColor#
Text=$#CashOnHand#
LeftMouseUpAction=["https://www.torn.com/stockexchange.php"]
ToolTipText=Go to Stock Market

[MeterRWIcon]
Meter=String
MeterStyle=StyleLeftIcon
FontColor=#TextDim#
Text=#RwIcon#
LeftMouseUpAction=["https://www.torn.com/factions.php?step=your#/war/rank"]
ToolTipText=#RwTooltip#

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
LeftMouseUpAction=["https://www.torn.com/factions.php?step=your#/war/rank"]
ToolTipText=#RwTooltip#

[MeterChainIcon]
Meter=String
MeterStyle=StyleLeftIcon
FontColor=#ChainColor#
Text=#ChainIcon#
LeftMouseUpAction=["https://www.torn.com/factions.php?step=your#/war/chain"]
ToolTipText=#ChainTooltip#

[MeterChainText]
Meter=String
MeterStyle=StyleLeftText
FontSize=(Round(8 * #Scale#))
FontColor=#ChainColor#
Text=#ChainText#
LeftMouseUpAction=["https://www.torn.com/factions.php?step=your#/war/chain"]
ToolTipText=#ChainTooltip#

; --- HOSPITAL / JAIL PROGRESS BAR ---
[MeterTravelBarBg]
Meter=Shape
X=#BarX#
Y=#BarY#
Shape=Rectangle 0,0,#BarW#,#BarH# | Fill Color #TravelBarBgColor# | StrokeWidth 0
Hidden=#HideTravelBg#
DynamicVariables=1

[MeterTravelBarFill]
Meter=Shape
X=(#BarX# + (#TravelIsReturning# = 1 ? (#BarW# - Max(#BarW# * Min(#TravelPct#,100) / 100, 0.1)) : 0))
Y=#BarY#
Shape=Rectangle 0,0,(Max(#BarW# * Min(#TravelPct#,100) / 100, 0.1)),#BarH# | Fill Color #TravelColor# | StrokeWidth 0
Hidden=#HideTravel#
DynamicVariables=1

; --- TRAVEL CONTRAIL ---
[MeterTravelTrail]
Meter=Shape
X=(#BarX# + (#TravelIsReturning# = 1 ? (#BarW# - Max(#BarW# * Min(#TravelPct#,100) / 100, 0.1)) : 0))
Y=(#BarY# + (#BarH# / 2) - (Round(#TravelTrailHeight# * #Scale#) / 2))
Shape=Rectangle 0,0,(Max(#BarW# * Min(#TravelPct#,100) / 100, 0.1)),(Round(#TravelTrailHeight# * #Scale#)),(Round(2 * #Scale#)) | Fill LinearGradient TrailGrad | StrokeWidth 0
TrailGrad=(#TravelIsReturning# = 1 ? 270 : 90) | #TrailColorStart# ; 0.0 | #TrailColorEnd# ; 1.0
Hidden=#HideTravelTrail#
DynamicVariables=1
ToolTipText=#TravelTooltip#
LeftMouseUpAction=["https://www.torn.com/page.php?sid=travel"]

; --- TRAVEL AIRPLANE ICON ---
[MeterTravelIcon]
Meter=Shape
X=(#BarX# + (#TravelIsReturning# = 1 ? (#BarW# - (#BarW# * Min(#TravelPct#,100) / 100) + Round(17 * #Scale#)) : ((#BarW# * Min(#TravelPct#,100) / 100) + (Round(13 * #Scale#) - Round(2 * #Scale#)))))
Y=(#BarY# + (#BarH# / 2) - (#TravelIsReturning# = 1 ? 0 : Round(4 * #Scale# / 1.5)))
Shape=Path PlanePath | StrokeWidth 0 | Fill Color #TravelColor# | Scale ((#TravelIsReturning# = 1 ? -1 : 1) * #Scale#), #Scale#, 0, 0
PlanePath=14,0 | LineTo 10,-1.8 | LineTo 3,-2.2 | LineTo 1,-2.5 | LineTo -4,-13 | LineTo -6.5,-13 | LineTo -3.5,-2.5 | LineTo -10,-2 | LineTo -13.5,-7.5 | LineTo -15.5,-7.5 | LineTo -13.5,-1 | LineTo -14.5,0 | LineTo -13.5,1 | LineTo -15.5,7.5 | LineTo -13.5,7.5 | LineTo -10,2 | LineTo -3.5,2.5 | LineTo -6.5,13 | LineTo -4,13 | LineTo 1,2.5 | LineTo 3,2.2 | LineTo 10,1.8 | ClosePath 1
Hidden=#HideTravelIcon#
DynamicVariables=1
ToolTipText=#TravelTooltip#
LeftMouseUpAction=["https://www.torn.com/page.php?sid=travel"]
