/-
  LVMC_11_16_040 — LVMC-11-16-040

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (obligation): The prima facie speed limit shall be fifteen miles per hour
    t2 (trigger): when traversing any intersection or street or highway
    t3 (condition): if during the last one hundred feet of his approach to such intersection
    t4 (subject): the driver
    t5 (condition): does not have a clear and unobstructed view of such intersection
    t6 (condition): and of any traffic upon all of the streets or highways entering such intersection for a distance of one hundred feet along all such streets or highways
    t7 (exception): except on a through street or highway
    t8 (exception): or at a traffic-controlled intersection

  Elements (span → atoms, derived):
    t1: atoms ['kin.speed'], derived []
    t2: atoms ['rel.occupies', 'st.intersection'], derived []
    t3: atoms ['kin.path_length', 'rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    t4: atoms ['ru.subject'], derived []
    t5: atoms ['st.sight_distance', 'st.region_geometry'], derived []
    t6: atoms ['st.sight_along_way', 'st.on_way', 'st.highway'], derived []
    t7: atoms ['rel.occupies', 'st.travel_region', 'st.lane', 'st.lane_enters', 'st.on_way', 'st.highway'], derived ['drv.road.priority_way_at']
    t8: atoms ['st.lane_enters', 'st.travel_region'], derived ['drv.control.stop_go_signal_operating', 'drv.road.yield_controlled_carrier']

  Literals the text states (each written through its Units constructor):
    t1: 15 mph — fifteen miles per hour
    t3: 100 ft — one hundred feet
    t6: 100 ft — one hundred feet

  How each span is written:
    t4: the class of `s` is `ru_subject s`.
    t2: some intersection x (`existsRegion "intersection"`) that s occupies now (`rel_occupies s x`).
    t3: `since (rel_occupies s x) (entry ∧ …)`: s has occupied x at every observation since an
        observation at which it entered x (`drv_position_enters_region s x`); the entry is the
        latest one, since leaving x breaks the run. At that entry observation the view condition
        is read with `onceWithin .path (100 ft) s`: at some observation of the last one hundred
        feet s travelled.
    t5: the sight distance at s is the sight distance (`st_sight_distance`) of a travel region s
        occupies at that observation (`existsRegion "travel_region" c`, `rel_occupies s c`),
        compared below the ground distance from s's body to x (`st_region_geometry_distance s x`).
        `st.sight_distance` is a region's attribute, so "at s" is read through the regions s
        occupies; some such region with a short sight distance makes the view not clear.
    t6: or some highway h on which x lies (`st_on_way x h`) has a sight along it from s
        (`st_sight_along_way s h`) below the literal 100 ft.
    t7 (lifts_duty, negated, read at the entry observation, inside the `since`): s occupied a
        carrier k entering x (`rel_occupies s k`, `st_lane_enters k x`), taken lanes first (k is a
        lane, or no lane s occupies enters x), lying on a highway h2 (`st_on_way k h2`) with
        `drv_road_priority_way_at x h2`.
    t8 (lifts_duty, negated, read at the judged observation):
        `drv_control_stop_go_signal_operating x`, or some travel region entering x
        (`st_lane_enters a x`) is `drv_road_yield_controlled_carrier a`.
    t1: obligation `kin_speed s ≤ 15 mph` at each observation the applicability holds.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_16_040

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH : Arg := .var "h"
def vK : Arg := .var "k"
def vL : Arg := .var "l"
def vH2 : Arg := .var "h2"
def vA : Arg := .var "a"

/-- The literals the text states. -/
def limitSpeed : Term := .lit (Units.mph 15) .metrePerSecond
def approachLength : Term := .lit (Units.feet 100) .metre
def sightLength : Term := .lit (Units.feet 100) .metre

def occupies (u r : Arg) : Formula := .atom "rel_occupies" [u, r] []

/-- Class of `s`: ru.subject -/
def clsS : Formula := .atom "ru_subject" [vS] []

/-- t5: the sight distance at s (of a travel region s occupies) is below the ground distance from
    s's body to x. -/
def viewOfIntersectionNotClear : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occupies vS vC)
      (.cmp (.measure "st_sight_distance" [vC]) .lt (.measure "st_region_geometry_distance" [vS, vX])))

/-- t6: for some highway h on which x lies, the sight along h from s is below the literal. -/
def viewAlongWayNotClear : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [vX, vH] [])
      (.cmp (.measure "st_sight_along_way" [vS, vH]) .lt sightLength))

/-- t5 / t6: the view is not clear. -/
def viewNotClear : Formula := .or viewOfIntersectionNotClear viewAlongWayNotClear

/-- t7: s is on a through street or highway: a carrier it occupies, lanes first, entering x and
    lying on a way with priority at x. -/
def onThroughWay : Formula :=
  .existsRegion (.lit "travel_region") "k"
    (.and (occupies vS vK)
      (.and (.atom "st_lane_enters" [vK, vX] [])
        (.and
          (.or (.existsRegion (.lit "lane") "l" (.same vL vK))
               (.not (.existsRegion (.lit "lane") "l"
                  (.and (occupies vS vL) (.atom "st_lane_enters" [vL, vX] [])))))
          (.existsRegion (.lit "highway") "h2"
            (.and (.atom "st_on_way" [vK, vH2] [])
              (.derived "drv_road_priority_way_at" [vX, vH2] []))))))

/-- t8: x is a traffic-controlled intersection. -/
def trafficControlled : Formula :=
  .or (.derived "drv_control_stop_go_signal_operating" [vX] [])
    (.existsRegion (.lit "travel_region") "a"
      (.and (.atom "st_lane_enters" [vA, vX] [])
        (.derived "drv_road_yield_controlled_carrier" [vA] [])))

/-- t3 at the entry observation: s enters x, the view was not clear at some observation of its last
    one hundred feet, and it is not on a through way (t7). -/
def obstructedEntry : Formula :=
  .and (.derived "drv_position_enters_region" [vS, vX] [])
    (.and (.onceWithin .path approachLength "s" viewNotClear)
      (.not onThroughWay))

/-- Applicability: t2 (trigger): when traversing any intersection or street or highway; t3 (condition): if during the last one hundred feet of his approach to such intersection; t5 (condition): does not have a clear and unobstructed view of such intersection; t6 (condition): and of any traffic upon all of the streets or highways entering such intersection for a distance of one hundred feet along all such streets or highways; t7 (exception, lifts_duty: negated): except on a through street or highway; t8 (exception, lifts_duty: negated): or at a traffic-controlled intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (occupies vS vX)
      (.and (.since (occupies vS vX) obstructedEntry)
        (.not trafficControlled)))

/-- Obligation: t1 (obligation): The prima facie speed limit shall be fifteen miles per hour -/
def obligation : Formula :=
  .cmp (.measure "kin_speed" [vS]) .le limitSpeed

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
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_16_040
