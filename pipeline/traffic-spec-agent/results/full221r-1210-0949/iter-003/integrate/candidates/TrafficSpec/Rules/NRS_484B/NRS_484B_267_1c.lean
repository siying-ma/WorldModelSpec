/-
  NRS_484B_267_1c — NRS-484B-267-1c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (standard): 1. Upon the immediate approach of
    c2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency,
    c3 (trigger): making use of flashing lights
    c4 (reference): meeting the requirements of subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3],
    c5 (subject): the driver of every other vehicle shall,
    c6 (exception): except when otherwise directed by a law enforcement officer:
    c7 (obligation): (c) Stop and remain
    c8 (reference): in such position
    c9 (condition): until the authorized emergency vehicle or official vehicle has passed.

  Elements (span → atoms, derived):
    c2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    c3: atoms ['sig.warning_lamp'], derived [], borrowing ['c4']
    c5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    c7: atoms [], derived ['drv.motion.at_rest']
    c9: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived []

  Compositions (span → node, as, map):
    c8: NRS_484B_267_1b_o1 as compliance map {'s': 's'}

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    c4: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each is written:
    c5  — class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    c2  — `ru_aggregate e "DEF-NRS-484A-020::authorized_emergency_vehicle"`, or
          `ru_official_vehicle e` with `ru_official_vehicle_kind e regulatory_agency`.
    c3/c4 — `sig_warning_lamp e red flashing front` (one lit lamp showing all three).
    c1/c9 — the immediate approach (operationalization): `prim_closest_approach_within e s` over
          p.siren_warning_horizon, and the closest-approach centre distance
          (`prim_closest_approach_distance`, same horizon) below p.siren_warning_clearance.
          `e` is some road user other than `s` (`not (same e s)`), the same `e` at every
          observation of the window: the approach of that `e` has held at every observation of
          the window p.pull_over_time behind (`holdsFor .time`), so the duty ends (c9, "has
          passed") at the first observation at which that approach no longer holds.
    c6  — lifts_duty, negated in the applicability: no device of kind human_direction with role
          police_officer governs a region of kind travel_region that s occupies (read at the
          judged observation).
    c7  — `drv_motion_at_rest s` with p.halt_speed_tolerance.
    c8  — `.rule "NRS_484B_267_1b_o1" [("s","s")]`, conjoined in the obligation.
  Case `until_passed` (requires halt): its situation is the applicability itself, so `when` is
  `.tt`; `shown` is `drv_motion_at_rest s`.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_1c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPullOverTime : Term := .param "p.pull_over_time"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

def vE : Arg := .var "e"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c2: e is an authorized emergency vehicle, or an official vehicle of a regulatory agency. -/
def emergencyOrOfficial : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- c3/c4: a lit red flashing warning lamp facing the front. -/
def flashingRedFront : Formula :=
  .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- c1 (operationalization): e and s approach each other within the horizon to below the
    clearance. -/
def immediateApproach : Formula :=
  .and (.derived "prim_closest_approach_within" [vE, vS] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vE, vS] [pSirenWarningHorizon])
             .lt pSirenWarningClearance)

/-- The immediate approach of e to s, at one observation. -/
def approachOf : Formula :=
  .and emergencyOrOfficial (.and flashingRedFront immediateApproach)

/-- c6: a police officer's direction governs a travel region s occupies. -/
def officerDirects : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
          (.existsDevice (.lit "human_direction") "d"
            (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
                  (.atom "dev_governs" [.var "d", .var "r"] []))))

/-- Applicability: c2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency,; c3 (trigger): making use of flashing lights; c6 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer:; c9 (condition): until the authorized emergency vehicle or official vehicle has passed. -/
def applicability : Formula :=
  .and (.existsUser "e"
          (.and (.not (.same vE vS))
                (.holdsFor .time pPullOverTime "s" approachOf)))
       (.not officerDirects)

/-- Obligation: c1 (standard): 1. Upon the immediate approach of; c7 (obligation): (c) Stop and remain -/
def obligation : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
       (.rule "NRS_484B_267_1b_o1" [("s", "s")])

def rule : Rule :=
  { id := "NRS_484B_267_1c"
    laws := ["NRS-484B-267-1c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "until_passed"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
          when := .tt } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "immediate approach"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.siren_warning_horizon", "p.siren_warning_clearance"]
          convention := "An emergency vehicle is on its immediate approach where its centre and s's approach each other within p.siren_warning_horizon to below p.siren_warning_clearance."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_1c
