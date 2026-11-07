; ============================================================
;  TornStatus - geometry of the travel route (PlaneRoute.inc)
;  TrackH and PlaneH stay even so the trail, the bars and the plane
;  all share RouteY as their exact center line.
; ============================================================

[Variables]
BarX=(Round(20 * #Scale#))
BarW=(#Width# - Round(40 * #Scale#))
RouteY=(Round(21 * #Scale#))
TrackH=(2 * Max(1, Round(1.25 * #Scale#)))
PlaneH=(2 * Round(9 * #Scale#))
PlaneW=(Round(#PlaneH# * 29.5 / 26))
BarHeight=(#RouteY# + #PlaneH# / 2 + 1)
; Plane drawn in a 29.5 x 26 box, vertically symmetric around y = 13
PlanePath0=29.5,13 | LineTo 25.5,11.2 | LineTo 18.5,10.8 | LineTo 16.5,10.5 | LineTo 11.5,0 | LineTo 9,0 | LineTo 12,10.5 | LineTo 5.5,11 | LineTo 2,5.5 | LineTo 0,5.5 | LineTo 2,12 | LineTo 1,13 | LineTo 2,14 | LineTo 0,20.5 | LineTo 2,20.5 | LineTo 5.5,15 | LineTo 12,15.5 | LineTo 9,26 | LineTo 11.5,26 | LineTo 16.5,15.5 | LineTo 18.5,15.2 | LineTo 25.5,14.8 | ClosePath 1
PlanePath1=0,13 | LineTo 4,11.2 | LineTo 11,10.8 | LineTo 13,10.5 | LineTo 18,0 | LineTo 20.5,0 | LineTo 17.5,10.5 | LineTo 24,11 | LineTo 27.5,5.5 | LineTo 29.5,5.5 | LineTo 27.5,12 | LineTo 28.5,13 | LineTo 27.5,14 | LineTo 29.5,20.5 | LineTo 27.5,20.5 | LineTo 24,15 | LineTo 17.5,15.5 | LineTo 20.5,26 | LineTo 18,26 | LineTo 13,15.5 | LineTo 11,15.2 | LineTo 4,14.8 | ClosePath 1
