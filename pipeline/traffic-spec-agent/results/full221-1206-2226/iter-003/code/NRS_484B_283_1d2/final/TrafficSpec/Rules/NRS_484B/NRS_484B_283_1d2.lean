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

  How each is written:
    s8: the class of `s` is `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    s4: some pedestrian signal head `h` (`existsDevice pedestrian_signal`) and some crosswalk `c`
        (`existsRegion crosswalk`) with `dev_governs_crossing h c`: the head is in place for c.
    s7: `countdownOn` = h shows `dont_walk_flashing` and its countdown attribute is displayed.
    s9: `crossedDuringCountdown` = `since countdownOn (countdownOn ∧ rel_occupies s c)`: s's
        footprint overlapped c at some observation of the current run of countdown observations
        (Core's `since` is ψ here, or φ here and since at the observation before).
    s10 (timing, in the applicability): h shows `dont_walk_steady` here, and
        `rises (¬ crossedDuringCountdown)`: crossedDuringCountdown held at the observation before
        and does not here. Since crossedDuringCountdown implies countdownOn, this is exactly the
        record's "at the observation before it showed dont_walk_flashing with its countdown and s
        overlapped c at some observation of that run": the observation at which the countdown
        reaches zero (the record's own narrowing on s10).
    s10 (duty, the obligation): s's footprint overlaps no roadway region
        (`forallRegion roadway r, ¬ rel_occupies s r`).
    s2: no_effect entries only; no formula reads them.

  Choices the record left open: none beyond the record's own s10 narrowing.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1d2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vH : Arg := .var "h"
def vC : Arg := .var "c"
def vR : Arg := .var "r"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s7: h shows the flashing "Don't Walk" accompanied by its countdown. -/
def countdownOn : Formula :=
  .and (.atom "dev_pedestrian_signal_state" [vH, .lit "dont_walk_flashing"] [])
       (.atom "dev_pedestrian_signal_countdown" [vH] [])

/-- s9: during the current run of countdown observations, s's footprint overlapped crosswalk c. -/
def crossedDuringCountdown : Formula :=
  .since countdownOn (.and countdownOn (.atom "rel_occupies" [vS, vC] []))

/-- s10 (timing): h shows steady "Don't Walk" here, the countdown run (with s on c) having held at
    the observation before: the countdown reaches zero here. -/
def countdownEnds : Formula :=
  .and (.atom "dev_pedestrian_signal_state" [vH, .lit "dont_walk_steady"] [])
       (.rises (.not crossedDuringCountdown))

/-- Applicability: s4, s7, s9 and the timing of s10. -/
def applicability : Formula :=
  .existsDevice (.lit "pedestrian_signal") "h"
    (.existsRegion (.lit "crosswalk") "c"
      (.and (.atom "dev_governs_crossing" [vH, vC] []) countdownEnds))

/-- Obligation: s10 — the crossing is complete: s's footprint overlaps no roadway. -/
def obligation : Formula :=
  .forallRegion (.lit "roadway") "r" (.not (.atom "rel_occupies" [vS, vR] []))

def rule : Rule :=
  { id := "NRS_484B_283_1d2"
    laws := ["NRS-484B-283-1d2"]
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
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_283_1d2
