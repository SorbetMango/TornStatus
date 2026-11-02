; ============================================================
;  TornStatus - airplane meter (PlaneMeter.inc)
;  Moves inside the route, so it never leaves the bar at 0% or 100%.
; ============================================================

[MeterTravelIcon]
Meter=Shape
X=(#BarX# + (#BarW# - #PlaneW#) * (#TravelIsReturning# = 1 ? (1 - Min(#TravelPct#,100) / 100) : (Min(#TravelPct#,100) / 100)))
Y=(#RouteY# - #PlaneH# / 2)
Shape=Path PlanePath#TravelIsReturning# | StrokeWidth 0 | Fill Color #TravelColor# | Scale (#PlaneH# / 26),(#PlaneH# / 26),0,0
PlanePath0=#PlanePath0#
PlanePath1=#PlanePath1#
Hidden=#HideTravelIcon#
DynamicVariables=1
ToolTipText=#TravelTooltip#
LeftMouseUpAction=["https://www.torn.com/page.php?sid=travel"]
