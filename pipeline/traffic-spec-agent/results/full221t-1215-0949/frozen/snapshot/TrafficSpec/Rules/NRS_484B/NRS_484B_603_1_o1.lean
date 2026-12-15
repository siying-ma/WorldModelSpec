/-
  NRS_484B_603_1_o1 — NRS-484B-603-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (condition): 1. The fact that the speed of a vehicle is lower than the prescribed limits
    t2 (obligation): does not relieve
    t3 (subject): a driver
    t4 (standard): from the duty to decrease speed
    t5 (condition): when approaching and crossing an intersection
    t6 (condition): when approaching and going around a curve
    t7 (condition): when approaching a hill crest
    t8 (condition): when traveling upon any narrow or winding highway
    t9 (condition): or when special hazards exist or may exist with respect to pedestrians or other traffic
    t10 (condition): or by reason of weather or other highway conditions
    t11 (sibling): and speed must be decreased
    t12 (sibling): as may be necessary to avoid colliding with
    t13 (sibling): any person, vehicle or other conveyance
    t14 (sibling): on or entering a highway
    t15 (sibling): in compliance with legal requirements and the duty of all persons to use due care

  Elements (span → atoms, derived):
    t2: atoms ['kin.speed'], derived []
    t3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t5: atoms ['rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters'], derived []
    t6: atoms ['st.curvature'], derived []
    t7: atoms ['st.crest', 'st.region_geometry'], derived []
    t8: atoms ['rel.occupies', 'st.highway', 'st.lane', 'st.lane_width', 'kin.extent', 'st.curvature'], derived []
    t9: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'ru.aggregate=DEF-NRS-484A-165::pedestrian', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    t10: atoms ['env.precipitation', 'env.wet_road', 'env.ice_or_snow', 'env.visibility', 'env.darkness'], derived []

  How each span is written:
    t3: the binder's class, ru_aggregate s "DEF-NRS-484A-320::vehicle".
    t2/t4: the obligation, four bounds as the record states them. D = v·T + v²/(a + a), the divisor
      a reading parameter only (no divisor reads a measured atom); `Term.cond` selects among the
      three stopping distances (ice, else wet road or precipitation, else dry).
      (1) where (i), (iii) or (vi) holds: D ≤ st.sight_distance of every highway region s
          occupies, D ≤ env.visibility, and in darkness D ≤ p.headlamp_sight_distance (the least
          of them, written as a conjunction).
      (2) where (ii) holds: v²·curvature ≤ p.curve_lateral_acceleration.
      (3) for every lane s occupies: v·k + v·k ≤ lane width − full width of s.
      (4) for every road user o ≠ s, pedestrian or traffic member, in s's path ahead:
          D ≤ rel.surface_gap(s, o).
    Applicability: s occupies a highway (st.highway, rel.occupies) and one of
      (i) t5: s occupies an intersection, or a lane it occupies enters an intersection
          (st_lane_enters);
      (ii) t6/t8 'winding': st.curvature > p.curvature_resolution;
      (iii) t7: st_region_geometry_distance to a crest ≤ p.crest_vicinity_reach;
      (iv) t8 'narrow': a lane s occupies with w − W < 2·v·k;
      (v) t9: a pedestrian or traffic member o ≠ s in s's path ahead
          (drv.interaction.in_path_ahead), or approaching under the closest-approach primitives
          within p.conflict_horizon to a centre distance below p.conflict_clearance;
      (vi) t10: precipitation, wet road, ice or snow, darkness, or env.visibility < D.
    t1 is the node's residue.
  Choice (declared as a narrowing on t4): st.sight_distance is a region's record; "at s's
    position" is read as the sight distance of each highway region s occupies.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_603_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCrestVicinityReach : Term := .param "p.crest_vicinity_reach"
def pCurvatureResolution : Term := .param "p.curvature_resolution"
def pCurveLateralAcceleration : Term := .param "p.curve_lateral_acceleration"
def pHeadlampSightDistance : Term := .param "p.headlamp_sight_distance"
def pLaneKeepingDeviationPerSpeed : Term := .param "p.lane_keeping_deviation_per_speed"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pStoppingDecelerationDry : Term := .param "p.stopping_deceleration_dry"
def pStoppingDecelerationIce : Term := .param "p.stopping_deceleration_ice"
def pStoppingDecelerationWet : Term := .param "p.stopping_deceleration_wet"

def zeroMetres : Term := .lit Q.zero .metre

/-! ### Vocabulary of the node -/

/-- t3: s is a vehicle (DEF-NRS-484A-320::vehicle, claimed whole). -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t2: the speed of s. -/
def speedS : Term := .measure "kin_speed" [vS]

def occupies (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

def iceOrSnow : Formula := .atom "env_ice_or_snow" [] []
def wetRoad : Formula := .atom "env_wet_road" [] []
def precipitation : Formula := .atom "env_precipitation" [] []
def darkness : Formula := .atom "env_darkness" [] []
def visibility : Term := .measure "env_visibility" []

/-- t4: the stopping distance at deceleration a, D = v·T + v²/(a + a); the divisor is a reading
    parameter only, never a measured atom. -/
def stoppingAt (a : Term) : Term :=
  .add (.mul speedS pPerceptionReactionTime) (.div (.mul speedS speedS) (.add a a))

/-- t4: s's stopping distance D, its deceleration selected by the surface: ice where
    env.ice_or_snow holds, else wet where env.wet_road or env.precipitation holds, else dry. -/
def stoppingDistance : Term :=
  .cond iceOrSnow (stoppingAt pStoppingDecelerationIce)
    (.cond (.or wetRoad precipitation) (stoppingAt pStoppingDecelerationWet)
      (stoppingAt pStoppingDecelerationDry))

/-- D ≤ L. -/
def stopsWithin (bound : Term) : Formula := .cmp stoppingDistance .le bound

/-- L < D. -/
def stopsBeyond (bound : Term) : Formula := .cmp bound .lt stoppingDistance

/-- t8: s's full width (kin.extent read as full width). -/
def fullWidthS : Term := .measure "kin_extent" [vS, .lit "width"]

/-- t8/t4: the lane-keeping deviation at s's speed. -/
def laneDrift : Term := .mul speedS pLaneKeepingDeviationPerSpeed

/-- t8: the lane width less s's full width (twice the margin on each side). -/
def laneSlack (l : String) : Term := .sub (.measure "st_lane_width" [.var l]) fullWidthS

/-- t9: the road user `o` is a pedestrian or a member of the traffic aggregate. -/
def hazardMember (o : String) : Formula :=
  .or (.atom "ru_aggregate" [.var o, .lit "DEF-NRS-484A-165::pedestrian"] [])
      (.atom "ru_aggregate" [.var o, .lit "DEF-NRS-484A-285::traffic"] [])

/-- t9: `o` lies in s's path ahead. -/
def inPathAhead (o : String) : Formula := .derived "drv_interaction_in_path_ahead" [vS, .var o] []

/-! ### The circumstances of the applicability -/

/-- s's footprint is on a highway. -/
def onHighway : Formula := .existsRegion (.lit "highway") "h" (occupies "h")

/-- (i) t5: s overlaps an intersection, or occupies a lane that enters an intersection. -/
def atIntersection : Formula :=
  .or (.existsRegion (.lit "intersection") "xIn" (occupies "xIn"))
      (.existsRegion (.lit "lane") "lApproach"
        (.and (occupies "lApproach")
          (.existsRegion (.lit "intersection") "xAhead"
            (.atom "st_lane_enters" [.var "lApproach", .var "xAhead"] []))))

/-- (ii) t6/t8: the curvature at s's position stands clear of the resolution. -/
def onCurve : Formula := .cmp (.measure "st_curvature" [vS]) .gt pCurvatureResolution

/-- (iii) t7: s's body within the crest-vicinity reach of a crest. -/
def nearCrest : Formula :=
  .existsRegion (.lit "crest") "c"
    (.cmp (.measure "st_region_geometry_distance" [vS, .var "c"]) .le pCrestVicinityReach)

/-- (iv) t8: s occupies a lane whose width less s's full width leaves on each side a margin below
    s's speed times the lane-keeping deviation: (w − W)/2 < v·k, written w − W < v·k + v·k. -/
def narrowLane : Formula :=
  .existsRegion (.lit "lane") "lNarrow"
    (.and (occupies "lNarrow") (.cmp (laneSlack "lNarrow") .lt (.add laneDrift laneDrift)))

/-- (v) t9: a pedestrian or traffic member other than s lies in s's path ahead, or approaches s
    within the conflict horizon to a closest-approach centre distance below the conflict clearance. -/
def hazardPresent : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (hazardMember "o")
        (.or (inPathAhead "o")
          (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
                  .lt pConflictClearance)))))

/-- (vi) t10: precipitation, a wet or icy/snow-covered road, darkness, or a visibility distance
    below s's stopping distance D. -/
def weatherOrConditions : Formula :=
  .or precipitation (.or wetRoad (.or iceOrSnow (.or darkness (stopsBeyond visibility))))

/-- Applicability: s on a highway and at least one of the circumstances (i)–(vi). t1 is a residue. -/
def applicability : Formula :=
  .and onHighway
    (.or atIntersection (.or onCurve (.or nearCrest (.or narrowLane (.or hazardPresent weatherOrConditions)))))

/-! ### The obligation (t2, t4) -/

/-- (1) where (i), (iii) or (vi) holds, D is at most the sight limit: the sight distance recorded
    for each highway region s occupies, the visibility distance, and in darkness the low-beam reach. -/
def withinSight : Formula :=
  .implies (.or atIntersection (.or nearCrest weatherOrConditions))
    (.and (.forallRegion (.lit "highway") "hSight"
            (.implies (occupies "hSight") (stopsWithin (.measure "st_sight_distance" [.var "hSight"]))))
      (.and (stopsWithin visibility)
            (.implies darkness (stopsWithin pHeadlampSightDistance))))

/-- (2) where (ii) holds, v² · curvature is at most the curve lateral acceleration. -/
def withinCurve : Formula :=
  .implies onCurve
    (.cmp (.mul (.mul speedS speedS) (.measure "st_curvature" [vS])) .le pCurveLateralAcceleration)

/-- (3) for every lane s occupies, v·k ≤ (w − W)/2, written v·k + v·k ≤ w − W. -/
def withinLane : Formula :=
  .forallRegion (.lit "lane") "lKeep"
    (.implies (occupies "lKeep") (.cmp (.add laneDrift laneDrift) .le (laneSlack "lKeep")))

/-- (4) for every pedestrian or traffic member in s's path ahead, D is at most the surface gap. -/
def withinGap : Formula :=
  .forallUser "oPath"
    (.implies (.and (.not (.same (.var "oPath") vS)) (.and (hazardMember "oPath") (inPathAhead "oPath")))
      (stopsWithin (.measure "rel_surface_gap" [vS, .var "oPath"])))

def obligation : Formula :=
  .and withinSight (.and withinCurve (.and withinLane withinGap))

def rule : Rule :=
  { id := "NRS_484B_603_1_o1"
    laws := ["NRS-484B-603-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the duty to decrease speed"
          concepts := ["drv.interaction.in_path_ahead", "env.darkness", "env.ice_or_snow", "env.visibility", "env.wet_road", "kin.extent", "kin.speed", "rel.surface_gap", "st.curvature", "st.lane_width", "st.sight_distance"]
          params := ["p.perception_reaction_time", "p.stopping_deceleration_dry", "p.stopping_deceleration_wet", "p.stopping_deceleration_ice", "p.headlamp_sight_distance", "p.curve_lateral_acceleration", "p.lane_keeping_deviation_per_speed"]
          convention := "the speed is decreased enough where it is at most every bound the present circumstances set: the stopping sight distance model (perception-reaction time at speed plus braking at a surface-dependent deceleration) against the distance the driver can see (the sight distance of the place, the visibility distance, and in darkness the low-beam reach) and against the gap to a pedestrian or traffic member in the path ahead; the side-friction model of horizontal curve design against the curvature; and the lane-keeping deviation per unit of speed against the lateral margin the lane leaves"
          surrogate := true } ]
    residues := ["the words say only that a speed below the posted limits does not lift the duty; the duty is the same whatever the speed's relation to the limits, so they add no condition"]  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "t4"
          why := "'st.sight_distance at s's position' is read as the sight distance the source records for each highway region s occupies; D must be within every one of them"
          kind := "reading" } ]
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_603_1_o1
