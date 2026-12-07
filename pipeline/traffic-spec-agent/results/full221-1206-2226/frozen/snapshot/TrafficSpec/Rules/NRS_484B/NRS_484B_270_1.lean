/-
  NRS_484B_270_1 — NRS-484B-270-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): 1. The driver of a motor vehicle
    a2 (standard): shall not intentionally
    a3 (obligation): interfere with the movement of a person
    a4 (condition): lawfully
    a5 (condition): riding a bicycle, an electric bicycle or an electric scooter

  Elements (span → atoms, derived):
    a1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    a3: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance', 'kin.accel_longitudinal'], derived []
    a5: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []

  How each span is written:
    a1  the class of `s`: `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`; 'the driver' is the
        record's observable reading (the vehicle's controlled motion), not restated here.
    a5  `rider r`: r carries one of the three admitted aggregates (a disjunction of the three
        `ru_aggregate` atoms); r is a road user of the scene other than s (`not (same r s)`).
    a4  `lawful .every "r"` (the record's rule set: r complies now with every rule engaged for it).
    a2  the operationalization: s moving (`not drv_motion_at_rest s`, p.halt_speed_tolerance) in the
        applicability, and s not braking at p.conflict_response_deceleration in the obligation
        (`kin_accel_longitudinal s > -p.conflict_response_deceleration`).
    a3  the conflict: `prim_closest_approach_within s r` (p.conflict_horizon) with
        `prim_closest_approach_distance s r` (same horizon) below p.conflict_clearance, while the
        rider brakes (`kin_accel_longitudinal r <= -p.conflict_response_deceleration`).
  The applicability is "s moving and some such rider r exists"; the obligation is, for every such
  rider r, the conjunction of a3 and a2's "s does not brake" does not hold. The rider's selection
  (class, other than s, lawful) is restated in the obligation's antecedent, as the record's "every
  such r". No choice beyond the record's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
/-- The rider, a quantified road user. -/
def vR : Arg := .var "r"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- a5: r rides a bicycle, an electric bicycle or an electric scooter (the cycle and its rider one
    road user). -/
def riderClass : Formula :=
  .or (.atom "ru_aggregate" [vR, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vR, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
         (.atom "ru_aggregate" [vR, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- a4 + a5: r, a road user other than s, lawfully riding one of the three. -/
def lawfulRider : Formula :=
  .and (.not (.same vR vS)) (.and riderClass (.lawful .every "r"))

/-- a2 (the moving part of the standard): s is not at rest. -/
def sMoving : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- Applicability: a4 (condition): lawfully; a5 (condition): riding a bicycle, an electric bicycle
    or an electric scooter; a2: s moving. -/
def applicability : Formula :=
  .and sMoving (.existsUser "r" lawfulRider)

/-- a3: s and r close on each other within the horizon to below the conflict clearance, and the
    rider brakes at the conflict-response deceleration. -/
def riderMadeToGiveWay : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vR] [pConflictHorizon])
    (.and (.cmp (.quantity "prim_closest_approach_distance" [vS, vR] [pConflictHorizon]) .lt
              pConflictClearance)
          (.cmp (.measure "kin_accel_longitudinal" [vR]) .le (.neg pConflictResponseDeceleration)))

/-- a2: s itself does not brake at the conflict-response deceleration. -/
def sNoEvasion : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vS]) .gt (.neg pConflictResponseDeceleration)

/-- Obligation: a2 (standard): shall not intentionally; a3 (obligation): interfere with the movement
    of a person — for every such rider r. -/
def obligation : Formula :=
  .forallUser "r" (.implies lawfulRider (.not (.and riderMadeToGiveWay sNoEvasion)))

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
      [ { standard := "intentionally"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal"]
          params := ["p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "evasive-action criterion of the traffic-conflict technique: intent, a state of mind, is read only through conduct that shows no attempt to avoid the conflict: s is moving (not drv.motion.at_rest) and does not itself brake at the conflict-response deceleration while the rider must"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_270_1
