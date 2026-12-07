/-
  LVMC_11_12_070_A_o2 — LVMC-11-12-070-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s0 (boilerplate): (A)
    s1 (subject): The driver of any vehicle
    s2 (sibling): shall stop as required by this Code
    s3 (trigger): at the entrance to a through highway
    s4 (boilerplate): and
    s5 (obligation): shall yield the right-of-way
    s6 (condition): to other vehicles which have entered the intersection from the through highway
    s7 (condition): or which are approaching
    s8 (standard): so closely on the through highway as to constitute an immediate hazard

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.travel_region', 'st.intersection', 'st.lane_enters', 'st.highway'], derived ['drv.position.enters_region', 'drv.road.yield_controlled_carrier', 'drv.road.priority_way_at']
    s5: atoms [], derived ['drv.position.enters_region']
    s6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.on_way', 'st.travel_region', 'st.highway'], derived []
    s7: atoms ['rel.occupies', 'st.lane_enters', 'st.travel_region'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_070_A_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"
def vV : Arg := .var "v"
def vC2 : Arg := .var "c2"

def vehicleAggregate : Arg := .lit "DEF-NRS-484A-320::vehicle"

def occupies (who region : Arg) : Formula := .atom "rel_occupies" [who, region] []
def laneEnters (c x : Arg) : Formula := .atom "st_lane_enters" [c, x] []
def onWay (c h : Arg) : Formula := .atom "st_on_way" [c, h] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAggregate] []

/-- s3: s enters intersection x here, having come from travel region c (s occupies x since s
    occupied c), c enters x and is yield-controlled. The record's whole selection of x, written
    once and reused in the obligation (rule 3c). -/
def entryFrom : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.since (occupies vS vX) (occupies vS vC))
      (.and (laneEnters vC vX)
        (.derived "drv_road_yield_controlled_carrier" [vC] [])))

def entersEntrance : Formula :=
  .and (.derived "drv_position_enters_region" [vS, vX] []) entryFrom

/-- Applicability: s3 (trigger): at the entrance to a through highway; s6 (condition): to other vehicles which have entered the intersection from the through highway; s7 (condition): or which are approaching -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and entersEntrance
      (.existsRegion (.lit "highway") "h" (.derived "drv_road_priority_way_at" [vX, vH] [])))

/-- s6: v occupies x and has occupied it continuously since an observation at which it occupied
    a travel region c2 lying on h and entering x. -/
def enteredFromThroughHighway : Formula :=
  .and (occupies vV vX)
    (.since (occupies vV vX)
      (.existsRegion (.lit "travel_region") "c2"
        (.and (occupies vV vC2) (.and (onWay vC2 vH) (laneEnters vC2 vX)))))

/-- s7 + s8: v occupies a travel region c2 lying on h and entering x, does not occupy x, and its
    ground distance to x is at most its speed times p.yield_critical_gap (written as a product). -/
def approachingHazard : Formula :=
  .existsRegion (.lit "travel_region") "c2"
    (.and (occupies vV vC2)
      (.and (onWay vC2 vH)
        (.and (laneEnters vC2 vX)
          (.and (.not (occupies vV vX))
            (.cmp (.measure "st_region_geometry_distance" [vV, vX]) .le
              (.mul (.measure "kin_speed" [vV]) pYieldCriticalGap))))))

/-- Obligation: s5 (obligation): shall yield the right-of-way; s8 (standard): so closely on the through highway as to constitute an immediate hazard -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies entersEntrance
      (.forallRegion (.lit "highway") "h"
        (.implies (.derived "drv_road_priority_way_at" [vX, vH] [])
          (.not (.existsUser "v"
            (.and (.not (.same vV vS))
              (.and (.atom "ru_aggregate" [vV, vehicleAggregate] [])
                (.or enteredFromThroughHighway approachingHazard))))))))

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
          concepts := ["kin.speed", "st.highway", "st.on_way", "st.region_geometry"]
          params := ["p.yield_critical_gap"]
          convention := "gap-acceptance convention: an approaching vehicle is an immediate hazard where the time it needs to reach the intersection at its present speed is below the critical gap a vehicle entering from a controlled approach needs; read as the ground distance from its body to x (st.region_geometry) at most its speed (kin.speed) times p.yield_critical_gap, written as a product, on an approach carrier that lies on the through highway h (st.on_way, st.highway); its distance and its speed both move the bound"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_12_070_A_o2
