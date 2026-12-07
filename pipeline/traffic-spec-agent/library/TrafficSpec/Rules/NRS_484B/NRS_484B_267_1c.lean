/-
  NRS_484B_267_1c — NRS-484B-267-1c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    p1 (standard): 1. Upon the immediate approach of
    p2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency
    p3 (trigger): making use of flashing lights meeting the requirements of
    p4 (reference): subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3]
    p5 (subject): the driver of every other vehicle shall
    p6 (exception): except when otherwise directed by a law enforcement officer
    c1 (obligation): (c) Stop and remain
    c2 (reference): in such position
    c3 (condition): until the authorized emergency vehicle or official vehicle has passed.

  Elements (span → atoms, derived):
    p2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    p3: atoms ['sig.warning_lamp'], derived [], borrowing ['p4']
    p5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    p6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    c1: atoms [], derived ['drv.motion.at_rest']
    c3: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived ['drv.interaction.wholly_behind']

  Compositions (span → node, as, map):
    c2: NRS_484B_267_1b_o1 as compliance map {'s': 's'}

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    p4: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each span is written:
    p5: the binder class, ru_aggregate s DEF-NRS-484A-320::vehicle.
    p2: an existential road user e, not the same as s, of the aggregate
        DEF-NRS-484A-020::authorized_emergency_vehicle, or ru_official_vehicle with
        ru_official_vehicle_kind regulatory_agency.
    p3/p4: sig_warning_lamp e red flashing front (one lit lamp showing all three).
    p1: prim_closest_approach_within (e, s, p.siren_warning_horizon) and
        prim_closest_approach_distance (e, s, p.siren_warning_horizon) ≤ p.siren_warning_clearance;
        with the lamp lit it must have held over the last p.pull_over_time (holdsFor .time).
    c3: drv_interaction_wholly_behind (s, e) is "e has passed s". The duty runs from an observation
        at which the approach had held for the pull-over time and s was not wholly behind e, through
        every later observation at which s is not wholly behind e: `since (¬passed) (held ∧ ¬passed)`.
    p6 (lifts_duty): negated in the applicability: a device of kind human_direction, role
        police_officer, indication proceed, slow or turn(any direction), governing a travel region
        s occupies.
    c1: drv_motion_at_rest s p.halt_speed_tolerance at the judged observation; "remain" is the sweep
        over every observation the duty spans.
    c2: `.rule NRS_484B_267_1b_o1 [s ↦ s]` conjoined in the obligation (compliance).
    Case emergency_vehicle_not_yet_passed: requires halt, shown = at rest, when = tt (the case's
    situation is the applicability itself).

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
def vD : Arg := .var "d"
def vR : Arg := .var "r"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- p2: e is an authorized emergency vehicle (admitted aggregate), or an official vehicle of kind
    regulatory_agency. -/
def emergencyOrRegulatory : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- p3 (borrowing p4, DEF-NRS-484A-480-3): a lit flashing red warning lamp visible from the front. -/
def lampLit : Formula :=
  .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- p1 (standard "immediate approach"): under constant velocities e's centre approaches s's within
    p.siren_warning_horizon, to a closest centre distance of at most p.siren_warning_clearance. -/
def immediateApproach : Formula :=
  .and (.derived "prim_closest_approach_within" [vE, vS] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vE, vS] [pSirenWarningHorizon]) .le
             pSirenWarningClearance)

/-- c3: e has passed s: s lies wholly behind e. -/
def passed : Formula := .derived "drv_interaction_wholly_behind" [vS, vE] []

/-- p1 + p3: the immediate approach with the lamp lit has held at every observation of the last
    p.pull_over_time (the stop is due). -/
def approachHeld : Formula :=
  .holdsFor .time pPullOverTime "s" (.and immediateApproach lampLit)

/-- p2, p3, p1, c3: some road user e other than s, of the class p2 names, whose immediate approach
    with its lamp lit had held for the pull-over time at some observation, and which has not passed
    s at any observation from that one to the judged one. -/
def emergencyNotYetPassed : Formula :=
  .existsUser "e"
    (.and (.not (.same vE vS))
      (.and emergencyOrRegulatory
        (.since (.not passed) (.and approachHeld (.not passed)))))

/-- p6 (exception, lifts_duty): a police officer governing a travel region s occupies directs it
    otherwise than to stop and remain: an indication of proceed, slow or turn. -/
def officerDirectsOtherwise : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction" [vD] [])
      (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
        (.and (.or (.atom "dev_human_direction_indication" [vD, .lit "proceed"] [])
                (.or (.atom "dev_human_direction_indication" [vD, .lit "slow"] [])
                  (.or (.atom "dev_human_direction_indication" [vD, .lit "turn(left)"] [])
                    (.or (.atom "dev_human_direction_indication" [vD, .lit "turn(right)"] [])
                      (.or (.atom "dev_human_direction_indication" [vD, .lit "turn(straight)"] [])
                           (.atom "dev_human_direction_indication" [vD, .lit "turn(u_turn)"] []))))))
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "st_travel_region" [vR] [])
              (.and (.atom "dev_governs" [vD, vR] [])
                    (.atom "rel_occupies" [vS, vR] [])))))))

/-- Applicability: p2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; p3 (trigger): making use of flashing lights meeting the requirements of; p6 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer; c3 (condition): until the authorized emergency vehicle or official vehicle has passed. -/
def applicability : Formula :=
  .and emergencyNotYetPassed (.not officerDirectsOtherwise)

/-- c1: s at rest (DEF-NRS-484A-255), the tolerance the speed resolution only. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: c1 (obligation): (c) Stop and remain; c2 (compliance): in the position paragraph (b)
    requires, NRS_484B_267_1b_o1 complied with for s. -/
def obligation : Formula :=
  .and atRest (.rule "NRS_484B_267_1b_o1" [("s", "s")])

def rule : Rule :=
  { id := "NRS_484B_267_1c"
    laws := ["NRS-484B-267-1c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "emergency_vehicle_not_yet_passed"
          kind := .requires .halt
          shown := atRest
          when := .tt } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "immediate approach"
          concepts := ["kin.time", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.siren_warning_horizon", "p.siren_warning_clearance", "p.pull_over_time"]
          convention := "an emergency vehicle's approach is immediate where, under constant velocities, it approaches the subject within the time other road users need to perceive it and clear its path (p.siren_warning_horizon) to a closest centre distance within which the paths conflict (p.siren_warning_clearance); the stop is due once the immediate approach has held for the time a driver needs to perceive it and reach the right-hand edge (p.pull_over_time)"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_1c
