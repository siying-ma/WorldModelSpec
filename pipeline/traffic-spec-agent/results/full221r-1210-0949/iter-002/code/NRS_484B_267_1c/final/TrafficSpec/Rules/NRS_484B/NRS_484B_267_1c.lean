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
    c5: binder class `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    c2/c9: `ru_aggregate e "DEF-NRS-484A-020::authorized_emergency_vehicle"` or
        (`ru_official_vehicle e` and `ru_official_vehicle_kind e regulatory_agency`); e is a road user
        quantified in the applicability, distinct from s (`not (same e s)`).
    c3/c4: `sig_warning_lamp e red flashing front`.
    c1 (operationalization): `prim_closest_approach_within e s horizon` and the closest-approach
        distance below `p.siren_warning_clearance`; this relation anchors e to s.
    c7 (record's reading): the approach of the same e has held at every observation of the window
        `p.pull_over_time` behind (`holdsFor .time`); the duty ends at the first observation at which
        the approach no longer holds (c9, e has passed). Obligation: `drv_motion_at_rest s`
        with `p.halt_speed_tolerance`.
    c6 (lifts_duty): negated in the applicability: no device of kind human_direction, role
        police_officer, governs a travel region s occupies.
    c8: `.rule "NRS_484B_267_1b_o1" [("s","s")]` conjoined into the obligation (compliance).
    Case `until_passed` (requires halt): `when` is the applicability itself, `shown` at rest.
    Purpose: device_instruction.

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

/-- The road user quantified as the emergency vehicle. -/
def vE : Arg := .var "e"

/-- Class of `s` (c5): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c2/c9: e is of the authorized emergency vehicle aggregate, or an official vehicle of kind
    regulatory_agency. -/
def emergencyOrOfficial : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- c3 with c4's borrowed words: a lit warning lamp, red, flashing, facing front. -/
def flashingRedFront : Formula :=
  .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- c1 (operationalization): e and s approach each other within the horizon to below the
    clearance (prim.closest_approach_within / _distance). -/
def immediateApproach : Formula :=
  .and (.derived "prim_closest_approach_within" [vE, vS] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vE, vS] [pSirenWarningHorizon])
             .lt pSirenWarningClearance)

/-- The immediate approach of e to s, as c1–c4 and c9 state it at one observation. -/
def approachOf : Formula :=
  .and emergencyOrOfficial (.and flashingRedFront immediateApproach)

/-- c6 (lifts_duty): a police officer's direction governs a travel region s occupies. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
          (.existsRegion (.lit "travel_region") "r"
             (.and (.atom "rel_occupies" [vS, .var "r"] [])
                   (.atom "dev_governs" [.var "d", .var "r"] []))))

/-- Applicability: some road user e other than s whose immediate approach has held at every
    observation of the window p.pull_over_time behind (c7 reading of the record; it ends when e has
    passed, c9), and no police officer's direction governs a travel region s occupies (c6). -/
def applicability : Formula :=
  .and (.existsUser "e"
          (.and (.not (.same vE vS))
                (.holdsFor .time pPullOverTime "s" approachOf)))
       (.not policeDirection)

/-- c7: s at rest (DEF-NRS-484A-255 through drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: c7 at rest, and c8 in the position of paragraph (b) (NRS_484B_267_1b_o1 complied with). -/
def obligation : Formula :=
  .and atRest (.rule "NRS_484B_267_1b_o1" [("s", "s")])

def rule : Rule :=
  { id := "NRS_484B_267_1c"
    laws := ["NRS-484B-267-1c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [ { name := "until_passed", kind := .requires .halt, shown := atRest, when := .tt } ]
    purposes := [.deviceInstruction]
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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_1c
