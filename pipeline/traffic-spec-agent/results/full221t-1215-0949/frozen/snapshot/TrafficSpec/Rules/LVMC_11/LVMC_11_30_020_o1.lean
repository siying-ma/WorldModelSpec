/-
  LVMC_11_30_020_o1 — LVMC-11-30-020

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): When traffic-control signals are not in place or not in operation
    t2 (subject): the driver of a vehicle
    t3 (obligation): shall yield the right-of-way
    t4 (standard): slowing down or stopping if need be to so yield
    t5 (condition): to a pedestrian
    t6 (condition): crossing the roadway upon which the vehicle is traveling
    t7 (condition): or when the pedestrian is approaching so closely from the opposite one-half of the roadway as to be in danger
    t8 (sibling): but no pedestrian shall suddenly leave a curb or other place of safety and walk or run into the path of a vehicle which is so close that it is impossible for the driver to yield
    t9 (reference): A pedestrians' right-of-way in a crosswalk is modified under the condition and as stated in Section 11.30.060 [LVMC-11-30-060-A, LVMC-11-30-060-B]

  Elements (span → atoms, derived):
    t1: atoms ['rel.occupies', 'st.crosswalk', 'st.intersection'], derived ['drv.control.stop_go_signal_operating']
    t2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t3: atoms ['kin.accel_longitudinal'], derived ['drv.motion.at_rest']
    t5: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    t6: atoms ['rel.occupies', 'st.roadway'], derived []

  Compositions (span → node, as, map):
    t9: LVMC_11_30_060_A as exception map {'s': 'p'}
    t9: LVMC_11_30_060_B as exception map {'s': 'p'}

  How each is written:
    t2: the class of s, `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t5: a road user p other than s (`.not (.same p s)`) with `ru_aggregate p "DEF-NRS-484A-165::pedestrian"`;
        p is quantified, not bound (existsUser in the applicability, forallUser in the obligation).
    t6: some region r of kind roadway that both s and p occupy (`rel_occupies`).
    t1: for every crosswalk c and every intersection i that p occupies, the stop-and-go signal concept
        `drv_control_stop_go_signal_operating` does not hold of it.
    t9: `.not (.ruleApplies "LVMC_11_30_060_A" [("s","p")])` and the same for `_B`, as exceptions of
        the selection of p.
    t3/t4: the obligation re-selects every p by the same selection (rule 3c: the roadway, the absence
        of an operating signal at p's crosswalks and intersections, the two exceptions), and where the
        centres of s and p approach within the horizon (`prim_closest_approach_within`) to a centre
        distance below the clearance (`prim_closest_approach_distance`, same horizon), requires s to
        be at rest (`drv_motion_at_rest` with the halt tolerance) or its longitudinal acceleration to
        be at most minus the conflict-response deceleration. Judged at every observation.
    t7: residue (the node's).
  No choice beyond the record's was made: no narrowing of this session.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_30_020_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
/-- The pedestrian the rule quantifies over, and the regions it selects. -/
def vP : Arg := .var "p"
def vR : Arg := .var "r"
def vC : Arg := .var "c"
def vI : Arg := .var "i"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t5: p is a pedestrian, a road user other than s. -/
def pedestrianP : Formula :=
  .and (.not (.same vP vS)) (.atom "ru_aggregate" [vP, .lit "DEF-NRS-484A-165::pedestrian"] [])

/-- t6: s and p occupy one roadway r. -/
def sharedRoadway : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and (.atom "rel_occupies" [vS, vR] []) (.atom "rel_occupies" [vP, vR] []))

/-- t1: no stop-and-go signal operates at any crosswalk or intersection p occupies. -/
def noSignalAtPedestrian : Formula :=
  .and
    (.forallRegion (.lit "crosswalk") "c"
      (.implies (.atom "rel_occupies" [vP, vC] [])
        (.not (.derived "drv_control_stop_go_signal_operating" [vC] []))))
    (.forallRegion (.lit "intersection") "i"
      (.implies (.atom "rel_occupies" [vP, vI] [])
        (.not (.derived "drv_control_stop_go_signal_operating" [vI] []))))

/-- t9: neither LVMC_11_30_060_A nor LVMC_11_30_060_B applies to p. -/
def noException : Formula :=
  .and (.not (.ruleApplies "LVMC_11_30_060_A" [("s", "p")]))
       (.not (.ruleApplies "LVMC_11_30_060_B" [("s", "p")]))

/-- The whole selection of the pedestrian p (t5, t6, t1, t9). -/
def selection : Formula :=
  .and pedestrianP (.and sharedRoadway (.and noSignalAtPedestrian noException))

/-- Applicability: t1 (trigger): When traffic-control signals are not in place or not in operation; t5 (condition): to a pedestrian; t6 (condition): crossing the roadway upon which the vehicle is traveling; t7 (condition): or when the pedestrian is approaching so closely from the opposite one-half of the roadway as to be in danger -/
def applicability : Formula := .existsUser "p" selection

/-- t4: the need to yield — the centres approach within the horizon to below the clearance. -/
def conflict : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vP] [pPedestrianCrossingConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vP] [pPedestrianCrossingConflictHorizon])
          .lt pPedestrianCrossingConflictClearance)

/-- t3/t4: yielding — at rest, or slowing at least at the conflict-response deceleration. -/
def yields : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pConflictResponseDeceleration))

/-- Obligation: t3 (obligation): shall yield the right-of-way; t4 (standard): slowing down or stopping if need be to so yield -/
def obligation : Formula :=
  .forallUser "p" (.implies selection (.implies conflict yields))

def rule : Rule :=
  { id := "LVMC_11_30_020_o1"
    laws := ["LVMC-11-30-020"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "slowing down or stopping if need be to so yield"
          concepts := ["drv.motion.at_rest", "kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance", "p.conflict_response_deceleration", "p.halt_speed_tolerance"]
          convention := "Traffic conflict technique: the need to yield (the right-of-way definition's danger of a crash from direction, speed and proximity) is an approach of the centres of vehicle and pedestrian, under constant velocities, within the time-to-collision horizon to a closest centre distance below the conflict clearance; slowing down is a longitudinal deceleration at least the conflict-response bound, above coasting and engine-braking levels; stopping is being at rest within the source's speed resolution. Direction, speed and proximity are all read through the constant-velocity projection."
          surrogate := false } ]
    residues := ["The alternative adds no restriction and no situation: a pedestrian on the opposite one-half of the roadway approaching the vehicle's half is on the same roadway, so already a pedestrian crossing the roadway upon which the vehicle travels (t6, read as occupancy of that roadway), and the danger it names is the danger of a crash that the right-of-way definition already makes the occasion of the yield (t4). The disjunct is subsumed by t6, so the duty is the same whether or not its words hold."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_30_020_o1
