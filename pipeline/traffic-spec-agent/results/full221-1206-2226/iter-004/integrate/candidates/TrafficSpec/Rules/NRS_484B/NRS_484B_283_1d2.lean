/-
  NRS_484B_283_1d2 — NRS-484B-283-1d2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (reference): Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]:
    s3 (boilerplate): (d)
    s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,
    s5 (boilerplate): such signals indicate as follows:
    s6 (boilerplate): (2)
    s7 (condition): While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated, is flashing and is accompanied by a countdown timer,
    s8 (subject): a pedestrian
    s9 (condition): may proceed across the highway in the direction of the signal,
    s10 (obligation): but must complete the crossing before the countdown timer gets to zero.

  Elements (span → atoms, derived):
    s4: atoms ['dev.pedestrian_signal', 'dev.governs_crossing', 'st.crosswalk'], derived []
    s7: atoms ['dev.pedestrian_signal'], derived []
    s8: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    s9: atoms ['rel.occupies', 'st.crosswalk', 'dev.governs_crossing'], derived []
    s10: atoms ['rel.occupies', 'st.roadway', 'dev.pedestrian_signal'], derived []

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
    s8: the class of s is `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    s4: `existsDevice pedestrian_signal h` and `existsRegion crosswalk c` with
        `dev_governs_crossing h c` (the source's record of the crosswalks h directs).
    s7: the flashing countdown is `dev_pedestrian_signal_state h dont_walk_flashing` and
        `dev_pedestrian_signal_countdown h`.
    s10 (trigger part, the record's reading of "the countdown timer gets to zero"): the
        observation at which h shows dont_walk_steady (`rises`, so not at the observation before)
        and showed the flashing countdown at the observation before; with `rises`, the outer
        `since steady (…)` can only be anchored at the observation before.
    s9: s's footprint overlaps c (`rel_occupies s c`) at some observation of the run of
        flashing-with-countdown observations ending at the one before: the inner
        `since flashing (flashing ∧ occupies)`.
    s10 (duty): at that observation s overlaps no roadway:
        `¬ existsRegion roadway r (rel_occupies s r)`.
    s2: no_effect entries only; no formula reads them.
  No choice beyond the record's own reading was needed: no narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1d2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s7: head `h` shows dont_walk_flashing accompanied by its countdown. -/
def flashingCountdown : Formula :=
  .and (.atom "dev_pedestrian_signal_state" [.var "h", .lit "dont_walk_flashing"] [])
       (.atom "dev_pedestrian_signal_countdown" [.var "h"] [])

/-- s10: head `h` shows dont_walk_steady (the countdown has reached zero). -/
def steady : Formula :=
  .atom "dev_pedestrian_signal_state" [.var "h", .lit "dont_walk_steady"] []

/-- s4: head `h` directs crossing on crosswalk `c`. -/
def directs : Formula := .atom "dev_governs_crossing" [.var "h", .var "c"] []

/-- s9: s's footprint overlaps crosswalk `c`. -/
def onCrosswalk : Formula := .atom "rel_occupies" [vS, .var "c"] []

/-- Applicability: s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,; s7 (condition): While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated, is flashing and is accompanied by a countdown timer,; s9 (condition): may proceed across the highway in the direction of the signal,

    Some pedestrian head `h` directs some crosswalk `c`; here `h` shows dont_walk_steady and did not at
    the observation before (`rises`), at which it showed dont_walk_flashing with its countdown (`since`
    with steady from the next observation: with `rises`, the flashing observation is exactly the one
    before); and in the run of flashing-with-countdown observations ending there, s overlapped `c`
    at some observation (inner `since`). -/
def applicability : Formula :=
  .existsDevice (.lit "pedestrian_signal") "h"
    (.existsRegion (.lit "crosswalk") "c"
      (.and directs
        (.and (.rises steady)
          (.since steady
            (.since flashingCountdown (.and flashingCountdown onCrosswalk))))))

/-- Obligation: s10 (obligation): but must complete the crossing before the countdown timer gets to zero.

    At the observation the countdown ends, s's footprint overlaps no roadway. -/
def obligation : Formula :=
  .not (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] []))

def rule : Rule :=
  { id := "NRS_484B_283_1d2"
    laws := ["NRS-484B-283-1d2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    purposes := [.deviceInstruction]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_283_1d2
