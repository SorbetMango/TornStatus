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
; Icons start hidden, TornCore shows the needed ones (Hide<name>, Slot<name>)
HideSync=1
SlotSync=0
HideEvents=1
SlotEvents=0
HideMessages=1
SlotMessages=0
HideNerve=1
SlotNerve=0
HideEnergy=1
SlotEnergy=0
HideDrug=1
SlotDrug=0
HideMed=1
SlotMed=0
HideBoost=1
SlotBoost=0
HideRace=1
SlotRace=0
HideRow=0
HideRaceCar=1
RacePct=0
IconCount=0
HideFlightTime=1
FlightTime=
HideCash=1
CashText=
RaceColor=#TextDim#
RaceTooltip=
HideProgress=1
ProgressPct=0
ProgressColor=#ColorHappy#
HideTravelIcon=1
HideTravelTrail=1
TravelPct=0
TravelIsReturning=0
TravelColor=#ColorHappy#
TravelTooltip=Travel
; The bars show the plane's tooltip in their own tip window (TornTip.lua),
; the plane widget shows a Windows tooltip (PlaneToolTip, set by TornPlane.lua).
PlaneToolTip=
PlaneHoverAction=[!CommandMeasure #LinkMeasure# "ShowTip('MeterTravelIcon')"]
PlaneLeaveAction=[!CommandMeasure #LinkMeasure# "HideTip()"]
PlanePressAction=
PlaneClickAction=[!CommandMeasure #LinkMeasure# "Click('MeterTravelIcon')"]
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
