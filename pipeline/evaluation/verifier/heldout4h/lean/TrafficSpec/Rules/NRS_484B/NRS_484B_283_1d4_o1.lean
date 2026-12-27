/-
  NRS_484B_283_1d4_o1 — NRS-484B-283-1d4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (reference): Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]:
    s3 (boilerplate): (d)
    s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,
    s5 (boilerplate): such signals indicate as follows:
    s6 (boilerplate): (4)
    s7 (condition): While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and steady
    s8 (subject): a pedestrian
    s9 (obligation): may not proceed to cross the highway,
    s10 (sibling): but a pedestrian who entered the highway lawfully pursuant to
    s11 (sibling): subparagraph (1) or (2) [NRS-484B-283-1d1, NRS-484B-283-1d2]
    s12 (exception): may continue to cross the highway
    s13 (sibling): but must proceed to a curb, sidewalk, safety zone if one is provided or other place of safety
    s14 (sibling): as soon as possible.

  Elements (span → atoms, derived):
    s4: atoms ['dev.pedestrian_signal', 'dev.governs_crossing', 'st.crosswalk', 'st.region_geometry'], derived []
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

  How each is written:
    s8: class of s is `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    s4 + s7 (applicability): some pedestrian-signal device h and some crosswalk region c with
      `dev_governs_crossing h c`, `dev_pedestrian_signal_state h dont_walk_steady`, and
      `st_region_geometry_distance s c ≤ p.pedestrian_vicinity_reach` (the tie anchoring c to s;
      h is anchored through c).
    s9 (obligation): the applicability's whole selection re-bound (every such h and c), and for
      each, `not (drv_position_enters_region s c)`.
    s12 (meets_duty): the record's residue (scope none): continuing across makes no entry, so the
      permission changes no verdict and no disjunct is written for it.
    s2: no_effect entries only; nothing is called.
  No reading of my own was chosen: `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1d4_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pPedestrianVicinityReach : Term := .param "p.pedestrian_vicinity_reach"

def zeroMetres : Term := .lit Q.zero .metre

def vH : Arg := .var "h"
def vC : Arg := .var "c"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s4 + s7, for one head `h` and one crosswalk `c`: `h` directs crossing on `c`
    (dev.governs_crossing), `h` shows steady don't walk (dev.pedestrian_signal state), and `c` lies
    within p.pedestrian_vicinity_reach of s's body (st.region_geometry distance). -/
def selection : Formula :=
  .and (.atom "dev_governs_crossing" [vH, vC] [])
    (.and (.atom "dev_pedestrian_signal_state" [vH, .lit "dont_walk_steady"] [])
      (.cmp (.measure "st_region_geometry_distance" [vS, vC]) .le pPedestrianVicinityReach))

/-- Applicability: s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,; s7 (condition): While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and steady -/
def applicability : Formula :=
  .existsDevice (.lit "pedestrian_signal") "h"
    (.existsRegion (.lit "crosswalk") "c" selection)

/-- Obligation: s9 (obligation): may not proceed to cross the highway — for every head and crosswalk
    of the applicability's whole selection, s does not enter the crosswalk (drv.position.enters_region).
    s12 (meets_duty) is the record's residue: continuing across makes no entry, so it changes no
    verdict and is not written. -/
def obligation : Formula :=
  .forallDevice (.lit "pedestrian_signal") "h"
    (.forallRegion (.lit "crosswalk") "c"
      (.implies selection (.not (.derived "drv_position_enters_region" [vS, vC] []))))

def rule : Rule :=
  { id := "NRS_484B_283_1d4_o1"
    laws := ["NRS-484B-283-1d4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["This node forbids only the step onto the crosswalk while the head shows steady don't walk. A pedestrian who entered under walk or under the countdown flashing and continues across makes no such step. The permission to continue therefore changes no verdict of this node."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_283_1d4_o1
