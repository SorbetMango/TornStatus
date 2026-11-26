; ============================================================
;  TornStatus - contrail and airplane (PlaneMeter.inc)
;  Shared by the bars and the plane widget, so the contrail always ends at the
;  plane. The plane moves inside the route, so it never leaves at 0% or 100%.
;  Mouse actions come from variables: the bars show their own tip window, the
;  widget a Windows tooltip and click-through (see StatusBarPlane.ini).
; ============================================================

[MeterTravelTrail]
Meter=Shape
X=(#BarX# + (#TravelIsReturning# = 1 ? (#BarW# - #PlaneW# / 2 - (#BarW# - #PlaneW#) * Min(#TravelPct#,100) / 100) : 0))
Y=(#RouteY# - #TrackH# / 2)
Shape=Rectangle 0,0,(#PlaneW# / 2 + (#BarW# - #PlaneW#) * Min(#TravelPct#,100) / 100),#TrackH# | Fill LinearGradient TrailGrad | StrokeWidth 0
TrailGrad=(#TravelIsReturning# = 1 ? 0 : 180) | #TrailColorStart# ; 0.0 | #TrailColorEnd# ; 1.0
Hidden=#HideTravelTrail#
DynamicVariables=1
ToolTipText=#PlaneToolTip#
MouseOverAction=#PlaneHoverAction#
MouseLeaveAction=#PlaneLeaveAction#
LeftMouseDownAction=#PlanePressAction#
LeftMouseUpAction=#PlaneClickAction#

; The plane comes after the contrail, so it is drawn on top of it.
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
