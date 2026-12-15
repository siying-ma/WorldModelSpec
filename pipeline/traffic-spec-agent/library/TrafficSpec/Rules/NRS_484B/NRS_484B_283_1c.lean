/-
  NRS_484B_283_1c — NRS-484B-283-1c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (reference): 1. Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]:
    b1 (boilerplate): (c)
    t1 (trigger): Whenever a vehicle is stopped at a marked crosswalk or at an unmarked crosswalk at an intersection,
    s1 (subject): the driver of any other vehicle
    c1 (condition): approaching from the rear
    o1 (obligation): shall not overtake and pass the stopped vehicle
    e1 (exception): until the driver has determined that the vehicle being overtaken was not stopped for the purpose of permitting a pedestrian to cross the highway.

  Elements (span → atoms, derived):
    t1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.crosswalk', 'st.region_geometry'], derived ['drv.motion.at_rest']
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c1: atoms ['rel.same_direction'], derived ['drv.interaction.wholly_behind']
    o1: atoms [], derived ['drv.interaction.draws_ahead_from_behind']
    e1: atoms ['rel.occupies', 'ru.aggregate=DEF-NRS-484A-165::pedestrian', 'st.crosswalk'], derived []

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    r1: NRS_484B_287_1a cumulative map {} — witnesses no_effect_1_complied, no_effect_1_broken
    r1: NRS_484B_287_1b cumulative map {} — witnesses no_effect_2_complied, no_effect_2_broken
    r1: NRS_484B_287_1c cumulative map {} — witnesses no_effect_3_complied, no_effect_3_broken
    r1: NRS_484B_287_1d cumulative map {} — witnesses no_effect_4_complied, no_effect_4_broken
    r1: NRS_484B_287_1e cumulative map {} — witnesses no_effect_5_complied, no_effect_5_broken
    r1: NRS_484B_290_o1 cumulative map {'s': 's'} — witnesses no_effect_6_complied, no_effect_6_broken
    r1: NRS_484B_290_o2 cumulative map {'s': 's'} — witnesses no_effect_7_complied, no_effect_7_broken
    r1: NRS_484B_290_o3 cumulative map {'s': 's'} — witnesses no_effect_8_complied, no_effect_8_broken
    r1: NRS_484B_350_1a cumulative map {'s': 's'} — witnesses no_effect_9_complied, no_effect_9_broken
    r1: NRS_484B_350_1b cumulative map {'s': 's'} — witnesses no_effect_10_complied, no_effect_10_broken

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: `s` is of the admitted aggregate DEF-NRS-484A-320::vehicle (`ru_aggregate`); "any other
        vehicle" is the stopped road user `v`, not `s` (`.not (.same s v)`).
    t1: `v` is of the vehicle aggregate, at rest now (`drv_motion_at_rest`, p.halt_speed_tolerance),
        and some region `k` of kind crosswalk (marked or unmarked: the quantifier's kind
        `crosswalk` covers both) lies within p.stop_point_tolerance of `v`'s body
        (`st_region_geometry_distance` of v and k, the ground distance, zero on overlap).
    c1: at the latest observation at which s lay wholly behind v (drv_interaction_wholly_behind of
        s and v), their headings were aligned (`rel_same_direction`, p.following_heading_tolerance):
        `since (¬ whollyBehind) (whollyBehind ∧ sameDirection)` — ψ at some observation j up to now,
        and s not wholly behind v at every observation after j, so j is the latest such one.
    o1: the duty is `¬ drv_interaction_draws_ahead_from_behind s v` (an event at the pass).
    e1 (meets_duty, beside the duty): no road user of the pedestrian aggregate overlaps k
        (`rel_occupies`) at any observation from the latest one at which s lay wholly behind v up to
        and including this one: `since (¬ped ∧ ¬whollyBehind) (whollyBehind ∧ ¬ped)`.
  The obligation re-binds `v` and `k` with the applicability's whole selection (class, not s, at
  rest, within the stop-point tolerance of k, approached from the rear; drawing ahead is the duty's
  own leaf, `.or (.not drawsAhead) noPedestrian`), for every such v and k.
  No choice beyond the record's was made; no narrowing is declared.
-/

def vV : Arg := .var "v"
def vK : Arg := .var "k"
def vP : Arg := .var "p"

def vehicleAggregate : Arg := .lit "DEF-NRS-484A-320::vehicle"
def pedestrianAggregate : Arg := .lit "DEF-NRS-484A-165::pedestrian"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAggregate] []

/-- t1, s1: `v` is a vehicle other than `s`, at rest now. -/
def stoppedOtherVehicle : Formula :=
  .and (.atom "ru_aggregate" [vV, vehicleAggregate] [])
    (.and (.not (.same vS vV))
      (.derived "drv_motion_at_rest" [vV] [pHaltSpeedTolerance]))

/-- t1: `v`'s body within the stop-point tolerance of crosswalk `k`. -/
def atCrosswalk : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vV, vK]) .le pStopPointTolerance

/-- c1: `s` lies wholly behind `v`, measured along `v`'s heading. -/
def whollyBehind : Formula := .derived "drv_interaction_wholly_behind" [vS, vV] []

/-- c1: at the latest observation at which `s` lay wholly behind `v`, their headings were aligned. -/
def approachedFromRear : Formula :=
  .since (.not whollyBehind)
    (.and whollyBehind (.atom "rel_same_direction" [vS, vV] [pFollowingHeadingTolerance]))

/-- o1: `s` overtakes and passes `v`. -/
def drawsAhead : Formula := .derived "drv_interaction_draws_ahead_from_behind" [vS, vV] []

/-- e1: a road user of the pedestrian aggregate overlaps crosswalk `k`. -/
def pedestrianOnCrosswalk : Formula :=
  .existsUser "p" (.and (.atom "ru_aggregate" [vP, pedestrianAggregate] [])
    (.atom "rel_occupies" [vP, vK] []))

/-- e1: no pedestrian on `k` at any observation from the latest one at which `s` lay wholly behind
    `v` up to and including this one. -/
def noPedestrianSinceBehind : Formula :=
  .since (.and (.not pedestrianOnCrosswalk) (.not whollyBehind))
    (.and whollyBehind (.not pedestrianOnCrosswalk))

/-- Applicability: t1 (trigger): Whenever a vehicle is stopped at a marked crosswalk or at an unmarked crosswalk at an intersection,; c1 (condition): approaching from the rear -/
def applicability : Formula :=
  .existsUser "v"
    (.and stoppedOtherVehicle
      (.and (.existsRegion (.lit "crosswalk") "k" atCrosswalk)
        (.and drawsAhead approachedFromRear)))

/-- Obligation: o1 (obligation): shall not overtake and pass the stopped vehicle; e1 (exception, meets_duty: beside the duty): until the driver has determined that the vehicle being overtaken was not stopped for the purpose of permitting a pedestrian to cross the highway. -/
def obligation : Formula :=
  .forallUser "v"
    (.forallRegion (.lit "crosswalk") "k"
      (.implies (.and stoppedOtherVehicle (.and atCrosswalk approachedFromRear))
        (.or (.not drawsAhead) noPedestrianSinceBehind)))

def rule : Rule :=
  { id := "NRS_484B_283_1c"
    laws := ["NRS-484B-283-1c"]
    binders :=
      [ { name := "s", cls := clsS } ]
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
