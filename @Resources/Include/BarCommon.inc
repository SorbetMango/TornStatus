; ============================================================
;  TornStatus - meters shared by all bars (BarCommon.inc)
;  One row, as tall as the icons. Needs Width and Scale from the bar.
;  UTF-16 LE: this file contains emoji.
; ============================================================

[Variables]
BarHeight=(Round(20 * #Scale#))
RowY=(#BarHeight# / 2)
; Left margin of the text and the route: BarMarginLeft=0 (UserVariables.inc) for a bar
; flush with the left edge of the screen.
LeftPad=(#BarMarginLeft# = 1 ? 20 : 4)
RouteMargin=#LeftPad#
; The route ends where the countdown to landing starts, at the right end of the bar.
RouteEnd=84
; The plane flies through the middle of the row, small enough to fit in it.
RouteY=#RowY#
PlaneH=(2 * Round(6 * #Scale#))
@IncludeRoute=#@#Include\PlaneRoute.inc
; Icons are hidden until needed (Hide<name>, set by TornCore). The visible ones
; sit next to each other from the right edge: Slot<name> is their place, 0 = rightmost.
IconFirst=15
IconStep=22
; In a race the car drives from the left margin to the visible icons. Its X is
; written out in the meter: [Variables] are expanded once, at load, so they cannot
; hold values the script changes (RacePct, IconCount).
RaceCarW=(Round(16 * #Scale#))

; Tooltip and link of a meter: TornLinks.meters maps the meter's name to both.
; A meter's own action (the sync icon's click) replaces the one from the style.
[StyleLink]
MouseOverAction=[!CommandMeasure #LinkMeasure# "ShowTip('#CURRENTSECTION#')"]
MouseLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]
LeftMouseUpAction=[!CommandMeasure #LinkMeasure# "Click('#CURRENTSECTION#')"]

[StyleIcon]
Y=#RowY#
StringAlign=CenterCenter
FontFace=Segoe UI Emoji
FontSize=(Round(9 * #Scale#))
AntiAlias=1
SolidColor=0,0,0,1
DynamicVariables=1

; Title, cash, war and chain flow left to right with one font size.
[StyleLeftText]
X=(Round(4 * #Scale#))R
Y=#RowY#
StringAlign=LeftCenter
FontFace=#FontMono#
FontSize=(Round(9 * #Scale#))
InlineSetting=Weight | 600
AntiAlias=1
SolidColor=0,0,0,1
Hidden=#HideRow#
DynamicVariables=1

; --- BORDER & BACKGROUND ---
[MeterBorder]
Meter=Shape
Shape=Rectangle 1,1,(#Width#-2),(#BarHeight#-2),(Round(4 * #Scale#)) | Fill Color #SurfaceCard# | StrokeWidth 1 | Stroke Color #SurfaceBorder#

; --- SYNC ICON (only when the data is old or failed to update) ---
[MeterSyncIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round((#IconFirst# + #IconStep# * #SlotSync#) * #Scale#))
FontColor=#SyncIconColor#
Text=↻
Hidden=#HideSync#
LeftMouseUpAction=[!CommandMeasure MeasureTornAPI "Update"]

; --- NOTIFICATIONS & MESSAGES (only while unread) ---
[MeterEventsIcon]
Meter=Shape
MeterStyle=StyleLink
X=(#Width# - Round((#IconFirst# + #IconStep# * #SlotEvents# + 6.5) * #Scale#))
Y=(#RowY# - Round(6.5 * #Scale#))
W=(Round(13 * #Scale#))
H=(Round(13 * #Scale#))
Shape=Ellipse (6.5 * #Scale#),(6.5 * #Scale#),(6.5 * #Scale#) | Fill Color #EventsCircleColor# | StrokeWidth 0
Shape2=Rectangle (5.75 * #Scale#),(2.2 * #Scale#),(1.5 * #Scale#),(5 * #Scale#),(0.75 * #Scale#) | Fill Color #EventsExclColor# | StrokeWidth 0
Shape3=Ellipse (6.5 * #Scale#),(9.5 * #Scale#),(0.85 * #Scale#) | Fill Color #EventsExclColor# | StrokeWidth 0
Hidden=#HideEvents#
DynamicVariables=1

[MeterMessages]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round((#IconFirst# + #IconStep# * #SlotMessages#) * #Scale#))
FontColor=#MessagesColor#
Text=✉
Hidden=#HideMessages#

; --- STATS (NERVE & ENERGY): dimmed for the last hour before full, bright when full ---
[MeterStatusNerveIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round((#IconFirst# + #IconStep# * #SlotNerve#) * #Scale#))
FontSize=(Round(7.5 * #Scale#))
FontColor=#NerveStatusColor#
Text=🔥
Hidden=#HideNerve#

[MeterStatusEnergyIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round((#IconFirst# + #IconStep# * #SlotEnergy#) * #Scale#))
FontColor=#EnergyStatusColor#
Text=⚡
Hidden=#HideEnergy#

; --- COOLDOWNS (DRUG, MEDICAL, BOOSTER): dimmed for the last hour, bright when ready ---
[MeterStatusDrugIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round((#IconFirst# + #IconStep# * #SlotDrug#) * #Scale#))
FontColor=#DrugStatusColor#
Text=💊
Hidden=#HideDrug#

[MeterStatusMedIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round((#IconFirst# + #IconStep# * #SlotMed#) * #Scale#))
FontColor=#MedStatusColor#
Text=🏥
Hidden=#HideMed#

[MeterStatusBoostIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round((#IconFirst# + #IconStep# * #SlotBoost#) * #Scale#))
FontColor=#BoostStatusColor#
Text=🚀
Hidden=#HideBoost#

; --- RACING: in Torn while no race is running ---
[MeterRaceIcon]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#Width# - Round((#IconFirst# + #IconStep# * #SlotRace#) * #Scale#))
FontColor=#RaceColor#
Text=🚗
Hidden=#HideRace#

; --- STATUS TITLE, CASH, WAR, CHAIN (flow left to right) ---
[MeterStatusTitle]
Meter=String
MeterStyle=StyleLeftText | StyleLink
X=(Round(#LeftPad# * #Scale#))
FontColor=#StatusTitleColor#
Text=#StatusTitleText#
InlineSetting=Weight | #StatusTitleWeight#

; Only above CashShowAbove on hand. Hidden, it takes no room: the next meter
; is placed after it.
[MeterCashVal]
Meter=String
MeterStyle=StyleLeftText | StyleLink
X=(#HideCash# = 1 ? 0 : Round(15 * #Scale#))R
FontColor=#CashColor#
Text=#CashText#
Hidden=#HideCash#

[MeterRWIcon]
Meter=String
MeterStyle=StyleLeftText | StyleLink
X=(Round(15 * #Scale#))R
InlineSetting=Weight | 700
FontColor=#TextDim#
Text=#RwIcon#

[MeterRWText]
Meter=String
MeterStyle=StyleLeftText | StyleLink
FontColor=#TextDim#
Text=#RwText#
InlineSetting2=Color | #RwEnemyColor#
InlinePattern2=([\d,]+)(?= vs)
InlineSetting3=Color | #RwOurColor#
InlinePattern3=(?<=vs )([\d,]+)

[MeterChainIcon]
Meter=String
MeterStyle=StyleLeftText | StyleLink
X=(Round(15 * #Scale#))R
InlineSetting=Weight | 700
FontColor=#ChainColor#
Text=#ChainIcon#

[MeterChainText]
Meter=String
MeterStyle=StyleLeftText | StyleLink
FontColor=#ChainColor#
Text=#ChainText#

; --- HOSPITAL / JAIL PROGRESS: a thin line along the bottom of the bar ---
[MeterProgressBg]
Meter=Shape
X=#BarX#
Y=(#BarHeight# - #TrackH# - 1)
Shape=Rectangle 0,0,(#Width# - #BarX# - Round(20 * #Scale#)),#TrackH# | Fill Color #ProgressBgColor# | StrokeWidth 0
Hidden=#HideProgress#
DynamicVariables=1

[MeterProgressFill]
Meter=Shape
X=#BarX#
Y=(#BarHeight# - #TrackH# - 1)
Shape=Rectangle 0,0,(Max((#Width# - #BarX# - Round(20 * #Scale#)) * Min(#ProgressPct#,100) / 100, 0.1)),#TrackH# | Fill Color #ProgressColor# | StrokeWidth 0
Hidden=#HideProgress#
DynamicVariables=1

; --- RACE: a car drives left to right over the race's progress (RacePct) ---
; Segoe UI Symbol draws the car as a plain glyph, so it takes the race color.
; The matrix mirrors it around its center so it faces right, where it drives.
[MeterRaceCar]
Meter=String
MeterStyle=StyleIcon | StyleLink
X=(#BarX# + #RaceCarW# / 2 + (#Width# - Round((#IconCount# = 0 ? 20 : #IconFirst# + #IconStep# * (#IconCount# - 1) + 14) * #Scale#) - #BarX# - #RaceCarW#) * #RacePct# / 100)
FontFace=Segoe UI Symbol
FontSize=(Round(10 * #Scale#))
FontColor=#RaceColor#
TransformationMatrix=-1;0;0;1;(2 * (#BarX# + #RaceCarW# / 2 + (#Width# - Round((#IconCount# = 0 ? 20 : #IconFirst# + #IconStep# * (#IconCount# - 1) + 14) * #Scale#) - #BarX# - #RaceCarW#) * #RacePct# / 100));0
Text=🚗
Hidden=#HideRaceCar#

; --- TRAVEL: contrail and airplane, shared with the plane widget ---
; In flight the plane has the row to itself (HideRow), with only the countdown.
[PlaneMeterHost]
@IncludePlaneMeter=#@#Include\PlaneMeter.inc

; Countdown to landing at the right end of the bar, where the route ends.
[MeterFlightTime]
Meter=String
MeterStyle=StyleLink
X=(#Width# - Round(12 * #Scale#))
Y=#RowY#
StringAlign=RightCenter
FontFace=#FontMono#
FontSize=(Round(9 * #Scale#))
InlineSetting=Weight | 700
FontColor=#TravelColor#
SolidColor=0,0,0,1
AntiAlias=1
Text=#FlightTime#
Hidden=#HideFlightTime#
DynamicVariables=1
