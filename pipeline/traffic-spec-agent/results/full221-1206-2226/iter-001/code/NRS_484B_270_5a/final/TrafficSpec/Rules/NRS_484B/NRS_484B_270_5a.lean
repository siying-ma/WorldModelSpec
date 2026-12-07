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
    d5: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []

  How each is written:
    d2: the binder class `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`; "the driver of" is the
        record's agency reading (the vehicle's conduct), carried by binding the vehicle.
    d5: applicability — some road user u, not s, with ru_aggregate u of the bicycle, electric
        bicycle or electric scooter aggregate (one disjunction). The obligation writes the same
        selection again over every such u.
    d4: `not rel_contact s u` for every such u.
    d3: operationalization (surrogate): where prim_closest_approach_within s u horizon and
        prim_closest_approach_distance s u horizon < p.conflict_clearance, s shows a response:
        drv_motion_at_rest s (p.halt_speed_tolerance) or kin_accel_longitudinal s ≤
        −p.conflict_response_deceleration. "below" is read strictly (<), "at least" as ≤ the
        negated deceleration, as the record states them.
  No choice beyond the record's was made: no narrowing is declared.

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

/-- The rider variable the applicability and the obligation each bind for themselves. -/
def vU : Arg := .var "u"

/-- Class of `s` (d2): ru.aggregate=DEF-NRS-484A-130::motor_vehicle. "The driver of" is the
    record's observable reading (the vehicle's controlled motion): nothing is written for it. -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- d5: road user `u`, other than `s`, of one of the three admitted aggregates (the person riding is
    read through the ridden device the scene tracks). -/
def rider : Formula :=
  .and (.not (.same vU vS))
    (.or (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-025::bicycle"] [])
      (.or (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
        (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484B-018::electric_scooter"] [])))

/-- Applicability: d5 (trigger): with a person riding a bicycle, an electric bicycle or an electric scooter -/
def applicability : Formula := .existsUser "u" rider

/-- d4: no collision, rel.contact between the bodies of `s` and `u`. -/
def noCollision : Formula := .not (.atom "rel_contact" [vS, vU] [])

/-- d3 (operationalization): a predicted conflict — the centres approach within p.conflict_horizon
    to a closest centre distance below p.conflict_clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt pConflictClearance)

/-- d3 (operationalization): the response showing due care — `s` at rest, or braking at a
    longitudinal acceleration of at most minus p.conflict_response_deceleration. -/
def response : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Obligation: d3 (standard): shall: (a) Exercise due care; d4 (obligation): to avoid a collision.
    For every rider `u` (the applicability's selection written again): no contact, and a response
    wherever a conflict is predicted. -/
def obligation : Formula :=
  .forallUser "u" (.implies rider (.and noCollision (.implies conflict response)))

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
