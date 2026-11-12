; ============================================================
;  TornStatus - geometry of the travel route (PlaneRoute.inc)
;  TrackH and PlaneH stay even so the trail, the bars and the plane
;  all share RouteY as their exact center line. The plane is an image.
; ============================================================

[Variables]
BarX=(Round(20 * #Scale#))
BarW=(#Width# - Round(40 * #Scale#))
RouteY=(Round(21 * #Scale#))
TrackH=(2 * Max(1, Round(1.25 * #Scale#)))
PlaneH=(2 * Round(9 * #Scale#))
; PlaneStyle (UserVariables.inc) names a folder in @Resources\Images with plane_0.png
; (flying out), plane_1.png (flying back) and style.inc (PlaneAspect = width / height).
@IncludePlaneStyle=#@#Images\#PlaneStyle#\style.inc
PlaneW=(Round(#PlaneH# * #PlaneAspect#))
BarHeight=(#RouteY# + #PlaneH# / 2 + 1)
