/-
  LVMC_11_12_070_A_o2 — LVMC-11-12-070-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): (A) The driver of any vehicle
    a2 (sibling): shall stop
    a2b (sibling): as required by this Code
    a3 (condition): at the entrance to a through highway
    a4 (boilerplate): and
    a5 (obligation): shall yield the right-of-way
    a6 (condition): to other vehicles which have entered the intersection from the through highway
    a7 (condition): or which are approaching so closely on the through highway
    a8 (standard): as to constitute an immediate hazard

  Elements (span → atoms, derived):
    a1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a3: atoms ['rel.occupies', 'st.highway', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.on_way', 'st.travel_region'], derived ['drv.road.priority_way_at']
    a5: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    a6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.travel_region'], derived []
    a7: atoms ['rel.occupies', 'st.lane', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.travel_region'], derived []

  How each is written:
    a1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder class).
    a3: an intersection x and a highway h with `drv_road_priority_way_at x h`, and an approach
        carrier c of s into x that does not lie on h. The approach carrier is taken lanes first, as
        st.lane_enters states (`approach`): a lane s occupies that enters x, or a travel region s
        occupies that enters x where no lane s occupies enters x.
    a5: `not (drv_position_enters_region s x ∧ some such v)` for every x, h the a3 selection
        picks (the selection restated in the obligation, as rule 3c requires; the duty is owed for
        each highway with priority and each carrier, which `forallRegion … implies` states).
    a6: v a vehicle other than s, `since (occupies v x) (occupies v x ∧ v occupies an approach
        carrier into x lying on h)`: v occupies x now and at every observation since one at which it
        occupied x and such a carrier (lanes first again).
    a7: v occupies an approach carrier into x lying on h (lanes first) and not x.
    a8: `prim_closest_approach_within s v [p.yield_critical_gap]` and the closest-approach centre
        distance `prim_closest_approach_distance s v [p.yield_critical_gap] < p.conflict_clearance`.

  No choice beyond the record's was made; the record's own a5 narrowing is the plan's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_070_A_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregate of the node. -/
def vehicleAggregate : String := "DEF-NRS-484A-320::vehicle"

def isVehicle (u : String) : Formula := .atom "ru_aggregate" [.var u, .lit vehicleAggregate] []
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
def entersInto (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def onWay (c h : String) : Formula := .atom "st_on_way" [.var c, .var h] []

/-- Road user `u` occupies an approach carrier `c` into intersection `x` satisfying `φ` (which
    reads `c`), the carriers taken lanes first as st.lane_enters states: a lane `u` occupies that
    enters `x`, or a travel region `u` occupies that enters `x` where no lane `u` occupies enters
    `x`. `l` names the guard's lane variable. -/
def approach (u x c l : String) (φ : Formula) : Formula :=
  .or
    (.existsRegion (.lit "lane") c (.and (occ u c) (.and (entersInto c x) φ)))
    (.and
      (.not (.existsRegion (.lit "lane") l (.and (occ u l) (entersInto l x))))
      (.existsRegion (.lit "travel_region") c (.and (occ u c) (.and (entersInto c x) φ))))

/-- a3: h is the way with priority at x and s is at an entrance to x from another way: an
    approach carrier of s into x lies on no such h. -/
def selection (x h : String) : Formula :=
  .and (.derived "drv_road_priority_way_at" [.var x, .var h] [])
       (approach "s" x "c" "l" (.not (onWay "c" h)))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := isVehicle "s"

/-- Applicability: a3 (condition): at the entrance to a through highway. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "highway") "h" (selection "x" "h"))

/-- a6: v has entered x from the through highway h. -/
def enteredFromThrough (v x h : String) : Formula :=
  .since (occ v x)
    (.and (occ v x) (approach v x "cv" "lv" (onWay "cv" h)))

/-- a8: the immediate hazard, as the operationalization reads it. -/
def immediateHazard (v : String) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var v] [pYieldCriticalGap])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, .var v] [pYieldCriticalGap])
             .lt pConflictClearance)

/-- a7 with a8: v approaches x on h, not in x, so closely as to be an immediate hazard. -/
def approachingClosely (v x h : String) : Formula :=
  .and (approach v x "cw" "lw" (onWay "cw" h))
    (.and (.not (occ v x)) (immediateHazard v))

/-- Some other vehicle the duty yields to, at x and h. -/
def yieldTo (x h : String) : Formula :=
  .existsUser "v"
    (.and (isVehicle "v")
      (.and (.not (.same (.var "v") vS))
        (.or (enteredFromThrough "v" x h) (approachingClosely "v" x h))))

/-- Obligation: a5 (obligation): shall yield the right-of-way; a8 (standard): as to constitute an
    immediate hazard. For every intersection x and highway h the a3 selection picks, s does not
    enter x while a vehicle a6 or a7/a8 names is there. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "highway") "h"
      (.implies (selection "x" "h")
        (.not (.and (.derived "drv_position_enters_region" [vS, .var "x"] [])
                    (yieldTo "x" "h")))))

def rule : Rule :=
  { id := "LVMC_11_12_070_A_o2"
    laws := ["LVMC-11-12-070-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "approaching so closely on the through highway as to constitute an immediate hazard"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_critical_gap", "p.conflict_clearance"]
          convention := "gap acceptance at a two-way stop-controlled intersection: an approaching major-street vehicle whose time to arrival is below the critical headway is an immediate hazard. Read as: the centres of s and v, under constant velocities, approach within the horizon p.yield_critical_gap (prim.closest_approach_within) to a closest-approach centre distance below p.conflict_clearance (prim.closest_approach_distance), the traffic-conflict reading of two bodies that would touch or nearly touch."
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_12_070_A_o2
