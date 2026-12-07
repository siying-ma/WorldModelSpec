/-
  NRS_484B_603_1 — NRS-484B-603-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (boilerplate): 1. The fact that the speed of
    a2 (subject): a vehicle
    a3 (condition): is lower than the prescribed limits does not relieve
    a4 (subject): a driver
    a5 (obligation): from the duty to decrease speed
    a6 (condition): when approaching and crossing an intersection,
    a7 (condition): when approaching and going around a curve,
    a8 (condition): when approaching a hill crest,
    a9 (standard): when traveling upon any narrow or winding highway,
    a10 (standard): or when special hazards exist or may exist with respect to pedestrians or other traffic,
    a11 (condition): or by reason of weather or other highway conditions,
    a12 (standard): and speed must be decreased as may be necessary to avoid colliding with any person, vehicle or other conveyance on or entering a highway
    a13 (standard): in compliance with legal requirements and the duty of all persons to use due care.

  Elements (span → atoms, derived):
    a2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a5: atoms ['kin.speed'], derived []
    a6: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'st.on_way', 'st.highway', 'st.sight_along_way'], derived []
    a7: atoms ['st.curvature', 'st.sight_distance'], derived []
    a8: atoms ['st.crest', 'st.region_geometry', 'st.sight_distance'], derived []
    a11: atoms ['env.precipitation', 'env.wet_road', 'env.ice_or_snow', 'env.visibility', 'env.darkness'], derived []

  How each is written:
    a2, a4: the binder's class, ru_aggregate with DEF-NRS-484A-320::vehicle.
    a3: residue; no condition. Applicability is `.tt`: the record reads the occasions as factors of
        one bound that holds at every observation of a vehicle.
    a5: kin_speed, read by its outcome (the record's narrowing).
    a11/a12: the stopping distance d = v·T + v²/(2a) with a selected by Term.cond: ice or snow →
        p.stopping_deceleration_ice, wet road or precipitation → wet, else dry; d ≤ env_visibility;
        in darkness d ≤ p.headlamp_sight_distance.
    a12/a13: for every road user o of the scene in s's path ahead (drv.interaction.in_path_ahead)
        whose footprint overlaps a highway, d ≤ rel_surface_gap(s, o).
    a10: for every road user q whose centre approaches s's within p.conflict_horizon
        (prim.closest_approach_within) to a centre distance below p.conflict_clearance
        (prim.closest_approach_distance), d ≤ rel_surface_gap(s, q). The record names the pedestrian
        and traffic aggregates, which it does not claim; every road user of the scene is read (traffic
        covers every road-user class).
    a6/a7/a8/a12: where s overlaps an intersection or a travel region entering one (st_lane_enters),
        is within p.crest_vicinity_reach of a crest (st_region_geometry_distance), or its curvature
        exceeds p.curvature_resolution, d ≤ st_sight_distance of every travel region s occupies
        (narrowing 1); at an intersection, d ≤ st_sight_along_way of each highway the intersection
        lies on that s does not occupy (narrowing 2).
    a9: v·v·st_curvature ≤ p.curve_lateral_acceleration; in every lane s occupies,
        st_lane_width − width(s) ≥ 2·v·p.lane_keeping_deviation_per_speed (the factor 2 written as a
        sum, no literal).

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
def pCurveLateralAcceleration : Term := .param "p.curve_lateral_acceleration"
def pHeadlampSightDistance : Term := .param "p.headlamp_sight_distance"
def pLaneKeepingDeviationPerSpeed : Term := .param "p.lane_keeping_deviation_per_speed"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pStoppingDecelerationDry : Term := .param "p.stopping_deceleration_dry"
def pStoppingDecelerationIce : Term := .param "p.stopping_deceleration_ice"
def pStoppingDecelerationWet : Term := .param "p.stopping_deceleration_wet"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s` (a2, a4): ru.aggregate=DEF-NRS-484A-320::vehicle, the admitted aggregate claimed
    whole; the driver is read through the vehicle it controls. -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: the record reads the occasions (a6, a7, a8, a11) as factors of one bound that
    holds at every observation of a vehicle, so nothing beyond the class is required here; a3 is a
    residue (no condition is read). -/
def applicability : Formula := .tt

-- ---------------------------------------------------------------------------------------------
-- a5, a12: the speed and the stopping distance it implies.
-- ---------------------------------------------------------------------------------------------

/-- a5: the speed the vehicle travels at (kin.speed). -/
def speed : Term := .measure "kin_speed" [vS]

/-- a11, a12: the surface deceleration — ice or snow, else wet surface or precipitation, else dry. -/
def deceleration : Term :=
  .cond (.atom "env_ice_or_snow" [] [])
    pStoppingDecelerationIce
    (.cond (.or (.atom "env_wet_road" [] []) (.atom "env_precipitation" [] []))
      pStoppingDecelerationWet
      pStoppingDecelerationDry)

/-- a12: the stopping distance d = v·p.perception_reaction_time + v²/(2a); the divisor reads only
    reading parameters. -/
def stoppingDistance : Term :=
  .add (.mul speed pPerceptionReactionTime)
       (.div (.mul speed speed) (.add deceleration deceleration))

/-- The stopping distance is at most the bound `g`. -/
def stopsWithin (g : Term) : Formula := .cmp stoppingDistance .le g

/-- The body gap from `s` to road user `o` (rel.surface_gap, the distance). -/
def gapTo (o : String) : Term := .measure "rel_surface_gap" [vS, .var o]

-- ---------------------------------------------------------------------------------------------
-- a12, a13: every road user on a highway in the path ahead.
-- ---------------------------------------------------------------------------------------------

/-- a12, a13: toward every road user of the scene that lies in s's path ahead with its footprint
    on a highway, the stopping distance is at most the body gap. -/
def pathAheadBound : Formula :=
  .forallUser "o"
    (.implies
      (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
            (.existsRegion (.lit "highway") "h" (.atom "rel_occupies" [.var "o", .var "h"] [])))
      (stopsWithin (gapTo "o")))

-- ---------------------------------------------------------------------------------------------
-- a10: special hazards — a road user approaching within the conflict horizon to below the
-- conflict clearance.
-- ---------------------------------------------------------------------------------------------

def conflictBound : Formula :=
  .forallUser "q"
    (.implies
      (.and (.derived "prim_closest_approach_within" [vS, .var "q"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "q"] [pConflictHorizon])
              .lt pConflictClearance))
      (stopsWithin (gapTo "q")))

-- ---------------------------------------------------------------------------------------------
-- a11, a12: visibility and darkness bound the distance seen.
-- ---------------------------------------------------------------------------------------------

def visibilityBound : Formula := stopsWithin (.measure "env_visibility" [])

def darknessBound : Formula :=
  .implies (.atom "env_darkness" [] []) (stopsWithin pHeadlampSightDistance)

-- ---------------------------------------------------------------------------------------------
-- a6, a7, a8, a12: the occasions on which the sight distance at s's position bounds d.
-- ---------------------------------------------------------------------------------------------

/-- a6: s overlaps intersection `i`, or a carrier (a travel region) it occupies enters `i`. -/
def approaches (i c : String) : Formula :=
  .or (.atom "rel_occupies" [vS, .var i] [])
      (.existsRegion (.lit "travel_region") c
        (.and (.atom "rel_occupies" [vS, .var c] [])
              (.atom "st_lane_enters" [.var c, .var i] [])))

/-- a6: approaching or crossing some intersection. -/
def atIntersection : Formula :=
  .existsRegion (.lit "intersection") "i" (approaches "i" "c")

/-- a8: within p.crest_vicinity_reach of a crest (ground distance, st.region_geometry). -/
def nearCrest : Formula :=
  .existsRegion (.lit "crest") "k"
    (.cmp (.measure "st_region_geometry_distance" [vS, .var "k"]) .le pCrestVicinityReach)

/-- a7, a9: the horizontal curvature at s's position. -/
def curvature : Term := .measure "st_curvature" [vS]

/-- a7, a12: on a curve — curvature above the map resolution. -/
def onCurve : Formula := .cmp curvature .gt pCurvatureResolution

/-- a12: the sight distance at s's position — of every travel region s occupies — bounds d. -/
def sightAtPosition : Formula :=
  .forallRegion (.lit "travel_region") "r"
    (.implies (.atom "rel_occupies" [vS, .var "r"] [])
      (stopsWithin (.measure "st_sight_distance" [.var "r"])))

def sightBound : Formula :=
  .implies (.or atIntersection (.or nearCrest onCurve)) sightAtPosition

/-- a6, a12: at an intersection, the sight along each other highway the intersection lies on
    (a highway s's footprint does not overlap) bounds d. -/
def crossingSightBound : Formula :=
  .forallRegion (.lit "intersection") "j"
    (.implies (approaches "j" "e")
      (.forallRegion (.lit "highway") "w"
        (.implies
          (.and (.atom "st_on_way" [.var "j", .var "w"] [])
                (.not (.atom "rel_occupies" [vS, .var "w"] [])))
          (stopsWithin (.measure "st_sight_along_way" [vS, .var "w"])))))

-- ---------------------------------------------------------------------------------------------
-- a9: narrow or winding highway.
-- ---------------------------------------------------------------------------------------------

/-- Winding: v² · curvature ≤ p.curve_lateral_acceleration. -/
def curveBound : Formula :=
  .cmp (.mul (.mul speed speed) curvature) .le pCurveLateralAcceleration

/-- Narrow: in every lane s occupies, lane width less s's width ≥ 2 · v · p.lane_keeping_deviation_per_speed. -/
def laneMarginBound : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.atom "rel_occupies" [vS, .var "l"] [])
      (.cmp (.sub (.measure "st_lane_width" [.var "l"]) (.measure "kin_extent" [vS, .lit "width"]))
        .ge
        (.add (.mul speed pLaneKeepingDeviationPerSpeed) (.mul speed pLaneKeepingDeviationPerSpeed))))

/-- Obligation: a5 read by its outcome — s's speed meets every bound at the observation. -/
def obligation : Formula :=
  .and pathAheadBound
    (.and conflictBound
      (.and visibilityBound
        (.and darknessBound
          (.and sightBound
            (.and crossingSightBound
              (.and curveBound laneMarginBound))))))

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
          concepts := ["kin.extent", "rel.occupies", "st.curvature", "st.lane", "st.lane_width"]
          params := ["p.lane_keeping_deviation_per_speed", "p.curve_lateral_acceleration", "p.curvature_resolution"]
          convention := "Narrow is read by degree through the lateral margin: where the vehicle occupies a lane, the lane's width (st.lane_width) less the vehicle's width (kin.extent) must be at least twice its speed times p.lane_keeping_deviation_per_speed (the lane-keeping deviation grows with speed). Winding is read through the curvature at its position (st.curvature): the speed squared times the curvature must not exceed p.curve_lateral_acceleration (horizontal curve side-friction design); a curvature above p.curvature_resolution marks a curve that limits the view (a12)."
          surrogate := false }
      , { standard := "special hazards exist or may exist with respect to pedestrians or other traffic"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within", "rel.surface_gap"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.perception_reaction_time"]
          convention := "A special hazard is a pedestrian (admitted aggregate DEF-NRS-484A-165::pedestrian) or other road user of the traffic aggregate (DEF-NRS-484A-285::traffic) whose centre approaches the vehicle's within p.conflict_horizon to a closest-approach distance below p.conflict_clearance (traffic-conflict technique time-to-collision threshold); for each such road user the vehicle's stopping distance at its speed (perception-reaction time plus braking at the surface deceleration of a12) must not exceed the gap between their bodies (rel.surface_gap)."
          surrogate := false }
      , { standard := "speed must be decreased as may be necessary to avoid colliding"
          concepts := ["drv.interaction.in_path_ahead", "env.darkness", "env.ice_or_snow", "env.precipitation", "env.visibility", "env.wet_road", "kin.speed", "rel.occupies", "rel.surface_gap", "st.highway", "st.sight_distance"]
          params := ["p.perception_reaction_time", "p.stopping_deceleration_dry", "p.stopping_deceleration_wet", "p.stopping_deceleration_ice", "p.headlamp_sight_distance", "p.crest_vicinity_reach"]
          convention := "Stopping-sight-distance model: the stopping distance d = v·p.perception_reaction_time + v²/(2a), a being p.stopping_deceleration_ice on an icy or snow-covered surface, p.stopping_deceleration_wet on a wet surface or under precipitation, p.stopping_deceleration_dry otherwise (Term.cond). At every observation d must not exceed the body gap (rel.surface_gap) to every road user of the scene, of any class, that lies in the vehicle's path ahead (drv.interaction.in_path_ahead) with its footprint on a highway; must not exceed env.visibility; and in darkness must not exceed p.headlamp_sight_distance. Where the vehicle overlaps an intersection or a carrier entering one, lies within p.crest_vicinity_reach of a crest, or is on a curve (curvature above p.curvature_resolution), d must not exceed st.sight_distance at its position, and at an intersection also st.sight_along_way of each other highway the intersection lies on."
          surrogate := true }
      , { standard := "the duty of all persons to use due care"
          concepts := ["drv.interaction.in_path_ahead", "kin.speed", "rel.surface_gap"]
          params := ["p.perception_reaction_time", "p.stopping_deceleration_dry"]
          convention := "Due care, a standard of the driver's state of mind, has only a surrogate: it is read through the same stopping-distance bound of a12 (perception-reaction time plus braking), which the vehicle's speed must meet toward every road user in its path ahead."
          surrogate := true } ]
    residues := ["The words deny that a speed below the prescribed limits relieves the duty: the duty is the same whatever the posted limit, so no condition is read."]  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "a12"
          why := "'st.sight_distance at its position' is read as the sight distance of every travel region the vehicle's footprint overlaps (lane, roadway, intersection): the distance must be within each of them."
          kind := "reading" }
      , { span := "a12"
          why := "'each other highway the intersection lies on' is read as each highway the intersection lies on (st.on_way) that the vehicle's footprint does not overlap (rel.occupies): inside the intersection, where it overlaps every way meeting there, no sight along a way is read."
          kind := "reading" } ]
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_603_1
