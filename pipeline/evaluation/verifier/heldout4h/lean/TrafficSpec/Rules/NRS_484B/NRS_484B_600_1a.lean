/-
  NRS_484B_600_1a — NRS-484B-600-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (obligation): 1. It is unlawful for any person to drive or operate
    r2 (subject): a vehicle of any kind or character
    r3 (standard): at: (a) A rate of speed greater than is reasonable or proper, having due regard for the traffic, surface and width of the highway, the weather and other highway conditions

  Elements (span → atoms, derived):
    r1: atoms ['kin.speed'], derived []
    r2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []

  How each is written:
    r2 — the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    applicability — the record's: s's footprint overlaps some highway region
      (`existsRegion highway h, rel_occupies s h`).
    r1 + r3 — the speed v = kin_speed(s) and the surrogate's four bounds, written as their
      conjunction (compliant where every bound holds). The deceleration d is selected by three
      exclusive implications: ice/snow → bounds (1)(2) at p.stopping_deceleration_ice; not ice,
      wet road or precipitation → at p.stopping_deceleration_wet; neither → at
      p.stopping_deceleration_dry. (A `Term.cond` selection was written first; the gate's
      evaluation overflowed its stack on it, see task_result.md.) No division is written: each
      stopping-distance bound v·t_pr + v²/(2d) ≤ L is multiplied through by 2d (> 0), written as
      (d + d) so that no literal enters:  v·t_pr·(d+d) + v·v ≤ (d+d)·L.
      (1) "within the least of st.sight_distance, env.visibility and, in darkness,
          p.headlamp_sight_distance" is the conjunction of the bound against each of them (the
          least is exceeded exactly where one of them is), the headlamp one under env_darkness.
          st.sight_distance is a region's: it is read at every highway region s occupies (the
          highway selection of the applicability, written again) — a narrowing, declared below.
      (2) for every road user b other than s with drv.interaction.in_path_ahead(s, b):
          v·t_pr·(d+d) + v·v ≤ (d+d)·rel_surface_gap(s, b) + kin_speed(b)².
      (3) v·v·st_curvature(s) ≤ p.curve_lateral_acceleration.
      (4) for every lane l s occupies: v·k + v·k ≤ st_lane_width(l) − kin_extent(s, width)
          (twice the deviation within the margin: the deviation within half of it).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_600_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCurveLateralAcceleration : Term := .param "p.curve_lateral_acceleration"
def pHeadlampSightDistance : Term := .param "p.headlamp_sight_distance"
def pLaneKeepingDeviationPerSpeed : Term := .param "p.lane_keeping_deviation_per_speed"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pStoppingDecelerationDry : Term := .param "p.stopping_deceleration_dry"
def pStoppingDecelerationIce : Term := .param "p.stopping_deceleration_ice"
def pStoppingDecelerationWet : Term := .param "p.stopping_deceleration_wet"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s's footprint overlaps the highway region `h`. -/
def onHighway (h : String) : Formula :=
  .atom "rel_occupies" [vS, .var h] []

/-- Applicability: s has its footprint on a highway (rel.occupies, st.highway). -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h" (onHighway "h")

/-- The speed of s. -/
def speedS : Term := .measure "kin_speed" [vS]

/-- The surface conditions that select the deceleration. -/
def iceOrSnow : Formula := .atom "env_ice_or_snow" [] []
def wetOrRain : Formula := .or (.atom "env_wet_road" [] []) (.atom "env_precipitation" [] [])

/-- Twice the deceleration `d`, 2d. -/
def twoD (d : Term) : Term := .add d d

/-- 2d times the stopping distance of s at `d`: v·t_pr·2d + v². -/
def reach (d : Term) : Term :=
  .add (.mul (.mul speedS pPerceptionReactionTime) (twoD d)) (.mul speedS speedS)

/-- The stopping distance of s at `d` is within the distance `L`: reach ≤ 2d·L. -/
def stopsWithin (d : Term) (L : Term) : Formula :=
  .cmp (reach d) .le (.mul (twoD d) L)

/-- (1) Sight at `d`: the highway's sight distance, the visibility and, in darkness, the headlamps. -/
def sightBound (d : Term) : Formula :=
  .and
    (.forallRegion (.lit "highway") "h"
      (.implies (onHighway "h") (stopsWithin d (.measure "st_sight_distance" [.var "h"]))))
    (.and
      (stopsWithin d (.measure "env_visibility" []))
      (.implies (.atom "env_darkness" [] []) (stopsWithin d pHeadlampSightDistance)))

/-- (2) Traffic at `d`: every road user in the path ahead of s. -/
def trafficBound (d : Term) : Formula :=
  .forallUser "b"
    (.implies
      (.and (.not (.same vS (.var "b")))
        (.derived "drv_interaction_in_path_ahead" [vS, .var "b"] []))
      (.cmp (reach d) .le
        (.add (.mul (twoD d) (.measure "rel_surface_gap" [vS, .var "b"]))
          (.mul (.measure "kin_speed" [.var "b"]) (.measure "kin_speed" [.var "b"])))))

/-- The stopping bounds (1) and (2) at the deceleration `d`. -/
def stoppingBounds (d : Term) : Formula := .and (sightBound d) (trafficBound d)

/-- The stopping bounds at the deceleration the surface and the weather select: ice or snow,
    else a wet road or precipitation, else dry. -/
def stoppingBound : Formula :=
  .and (.implies iceOrSnow (stoppingBounds pStoppingDecelerationIce))
    (.and (.implies (.and (.not iceOrSnow) wetOrRain) (stoppingBounds pStoppingDecelerationWet))
      (.implies (.and (.not iceOrSnow) (.not wetOrRain)) (stoppingBounds pStoppingDecelerationDry)))

/-- (3) Curve: v²·curvature ≤ the accepted lateral acceleration. -/
def curveBound : Formula :=
  .cmp (.mul (.mul speedS speedS) (.measure "st_curvature" [vS])) .le pCurveLateralAcceleration

/-- (4) Width: twice the lane-keeping deviation within the margin of every lane s occupies. -/
def widthBound : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.atom "rel_occupies" [vS, .var "l"] [])
      (.cmp (.add (.mul speedS pLaneKeepingDeviationPerSpeed) (.mul speedS pLaneKeepingDeviationPerSpeed))
        .le
        (.sub (.measure "st_lane_width" [.var "l"]) (.measure "kin_extent" [vS, .lit "width"]))))

/-- Obligation: r1 + r3 — the speed of s within every bound of the surrogate. -/
def obligation : Formula :=
  .and stoppingBound (.and curveBound widthBound)

def rule : Rule :=
  { id := "NRS_484B_600_1a"
    laws := ["NRS-484B-600-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "a rate of speed greater than is reasonable or proper, having due regard for the traffic, surface and width of the highway, the weather and other highway conditions"
          concepts := ["drv.interaction.in_path_ahead", "env.darkness", "env.ice_or_snow", "env.precipitation", "env.visibility", "env.wet_road", "kin.extent", "kin.speed", "rel.occupies", "rel.surface_gap", "st.curvature", "st.highway", "st.lane", "st.lane_width", "st.sight_distance"]
          params := ["p.perception_reaction_time", "p.stopping_deceleration_dry", "p.stopping_deceleration_wet", "p.stopping_deceleration_ice", "p.curve_lateral_acceleration", "p.lane_keeping_deviation_per_speed", "p.headlamp_sight_distance"]
          convention := "stopping sight distance and side-friction design models (AASHTO): the speed v (kin.speed) of a vehicle on a highway (rel.occupies, st.highway) is no greater than reasonable or proper where (1) its stopping distance v·p.perception_reaction_time + v²/(2d) is within the distance it can see, the least of st.sight_distance, env.visibility and, in darkness (env.darkness), p.headlamp_sight_distance, the deceleration d selected by the surface and weather: p.stopping_deceleration_ice on ice or snow (env.ice_or_snow), else p.stopping_deceleration_wet on a wet road or in precipitation (env.wet_road, env.precipitation), else p.stopping_deceleration_dry; (2) for the traffic, its stopping distance is within the gap (rel.surface_gap) to each road user, of any class, in its path ahead (drv.interaction.in_path_ahead) plus that road user's own stopping distance at d; (3) in a bend, v²·st.curvature is at most p.curve_lateral_acceleration; (4) for the width, v·p.lane_keeping_deviation_per_speed is at most half the margin between the width of the lane it occupies (st.lane_width, st.lane) and its own width (kin.extent). Each factor enters the bound by its degree"
          surrogate := true } ]
    residues := []
    narrowings :=
      [ { span := "r3"
          why := "st.sight_distance is a region's attribute and the record names no region for it: it is read at every highway region s occupies (the applicability's highway selection), the stopping distance within each one's sight distance."
          kind := "reading" } ]
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_600_1a
