[Variables]
; ============================================================
;  TornStatus - runtime variables (TornVars.inc)
;  Defaults shown until the first TornCore.view() fills them in.
; ============================================================

CompactTitle=0
; Script measure that opens links: the bar script, or the mock in the test bars
LinkMeasure=MeasureLuaParser
StatusTitleText=Connecting to Torn...
StatusTitleColor=#TextDim#
StatusTitleWeight=400
StatusFontSize=9
HideTravel=1
HideTravelIcon=1
HideTravelBg=1
HideTravelTrail=1
TravelPct=0
TravelIsReturning=0
TravelColor=#ColorHappy#
TravelTooltip=Travel
; The bars show the plane's tooltip in their own tip window (TornTip.lua),
; the plane widget shows a Windows tooltip (PlaneToolTip, set by TornPlane.lua).
PlaneToolTip=
PlaneHoverAction=[!CommandMeasure #LinkMeasure# "ShowTip('TravelTooltip', 'MeterTravelIcon')"]
PlaneLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]
PlanePressAction=
PlaneClickAction=[!CommandMeasure #LinkMeasure# "Open('travel')"]
TrailColorStart=255,255,255,0
TrailColorEnd=255,255,255,255
SyncIconColor=#TextMuted#
SyncTooltip=Click to force sync API
StocksTooltip=Go to Stock Market
CashOnHand=0
RwIcon=
RwText=
RwTooltip=
ChainIcon=
ChainText=
ChainTooltip=
ChainColor=#TextDim#
EnergyStatusColor=180,180,180,100
NerveStatusColor=180,180,180,100
DrugStatusColor=180,180,180,100
MedStatusColor=180,180,180,100
BoostStatusColor=180,180,180,100
DrugValColor=#TextWhite#
MedValColor=#TextWhite#
BoostValColor=#TextWhite#
EventsCircleColor=100,116,139,90
EventsExclColor=180,180,180,180
EventsTooltip=Events: None
MessagesColor=180,180,180,100
MessagesTooltip=Messages: None
EnergyTooltip=
NerveTooltip=
DrugTooltip=
MedTooltip=
BoostTooltip=
DrugLink=item
EnergyText=0/0
NerveText=0/0
DrugTime=--:--:--
MedTime=--:--:--
BoostTime=--:--:--
