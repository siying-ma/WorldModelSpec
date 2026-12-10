/-
  NRS_484B_603_1 — NRS-484B-603-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (boilerplate): 1.
    h2 (boilerplate): The fact that the speed of
    h3 (subject): a vehicle
    h4 (condition): is lower than the prescribed limits does not relieve
    h5 (subject): a driver
    h6 (obligation): from the duty to decrease speed
    h7 (trigger): when approaching and crossing an intersection,
    h8 (trigger): when approaching and going around a curve,
    h9 (trigger): when approaching a hill crest,
    h10 (standard): when traveling upon any narrow or winding highway,
    h11 (standard): or when special hazards exist or may exist with respect to
    h12 (condition): pedestrians
    h13 (condition): or other traffic,
    h14 (standard): or by reason of weather or other highway conditions,
    h15 (standard): and speed must be decreased as may be necessary to avoid colliding with any person, vehicle or other conveyance on or entering a highway in compliance with legal requirements and the duty of all persons to use due care.

  Elements (span → atoms, derived):
    h3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h6: atoms ['kin.accel_longitudinal'], derived []
    h7: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived []
    h8: atoms ['st.curvature', 'kin.path_length'], derived []
    h9: atoms ['st.crest', 'st.region_geometry', 'kin.position', 'kin.velocity'], derived []
    h12: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    h13: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived []

  Compositions (span → node, as, map):
    h15: NRS_484B_600_1a as compliance map {'s': 's'}

  How each is written:
    h3/h5  the class of s: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    h7     some intersection i that s's footprint overlaps (crossing), or that a travel region c s
           occupies enters at its entrance end (`st_lane_enters c i`, approaching). The carrier
           ranges over `travel_region` as the element names it; inside an existential the
           lane-first guard of the `st.lane_enters` contract changes no decided value (a lane that
           enters makes the disjunct true whatever a roadway beneath it records), so it is not
           written.
    h8+h10 (winding) one leaf: the curvature at s's position above p.curvature_resolution at some
           observation within p.curve_approach_reach of path s travels ahead (`within .path`,
           which reads kin.path_length and includes the judged observation): going around a curve
           and travelling a winding highway are the judged observation's value, approaching a curve
           a later one in the window.
    h9     some crest k with `st_region_geometry_distance s k` at most p.crest_vicinity_reach and
           s's velocity pointing toward k's reference point: v·c > v·p (kin.velocity,
           st_region_geometry reference point, kin.position), the dot product of the velocity with
           the offset from s to the crest positive, written without a literal.
    h10    (narrow) some lane s occupies whose st.lane_width is at most p.narrow_lane_width, or some
           zone sign of kind narrow_highway governing a travel region s occupies.
    h11–13 some pedestrian p (DEF-NRS-484A-165) whose body lies within p.pedestrian_vicinity_reach
           of s's (rel.surface_gap distance) or whose centre closes on s's within
           p.pedestrian_crossing_conflict_horizon to below p.pedestrian_crossing_conflict_clearance;
           or some member o of the traffic (DEF-NRS-484A-285) other than s closing on s within
           p.conflict_horizon to below p.conflict_clearance (prim.closest_approach_within and
           prim.closest_approach_distance).
    h14    rain or snow falling, wet, icy or snow-covered road, darkness, or env.visibility below
           p.headlamp_sight_distance.
    h4     residue (the plan's).
    Obligation (h6, h15): s complies with NRS_484B_600_1a (`.rule`, map s ↦ s), or s decreases
           its speed: kin.accel_longitudinal below minus p.deceleration_resolution.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_603_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCrestVicinityReach : Term := .param "p.crest_vicinity_reach"
def pCurvatureResolution : Term := .param "p.curvature_resolution"
def pCurveApproachReach : Term := .param "p.curve_approach_reach"
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pHeadlampSightDistance : Term := .param "p.headlamp_sight_distance"
def pNarrowLaneWidth : Term := .param "p.narrow_lane_width"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"
def pPedestrianVicinityReach : Term := .param "p.pedestrian_vicinity_reach"

def zeroMetres : Term := .lit Q.zero .metre

def occupies (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- h7: s crosses an intersection (its footprint overlaps it) or approaches it (occupies a carrier
    whose entrance end is it). -/
def atIntersection : Formula :=
  .existsRegion (.lit "intersection") "i"
    (.or (occupies "s" "i")
      (.existsRegion (.lit "travel_region") "c"
        (.and (occupies "s" "c") (.atom "st_lane_enters" [.var "c", .var "i"] []))))

/-- h8, h10 (winding): the roadway's curvature above the resolution here or within the approach
    distance s travels ahead. -/
def curveHereOrAhead : Formula :=
  .within .path pCurveApproachReach "s"
    (.cmp (.measure "st_curvature" [vS]) .gt pCurvatureResolution)

/-- h9: a crest within the vicinity reach of s's body, s moving toward its reference point. -/
def approachingCrest : Formula :=
  let vx : Term := .measure "kin_velocity" [vS, .lit "x"]
  let vy : Term := .measure "kin_velocity" [vS, .lit "y"]
  let cx : Term := .measure "st_region_geometry" [.var "k", .lit "x"]
  let cy : Term := .measure "st_region_geometry" [.var "k", .lit "y"]
  let px : Term := .measure "kin_position" [vS, .lit "x"]
  let py : Term := .measure "kin_position" [vS, .lit "y"]
  .existsRegion (.lit "crest") "k"
    (.and (.cmp (.measure "st_region_geometry_distance" [vS, .var "k"]) .le pCrestVicinityReach)
      (.cmp (.add (.mul vx cx) (.mul vy cy)) .gt (.add (.mul vx px) (.mul vy py))))

/-- h10 (narrow): the lane s occupies no wider than the narrow width, or a narrow-highway zone
    sign governing a travel region s occupies. -/
def narrowHighway : Formula :=
  .or
    (.existsRegion (.lit "lane") "l"
      (.and (occupies "s" "l") (.cmp (.measure "st_lane_width" [.var "l"]) .le pNarrowLaneWidth)))
    (.existsDevice (.lit "zone_sign") "d"
      (.and (.atom "dev_zone_sign_kind" [.var "d", .lit "narrow_highway"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] []) (occupies "s" "r")))))

/-- h11, h12: a special hazard with respect to a pedestrian. -/
def pedestrianHazard : Formula :=
  .existsUser "p"
    (.and (.atom "ru_aggregate" [.var "p", .lit "DEF-NRS-484A-165::pedestrian"] [])
      (.or (.cmp (.measure "rel_surface_gap" [vS, .var "p"]) .le pPedestrianVicinityReach)
        (.and (.derived "prim_closest_approach_within" [vS, .var "p"] [pPedestrianCrossingConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "p"] [pPedestrianCrossingConflictHorizon])
            .lt pPedestrianCrossingConflictClearance))))

/-- h11, h13: a special hazard with respect to another member of the traffic. -/
def trafficHazard : Formula :=
  .existsUser "o"
    (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same (.var "o") vS))
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
            .lt pConflictClearance))))

/-- h14: weather or other highway conditions. -/
def weatherOrSurface : Formula :=
  .or (.atom "env_precipitation" [] [])
    (.or (.atom "env_wet_road" [] [])
      (.or (.atom "env_ice_or_snow" [] [])
        (.or (.atom "env_darkness" [] [])
          (.cmp (.measure "env_visibility" []) .lt pHeadlampSightDistance))))

/-- Applicability: h7, h8, h9 (triggers); h10, h11–h13, h14 (standards: the listed situations). -/
def applicability : Formula :=
  .or atIntersection
    (.or curveHereOrAhead
      (.or approachingCrest
        (.or narrowHighway
          (.or pedestrianHazard
            (.or trafficHazard weatherOrSurface)))))

/-- Obligation: h15 (compliance with NRS_484B_600_1a) or h6 (decreasing speed). -/
def obligation : Formula :=
  .or (.rule "NRS_484B_600_1a" [("s", "s")])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .lt (.neg pDecelerationResolution))

def rule : Rule :=
  { id := "NRS_484B_603_1"
    laws := ["NRS-484B-603-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "narrow or winding highway"
          concepts := ["dev.governs", "dev.zone_sign", "rel.occupies", "st.curvature", "st.lane", "st.lane_width", "st.travel_region"]
          params := ["p.narrow_lane_width", "p.curvature_resolution"]
          convention := "road design: a highway is narrow where the lane s occupies is no wider than p.narrow_lane_width (st.lane_width), the minimum lane width of design standards, or where a narrow_highway zone sign governs a travel region s overlaps; it is winding where the curvature at s's position exceeds p.curvature_resolution"
          surrogate := false }
      , { standard := "special hazards exist or may exist"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "rel.surface_gap"]
          params := ["p.pedestrian_vicinity_reach", "p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: a special hazard exists with respect to a pedestrian whose body lies within p.pedestrian_vicinity_reach of s's body (rel.surface_gap; one that may exist) or that approaches s within p.pedestrian_crossing_conflict_horizon to below p.pedestrian_crossing_conflict_clearance, and with respect to another member of the traffic that approaches s within p.conflict_horizon to below p.conflict_clearance"
          surrogate := false }
      , { standard := "weather or other highway conditions"
          concepts := ["env.darkness", "env.ice_or_snow", "env.precipitation", "env.visibility", "env.wet_road"]
          params := ["p.headlamp_sight_distance"]
          convention := "weather and surface hazards of speed-management practice: a hazard by reason of weather or highway conditions exists while rain or snow falls, the surface is wet, icy or snow-covered, it is dark, or the visibility distance (env.visibility) is below p.headlamp_sight_distance, the distance a low beam lights"
          surrogate := false } ]
    residues := ["the duty applies whatever s's speed relative to the limits; the words remove a defence and add no condition, so the duty is the same with or without them"]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_603_1
