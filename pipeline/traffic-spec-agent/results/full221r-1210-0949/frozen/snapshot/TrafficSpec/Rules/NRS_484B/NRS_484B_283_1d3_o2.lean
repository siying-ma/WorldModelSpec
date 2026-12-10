/-
  NRS_484B_283_1d3_o2 — NRS-484B-283-1d3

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
    s8 (sibling): a pedestrian
    s9 (sibling): may not proceed to cross the highway,
    s10 (subject): but a pedestrian who entered the highway lawfully pursuant to
    s11 (reference): subparagraph (1) [NRS-484B-283-1d1]
    s12 (condition): may continue to cross the highway
    s13 (obligation): but must proceed to a curb, sidewalk, safety zone if one is provided or other place of safety before the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and steady.

  Elements (span → atoms, derived):
    s4: atoms ['dev.pedestrian_signal', 'dev.governs_crossing', 'st.crosswalk'], derived []
    s7: atoms ['dev.pedestrian_signal'], derived []
    s10: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian', 'rel.occupies', 'st.crosswalk', 'dev.pedestrian_signal', 'dev.governs_crossing'], derived ['drv.position.enters_region'], borrowing ['s11']
    s12: atoms ['rel.occupies', 'st.crosswalk'], derived []
    s13: atoms ['rel.occupies', 'st.roadway', 'st.safety_zone', 'dev.pedestrian_signal'], derived []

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

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s11: NRS-484B-283-1d1: While the “Walk” indication or walking person symbol is illuminated, pedestrians facing the signal may proceed across the highway in the direction of the signal

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1d3_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  HOW EACH SPAN IS WRITTEN

  s4: `existsDevice pedestrian_signal h` and `existsRegion crosswalk c` with
      `dev_governs_crossing h c` — the head is "in place" at c by the source's record only.
  s7: `flashNoTimer h` = `dev_pedestrian_signal_state h dont_walk_flashing` and not
      `dev_pedestrian_signal_countdown h`.
  s13 (the instant): `dev_pedestrian_signal_state h dont_walk_steady` here, and at the observation
      before `flashNoTimer h`. "At the observation before" is read through `rises`: since the head
      shows steady here, `flashNoTimer` is false here, so `rises (not (flashNoTimer ∧ X))` here is
      exactly "flashNoTimer ∧ X held at the previous observation" (false at the first observation).
  s10/s11: `walkEntry` = `since (not E) (E ∧ walk)`, E = `drv_position_enters_region s c`: the latest
      entry of s onto c so far occurred while h showed walk (an entry before the recording is no rise,
      so a pedestrian on c from the first observation has none). It is read at the observation just
      before the flashing run starts: `runStart` = `flashNoTimer ∧ rises (not (not flashNoTimer ∧
      walkEntry))`, which at an observation where `flashNoTimer` holds is "flashNoTimer did not hold
      and walkEntry held at the observation before" — the first observation of the run, the latest
      entry before it under walk.
  s12: `since flashNoTimer (rel_occupies s c ∧ since flashNoTimer runStart)`, read at the previous
      observation: s overlapped c at some observation of the run that ends there.
  s13 (the duty): every roadway s's footprint overlaps none of (`forallRegion roadway r`, not
      `rel_occupies s r`), or s overlaps some safety zone (`existsRegion safety_zone z`).

  No choice beyond the record's own narrowing (s13) was made.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

def vH : Arg := .var "h"
def vC : Arg := .var "c"

/-- h shows dont_walk_flashing without its countdown attribute. -/
def flashNoTimer : Formula :=
  .and (.atom "dev_pedestrian_signal_state" [vH, .lit "dont_walk_flashing"] [])
       (.not (.atom "dev_pedestrian_signal_countdown" [vH] []))

/-- h shows walk. -/
def walk : Formula := .atom "dev_pedestrian_signal_state" [vH, .lit "walk"] []

/-- h shows dont_walk_steady. -/
def steady : Formula := .atom "dev_pedestrian_signal_state" [vH, .lit "dont_walk_steady"] []

/-- s enters c at the observation. -/
def entersC : Formula := .derived "drv_position_enters_region" [vS, vC] []

/-- s's latest entry onto c so far occurred while h showed walk. -/
def walkEntry : Formula := .since (.not entersC) (.and entersC walk)

/-- The first observation of a run of flashNoTimer, s's latest entry onto c before it under walk. -/
def runStart : Formula :=
  .and flashNoTimer (.rises (.not (.and (.not flashNoTimer) walkEntry)))

/-- Within such a run: s overlapped c at some observation of the run so far. -/
def continuedCrossing : Formula :=
  .since flashNoTimer (.and (.atom "rel_occupies" [vS, vC] []) (.since flashNoTimer runStart))

/-- Applicability: s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,; s7 (condition): While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and flashing but is not accompanied by a countdown timer,; s12 (condition): may continue to cross the highway -/
def applicability : Formula :=
  .existsDevice (.lit "pedestrian_signal") "h"
    (.existsRegion (.lit "crosswalk") "c"
      (.and (.atom "dev_governs_crossing" [vH, vC] [])
        (.and steady
          (.rises (.not (.and flashNoTimer continuedCrossing))))))

/-- Obligation: s13 (obligation): but must proceed to a curb, sidewalk, safety zone if one is provided or other place of safety before the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and steady. -/
def obligation : Formula :=
  .or (.forallRegion (.lit "roadway") "r" (.not (.atom "rel_occupies" [vS, .var "r"] [])))
      (.existsRegion (.lit "safety_zone") "z" (.atom "rel_occupies" [vS, .var "z"] []))

def rule : Rule :=
  { id := "NRS_484B_283_1d3_o2"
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
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_283_1d3_o2
