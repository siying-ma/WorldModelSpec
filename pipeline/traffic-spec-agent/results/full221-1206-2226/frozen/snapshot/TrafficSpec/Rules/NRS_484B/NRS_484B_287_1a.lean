/-
  NRS_484B_287_1a — NRS-484B-287-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (reference): 1. Except as provided in NRS 484B.290 [NRS-484B-290]
    r2 (subject): (a) Every pedestrian
    r3 (trigger): crossing a highway
    r4 (condition): at any point other than within a marked crosswalk or within an unmarked crosswalk at an intersection
    r5 (obligation): shall yield
    r6 (standard): the right-of-way
    r7 (condition): to all vehicles upon the highway

  Elements (span → atoms, derived):
    r2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    r3: atoms ['rel.occupies', 'st.roadway', 'st.lane', 'st.on_way', 'st.highway'], derived ['drv.motion.moves_along_carrier']
    r4: atoms ['rel.occupies', 'st.crosswalk'], derived []
    r5: atoms [], derived ['drv.motion.at_rest']
    r7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.highway'], derived []

  Compositions (span → node, as, map):
    r1: NRS_484B_290_o1 as exception map {'p': 's', 's': 'v'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    r1: NRS_484B_290_o2 disjoint map {'p': 's'} — witnesses no_effect_1_target, no_effect_1_node
    r1: NRS_484B_290_o3 disjoint map {'p': 's'} — witnesses no_effect_2_target, no_effect_2_node

  How each is written:
    r2: the class of s is ru_aggregate(s, DEF-NRS-484A-165::pedestrian).
    r3: some region r of kind roadway that s occupies lies on (st_on_way) some region h of kind
        highway; and for every lane l s occupies, drv_motion_moves_along_carrier(s, l) with
        p.halt_speed_tolerance and p.pedestrian_along_way_tolerance is false.
    r4: for every crosswalk c (marked or not), s does not occupy c.
    r1: no road user v for which NRS_484B_290_o1 applies with p ↦ s, s ↦ v (exception, in the
        applicability, negated).
    r5/r6/r7: drv_motion_at_rest(s), or for every roadway r and highway h with s occupying r and r
        on h (the applicability's selection of h, re-bound), every v with
        ru_aggregate(v, DEF-NRS-484A-320::vehicle) occupying h is not in conflict with s:
        not (prim_closest_approach_within(s, v; horizon) and
        prim_closest_approach_distance(s, v; horizon) < clearance).
    Case conflict_with_vehicle_on_highway (requires halt): when some such vehicle is in conflict;
        shown: drv_motion_at_rest(s).
    The crosswalk condition is a condition on s (its footprint), not on the selected roadway, so it
    is not repeated in the obligation's re-binding of h; the applicability already requires it.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_287_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- r3: the roadway `r` s overlaps lies on the highway `h` (st.roadway, st.on_way, st.highway). -/
def onRoadwayOfHighway (r h : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var r] []) (.atom "st_on_way" [.var r, .var h] [])

/-- r4: s overlaps no crosswalk, marked or unmarked. -/
def outsideEveryCrosswalk : Formula :=
  .forallRegion (.lit "crosswalk") "c" (.not (.atom "rel_occupies" [vS, .var "c"] []))

/-- r3 'crossing': s moves along no lane it overlaps. -/
def movesAlongNoLane : Formula :=
  .forallRegion (.lit "lane") "l"
    (.implies (.atom "rel_occupies" [vS, .var "l"] [])
      (.not (.derived "drv_motion_moves_along_carrier" [vS, .var "l"]
        [pHaltSpeedTolerance, pPedestrianAlongWayTolerance])))

/-- r1: NRS 484B.290 (o1) applies to some vehicle with s as its protected person. -/
def blindPedestrianException : Formula :=
  .existsUser "v" (.ruleApplies "NRS_484B_290_o1" [("p", "s"), ("s", "v")])

/-- r6: vehicle `v` approaches s within the conflict horizon to a closest-approach centre distance
    below the conflict clearance (the danger of a crash). -/
def conflict (v : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var v] [pPedestrianCrossingConflictHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var v] [pPedestrianCrossingConflictHorizon])
      .lt pPedestrianCrossingConflictClearance)

/-- r7: vehicle `v` upon the highway `h`. -/
def vehicleUpon (v h : String) : Formula :=
  .and (.atom "ru_aggregate" [.var v, .lit "DEF-NRS-484A-320::vehicle"] [])
    (.atom "rel_occupies" [.var v, .var h] [])

/-- Applicability: r3 (trigger): crossing a highway; r4 (condition): at any point other than within a marked crosswalk or within an unmarked crosswalk at an intersection; r1: except as provided in NRS 484B.290 -/
def applicability : Formula :=
  .and
    (.existsRegion (.lit "roadway") "r"
      (.existsRegion (.lit "highway") "h" (onRoadwayOfHighway "r" "h")))
    (.and outsideEveryCrosswalk
      (.and movesAlongNoLane (.not blindPedestrianException)))

/-- Obligation: r5 (obligation): shall yield; r6 (standard): the right-of-way; r7: to all vehicles
    upon the highway, `h` re-bound with its whole selection (a highway on which a roadway s overlaps
    lies), for every such highway. -/
def obligation : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.forallRegion (.lit "roadway") "r"
      (.forallRegion (.lit "highway") "h"
        (.implies (onRoadwayOfHighway "r" "h")
          (.forallUser "v" (.implies (vehicleUpon "v" "h") (.not (conflict "v")))))))

/-- Case situation: some vehicle upon a highway on which a roadway s overlaps lies is in conflict. -/
def conflictSituation : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.existsRegion (.lit "highway") "h"
      (.and (onRoadwayOfHighway "r" "h")
        (.existsUser "v" (.and (vehicleUpon "v" "h") (conflict "v")))))

def rule : Rule :=
  { id := "NRS_484B_287_1a"
    laws := ["NRS-484B-287-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "conflict_with_vehicle_on_highway"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
          when := conflictSituation } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "the right-of-way: precedence owed to another 'approaching under such circumstances of direction, speed and proximity as to give rise to the danger of a crash unless one grants precedence to the other' (DEF-NRS-484A-210)"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.pedestrian_crossing_conflict_horizon", "p.pedestrian_crossing_conflict_clearance"]
          convention := "traffic-conflict technique: a vehicle whose centre, under constant velocities, comes within the conflict clearance of the pedestrian's within the time-to-collision horizon is in danger of a crash with it; direction, speed and proximity are all read through that extrapolated approach"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_287_1a
