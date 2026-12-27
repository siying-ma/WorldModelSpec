/-
  LVMC_11_12_070_A_o1 — LVMC-11-12-070-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): (A) The driver of any vehicle
    a2 (obligation): shall stop
    a2b (reference): as required by this Code
    a3 (condition): at the entrance to a through highway
    a4 (boilerplate): and
    a5 (sibling): shall yield the right-of-way
    a6 (sibling): to other vehicles which have entered the intersection from the through highway
    a7 (sibling): or which are approaching so closely on the through highway
    a8 (sibling): as to constitute an immediate hazard

  Elements (span → atoms, derived):
    a1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a2: atoms [], derived []
    a3: atoms ['rel.occupies', 'st.highway', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.on_way', 'st.travel_region'], derived ['drv.road.priority_way_at']

  Compositions (span → node, as, map):
    a2b: LVMC_11_20_040 as compliance map {'s': 's'}

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_12_070_A_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    a1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the admitted aggregate claimed whole.
    a3: an intersection x and a travel region c that s occupies (rel_occupies) and that enters x
        (st_lane_enters), lanes first: c is a lane (st_lane, which covers the kinds refining a
        lane), or c is a carrier of another kind while no lane l that s occupies enters x (the
        guard st.lane_enters's contract states for a quantifier over st.travel_region). Some
        highway h is the way with priority at x (drv_road_priority_way_at x h), and c lies on no
        highway that has priority at x (for every such h, not st_on_way c h): s comes from an
        intersecting highway. The intersection x itself never passes: it lies on every way that
        meets there, the priority way included.
    a2/a2b: the obligation is the composition: rule LVMC_11_20_040 complied with, s ↦ s. No halt
        of this rule's own is stated (the record's a2 claims nothing).
  No choice beyond the record's was made: no narrowing is declared.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c lies on no highway that has priority at x. -/
def onNoPriorityWay : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (.derived "drv_road_priority_way_at" [.var "x", .var "h"] [])
      (.not (.atom "st_on_way" [.var "c", .var "h"] [])))

/-- Some highway is the way with priority at x. -/
def somePriorityWay : Formula :=
  .existsRegion (.lit "highway") "h"
    (.derived "drv_road_priority_way_at" [.var "x", .var "h"] [])

/-- c is an approach carrier of s into x: a lane entering x, or a carrier of another kind entering
    x while no lane s occupies enters x. -/
def approachCarrier : Formula :=
  .and (.atom "rel_occupies" [vS, .var "c"] [])
    (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
      (.or (.atom "st_lane" [.var "c"] [])
        (.not (.existsRegion (.lit "lane") "l"
          (.and (.atom "rel_occupies" [vS, .var "l"] [])
            (.atom "st_lane_enters" [.var "l", .var "x"] []))))))

/-- Applicability: a3 (condition): at the entrance to a through highway -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.and approachCarrier (.and somePriorityWay onNoPriorityWay)))

/-- Obligation: a2 (obligation): shall stop, a2b as required by this Code — LVMC_11_20_040 complied with. -/
def obligation : Formula := .rule "LVMC_11_20_040" [("s", "s")]

def rule : Rule :=
  { id := "LVMC_11_12_070_A_o1"
    laws := ["LVMC-11-12-070-A"]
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

end TrafficSpec.Rules.LVMC_11_12_070_A_o1
