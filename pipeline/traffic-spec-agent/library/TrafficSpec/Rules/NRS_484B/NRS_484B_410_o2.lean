/-
  NRS_484B_410_o2 — NRS-484B-410

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): A person
    s2 (exception): except when stopping, standing or parking where no parking is permitted
    s3 (sibling): shall not start
    s4 (subject): a vehicle
    s5 (sibling): which is stopped, standing or parked on a highway
    s6 (obligation): nor enter upon a highway
    s7 (standard): unless and until such movement can be made with safety

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms ['dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region', 'st.curb_zone'], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms ['rel.occupies', 'st.highway'], derived ['drv.position.enters_region']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_410_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.

  s4 (class): `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
  s1 (subject): `ru_subject s`, in the applicability.
  s6 (trigger): some region `h` of kind `highway` that s enters at the observation:
      `drv_position_enters_region s h`.
  s2 (exception, lifts_duty, negated in the applicability): "stopping, standing or parking where
      no parking is permitted", the halt `drv_motion_at_rest s` (tolerance p.halt_speed_tolerance)
      with s's footprint overlapping (`rel_occupies`) either a travel region governed
      (`dev_governs`) by a regulatory sign of code no_parking / no_standing / no_stopping whose
      conditions hold for s (`prim_conditions_hold`), or a curb zone of kind no_parking /
      no_stopping / fire_lane. The record reads it at the observation before the entry. The
      language has no "previous observation" operator, so it is written exactly with `since`:
      `since (rel_occupies s h) (¬ rel_occupies s h ∧ Exc)` is Exc at the last observation before
      s's current stay in h began; at the observation of entry (s in h now and not at the one
      before), that is Exc at the previous observation, which is what the record states.
  s7 (standard, the obligation): no road user other than s (`¬ same o s`) whose centre approaches
      s's within p.conflict_horizon (`prim_closest_approach_within`) to a closest-approach centre
      distance (`prim_closest_approach_distance`) below p.conflict_clearance.
  No choice beyond the record's was made; no narrowing is declared.
-/

def vH : Arg := .var "h"
def vR : Arg := .var "r"
def vZ : Arg := .var "z"
def vD : Arg := .var "d"
def vO : Arg := .var "o"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- A regulatory sign `d` of a no-parking code (no_parking, no_standing, no_stopping). -/
def noParkingCode : Formula :=
  .or (.atom "dev_regulatory_sign_code" [vD, .lit "no_parking"] [])
    (.or (.atom "dev_regulatory_sign_code" [vD, .lit "no_standing"] [])
         (.atom "dev_regulatory_sign_code" [vD, .lit "no_stopping"] []))

/-- A curb zone `z` of a no-parking kind (no_parking, no_stopping, fire_lane). -/
def noParkingCurb : Formula :=
  .or (.atom "st_curb_zone_kind" [vZ, .lit "no_parking"] [])
    (.or (.atom "st_curb_zone_kind" [vZ, .lit "no_stopping"] [])
         (.atom "st_curb_zone_kind" [vZ, .lit "fire_lane"] []))

/-- s2 at one observation: s at rest where no parking is permitted. -/
def haltedWhereNoParking : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.or
      (.existsRegion (.lit "travel_region") "r"
        (.and (.atom "rel_occupies" [vS, vR] [])
          (.existsDevice (.lit "regulatory_sign") "d"
            (.and (.atom "dev_governs" [vD, vR] [])
              (.and noParkingCode
                (.derived "prim_conditions_hold" [vD, vS] []))))))
      (.existsRegion (.lit "curb_zone") "z"
        (.and (.atom "rel_occupies" [vS, vZ] []) noParkingCurb)))

/-- s2 at the observation before the entry into `h`: the exception at the last observation before
    s's current stay in `h` began (at the entry, the previous observation). -/
def exceptionBeforeEntry : Formula :=
  .since (.atom "rel_occupies" [vS, vH] [])
    (.and (.not (.atom "rel_occupies" [vS, vH] [])) haltedWhereNoParking)

/-- Applicability: s2 (exception, lifts_duty: negated): except when stopping, standing or parking where no parking is permitted -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "highway") "h"
      (.and (.derived "drv_position_enters_region" [vS, vH] [])
        (.not exceptionBeforeEntry)))

/-- Obligation: s6 (obligation): nor enter upon a highway; s7 (standard): unless and until such movement can be made with safety -/
def obligation : Formula :=
  .not (.existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
        (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt
          pConflictClearance))))

def rule : Rule :=
  { id := "NRS_484B_410_o2"
    laws := ["NRS-484B-410"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "such movement can be made with safety"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_horizon", "p.conflict_clearance"]
          convention := "traffic-conflict technique: the entry is made with safety where no other road user, of whatever class, approaches s within the time-to-collision horizon p.conflict_horizon (prim.closest_approach_within) to a closest-approach centre distance (prim.closest_approach_distance) below p.conflict_clearance at the observation of entry."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_410_o2
