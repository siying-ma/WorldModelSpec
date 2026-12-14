/-
  NRS_484B_603_1_o2 — NRS-484B-603-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (sibling): 1. The fact that the speed of a vehicle is lower than the prescribed limits
    t2 (sibling): does not relieve
    t3 (subject): a driver
    t4 (sibling): from the duty to decrease speed
    t5 (sibling): when approaching and crossing an intersection
    t6 (sibling): when approaching and going around a curve
    t7 (sibling): when approaching a hill crest
    t8 (sibling): when traveling upon any narrow or winding highway
    t9 (sibling): or when special hazards exist or may exist with respect to pedestrians or other traffic
    t10 (sibling): or by reason of weather or other highway conditions
    t11 (obligation): and speed must be decreased
    t12 (standard): as may be necessary to avoid colliding with
    t13 (condition): any person, vehicle or other conveyance
    t14 (condition): on or entering a highway
    t15 (standard): in compliance with legal requirements and the duty of all persons to use due care

  Elements (span → atoms, derived):
    t3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t11: atoms ['kin.speed', 'kin.accel_longitudinal'], derived ['drv.motion.at_rest']
    t13: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t14: atoms ['rel.occupies', 'st.highway'], derived ['drv.position.enters_region']

  How each is written:
    t3: the class of s, ru_aggregate DEF-NRS-484A-320::vehicle; with the applicability's
        requirement that s's footprint overlaps a highway (st_highway, rel_occupies).
    t13: every road user u of the scene other than s (`.not (.same u s)`) carrying the traffic
        aggregate or the vehicle aggregate, each claimed whole.
    t14: u's footprint overlaps a highway region, or it enters one at the observation
        (drv_position_enters_region), over the scene's regions of kind highway.
    applicability: s on a highway and some such u in s's path ahead (drv_interaction_in_path_ahead)
        or in a serious conflict (prim_closest_approach_within at p.conflict_horizon and
        prim_closest_approach_distance below p.conflict_clearance).
    t11/t12/t15 obligation: for every such u (the obligation restates the whole selection of u):
        where u is in s's path ahead, the stopping distance v·t_r + v²/(2a) is at most the surface
        gap (rel_surface_gap without a component: the distance), written as products
        2a·(v·t_r) + v·v ≤ 2a·gap with 2a as a + a; a is p.stopping_deceleration_ice where
        env_ice_or_snow, else p.stopping_deceleration_wet where env_wet_road or env_precipitation,
        else p.stopping_deceleration_dry (one bound per surface case, each under its case's
        condition); and where u is in a serious conflict, s is at
        rest (drv_motion_at_rest, p.halt_speed_tolerance) or kin_accel_longitudinal is at most
        minus p.conflict_response_deceleration.
  No choice beyond the record's own narrowings was needed.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_603_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pStoppingDecelerationDry : Term := .param "p.stopping_deceleration_dry"
def pStoppingDecelerationIce : Term := .param "p.stopping_deceleration_ice"
def pStoppingDecelerationWet : Term := .param "p.stopping_deceleration_wet"

def zeroMetres : Term := .lit Q.zero .metre

def vU : Arg := .var "u"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t3 / applicability: s's footprint overlaps a highway. -/
def subjectOnHighway : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_highway" [.var "h"] []) (.atom "rel_occupies" [vS, .var "h"] []))

/-- t13: u is a road user other than s, of the traffic aggregate or the vehicle aggregate. -/
def otherRoadUser : Formula :=
  .and (.not (.same vU vS))
    (.or (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-285::traffic"] [])
         (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-320::vehicle"] []))

/-- t14: u's footprint overlaps a highway, or comes onto one at the observation. -/
def onOrEnteringHighway : Formula :=
  .existsRegion (.lit "highway") "w"
    (.and (.atom "st_highway" [.var "w"] [])
      (.or (.atom "rel_occupies" [vU, .var "w"] [])
           (.derived "drv_position_enters_region" [vU, .var "w"] [])))

/-- t12: u lies in s's path ahead. -/
def inPathAhead : Formula := .derived "drv_interaction_in_path_ahead" [vS, vU] []

/-- t12/t15: a serious conflict: the centres approach within the horizon to below the clearance. -/
def seriousConflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt pConflictClearance)

/-- The road users the duty is owed to (t13, t14), in s's path ahead or in a serious conflict. -/
def engagingUser : Formula :=
  .and (.or inPathAhead seriousConflict) (.and otherRoadUser onOrEnteringHighway)

/-- Applicability: t13 (condition): any person, vehicle or other conveyance; t14 (condition): on or entering a highway -/
def applicability : Formula :=
  .and subjectOnHighway (.existsUser "u" engagingUser)

def speedS : Term := .measure "kin_speed" [vS]

/-- t11/t12: stopping distance v·t_r + v²/(2a) at most the surface gap g at deceleration a,
    written as products: 2a·(v·t_r) + v·v ≤ 2a·g. -/
def stoppingWithinGapAt (a : Term) : Formula :=
  .cmp (.add (.mul (.add a a) (.mul speedS pPerceptionReactionTime)) (.mul speedS speedS))
    .le (.mul (.add a a) (.measure "rel_surface_gap" [vS, vU]))

def iceOrSnow : Formula := .atom "env_ice_or_snow" [] []
def wetOrPrecipitation : Formula :=
  .or (.atom "env_wet_road" [] []) (.atom "env_precipitation" [] [])

/-- The surface-dependent deceleration (t12): ice where env_ice_or_snow; else wet where the road is
    wet or precipitation falls; else dry. -/
def stoppingWithinGap : Formula :=
  .and (.implies iceOrSnow (stoppingWithinGapAt pStoppingDecelerationIce))
    (.and (.implies (.and (.not iceOrSnow) wetOrPrecipitation) (stoppingWithinGapAt pStoppingDecelerationWet))
      (.implies (.and (.not iceOrSnow) (.not wetOrPrecipitation)) (stoppingWithinGapAt pStoppingDecelerationDry)))

/-- t11/t12/t15: the conflict answered by a halt or a deceleration above coasting levels. -/
def conflictAnswered : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Obligation: t11 (obligation): and speed must be decreased; t12 (standard): as may be necessary to avoid colliding with; t15 (standard): in compliance with legal requirements and the duty of all persons to use due care -/
def obligation : Formula :=
  .forallUser "u"
    (.and
      (.implies (.and inPathAhead (.and otherRoadUser onOrEnteringHighway)) stoppingWithinGap)
      (.implies (.and seriousConflict (.and otherRoadUser onOrEnteringHighway)) conflictAnswered))

def rule : Rule :=
  { id := "NRS_484B_603_1_o2"
    laws := ["NRS-484B-603-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "as may be necessary to avoid colliding with"
          concepts := ["drv.interaction.in_path_ahead", "drv.motion.at_rest", "env.ice_or_snow", "env.precipitation", "env.wet_road", "kin.accel_longitudinal", "kin.speed", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.surface_gap"]
          params := ["p.perception_reaction_time", "p.stopping_deceleration_dry", "p.stopping_deceleration_wet", "p.stopping_deceleration_ice", "p.conflict_horizon", "p.conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "stopping sight distance model (perception-reaction time at speed plus braking at a surface-dependent deceleration) against the gap to a road user in the path ahead; traffic-conflict technique (an approach to the conflict clearance within the time-to-collision horizon) answered by a deceleration above coasting and engine-braking levels or a halt"
          surrogate := true }
      , { standard := "in compliance with legal requirements and the duty of all persons to use due care"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: due care in decreasing speed is shown by answering every serious conflict with a road user, within the time-to-collision horizon below the conflict clearance, by a deceleration above coasting and engine-braking levels or a halt"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_603_1_o2
