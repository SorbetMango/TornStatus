; ============================================================
;  TornStatus - airplane meter (PlaneMeter.inc)
;  Moves inside the route, so it never leaves the bar at 0% or 100%.
; ============================================================

[MeterTravelIcon]
Meter=Image
X=(#BarX# + (#BarW# - #PlaneW#) * (#TravelIsReturning# = 1 ? (1 - Min(#TravelPct#,100) / 100) : (Min(#TravelPct#,100) / 100)))
Y=(#RouteY# - #PlaneH# / 2)
W=#PlaneW#
H=#PlaneH#
; plane_0 flies out, plane_1 flies back; the folder is chosen by PlaneStyle.
ImageName=#@#Images\#PlaneStyle#\plane_#TravelIsReturning#.png
ImageTint=#TravelColor#
; Nearly invisible background: transparent pixels react to the mouse too.
SolidColor=0,0,0,1
Hidden=#HideTravelIcon#
DynamicVariables=1
ToolTipText=#PlaneToolTip#
MouseOverAction=#PlaneHoverAction#
MouseLeaveAction=#PlaneLeaveAction#
LeftMouseDownAction=#PlanePressAction#
LeftMouseUpAction=#PlaneClickAction#
