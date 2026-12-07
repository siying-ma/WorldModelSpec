/-
  NRS_484B_280_1a — NRS-484B-280-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (boilerplate): 1.
    h2 (subject): A driver of a motor vehicle
    h3 (standard): shall: (a) Exercise due care
    h4 (obligation): to avoid a collision
    h5 (trigger): with a pedestrian

  Elements (span → atoms, derived):
    h2: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    h4: atoms ['rel.contact'], derived []
    h5: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []

  How each is written:
    h2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`; "a driver of" is
        the plan's observable (agency) reading: the duty binds the vehicle's conduct.
    h5: the applicability is some road user `p`, not `s`, with
        `ru_aggregate p "DEF-NRS-484A-165::pedestrian"`.
    h4: for every such `p`, the bodies of `s` and `p` are not in contact (`rel_contact s p`).
    h3: for every such `p`, where `prim_closest_approach_within s p horizon` holds and the
        closest-approach centre distance (`prim_closest_approach_distance s p horizon`) is below the
        conflict clearance, `s` is at rest (`drv_motion_at_rest s halt_speed_tolerance`) or its
        longitudinal acceleration is at most minus the conflict response deceleration.
        The pedestrian quantifier of the obligation repeats the applicability's whole selection
        (not `s`, of the pedestrian aggregate); the obligation is the conjunction of the two
        limbs, as the record's obligation states ("not in contact; and where … approach …").
    No choice beyond the record's own reading was taken; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_280_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The pedestrian quantified over. -/
def vP : Arg := .var "p"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- `p` is a pedestrian other than `s` (h5). -/
def isPedestrian : Formula :=
  .and (.not (.same vP vS)) (.atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] [])

/-- Applicability: h5 (trigger): with a pedestrian -/
def applicability : Formula := .existsUser "p" isPedestrian

/-- h4: the bodies of `s` and `p` are not in contact. -/
def noCollision : Formula := .not (.atom "rel_contact" [vS, vP] [])

/-- h3: the centres approach within the horizon to a closest distance below the clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
      .lt pPedestrianCrossingConflictClearance)

/-- h3: the response — at rest, or braking at least at the conflict response deceleration. -/
def response : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Obligation: h3 (standard): shall: (a) Exercise due care; h4 (obligation): to avoid a collision -/
def obligation : Formula :=
  .forallUser "p" (.implies isPedestrian (.and noCollision (.implies conflict response)))

def rule : Rule :=
  { id := "NRS_484B_280_1a"
    laws := ["NRS-484B-280-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "due care"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique for vehicle-pedestrian conflicts: where the vehicle and the pedestrian approach within p.pedestrian_crossing_conflict_horizon to below p.pedestrian_crossing_conflict_clearance, due care is shown by a response, the vehicle at rest or braking at a deceleration of at least p.conflict_response_deceleration"
          surrogate := true } ]
    residues := []
    narrowings := []
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_280_1a
