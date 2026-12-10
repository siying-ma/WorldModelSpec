/-
  NRS_484B_270_1 — NRS-484B-270-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (subject): 1. The driver of a motor vehicle
    f2 (standard): shall not intentionally
    f3 (obligation): interfere with the movement
    f4 (boilerplate): of a person
    f5 (condition): lawfully
    f6 (condition): riding a bicycle, an electric bicycle or an electric scooter

  Elements (span → atoms, derived):
    f1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    f3: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance', 'kin.accel_longitudinal', 'rel.contact'], derived ['drv.motion.at_rest']
    f6: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []

  How each span is written:
    f1: the class of `s` is `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`; the driver is read
        through the vehicle's motion (the record's observable reading, not restated).
    f6: the rider is a road user `b` other than `s` (`.not (.same s b)`) of one of the three
        admitted aggregates, joined by `.or`.
    f5: `.lawful .every "b"` (the record's rule set: scope every, who b), conjoined with f6.
    Applicability: some such `b` is in the scene.
    f3 with the f2 standard: for every such `b` (the applicability's whole selection of `b`
        written again in the obligation), `s` and `b` are not in contact (`rel_contact`), and where
        the centres approach within `p.conflict_horizon`
        (`prim_closest_approach_within`) to a closest-approach centre distance below
        `p.conflict_clearance` (`prim_closest_approach_distance`), `s` is at rest
        (`drv_motion_at_rest`, `p.halt_speed_tolerance`) or its longitudinal acceleration is at most
        `-p.conflict_response_deceleration` (`kin_accel_longitudinal`).
  No choice beyond the record's obligation text was needed: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
/-- The rider, a quantified road user. -/
def vB : Arg := .var "b"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- f6: `b` is a road user other than `s` of the bicycle, electric bicycle or electric scooter
    aggregate. -/
def rider : Formula :=
  .and (.not (.same vS vB))
    (.or (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484A-025::bicycle"] [])
      (.or (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
        (.atom "ru_aggregate" [vB, .lit "DEF-NRS-484B-018::electric_scooter"] [])))

/-- f5 + f6: the rider riding lawfully. -/
def lawfulRider : Formula := .and rider (.lawful .every "b")

/-- Applicability: f5 (condition): lawfully; f6 (condition): riding a bicycle, an electric bicycle or an electric scooter -/
def applicability : Formula := .existsUser "b" lawfulRider

/-- f3 read through f2: a serious conflict with `b` (closest approach within the horizon below the
    clearance). -/
def seriousConflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vB] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vB] [pConflictHorizon]) .lt pConflictClearance)

/-- f2: the response — at rest, or decelerating at least the response deceleration. -/
def response : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Obligation: f2 (standard): shall not intentionally; f3 (obligation): interfere with the movement -/
def obligation : Formula :=
  .forallUser "b"
    (.implies lawfulRider
      (.and (.not (.atom "rel_contact" [vS, vB] []))
        (.implies seriousConflict response)))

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
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_clearance", "p.conflict_horizon", "p.conflict_response_deceleration"]
          convention := "traffic-conflict technique: a driver who, in a serious conflict with the rider (closest approach within the conflict horizon below the conflict clearance), neither halts nor decelerates at a response level shows the conduct an intention to interfere would produce; intent is a state of mind and is read only through that conduct"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_270_1
