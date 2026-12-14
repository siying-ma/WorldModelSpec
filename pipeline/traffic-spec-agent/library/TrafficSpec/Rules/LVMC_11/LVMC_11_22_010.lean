/-
  LVMC_11_22_010 — LVMC-11-22-010

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    o1 (obligation): A person shall
    t1 (trigger): when operating a vehicle
    d1 (standard): give his full time and attention to the operation of the vehicle

  Elements (span → atoms, derived):
    o1: atoms ['ru.subject'], derived []
    t1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.at_rest']

  How each is written:
    class of s: ru_aggregate(s, "DEF-NRS-484A-320::vehicle").
    o1: ru_subject(s) in the applicability — the person is read through the subject vehicle
        (the record's own observable_reading narrowing, agency); the duty's content is d1.
    t1: "when operating" = the vehicle is not at rest:
        not drv_motion_at_rest(s; p.halt_speed_tolerance), in the applicability.
    d1 (surrogate operationalization, as the record states it): there is no road user u, of any
        class, other than s (not same u s), with prim_closest_approach_within(s,u; p.conflict_horizon)
        and prim_closest_approach_distance(s,u; p.conflict_horizon) < p.conflict_clearance, while
        kin_accel_longitudinal(s) > -p.conflict_response_deceleration (s not braking).
        Strict comparisons as the record words them ("below", "above").

  No choice beyond the record's own readings was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_22_010

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The road user the obligation's quantifier ranges over (any class, any road user but `s`). -/
def vU : Arg := .var "u"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: o1 (the person, read through the subject vehicle: `s` is the judged road user)
    and t1 (trigger): when operating a vehicle — the vehicle is not at rest. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))

/-- The conflict with road user `u`: the centres approach within the horizon to a centre distance
    below the clearance. -/
def conflictWith : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon])
      .lt pConflictClearance)

/-- `s` is not braking at the response deceleration: its longitudinal acceleration is above minus
    the response deceleration. -/
def notBraking : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vS]) .gt (.neg pConflictResponseDeceleration)

/-- Obligation: o1 (obligation): A person shall; d1 (standard): give his full time and attention
    to the operation of the vehicle — surrogate: no road user other than `s` is in an unanswered
    conflict with it. -/
def obligation : Formula :=
  .not (.existsUser "u"
    (.and (.not (.same vU vS)) (.and conflictWith notBraking)))

def rule : Rule :=
  { id := "LVMC_11_22_010"
    laws := ["LVMC-11-22-010"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "full time and attention to the operation of the vehicle"
          concepts := ["kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.conflict_response_deceleration"]
          convention := "traffic-conflict technique: inattention is shown by a conflict left unanswered - the subject and another road user approach, under constant velocities, to a centre distance below the conflict clearance within the time-to-collision horizon while the subject is not decelerating at the response deceleration"
          surrogate := true } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_22_010
