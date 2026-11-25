/-
  NRS_484B_600_1a — NRS-484B-600-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): It is unlawful for any person to drive or operate a vehicle of any kind or character at:
    s2 (obligation): A rate of speed
    s3 (standard): greater than is reasonable or proper, having due regard for
    s4 (condition): the traffic,
    s5 (condition): surface and width of the highway, the weather and other highway conditions.

  Elements (span → atoms, derived):
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap'], derived []
    s5: atoms ['env.ice_or_snow', 'env.wet_road', 'env.precipitation', 'env.visibility', 'st.sight_distance', 'st.curvature', 'st.lane', 'st.lane_width', 'rel.occupies', 'kin.extent'], derived []
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['kin.speed'], derived []

  How each span is written:
    s1 — the class of `ego`: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`. The applicability adds
         nothing (`.tt`): the surrogate standard is the whole duty, and s4/s5 are the factors the
         standard has regard to, written inside the obligation.
    s2 — `kin_speed ego`, read through the stopping distance, the lateral acceleration and the lane
         margin.
    s3 — the operationalization, as the record's obligation states it:
         SD = `Term.cond` over `env_ice_or_snow`, then `env_wet_road ∨ env_precipitation`, selecting
         `drv_motion_stopping_distance(ego; p.stopping_sight_reaction_time, D)` with D the icy, wet
         or dry deceleration (the concept takes constant parameters, so the selection is among three
         calls); LAT the same selection among the three side accelerations. The obligation is the
         conjunction of
         (2) SD ≤ env_visibility;
         (1)+(5) for every lane `l` ego occupies (`forallRegion lane`, `rel_occupies ego l`):
             SD ≤ st_sight_distance l, and
             kin_speed ego · p.basic_speed_lane_margin_time ≤ st_lane_width l − kin_extent ego width;
         (3) for every road user `k` (not `same ego k`) of the traffic aggregate with
             prim_closest_approach_within(ego, k; horizon) and
             prim_closest_approach_distance(ego, k; horizon) < p.right_of_way_clearance:
             SD ≤ rel_surface_gap(ego, k) (the distance, no component);
         (4) st_curvature ego · speed · speed ≤ LAT.
    s4/s5 — written inside the obligation as above, each atom by its contract.

  Choice the record left open (declared in `narrowings`):
    s3 — "st.sight_distance at the vehicle's position": the atom is a region's measure; the
         position is read as each lane the vehicle occupies (the only region the node claims and
         anchors to ego through rel.occupies), so where the vehicle occupies no lane the sight
         distance bound reads nothing, as the record already says of the width bound.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_600_1a

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"
def vLane : Arg := .var "l"
def vOther : Arg := .var "k"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pBasicSpeedConflictHorizon : Term := .param "p.basic_speed_conflict_horizon"
def pBasicSpeedDecelDry : Term := .param "p.basic_speed_decel_dry"
def pBasicSpeedDecelIce : Term := .param "p.basic_speed_decel_ice"
def pBasicSpeedDecelWet : Term := .param "p.basic_speed_decel_wet"
def pBasicSpeedLaneMarginTime : Term := .param "p.basic_speed_lane_margin_time"
def pBasicSpeedLateralAccelDry : Term := .param "p.basic_speed_lateral_accel_dry"
def pBasicSpeedLateralAccelIce : Term := .param "p.basic_speed_lateral_accel_ice"
def pBasicSpeedLateralAccelWet : Term := .param "p.basic_speed_lateral_accel_wet"
def pRightOfWayClearance : Term := .param "p.right_of_way_clearance"
def pStoppingSightReactionTime : Term := .param "p.stopping_sight_reaction_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: the standard is the whole duty (surrogate); s4 and s5 are the factors the
    standard has regard to and are read inside the obligation. -/
def applicability : Formula := .tt

/-- Surface states (s5): icy or snow-covered; else wet road or precipitation. -/
def iceOrSnow : Formula := .atom "env_ice_or_snow" [] []
def wetOrPrecipitation : Formula := .or (.atom "env_wet_road" [] []) (.atom "env_precipitation" [] [])

/-- Speed of ego (s2). -/
def speed : Term := .measure "kin_speed" [vEgo]

/-- The stopping distance with a given deceleration. -/
def stoppingWith (decel : Term) : Term :=
  .quantity "drv_motion_stopping_distance" [vEgo] [pStoppingSightReactionTime, decel]

/-- SD: the stopping distance with the deceleration the surface selects. -/
def stoppingDistance : Term :=
  .cond iceOrSnow (stoppingWith pBasicSpeedDecelIce)
    (.cond wetOrPrecipitation (stoppingWith pBasicSpeedDecelWet) (stoppingWith pBasicSpeedDecelDry))

/-- LAT: the side acceleration the surface selects. -/
def lateralBound : Term :=
  .cond iceOrSnow pBasicSpeedLateralAccelIce
    (.cond wetOrPrecipitation pBasicSpeedLateralAccelWet pBasicSpeedLateralAccelDry)

/-- (2) SD within the visibility distance (weather). -/
def visibilityBound : Formula :=
  .cmp stoppingDistance .le (.measure "env_visibility" [])

/-- (1) and (5): in every lane ego occupies, SD within the sight distance there (other highway
    conditions), and the speed's lane margin within the lane width less ego's width (width). -/
def laneBounds : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.atom "rel_occupies" [vEgo, vLane] [])
      (.and
        (.cmp stoppingDistance .le (.measure "st_sight_distance" [vLane]))
        (.cmp (.mul speed pBasicSpeedLaneMarginTime) .le
          (.sub (.measure "st_lane_width" [vLane]) (.measure "kin_extent" [vEgo, .lit "width"])))))

/-- (3) SD within the surface gap to every member of traffic on a conflict course with ego. -/
def trafficBound : Formula :=
  .forallUser "k"
    (.implies
      (.and (.not (.same vEgo vOther))
        (.and (.atom "ru_aggregate" [vOther, .lit "DEF-NRS-484A-285::traffic"] [])
          (.and (.derived "prim_closest_approach_within" [vEgo, vOther] [pBasicSpeedConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vEgo, vOther] [pBasicSpeedConflictHorizon])
              .lt pRightOfWayClearance))))
      (.cmp stoppingDistance .le (.measure "rel_surface_gap" [vEgo, vOther])))

/-- (4) The lateral acceleration on the curve within the side acceleration the surface selects. -/
def curveBound : Formula :=
  .cmp (.mul (.mul (.measure "st_curvature" [vEgo]) speed) speed) .le lateralBound

/-- Obligation: s2 (obligation): A rate of speed; s3 (standard): greater than is reasonable or proper, having due regard for -/
def obligation : Formula :=
  .and visibilityBound (.and laneBounds (.and trafficBound curveBound))

def rule : Rule :=
  { id := "NRS_484B_600_1a"
    laws := ["NRS-484B-600-1a"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "a rate of speed greater than is reasonable or proper, having due regard for the traffic, surface and width of the highway, the weather and other highway conditions"
          concepts := ["drv.motion.stopping_distance", "env.ice_or_snow", "env.precipitation", "env.visibility", "env.wet_road", "kin.extent", "kin.speed", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.occupies", "rel.surface_gap", "st.curvature", "st.lane", "st.lane_width", "st.sight_distance"]
          params := ["p.stopping_sight_reaction_time", "p.basic_speed_decel_dry", "p.basic_speed_decel_wet", "p.basic_speed_decel_ice", "p.basic_speed_lateral_accel_dry", "p.basic_speed_lateral_accel_wet", "p.basic_speed_lateral_accel_ice", "p.basic_speed_conflict_horizon", "p.right_of_way_clearance", "p.basic_speed_lane_margin_time"]
          convention := "Assured-clear-distance and curve-speed reading. The stopping distance SD = drv.motion.stopping_distance(ego; reaction time p.stopping_sight_reaction_time, deceleration selected by the surface: p.basic_speed_decel_ice where env.ice_or_snow, else p.basic_speed_decel_wet where env.wet_road or env.precipitation, else p.basic_speed_decel_dry) must not exceed (1) the sight distance at the vehicle's position (st.sight_distance; other highway conditions), (2) the visibility distance (env.visibility; weather), and (3) the surface gap (rel.surface_gap) to every member of traffic (ru.aggregate=DEF-NRS-484A-285::traffic) on a conflict course with it, whose centres approach within p.basic_speed_conflict_horizon (prim.closest_approach_within) to a centre distance below p.right_of_way_clearance (prim.closest_approach_distance) (traffic); (4) the lateral acceleration on the curve, st.curvature times the speed squared, must not exceed the side acceleration selected by the same surface states among p.basic_speed_lateral_accel_ice / _wet / _dry (surface, weather, other highway conditions); (5) in every lane the vehicle occupies (st.lane, rel.occupies), its speed times p.basic_speed_lane_margin_time must not exceed the lane width (st.lane_width) less its own width (kin.extent) (width). Each magnitude moves its bound; the surface states select among bounds. Sources: AASHTO stopping sight distance model, curve side-friction studies, traffic conflict technique, lane-keeping studies."
          surrogate := true } ]
    residues := []
    narrowings :=
      [ { span := "s3"
          why := "st.sight_distance is a region's measure; 'the sight distance at the vehicle's position' is read as the sight distance of each lane the vehicle occupies (rel.occupies), so where the vehicle occupies no lane the sight-distance bound reads nothing, as the record already reads the width bound."
          kind := "reading" } ]
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_600_1a
