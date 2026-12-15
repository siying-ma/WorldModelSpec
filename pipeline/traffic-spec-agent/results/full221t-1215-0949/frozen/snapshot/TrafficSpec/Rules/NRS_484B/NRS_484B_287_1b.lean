/-
  NRS_484B_287_1b — NRS-484B-287-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (reference): 1. Except as provided in NRS 484B.290 [NRS-484B-290]
    r2 (subject): (b) Any pedestrian
    r3 (trigger): crossing a highway
    r4 (condition): at a point where a pedestrian tunnel or overhead pedestrian crossing has been provided
    r5 (obligation): shall yield
    r6 (standard): the right-of-way
    r7 (condition): to all vehicles upon the highway

  Elements (span → atoms, derived):
    r2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    r3: atoms ['rel.occupies', 'st.roadway', 'st.lane', 'st.on_way', 'st.highway'], derived ['drv.motion.moves_along_carrier']
    r4: atoms ['rel.occupies', 'st.pedestrian_grade_separation'], derived []
    r5: atoms [], derived ['drv.motion.at_rest']
    r7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.highway'], derived []

  Compositions (span → node, as, map):
    r1: NRS_484B_290_o1 as exception map {'p': 's', 's': 'v'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    r1: NRS_484B_290_o2 disjoint map {'p': 's'} — witnesses no_effect_1_target, no_effect_1_node
    r1: NRS_484B_290_o3 disjoint map {'p': 's'} — witnesses no_effect_2_target, no_effect_2_node

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_287_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"
def pPedestrianCrossingConflictClearance : Term := .param "p.pedestrian_crossing_conflict_clearance"
def pPedestrianCrossingConflictHorizon : Term := .param "p.pedestrian_crossing_conflict_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    r2: the binder class, `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    r3: some roadway region r that s occupies (`rel_occupies s r`) lies on some highway region h
        (`st_on_way r h`); and for every lane l that s occupies, s does not move along l
        (`drv_motion_moves_along_carrier s l` with p.halt_speed_tolerance and
        p.pedestrian_along_way_tolerance, negated).
    r4: some pedestrian grade separation region g that s occupies (`rel_occupies s g`).
    r1: NRS_484B_290_o1 as exception: `.not (.existsUser "v" (.ruleApplies … [p ↦ s, s ↦ v]))`.
    r5/r6/r7 (obligation): s at rest (`drv_motion_at_rest s` with p.halt_speed_tolerance), or, for
        every roadway r s occupies and every highway h r lies on (the applicability's selection of
        the highway re-bound whole), no vehicle v (`ru_aggregate v "DEF-NRS-484A-320::vehicle"`)
        occupying h has `prim_closest_approach_within v s horizon` with
        `prim_closest_approach_distance v s horizon` below the clearance.
    Case conflict_with_vehicle_on_highway: `when` is the existence of such a vehicle on the highway
        of a roadway s occupies; `shown` is s at rest.
  No choice beyond the record's words was made.
-/

def vV : Arg := .var "v"
def vR : Arg := .var "r"
def vH : Arg := .var "h"
def vL : Arg := .var "l"
def vG : Arg := .var "g"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- r6: vehicle v approaches s, within the horizon, to a closest-approach centre distance below
    the clearance. -/
def conflict (v : Arg) : Formula :=
  .and (.derived "prim_closest_approach_within" [v, vS] [pPedestrianCrossingConflictHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [v, vS] [pPedestrianCrossingConflictHorizon])
             .lt pPedestrianCrossingConflictClearance)

/-- r7: v is a vehicle upon the highway h. -/
def vehicleOn (v h : Arg) : Formula :=
  .and (.atom "ru_aggregate" [v, .lit "DEF-NRS-484A-320::vehicle"] [])
       (.atom "rel_occupies" [v, h] [])

/-- r5: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Applicability: r3 (trigger): crossing a highway; r4 (condition): at a point where a pedestrian tunnel or overhead pedestrian crossing has been provided; r7 (condition): to all vehicles upon the highway -/
def applicability : Formula :=
  .and
    (.existsRegion (.lit "roadway") "r"
      (.and (.atom "rel_occupies" [vS, vR] [])
            (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [vR, vH] []))))
    (.and
      (.existsRegion (.lit "pedestrian_grade_separation") "g" (.atom "rel_occupies" [vS, vG] []))
      (.and
        (.forallRegion (.lit "lane") "l"
          (.implies (.atom "rel_occupies" [vS, vL] [])
                    (.not (.derived "drv_motion_moves_along_carrier" [vS, vL]
                            [pHaltSpeedTolerance, pPedestrianAlongWayTolerance]))))
        (.not (.existsUser "v" (.ruleApplies "NRS_484B_290_o1" [("p", "s"), ("s", "v")])))))

/-- Obligation: r5 (obligation): shall yield; r6 (standard): the right-of-way -/
def obligation : Formula :=
  .or atRest
    (.forallRegion (.lit "roadway") "r"
      (.implies (.atom "rel_occupies" [vS, vR] [])
        (.forallRegion (.lit "highway") "h"
          (.implies (.atom "st_on_way" [vR, vH] [])
            (.forallUser "v" (.implies (vehicleOn vV vH) (.not (conflict vV))))))))

/-- Case conflict_with_vehicle_on_highway: some vehicle upon the highway of a roadway s occupies
    is in conflict with s. -/
def conflictWhen : Formula :=
  .existsRegion (.lit "roadway") "r"
    (.and (.atom "rel_occupies" [vS, vR] [])
      (.existsRegion (.lit "highway") "h"
        (.and (.atom "st_on_way" [vR, vH] [])
          (.existsUser "v" (.and (vehicleOn vV vH) (conflict vV))))))

def rule : Rule :=
  { id := "NRS_484B_287_1b"
    laws := ["NRS-484B-287-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "conflict_with_vehicle_on_highway"
          kind := .requires .halt
          shown := atRest
          when := conflictWhen } ]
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

end TrafficSpec.Rules.NRS_484B_287_1b
