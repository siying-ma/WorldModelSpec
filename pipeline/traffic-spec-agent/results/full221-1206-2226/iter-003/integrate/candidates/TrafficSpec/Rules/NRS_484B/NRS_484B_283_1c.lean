/-
  NRS_484B_283_1c — NRS-484B-283-1c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (reference): Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]:
    s3 (boilerplate): (c)
    s4 (trigger): Whenever a vehicle is stopped at a marked crosswalk or at an unmarked crosswalk at an intersection,
    s5 (subject): the driver of any other vehicle
    s6 (obligation): approaching from the rear shall not overtake and pass the stopped vehicle
    s7 (exception): until the driver has determined that the vehicle being overtaken was not stopped for the purpose of permitting a pedestrian to cross the highway.

  Elements (span → atoms, derived):
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.crosswalk', 'st.region_geometry'], derived ['drv.motion.at_rest']
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms [], derived ['drv.interaction.passes_from_behind', 'drv.interaction.wholly_behind']
    s7: atoms ['rel.occupies', 'ru.aggregate=DEF-NRS-484A-165::pedestrian', 'st.crosswalk'], derived []

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s2: NRS_484B_287_1a cumulative map {} — witnesses no_effect_1_complied, no_effect_1_broken
    s2: NRS_484B_287_1b cumulative map {} — witnesses no_effect_2_complied, no_effect_2_broken
    s2: NRS_484B_287_1c cumulative map {} — witnesses no_effect_3_complied, no_effect_3_broken
    s2: NRS_484B_287_1d cumulative map {} — witnesses no_effect_4_complied, no_effect_4_broken
    s2: NRS_484B_287_1e cumulative map {} — witnesses no_effect_5_complied, no_effect_5_broken
    s2: NRS_484B_290_o1 cumulative map {'s': 's'} — witnesses no_effect_6_complied, no_effect_6_broken
    s2: NRS_484B_290_o2 cumulative map {'s': 's'} — witnesses no_effect_7_complied, no_effect_7_broken
    s2: NRS_484B_290_o3 cumulative map {'s': 's'} — witnesses no_effect_8_complied, no_effect_8_broken
    s2: NRS_484B_350_1a cumulative map {'s': 's'} — witnesses no_effect_9_complied, no_effect_9_broken
    s2: NRS_484B_350_1b cumulative map {'s': 's'} — witnesses no_effect_10_complied, no_effect_10_broken

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vV : Arg := .var "v"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s4/s5 (classes): `ru_aggregate x "DEF-NRS-484A-320::vehicle"` for s and for v.
    s6: `passes` is drv.interaction.passes_from_behind(s, v, p.following_heading_tolerance), the
      event of the pass; `whollyBehind` is drv.interaction.wholly_behind(s, v). "From the last
      observation at which s lay wholly behind v up to this one" is `.since (.not whollyBehind) X`:
      X at some observation j at or before now with s not wholly behind v at every observation
      after j up to now, so j lies at or after the last observation at which s lay wholly behind v
      (Temporal.sinceAll: ψ ∨ (φ ∧ since at the previous observation)).
    s4 (applicability): passes ∧ ∃ crosswalk c, since(¬whollyBehind, at_rest(v, p.halt_speed_tolerance)
      ∧ st_region_geometry_distance(v, c) ≤ p.stop_point_tolerance). st.crosswalk is the quantifier
      kind, which covers the marked and the unmarked crosswalk alike.
    s7 (exception, meets_duty, beside the duty): for every crosswalk c the applicability selects
      (the whole selection written again), no pedestrian's footprint overlapped c at any observation
      of the same interval: ¬ since(¬whollyBehind, ∃ p, ru_aggregate p pedestrian ∧ rel_occupies p c).
    Obligation: ¬passes ∨ exception.
  Choices the record left open: the exception is required of every crosswalk the selection admits
  (a vehicle at rest within the tolerance of two crosswalks is read as possibly stopped for either);
  this is the record's "that crosswalk c" read for each c the applicability selects, not a narrowing.
-/

def wbSV : Formula := .derived "drv_interaction_wholly_behind" [vS, vV] []
def passesSV : Formula := .derived "drv_interaction_passes_from_behind" [vS, vV] [pFollowingHeadingTolerance]

/-- Some observation from the last one at which s lay wholly behind v up to the judged one. -/
def overOvertaking (φ : Formula) : Formula := .since (.not wbSV) φ

/-- v stopped at crosswalk `c`: at rest, its body within the stop-point tolerance of `c`. -/
def stoppedAt (c : String) : Formula :=
  .and (.derived "drv_motion_at_rest" [vV] [pHaltSpeedTolerance])
       (.cmp (.measure "st_region_geometry_distance" [vV, .var c]) .le pStopPointTolerance)

/-- The crosswalk selection: v stopped at `c` at some observation of the overtaking. -/
def selected (c : String) : Formula := overOvertaking (stoppedAt c)

/-- Some pedestrian's footprint overlaps crosswalk `c`. -/
def pedestrianOn (c : String) : Formula :=
  .existsUser "p"
    (.and (.atom "ru_aggregate" [.var "p", .lit "DEF-NRS-484A-165::pedestrian"] [])
          (.atom "rel_occupies" [.var "p", .var c] []))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []
/-- Class of `v`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsV : Formula := .atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s4 (trigger): Whenever a vehicle is stopped at a marked crosswalk or at an unmarked crosswalk at an intersection, -/
def applicability : Formula :=
  .and passesSV (.existsRegion (.lit "crosswalk") "c" (selected "c"))

/-- Obligation: s6 (obligation): approaching from the rear shall not overtake and pass the stopped vehicle; s7 (exception, meets_duty: beside the duty): until the driver has determined that the vehicle being overtaken was not stopped for the purpose of permitting a pedestrian to cross the highway. -/
def obligation : Formula :=
  .or (.not passesSV)
      (.forallRegion (.lit "crosswalk") "c"
        (.implies (selected "c") (.not (overOvertaking (pedestrianOn "c")))))

def rule : Rule :=
  { id := "NRS_484B_283_1c"
    laws := ["NRS-484B-283-1c"]
    binders :=
      [ { name := "s", cls := clsS }
      , { name := "v", cls := clsV } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_283_1c
