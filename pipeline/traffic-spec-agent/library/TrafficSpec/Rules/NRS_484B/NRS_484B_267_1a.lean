/-
  NRS_484B_267_1a — NRS-484B-267-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    p1 (standard): 1. Upon the immediate approach of
    p2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency
    p3 (trigger): making use of flashing lights meeting the requirements of
    p4 (reference): subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3]
    p5 (subject): the driver of every other vehicle shall
    p6 (exception): except when otherwise directed by a law enforcement officer
    p7 (obligation): (a) Yield the right-of-way.

  Elements (span → atoms, derived):
    p2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    p3: atoms ['sig.warning_lamp'], derived [], borrowing ['p4']
    p5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    p6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    p7: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    p4: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each span is written:
    p5: the class of s, ru_aggregate s "DEF-NRS-484A-320::vehicle".
    p2: some road user e (`existsUser`), not s (`.not (.same e s)`), with
        ru_aggregate e "DEF-NRS-484A-020::authorized_emergency_vehicle", or ru_official_vehicle e
        and ru_official_vehicle_kind e regulatory_agency.
    p3/p4: sig_warning_lamp e red flashing front.
    p1: the operationalization: prim_closest_approach_within e s (p.siren_warning_horizon) and
        prim_closest_approach_distance e s (p.siren_warning_horizon) ≤ p.siren_warning_clearance.
    p6 (lifts_duty): negated in the applicability: some device of kind human_direction with role
        police_officer and indication proceed or turn(dir) (each ArrowDir spelled) that governs
        (dev_governs) a region of kind travel_region s occupies (rel_occupies).
    p7: for every road user e meeting p1–p3 (the "each such e" of the record), s is at rest
        (drv_motion_at_rest, p.halt_speed_tolerance) or s and e do not approach within
        p.conflict_horizon to a closest centre distance at most p.conflict_clearance.
  No choice beyond the record's own words was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def vE : Arg := .var "e"
def vD : Arg := .var "d"
def vR : Arg := .var "r"

/-- Class of `s` (p5): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- p2: `e` is of the aggregate authorized_emergency_vehicle, or an official vehicle of kind
    regulatory_agency. -/
def emergencyOrRegulatory (e : Arg) : Formula :=
  .or (.atom "ru_aggregate" [e, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [e] [])
            (.atom "ru_official_vehicle_kind" [e, .lit "regulatory_agency"] []))

/-- p3 (borrowing p4): a lit warning lamp of `e`, red, flashing, facing front. -/
def flashingRedFront (e : Arg) : Formula :=
  .atom "sig_warning_lamp" [e, .lit "red", .lit "flashing", .lit "front"] []

/-- Under constant velocities `a` and `b` approach within `h` to a closest centre distance at most `c`. -/
def approachWithin (a b : Arg) (h c : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [a, b] [h])
       (.cmp (.quantity "prim_closest_approach_distance" [a, b] [h]) .le c)

/-- p1 + p2 + p3: `e`, other than `s`, of the classes of p2, its red flashing front lamp lit, its
    approach to `s` immediate (p.siren_warning_horizon, p.siren_warning_clearance). -/
def trigger (e : Arg) : Formula :=
  .and (.not (.same e vS))
    (.and (emergencyOrRegulatory e)
      (.and (flashingRedFront e)
            (approachWithin e vS pSirenWarningHorizon pSirenWarningClearance)))

/-- p6: a person in the role police_officer governs a travel region `s` occupies and indicates
    proceed or turn(dir) (a direction other than the yielding p7 requires). -/
def otherwiseDirected : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.or (.atom "dev_human_direction_indication" [vD, .lit "proceed"] [])
              (.or (.atom "dev_human_direction_indication" [vD, .lit "turn(left)"] [])
                (.or (.atom "dev_human_direction_indication" [vD, .lit "turn(right)"] [])
                  (.or (.atom "dev_human_direction_indication" [vD, .lit "turn(straight)"] [])
                       (.atom "dev_human_direction_indication" [vD, .lit "turn(u_turn)"] [])))))
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [vD, vR] [])
                    (.atom "rel_occupies" [vS, vR] [])))))

/-- Applicability: p2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; p3 (trigger): making use of flashing lights meeting the requirements of; p6 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer -/
def applicability : Formula :=
  .and (.existsUser "e" (trigger vE)) (.not otherwiseDirected)

/-- Obligation: p1 (standard): 1. Upon the immediate approach of; p7 (obligation): (a) Yield the right-of-way.
    For each such `e`: `s` is at rest, or `s` and `e` are not in conflict (approach within
    p.conflict_horizon to at most p.conflict_clearance). -/
def obligation : Formula :=
  .forallUser "e"
    (.implies (trigger vE)
      (.or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
           (.not (approachWithin vS vE pConflictHorizon pConflictClearance))))

def rule : Rule :=
  { id := "NRS_484B_267_1a"
    laws := ["NRS-484B-267-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "immediate approach"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.siren_warning_horizon", "p.siren_warning_clearance"]
          convention := "an emergency vehicle's approach is immediate where, under constant velocities, it approaches the subject within the time other road users need to perceive it and clear its path (p.siren_warning_horizon) to a closest centre distance within which the paths conflict (p.siren_warning_clearance)"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_1a
