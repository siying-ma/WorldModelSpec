/-
  NRS_484B_270_5a — NRS-484B-270-5a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (boilerplate): 5.
    d2 (subject): The driver of a motor vehicle
    d3 (standard): shall: (a) Exercise due care
    d4 (obligation): to avoid a collision
    d5 (trigger): with a person riding a bicycle, an electric bicycle or an electric scooter
    d6 (boilerplate): and

  Elements (span → atoms, derived):
    d2: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    d4: atoms ['rel.contact'], derived []
    d5: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter', 'rel.contact', 'prim.closest_approach_within'], derived []

  How each span is written:
    d2: the binder s's class, `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`; 'the driver of'
        is the record's own agency reading (the vehicle's conduct), not restated here.
    d5: a quantified road user u, not s (`.not (.same s u)`), of one of the three aggregates
        (`ru_aggregate u <id>`, one disjunct each), tied to s by `rel_contact s u` or
        `prim_closest_approach_within s u p.conflict_horizon` — the record's selection, written
        identically in the applicability (`existsUser`) and the obligation (`forallUser`).
    d4: `.not (rel_contact s u)` for every selected u.
    d3: the operationalization: where `prim_closest_approach_within s u h` and
        `prim_closest_approach_distance s u h < p.conflict_clearance`, s is `drv_motion_at_rest`
        (p.halt_speed_tolerance) or `kin_accel_longitudinal s ≤ -p.conflict_response_deceleration`.
  Choices the record left open: none beyond the record's own narrowings; no narrowing is added.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_5a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The rider quantified over (d5). -/
def vU : Arg := .var "u"

/-- Class of `s` (d2): ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- d5: `u` rides a bicycle, an electric bicycle or an electric scooter (the ridden device's aggregate). -/
def riderClass : Formula :=
  .or (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
         (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- d4/d5: the bodies of `s` and `u` touch or overlap (a collision). -/
def contact : Formula := .atom "rel_contact" [vS, vU] []

/-- d5/d3: the centres of `s` and `u` approach each other within the conflict horizon. -/
def approaches : Formula := .derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon]

/-- d5: the rider tied to `s` by a possible collision; the same selection in both formulas. -/
def selection : Formula :=
  .and (.not (.same vS vU)) (.and riderClass (.or contact approaches))

/-- d3: a predicted conflict — approach within the horizon to a closest centre distance below the clearance. -/
def conflict : Formula :=
  .and approaches
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt pConflictClearance)

/-- d3: the response — `s` at rest, or braking at least at the response deceleration. -/
def response : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Applicability: d5 (trigger): with a person riding a bicycle, an electric bicycle or an electric scooter -/
def applicability : Formula := .existsUser "u" selection

/-- Obligation: d3 (standard): shall: (a) Exercise due care; d4 (obligation): to avoid a collision -/
def obligation : Formula :=
  .forallUser "u" (.implies selection (.and (.not contact) (.implies conflict response)))

def rule : Rule :=
  { id := "NRS_484B_270_5a"
    laws := ["NRS-484B-270-5a"]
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
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "traffic-conflict technique: where the vehicle and the rider approach within p.conflict_horizon to below p.conflict_clearance, due care is shown by a response, the vehicle at rest or braking at a deceleration of at least p.conflict_response_deceleration"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_270_5a
