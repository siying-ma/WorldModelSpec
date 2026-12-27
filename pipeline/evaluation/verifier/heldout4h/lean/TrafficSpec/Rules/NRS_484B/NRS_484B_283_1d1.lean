/-
  NRS_484B_283_1d1 — NRS-484B-283-1d1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (reference): Except as otherwise provided in NRS 484B.287 [NRS-484B-287-1a, NRS-484B-287-1b, NRS-484B-287-1c, NRS-484B-287-1d, NRS-484B-287-1e], 484B.290 [NRS-484B-290] and 484B.350 [NRS-484B-350-1a, NRS-484B-350-1b]:
    s3 (boilerplate): (d)
    s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,
    s5 (boilerplate): such signals indicate as follows:
    s6 (boilerplate): (1)
    s7 (condition): While the “Walk” indication or walking person symbol is illuminated,
    s8 (trigger): pedestrians facing the signal may proceed across the highway in the direction of the signal
    s9 (obligation): and must be given the right-of-way
    s10 (subject): by the drivers of all vehicles.

  Elements (span → atoms, derived):
    s4: atoms ['dev.pedestrian_signal', 'dev.governs_crossing', 'st.crosswalk'], derived []
    s7: atoms ['dev.pedestrian_signal'], derived []
    s8: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian', 'rel.occupies', 'st.crosswalk', 'dev.governs_crossing'], derived []
    s9: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    s10: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []

  Compositions (span → node, as, map):
    s2: NRS_484B_287_1b as exception map {'s': 'p'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    s2: NRS_484B_287_1a disjoint map {'s': 'p'} — witnesses no_effect_1_target, no_effect_1_node
    s2: NRS_484B_287_1c cumulative map {'s': 'p'} — witnesses no_effect_2_complied, no_effect_2_broken
    s2: NRS_484B_287_1d cumulative map {'s': 'p'} — witnesses no_effect_3_complied, no_effect_3_broken
    s2: NRS_484B_287_1e cumulative map {'s': 'p'} — witnesses no_effect_4_complied, no_effect_4_broken
    s2: NRS_484B_290_o1 cumulative map {'s': 's', 'p': 'p'} — witnesses no_effect_5_complied, no_effect_5_broken
    s2: NRS_484B_290_o2 cumulative map {'s': 's', 'p': 'p'} — witnesses no_effect_6_complied, no_effect_6_broken
    s2: NRS_484B_290_o3 cumulative map {'s': 's', 'p': 'p'} — witnesses no_effect_7_complied, no_effect_7_broken
    s2: NRS_484B_350_1a cumulative map {'s': 's'} — witnesses no_effect_8_complied, no_effect_8_broken
    s2: NRS_484B_350_1b cumulative map {'s': 's'} — witnesses no_effect_9_complied, no_effect_9_broken

  How each is written:
    s10: binder s's class is ru_aggregate(s, DEF-NRS-484A-320::vehicle); "the drivers" is the
         record's observable reading through s's own motion.
    s8:  binder p's class is ru_aggregate(p, DEF-NRS-484A-165::pedestrian); the pedestrian facing
         the signal and crossing in its direction is p's footprint on a crosswalk c (existsRegion of
         kind crosswalk, rel_occupies(p, c)).
    s4, s7: some pedestrian signal head h (existsDevice of kind pedestrian_signal) directs crossing
         on that c (dev_governs_crossing(h, c)) and displays walk at the judged observation
         (dev_pedestrian_signal_state(h, walk)). c is anchored by rel_occupies to p; h by its
         relation to c.
    s2:  exception: .not (.ruleCase NRS_484B_287_1b conflict_with_vehicle_on_highway {s ↦ p}),
         conjoined into the applicability.
    s9:  s at rest (drv_motion_at_rest, p.halt_speed_tolerance), or not
         prim_closest_approach_within(s, p, horizon), or prim_closest_approach_distance(s, p,
         horizon) ≥ clearance; the distance is read only where the approach is within the horizon
         (otherwise the second disjunct already decides).
  No choice beyond the record's own narrowings was made; `narrowings` stays empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_283_1d1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vP : Arg := .var "p"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s` (s10): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []
/-- Class of `p` (s8): ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsP : Formula := .atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s4, s7, s8: some crosswalk `c` that p's footprint overlaps is directed (dev.governs_crossing) by
    a pedestrian signal head `h` displaying walk at the judged observation. -/
def walkHeadDirectsCrossingOfP : Formula :=
  .existsRegion (.lit "crosswalk") "c"
    (.and (.atom "rel_occupies" [vP, .var "c"] [])
      (.existsDevice (.lit "pedestrian_signal") "h"
        (.and (.atom "dev_governs_crossing" [.var "h", .var "c"] [])
              (.atom "dev_pedestrian_signal_state" [.var "h", .lit "walk"] []))))

/-- s2: the exception, NRS_484B_287_1b's case conflict_with_vehicle_on_highway with its `s` ↦ p. -/
def exceptionConflictOnHighway : Formula :=
  .ruleCase "NRS_484B_287_1b" "conflict_with_vehicle_on_highway" [("s", "p")]

/-- Applicability: s4 (condition): Whenever signals exhibiting the words “Walk,” “Don’t Walk,” “Wait” or similar symbols are in place,; s7 (condition): While the “Walk” indication or walking person symbol is illuminated,; s8 (trigger): pedestrians facing the signal may proceed across the highway in the direction of the signal -/
def applicability : Formula :=
  .and walkHeadDirectsCrossingOfP (.not exceptionConflictOnHighway)

/-- s9: precedence granted by halting. -/
def sAtRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
/-- s9: s and p approach each other within the conflict horizon. -/
def approachWithinHorizon : Formula :=
  .derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon]
/-- s9: the closest-approach centre distance is at least the conflict clearance. -/
def approachClear : Formula :=
  .cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
    .ge pPedestrianCrossingConflictClearance

/-- Obligation: s9 (obligation): and must be given the right-of-way -/
def obligation : Formula :=
  .or sAtRest (.or (.not approachWithinHorizon) approachClear)

def rule : Rule :=
  { id := "NRS_484B_283_1d1"
    laws := ["NRS-484B-283-1d1"]
    binders :=
      [ { name := "s", cls := clsS }
      , { name := "p", cls := clsP } ]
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

end TrafficSpec.Rules.NRS_484B_283_1d1
