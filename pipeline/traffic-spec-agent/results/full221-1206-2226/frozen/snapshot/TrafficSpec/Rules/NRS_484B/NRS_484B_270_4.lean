/-
  NRS_484B_270_4 — NRS-484B-270-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (boilerplate): 4.
    c2 (reference): Except as otherwise provided in subsection 3 [NRS-484B-270-3]
    c3 (subject): the driver of a motor vehicle
    c4 (obligation): shall not enter or proceed through an intersection
    c5 (condition): while driving within a pathway or lane provided for bicycles, electric bicycles or electric scooters

  Elements (span → atoms, derived):
    c3: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    c4: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region', 'drv.motion.at_rest']
    c5: atoms ['rel.occupies', 'st.bicycle_lane_or_path'], derived []

  Compositions (span → node, as, map):
    c2: NRS_484B_270_3_o2 as exception map {'s': 's'}  (six cases, each read by ruleCase)

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    c2: NRS_484B_270_3_o1 cumulative map {'s': 's'} — witnesses no_effect_1_complied, no_effect_1_broken

  How each span is written:
    c3: the class of `s` is `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`; 'the driver of' is the
        record's observable (agency) reading: the vehicle's own motion is judged.
    c5: applicability — some region of kind `bicycle_lane_or_path` that `s`'s footprint overlaps
        (`rel_occupies`). 'driving' is not a separate condition: the motion is the obligation's.
    c2: applicability — conjoined with the negation of each of the six cases of NRS_484B_270_3_o2
        (`.not (.ruleCase …)`), `s ↦ s`.
    c4: obligation — for every region of kind `intersection`: `s` does not enter it
        (`drv_position_enters_region`) and, where its footprint overlaps it (`rel_occupies`), `s` is at
        rest (`drv_motion_at_rest` with p.halt_speed_tolerance).
    Case `within_intersection_in_bicycle_lane` (requires halt): under the applicability, `s` overlaps
        some intersection; shown is `s` at rest.

  No reading beyond the record's was chosen: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_270_4

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- c5: `s`'s footprint overlaps a bicycle lane or path. -/
def inBicycleLane : Formula :=
  .existsRegion (.lit "bicycle_lane_or_path") "b" (.atom "rel_occupies" [vS, .var "b"] [])

/-- c2: the case `name` of NRS_484B_270_3_o2, its `s` mapped to `s`. -/
def o2Case (name : String) : Formula :=
  .ruleCase "NRS_484B_270_3_o2" name [("s", "s")]

/-- c2: none of subsection 3's cases holds for `s`. -/
def noSubsection3Case : Formula :=
  .and (.not (o2Case "entering_or_exiting_alley_or_driveway"))
    (.and (.not (o2Case "disabled_vehicle"))
      (.and (.not (o2Case "avoiding_conflict"))
        (.and (.not (o2Case "official_duties"))
          (.and (.not (o2Case "police_direction"))
            (.not (o2Case "emergency"))))))

/-- Applicability: c5 (condition) and c2 (exception). -/
def applicability : Formula := .and inBicycleLane noSubsection3Case

/-- `s` at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: c4 (obligation): shall not enter or proceed through an intersection. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "i"
    (.and (.not (.derived "drv_position_enters_region" [vS, .var "i"] []))
      (.implies (.atom "rel_occupies" [vS, .var "i"] []) atRest))

/-- Case situation: `s` overlaps some intersection. -/
def inIntersection : Formula :=
  .existsRegion (.lit "intersection") "j" (.atom "rel_occupies" [vS, .var "j"] [])

def rule : Rule :=
  { id := "NRS_484B_270_4"
    laws := ["NRS-484B-270-4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "within_intersection_in_bicycle_lane"
          kind := .requires .halt
          shown := atRest
          when := inIntersection } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_270_4
