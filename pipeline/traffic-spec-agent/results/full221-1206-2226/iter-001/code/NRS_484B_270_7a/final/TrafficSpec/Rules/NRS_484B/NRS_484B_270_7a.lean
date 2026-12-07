/-
  NRS_484B_270_7a — NRS-484B-270-7a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (boilerplate): 7.
    f2 (subject): The operator of a bicycle, an electric bicycle or an electric scooter
    f3 (standard): shall not: (a) Intentionally
    f4 (obligation): interfere with the movement
    f5 (trigger): of a motor vehicle
    f6 (boilerplate): or

  Elements (span → atoms, derived):
    f2: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    f4: atoms ['kin.accel_longitudinal'], derived []
    f5: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []

  How each is written:
    f2: the class of `s` is the disjunction of the three `ru_aggregate` atoms, each with its
        aggregate id; "the operator of" is the record's observable (agency) reading: the duty binds
        the device's conduct.
    f5: a road user `v`, not `s` (`same`), with `ru_aggregate v DEF-NRS-484A-130::motor_vehicle`;
        the applicability is that some such `v` exists, the obligation is stated for every one.
    f3+f4: the record's surrogate operationalization, conjoined and negated: not
        (`s` not `drv_motion_at_rest` (p.halt_speed_tolerance) ∧
         `prim_closest_approach_within s v` (p.conflict_horizon) ∧
         `prim_closest_approach_distance s v` (p.conflict_horizon) < p.conflict_clearance ∧
         `kin_accel_longitudinal v` ≤ −p.conflict_response_deceleration).
        The distance is undefined where the centres do not approach within the horizon; the
        conjunct `prim_closest_approach_within` false then decides the conjunction false.
  No choice beyond the record's: no narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_7a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The quantified motor vehicle. -/
def vV : Arg := .var "v"

/-- Class of `s` (f2): ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
      (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- f5: `v` is a road user other than `s`, of the aggregate DEF-NRS-484A-130::motor_vehicle. -/
def otherMotorVehicle : Formula :=
  .and (.not (.same vV vS)) (.atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-130::motor_vehicle"] [])

/-- Applicability: f5 (trigger): of a motor vehicle — some such road user is in the scene. -/
def applicability : Formula := .existsUser "v" otherMotorVehicle

/-- f3 + f4, the surrogate of intentional interference with `v`'s movement: `s` moving (not at rest
    within p.halt_speed_tolerance), the centres of `s` and `v` approaching within p.conflict_horizon
    to a closest centre distance below p.conflict_clearance, and `v` braking at least
    p.conflict_response_deceleration (its longitudinal acceleration at most its negation). -/
def interference : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
    (.and (.derived "prim_closest_approach_within" [vS, vV] [pConflictHorizon])
      (.and (.cmp (.quantity "prim_closest_approach_distance" [vS, vV] [pConflictHorizon]) .lt pConflictClearance)
        (.cmp (.measure "kin_accel_longitudinal" [vV]) .le (.neg pConflictResponseDeceleration))))

/-- Obligation: f3 (standard): shall not: (a) Intentionally; f4 (obligation): interfere with the movement —
    for every motor vehicle `v` other than `s`, no such interference. -/
def obligation : Formula :=
  .forallUser "v" (.implies otherMotorVehicle (.not interference))

def rule : Rule :=
  { id := "NRS_484B_270_7a"
    laws := ["NRS-484B-270-7a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "Intentionally (interfering): a state of mind"
          concepts := ["drv.motion.at_rest", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.halt_speed_tolerance", "p.conflict_horizon", "p.conflict_clearance", "p.conflict_response_deceleration"]
          convention := "intent read through the rider's own conduct: the rider is moving (not at rest within the standstill tolerance) while its centre and the motor vehicle's approach within p.conflict_horizon to below p.conflict_clearance and the motor vehicle brakes at least p.conflict_response_deceleration (traffic-conflict technique)"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_270_7a
