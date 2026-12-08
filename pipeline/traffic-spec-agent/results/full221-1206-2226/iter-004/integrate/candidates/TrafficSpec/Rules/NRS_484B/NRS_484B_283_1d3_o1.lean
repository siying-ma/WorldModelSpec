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
    s9: atoms ['rel.occupies', 'st.crosswalk', 'st.region_geometry'], derived ['drv.position.enters_region']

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

  How each span is written:
    s8: the class of `s` is `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    s4: a pedestrian signal head `h` (existsDevice over kind pedestrian_signal: dev.pedestrian_signal)
        that directs crossing on a crosswalk `c` (existsRegion over kind crosswalk: st.crosswalk),
        `dev_governs_crossing h c`.
    s7: `dev_pedestrian_signal_state h dont_walk_flashing` and not `dev_pedestrian_signal_countdown h`
        (unknown where the countdown attribute is unobserved), at the judged observation.
    s9: the record's own narrowing: `s` at that crossing, `st_region_geometry_distance s c ≤
        p.pedestrian_vicinity_reach` (this ties `c`, and through it `h`, to `s`); the duty is
        `not (drv_position_enters_region s c)` (the concept reads rel.occupies), for every (h, c)
        of the applicability's whole selection, bound again in the obligation.
    s12: a residue of scope none (meets_duty): continuing across makes no entry, so it changes no
        verdict and is not written.
    purposes: device_instruction.
  No choice beyond the record's was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1d3_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pPedestrianVicinityReach : Term := .param "p.pedestrian_vicinity_reach"

def zeroMetres : Term := .lit Q.zero .metre

def vH : Arg := .var "h"
def vC : Arg := .var "c"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s4: the head `h` (a pedestrian signal, quantified by kind) directs crossing on crosswalk `c`. -/
def headDirects : Formula := .atom "dev_governs_crossing" [vH, vC] []

/-- s7: the head shows dont_walk_flashing, not accompanied by its countdown attribute. -/
def flashingNoCountdown : Formula :=
  .and (.atom "dev_pedestrian_signal_state" [vH, .lit "dont_walk_flashing"] [])
       (.not (.atom "dev_pedestrian_signal_countdown" [vH] []))

/-- s9 (the record's narrowing): s's body lies within the vicinity reach of `c`
    (st.region_geometry ground distance, zero when overlapping). -/
def atCrossing : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, vC]) .le pPedestrianVicinityReach

/-- The whole selection of (h, c), shared by applicability and obligation. -/
def selection : Formula := .and headDirects (.and flashingNoCountdown atCrossing)

/-- Applicability: s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,; s7 (condition): While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and flashing but is not accompanied by a countdown timer, -/
def applicability : Formula :=
  .existsDevice (.lit "pedestrian_signal") "h"
    (.existsRegion (.lit "crosswalk") "c" selection)

/-- Obligation: s9 (obligation): may not proceed to cross the highway — for every selected (h, c),
    s does not enter c here (drv.position.enters_region). s12 is a residue (scope none): the
    permission to continue changes no verdict, since continuing makes no entry. -/
def obligation : Formula :=
  .forallDevice (.lit "pedestrian_signal") "h"
    (.forallRegion (.lit "crosswalk") "c"
      (.implies selection (.not (.derived "drv_position_enters_region" [vS, vC] []))))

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
    residues := ["This node forbids only the step onto the crosswalk while the head flashes without a countdown. A pedestrian who entered under walk and continues across makes no such step, so the permission to continue changes no verdict of this node."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_283_1d3_o1
