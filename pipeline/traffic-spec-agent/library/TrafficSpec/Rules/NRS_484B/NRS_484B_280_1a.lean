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
    h5: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian', 'rel.contact', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_280_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    h2: the class of `s` is the aggregate atom `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`;
        "a driver of" is the plan's observable (agency) reading: the vehicle's own conduct.
    h5: the pedestrian is a road user `p`, not `s`, of the aggregate DEF-NRS-484A-165::pedestrian,
        tied to `s` inside the same quantifier by contact (`rel_contact s p`) or by conflict: the
        centres approach within the horizon (`prim_closest_approach_within s p horizon`) to a
        closest-approach centre distance below the clearance
        (`prim_closest_approach_distance s p horizon < clearance`).
    h4: the collision avoided is `not (rel_contact s p)`.
    h3: due care (surrogate operationalization): where `s` and `p` are in conflict, `s` is at rest
        (`drv_motion_at_rest s halt_speed_tolerance`) or its longitudinal acceleration is at most
        minus `conflict_response_deceleration`.
  The obligation binds `p` again with the applicability's whole selection (class, not `s`, contact
  or conflict), and requires both limbs for every such `p`. No choice beyond the record's.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- The pedestrian variable. -/
def vP : Arg := .var "p"

/-- h5: `p` is of the aggregate DEF-NRS-484A-165::pedestrian. -/
def isPedestrian : Formula := .atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- h4/h5: the bodies of `s` and `p` touch or overlap. -/
def contact : Formula := .atom "rel_contact" [vS, vP] []

/-- h5/h3: the centres of `s` and `p` approach within the horizon to a centre distance below the
    clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
      .lt pPedestrianCrossingConflictClearance)

/-- h5: the pedestrian the duty concerns: a road user other than `s`, a pedestrian, in contact or in
    conflict with `s`. -/
def selected : Formula :=
  .and (.not (.same vS vP)) (.and isPedestrian (.or contact conflict))

/-- h3: the response shown by `s`: at rest, or braking at least at the response deceleration. -/
def response : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Applicability: h5 (trigger): with a pedestrian -/
def applicability : Formula := .existsUser "p" selected

/-- Obligation: h3 (standard): shall: (a) Exercise due care; h4 (obligation): to avoid a collision -/
def obligation : Formula :=
  .forallUser "p" (.implies selected (.and (.not contact) (.implies conflict response)))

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
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_280_1a
