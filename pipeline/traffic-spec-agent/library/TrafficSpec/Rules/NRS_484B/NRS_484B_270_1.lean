/-
  NRS_484B_270_1 — NRS-484B-270-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    S1 (boilerplate): 1.
    S2 (subject): The driver of a motor vehicle
    S3 (obligation): shall not intentionally interfere with the movement of a person
    S6 (condition): lawfully riding a bicycle, an electric bicycle or an electric scooter

  Elements (span → atoms, derived):
    S2: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    S6: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived ['drv.motion.at_rest']

  How each is written:
    S2: binder class `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`; 'The driver of' is the
        record's observable reading (agency), so the applicability adds nothing (`.tt`).
    S6: the range of the rider quantifier inside the obligation, as the record's obligation puts it:
        r ≠ s, r of one of the three aggregates (disjunction of `ru_aggregate`), and r moving
        (`not drv_motion_at_rest r` with p.halt_speed_tolerance). A scene with no such r complies.
    S3: per the operationalization (surrogate): it is not the case that s is moving
        (`not drv_motion_at_rest s`), s's kin_accel_longitudinal > −p.conflict_response_deceleration,
        prim_closest_approach_within s r over p.conflict_horizon, and the closest-approach distance
        (same horizon) < p.conflict_clearance. The distance is conjoined after the `within` leaf, so
        where no approach occurs the conflict is decidedly false, not undefined.
  No choice beyond the record's: no narrowing declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The rider, quantified inside the obligation ('of a person'). -/
def vR : Arg := .var "r"

/-- Class of `s` (S2): ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- Applicability: the record's applicability is the subject's class alone ("s is of
    DEF-NRS-484A-130::motor_vehicle; its controlled motion is read as driving"); the S6 condition
    is the range of the rider quantifier inside the obligation, so a scene with no such rider
    complies ("With no such road user in the scene the duty is met"). -/
def applicability : Formula := .tt

/-- S6: r is of one of the three admitted aggregates. -/
def riderClass : Formula :=
  .or (.atom "ru_aggregate" [vR, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vR, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
      (.atom "ru_aggregate" [vR, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- At rest, per drv.motion.at_rest with the halt speed tolerance. -/
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- S6 'lawfully riding': the rider is moving (observable reading of the record). -/
def riderMoving : Formula := .not (atRest vR)

/-- S3, the conflict: the centres approach within the horizon to a closest-approach centre
    distance below the conflict clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vR] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vR] [pConflictHorizon]) .lt
      pConflictClearance)

/-- S3, no response: s is moving and not decelerating at the conflict-response deceleration. -/
def noResponse : Formula :=
  .and (.not (atRest vS))
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .gt (.neg pConflictResponseDeceleration))

/-- Obligation: S3 (obligation): shall not intentionally interfere with the movement of a person -/
def obligation : Formula :=
  .forallUser "r"
    (.implies (.and (.not (.same vR vS)) (.and riderClass riderMoving))
      (.not (.and noResponse conflict)))

def rule : Rule :=
  { id := "NRS_484B_270_1"
    laws := ["NRS-484B-270-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "intentionally interfere with the movement (of a moving rider)"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "Interference with a rider's movement is a traffic conflict of the traffic-conflict technique: the centres of the motor vehicle and the moving rider approach within the conflict horizon (prim.closest_approach_within, 'the centres of two road users approach each other at some time between the observation and the horizon') to a closest-approach centre distance (prim.closest_approach_distance) below the conflict clearance, the two bounding it together since each 'alone establishes none' of a danger; mapping index reuse 'interfere with the movement' -> kin.accel_longitudinal (NRS_484B_270_7a). Intent is not observable; it is bounded by the driver's failure to respond to that conflict: a motor vehicle that is neither at rest (drv.motion.at_rest, 'complete cessation from movement') nor decelerating (kin.accel_longitudinal, 'acceleration along heading, signed', not read as speed) at the conflict-response deceleration (above coasting and engine-braking levels) is taken to press the interference rather than avoid it. 'of a person' names the rider r, quantified inside the obligation."
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_270_1
