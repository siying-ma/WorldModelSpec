/-
  NRS_484B_283_1d4_o2 — NRS-484B-283-1d4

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
    s8 (sibling): a pedestrian
    s9 (sibling): may not proceed to cross the highway,
    s10 (subject): but a pedestrian who entered the highway lawfully pursuant to
    s11 (reference): subparagraph (1) or (2) [NRS-484B-283-1d1, NRS-484B-283-1d2]
    s12 (condition): may continue to cross the highway
    s13 (obligation): but must proceed to a curb, sidewalk, safety zone if one is provided or other place of safety
    s14 (standard): as soon as possible.

  Elements (span → atoms, derived):
    s4: atoms ['dev.pedestrian_signal', 'dev.governs_crossing', 'st.crosswalk'], derived []
    s7: atoms ['dev.pedestrian_signal'], derived []
    s10: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian', 'rel.occupies', 'st.crosswalk', 'dev.pedestrian_signal', 'dev.governs_crossing'], derived ['drv.position.enters_region'], borrowing ['s11']
    s12: atoms ['rel.occupies', 'st.crosswalk'], derived []
    s13: atoms ['rel.occupies', 'st.roadway', 'st.safety_zone'], derived []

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
    s11: NRS-484B-283-1d2: While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated, is flashing and is accompanied by a countdown timer, a pedestrian may proceed across the highway in the direction of the signal

  How each span is written:
    class (s8/s10): ru_aggregate(s, DEF-NRS-484A-165::pedestrian).
    s4: some pedestrian signal head h (existsDevice pedestrian_signal) and some crosswalk c
        (existsRegion crosswalk) with dev_governs_crossing(h, c): the head's own record, never nearness.
    s7: dev_pedestrian_signal_state(h, dont_walk_steady) at the judged observation.
    s12: rel_occupies(s, c) at the judged observation.
    s13 (where the duty runs): s overlaps some roadway (existsRegion roadway) and no safety zone
        (not existsRegion safety_zone) — in the applicability, as the record's applicability puts it.
    s10/s11: s's latest entry onto c was lawful, written
        since(not (enters(s,c) and not lawfulState), enters(s,c) and lawfulState),
        lawfulState = state walk, or state dont_walk_flashing with the countdown attribute
        (dev_pedestrian_signal_countdown); enters = drv_position_enters_region(s, c). "Some lawful
        entry with no unlawful entry since" is the same as "the latest entry was lawful" (a later
        lawful entry leaves the latest one lawful). Entries before the recording are not counted
        (since reads only the recording).
    s13/s14 (obligation): not holdsFor(time, p.pedestrian_crossing_pause_time, s,
        drv_motion_at_rest(s; p.halt_speed_tolerance)).
    purposes: deviceInstruction (the record's purpose on s4).
  No choice beyond the record's reading was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1d4_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingPauseTime : Term := .param "p.pedestrian_crossing_pause_time"

def zeroMetres : Term := .lit Q.zero .metre

def vH : Arg := .var "h"
def vC : Arg := .var "c"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- The head `h` shows the pedestrian-signal state `st` (dev.pedestrian_signal). -/
def shows (st : String) : Formula := .atom "dev_pedestrian_signal_state" [vH, .lit st] []

/-- s10/s11: the state of `h` at an observation that makes an entry lawful under subparagraph (1)
    (walk) or (2) (flashing don't walk accompanied by its countdown). -/
def lawfulEntryState : Formula :=
  .or (shows "walk")
      (.and (shows "dont_walk_flashing") (.atom "dev_pedestrian_signal_countdown" [vH] []))

/-- s's entry onto `c` at the observation (drv.position.enters_region). -/
def entersC : Formula := .derived "drv_position_enters_region" [vS, vC] []

/-- s10: s's latest entry onto `c` was lawful: some entry occurred under a lawful state, and no
    entry under any other state has occurred since (so the latest entry is a lawful one). -/
def enteredLawfully : Formula :=
  .since (.not (.and entersC (.not lawfulEntryState))) (.and entersC lawfulEntryState)

/-- s13: s's footprint overlaps some roadway and no safety zone (still short of a place of safety). -/
def shortOfSafety : Formula :=
  .and (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] []))
       (.not (.existsRegion (.lit "safety_zone") "z" (.atom "rel_occupies" [vS, .var "z"] [])))

/-- Applicability: s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,; s7 (condition): While the “Don’t Walk” or “Wait” indication or an upraised hand symbol is illuminated and steady; s12 (condition): may continue to cross the highway -/
def applicability : Formula :=
  .existsDevice (.lit "pedestrian_signal") "h"
    (.existsRegion (.lit "crosswalk") "c"
      (.and (.atom "dev_governs_crossing" [vH, vC] [])
        (.and (shows "dont_walk_steady")
          (.and (.atom "rel_occupies" [vS, vC] [])
            (.and shortOfSafety enteredLawfully)))))

/-- Obligation: s13 (obligation): but must proceed to a curb, sidewalk, safety zone if one is provided or other place of safety; s14 (standard): as soon as possible. -/
def obligation : Formula :=
  .not (.holdsFor .time pPedestrianCrossingPauseTime "s"
    (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))

def rule : Rule :=
  { id := "NRS_484B_283_1d4_o2"
    laws := ["NRS-484B-283-1d4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "as soon as possible"
          concepts := ["drv.motion.at_rest"]
          params := ["p.halt_speed_tolerance", "p.pedestrian_crossing_pause_time"]
          convention := ""
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_283_1d4_o2
