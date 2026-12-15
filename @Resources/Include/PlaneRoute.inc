; ============================================================
;  TornStatus - geometry of the travel route (PlaneRoute.inc)
;  The includer sets RouteMargin, RouteEnd, RouteY (center line of the route) and PlaneH (even, so the
;  plane and the trail share RouteY as their exact center). The plane is an image.
; ============================================================

[Variables]
; RouteMargin and RouteEnd (set by the includer): space left and right of the route, before scaling.
BarX=(Round(#RouteMargin# * #Scale#))
BarW=(#Width# - #BarX# - Round(#RouteEnd# * #Scale#))
TrackH=(2 * Max(1, Round(1.25 * #Scale#)))
; PlaneStyle (UserVariables.inc) names a folder in @Resources\Images with plane_0.png
; (flying out), plane_1.png (flying back) and style.inc (PlaneAspect = width / height).
@IncludePlaneStyle=#@#Images\#PlaneStyle#\style.inc
PlaneW=(Round(#PlaneH# * #PlaneAspect#))
