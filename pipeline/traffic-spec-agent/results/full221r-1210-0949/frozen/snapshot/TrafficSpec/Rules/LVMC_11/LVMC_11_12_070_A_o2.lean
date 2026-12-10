/-
  LVMC_11_12_070_A_o2 — LVMC-11-12-070-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): (A) The driver of any vehicle
    a2 (sibling): shall stop
    a3 (sibling): as required by this Code
    a4 (condition): at the entrance to a through highway
    a5 (boilerplate): and
    a6 (obligation): shall yield the right-of-way
    a7 (condition): to other vehicles
    a8 (condition): which have entered the intersection from the through highway
    a9 (boilerplate): or
    a10 (standard): which are approaching so closely on the through highway as to constitute an immediate hazard

  Elements (span → atoms, derived):
    a1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a4: atoms ['rel.occupies', 'st.travel_region', 'st.lane', 'st.lane_enters', 'st.intersection', 'st.highway', 'st.on_way'], derived ['drv.road.priority_way_at']
    a6: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    a7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a8: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.travel_region'], derived []

  How each is written.
    a1: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    a4: `atEntrance x h` — x (an intersection) lies on h (a highway), `drv_road_priority_way_at x h`,
        and s occupies a carrier c that enters x and does not lie on h, the carriers taken lanes
        first as `st.lane_enters` states: a lane s occupies that enters x, or, only where no lane s
        occupies enters x, a travel region of another kind (x itself never qualifies: it lies on
        h). The applicability is `∃ intersection x, ∃ highway h, atEntrance x h`.
    a6: the obligation re-binds x and h with the whole selection `atEntrance x h` and judges each
        observation at which s enters x (`drv_position_enters_region s x`): for every such x and h,
        no other vehicle v of a7/a8/a10 exists. Where s does not enter x the implication holds.
    a7: `v` ranges over the scene's road users, `.not (.same v s)` and
        `ru_aggregate v "DEF-NRS-484A-320::vehicle"`.
    a8: v occupies x, and has occupied x at every observation since one at which it occupied a
        carrier c' (a travel region, not an intersection) lying on h and entering x. A carrier is an
        approach segment, not the junction itself (`st.lane_enters`), so a travel region that is an
        intersection is excluded (`st_intersection`, the exclusion `drv.road.priority_way_at`
        states for an approach); x lies on h, so without it c' = x would leave the relation
        unknown wherever v is in x:
        `occ v x ∧ since (occ v x) (throughApproach v)`.
    a10: v occupies a carrier c' lying on h that enters x (`throughApproach v`) and the ground
        distance from v's body to x (`st_region_geometry_distance v x`) is below
        `kin_speed v × p.yield_critical_gap` — the operationalization's product, no division.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_070_A_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vX : Arg := .var "x"
def vH : Arg := .var "h"
def vV : Arg := .var "v"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

/-- The admitted aggregate the node claims. -/
def vehicleAggregate : Arg := .lit "DEF-NRS-484A-320::vehicle"

def occ (u r : Arg) : Formula := .atom "rel_occupies" [u, r] []
def entersX (c : Arg) : Formula := .atom "st_lane_enters" [c, vX] []
def onWay (r w : Arg) : Formula := .atom "st_on_way" [r, w] []
def isIntersection (r : Arg) : Formula := .atom "st_intersection" [r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAggregate] []

/-- a4: s occupies a carrier entering x that does not lie on h; lanes first, another travel-region
    kind only where no lane s occupies enters x. -/
def minorApproach : Formula :=
  .or
    (.existsRegion (.lit "lane") "c"
      (.and (occ vS (.var "c")) (.and (entersX (.var "c")) (.not (onWay (.var "c") vH)))))
    (.and
      (.not (.existsRegion (.lit "lane") "cl"
        (.and (occ vS (.var "cl")) (entersX (.var "cl")))))
      (.existsRegion (.lit "travel_region") "co"
        (.and (occ vS (.var "co")) (.and (entersX (.var "co")) (.not (onWay (.var "co") vH))))))

/-- a4: s is at the entrance to the through highway h at intersection x. -/
def atEntrance : Formula :=
  .and (onWay vX vH)
    (.and (.derived "drv_road_priority_way_at" [vX, vH] []) minorApproach)

/-- Applicability: a4 (condition): at the entrance to a through highway -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "highway") "h" atEntrance)

/-- a8 / a10: road user `u` occupies a carrier (a travel region, not an intersection) lying on h that
    enters x. -/
def throughApproach (u : Arg) (cv : String) : Formula :=
  .existsRegion (.lit "travel_region") cv
    (.and (.not (isIntersection (.var cv)))
      (.and (occ u (.var cv)) (.and (onWay (.var cv) vH) (entersX (.var cv)))))

/-- a7: another vehicle. -/
def otherVehicle : Formula :=
  .and (.not (.same vV vS)) (.atom "ru_aggregate" [vV, vehicleAggregate] [])

/-- a8: v has entered x from the through highway h and is still in it. -/
def enteredFromThrough : Formula :=
  .and (occ vV vX) (.since (occ vV vX) (throughApproach vV "c1"))

/-- a10: v approaches on h so closely as to constitute an immediate hazard: its distance to x is
    below its speed times the critical gap. -/
def approachingClosely : Formula :=
  .and (throughApproach vV "c2")
    (.cmp (.measure "st_region_geometry_distance" [vV, vX]) .lt
      (.mul (.measure "kin_speed" [vV]) pYieldCriticalGap))

/-- Obligation: a6 (obligation): shall yield the right-of-way; a10 (standard): which are approaching so closely on the through highway as to constitute an immediate hazard -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "highway") "h"
      (.implies
        (.and atEntrance (.derived "drv_position_enters_region" [vS, vX] []))
        (.not (.existsUser "v"
          (.and otherVehicle (.or enteredFromThrough approachingClosely))))))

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
          concepts := ["kin.speed", "rel.occupies", "st.lane_enters", "st.on_way", "st.region_geometry", "st.travel_region"]
          params := ["p.yield_critical_gap"]
          convention := "Gap acceptance at a two-way stop-controlled intersection: v occupies a carrier lying on h that enters x (approaching on the through highway) and its time to reach x is below the critical headway, written without a division as: the ground distance from v's body to x (st.region_geometry) is below v's speed (kin.speed) times p.yield_critical_gap ('the shortest time gap to an approaching major-street vehicle a minor-street driver accepts for entering; a smaller time to arrival is an immediate hazard'). The bound moves with v's distance and speed."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_12_070_A_o2
