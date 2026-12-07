/-
  NRS_484B_283_1d3_o1 — NRS-484B-283-1d3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (reference): Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]:
    s3 (boilerplate): (d)
    s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,
    s5 (boilerplate): such signals indicate as follows:
    s6 (boilerplate): (3)
    s7 (condition): While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and flashing but is not accompanied by a countdown timer,
    s8 (subject): a pedestrian
    s9 (obligation): may not proceed to cross the highway,
    s10 (sibling): but a pedestrian who entered the highway lawfully pursuant to
    s11 (sibling): subparagraph (1) [NRS-484B-283-1d1]
    s12 (exception): may continue to cross the highway
    s13 (sibling): but must proceed to a curb, sidewalk, safety zone if one is provided or other place of safety before the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and steady.

  Elements (span → atoms, derived):
    s4: atoms ['dev.pedestrian_signal', 'dev.governs_crossing', 'st.crosswalk'], derived []
    s7: atoms ['dev.pedestrian_signal'], derived []
    s8: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    s9: atoms ['rel.occupies', 'st.crosswalk'], derived ['drv.position.enters_region']

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s2: NRS_484B_287_1a cumulative map {'s': 's'} — witnesses no_effect_1_complied, no_effect_1_broken
    s2: NRS_484B_287_1b cumulative map {'s': 's'} — witnesses no_effect_2_complied, no_effect_2_broken
    s2: NRS_484B_287_1c cumulative map {'s': 's'} — witnesses no_effect_3_complied, no_effect_3_broken
    s2: NRS_484B_287_1d cumulative map {'s': 's'} — witnesses no_effect_4_complied, no_effect_4_broken
    s2: NRS_484B_287_1e cumulative map {'s': 's'} — witnesses no_effect_5_complied, no_effect_5_broken
    s2: NRS_484B_290_o1 cumulative map {'p': 's'} — witnesses no_effect_6_complied, no_effect_6_broken
    s2: NRS_484B_290_o2 cumulative map {'p': 's'} — witnesses no_effect_7_complied, no_effect_7_broken
    s2: NRS_484B_290_o3 cumulative map {'p': 's'} — witnesses no_effect_8_complied, no_effect_8_broken
    s2: NRS_484B_350_1a cumulative map {} — witnesses no_effect_9_complied, no_effect_9_broken
    s2: NRS_484B_350_1b cumulative map {} — witnesses no_effect_10_complied, no_effect_10_broken

  Writing (coding session):
    s8: ru_aggregate(s, "DEF-NRS-484A-165::pedestrian") as the class of s.
    s4+s7: some device h of kind pedestrian_signal and some region c of kind crosswalk with
      dev_governs_crossing(h, c), dev_pedestrian_signal_state(h, dont_walk_flashing) and not
      dev_pedestrian_signal_countdown(h), at the judged observation.
    s9: for every such (h, c), written whole again, not drv_position_enters_region(s, c).
    s12: the record's residue (scope none); no disjunct.
    Open defect: the record's applicability relates neither h nor c to s, and the gate refuses
    it as UNANCHORED_VARIABLE (see task_result.md); no tie the record does not state was added.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1d3_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s4 + s7, for one head `h` and one crosswalk `c`: `h` (a pedestrian signal head, by the
    quantifier's kind) directs crossing on `c` (dev.governs_crossing), and shows
    dont_walk_flashing without its countdown attribute, at the judged observation. -/
def flashingNoCountdown (h c : Arg) : Formula :=
  .and (.atom "dev_governs_crossing" [h, c] [])
    (.and (.atom "dev_pedestrian_signal_state" [h, .lit "dont_walk_flashing"] [])
      (.not (.atom "dev_pedestrian_signal_countdown" [h] [])))

/-- Applicability: s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,; s7 (condition): While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and flashing but is not accompanied by a countdown timer, -/
def applicability : Formula :=
  .existsDevice (.lit "pedestrian_signal") "h"
    (.existsRegion (.lit "crosswalk") "c" (flashingNoCountdown (.var "h") (.var "c")))

/-- Obligation: s9 (obligation): may not proceed to cross the highway,; s12 (exception, meets_duty: beside the duty): may continue to cross the highway
    For every crosswalk `c` directed by a pedestrian head flashing without a countdown here,
    `s` does not enter `c` at this observation (drv.position.enters_region). The selection of
    the applicability (head, crosswalk, state, countdown) is written again whole. s12 is the
    record's residue (scope none): it adds no disjunct. -/
def obligation : Formula :=
  .forallDevice (.lit "pedestrian_signal") "h"
    (.forallRegion (.lit "crosswalk") "c"
      (.implies (flashingNoCountdown (.var "h") (.var "c"))
        (.not (.derived "drv_position_enters_region" [vS, .var "c"] []))))

def rule : Rule :=
  { id := "NRS_484B_283_1d3_o1"
    laws := ["NRS-484B-283-1d3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["This node forbids only the step onto the crosswalk while the head flashes without a countdown; a pedestrian who entered under walk and continues across makes no such step, so the permission to continue changes no verdict of this node."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_283_1d3_o1
