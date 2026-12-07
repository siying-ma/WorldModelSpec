/-
  LVMC_11_16_040 — LVMC-11-16-040

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (obligation): The prima facie speed limit shall be fifteen miles per hour
    s2 (trigger): when traversing any intersection
    s3 (trigger): or street or highway
    s4 (condition): if during the last one hundred feet of his approach to such intersection
    s5 (subject): the driver
    s6 (condition): does not have a clear and unobstructed view of such intersection
    s7 (condition): and of any traffic upon all of the streets or highways entering such intersection for a distance of one hundred feet along all such streets or highways
    s8 (exception): except on a through street or highway
    s9 (exception): or at a traffic-controlled intersection

  Elements (span → atoms, derived):
    s1: atoms ['kin.speed'], derived []
    s2: atoms ['rel.occupies', 'st.intersection'], derived []
    s4: atoms ['st.region_geometry', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'rel.occupies'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms ['st.sight_distance', 'st.region_geometry'], derived []
    s7: atoms ['st.sight_along_way', 'st.highway', 'st.on_way', 'st.lane_enters', 'st.travel_region'], derived []
    s8: atoms ['rel.occupies', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.travel_region'], derived ['drv.road.priority_way_at']
    s9: atoms ['dev.traffic_signal', 'dev.governs', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived ['drv.road.yield_controlled_carrier']

  Literals the text states (each written through its Units constructor):
    s1: 15 mph — fifteen miles per hour
    s4: 100 ft — one hundred feet
    s7: 100 ft — one hundred feet

  How each span is written:
    s5: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the binder's class.
    s2: some intersection x (region quantifier of kind `intersection`) that s occupies now.
    s4: some travel region c (quantifier of kind `travel_region`) with `st_lane_enters c x`; the
        approach is `Formula.since φ ψ`, ψ the observation at which s occupies c and not x, its
        body within 100 ft of x (`st_region_geometry_distance s x ≤ 100 ft`) and its view not
        clear (s6 ∨ s7); φ: s on c within 100 ft of x, or on x, at every observation after.
    s6: `st_sight_distance c < st_region_geometry_distance s x` (the sight distance of the place s
        occupies, c, shorter than its ground distance to x).
    s7: some highway h with `st_on_way x h`, not `st_on_way c h`, and `st_sight_along_way s h`
        below 100 ft.
    s8 (lifts_duty): negated inside the selection of c, x: some highway h with `st_on_way c h`
        and `drv_road_priority_way_at x h`.
    s9 (lifts_duty): negated inside the selection of x: some traffic signal head d governing x
        or a travel region c' entering x, or some travel region c' entering x that is
        `drv_road_yield_controlled_carrier c'`.
    s1: `kin_speed s ≤ 15 mph`.
  No choice beyond the record's applicability text was made; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_16_040

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"
def vE : Arg := .var "e"
def vD : Arg := .var "d"

/-- s1: fifteen miles per hour. -/
def limit15 : Term := .lit (Units.mph 15) .metrePerSecond

/-- s4, s7: one hundred feet. -/
def hundredFeet : Term := .lit (Units.feet 100) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s's body's ground distance to x. -/
def distToX : Term := .measure "st_region_geometry_distance" [vS, vX]

/-- s4: s's body within one hundred feet of x. -/
def withinApproach : Formula := .cmp distToX .le hundredFeet

/-- s6: the sight distance at s's place c is shorter than its ground distance to x. -/
def viewOfIntersectionObstructed : Formula :=
  .cmp (.measure "st_sight_distance" [vC]) .lt distToX

/-- s7: for some highway h on which x lies and c does not, the sight along h is below 100 ft. -/
def viewAlongWayObstructed : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [vX, vH] [])
      (.and (.not (.atom "st_on_way" [vC, vH] []))
        (.cmp (.measure "st_sight_along_way" [vS, vH]) .lt hundredFeet)))

/-- s4 with s6/s7: the start of the last hundred feet of approach with the view not clear. -/
def approachStart : Formula :=
  .and (.atom "rel_occupies" [vS, vC] [])
    (.and (.not (.atom "rel_occupies" [vS, vX] []))
      (.and withinApproach
        (.or viewOfIntersectionObstructed viewAlongWayObstructed)))

/-- s4: since then, s on c within one hundred feet of x, or on x. -/
def approachContinues : Formula :=
  .or (.and (.atom "rel_occupies" [vS, vC] []) withinApproach)
    (.atom "rel_occupies" [vS, vX] [])

/-- s8: c lies on a highway that is the priority way at x. -/
def throughStreet : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [vC, vH] [])
      (.derived "drv_road_priority_way_at" [vX, vH] []))

/-- s9: a traffic signal head governs x or a travel region entering x, or a travel region entering
    x is a yield-controlled carrier. -/
def trafficControlled : Formula :=
  .or
    (.existsDevice (.lit "traffic_signal") "d"
      (.or (.atom "dev_governs" [vD, vX] [])
        (.existsRegion (.lit "travel_region") "e"
          (.and (.atom "st_lane_enters" [vE, vX] [])
            (.atom "dev_governs" [vD, vE] [])))))
    (.existsRegion (.lit "travel_region") "e"
      (.and (.atom "st_lane_enters" [vE, vX] [])
        (.derived "drv_road_yield_controlled_carrier" [vE] [])))

/-- Applicability: s2 (trigger): when traversing any intersection; s3 (trigger): or street or highway; s4 (condition): if during the last one hundred feet of his approach to such intersection; s6 (condition): does not have a clear and unobstructed view of such intersection; s7 (condition): and of any traffic upon all of the streets or highways entering such intersection for a distance of one hundred feet along all such streets or highways; s8 (exception, lifts_duty: negated): except on a through street or highway; s9 (exception, lifts_duty: negated): or at a traffic-controlled intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (.atom "rel_occupies" [vS, vX] [])
      (.and (.not trafficControlled)
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "st_lane_enters" [vC, vX] [])
            (.and (.since approachContinues approachStart)
              (.not throughStreet))))))

/-- Obligation: s1 (obligation): The prima facie speed limit shall be fifteen miles per hour -/
def obligation : Formula :=
  .cmp (.measure "kin_speed" [vS]) .le limit15

def rule : Rule :=
  { id := "LVMC_11_16_040"
    laws := ["LVMC-11-16-040"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The condition that follows is stated of \"such intersection\" only, so traversing a street or highway engages the limit only where it is the traversal of an intersection; the words add no case."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_16_040
