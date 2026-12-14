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
    a2: atoms [], derived ['drv.motion.at_rest']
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

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (a1), claimed whole. -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- `s` occupies carrier `c`, which enters intersection `x` (st.lane_enters). -/
def occupiesEntering (c x : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var c] []) (.atom "st_lane_enters" [.var c, .var x] [])

/-- a3 "through highway": some highway `h` is the way with priority at `x` (drv.road.priority_way_at),
    and "the entrance to" it: carrier `c` lies on no highway with priority at `x` (st.on_way), so
    that `s` comes from an intersecting highway. -/
def offThroughHighway (c x : String) : Formula :=
  .and
    (.existsRegion (.lit "highway") "h" (.derived "drv_road_priority_way_at" [.var x, .var "h"] []))
    (.forallRegion (.lit "highway") "h2"
      (.implies (.derived "drv_road_priority_way_at" [.var x, .var "h2"] [])
        (.not (.atom "st_on_way" [.var c, .var "h2"] []))))

/-- Applicability, a3 (condition) "at the entrance to a through highway": `s` occupies an approach
    carrier `c` into an intersection `x` — a lane (or a kind refining it) entering `x`, or a carrier
    of another travel-region kind entering `x` where no lane `s` occupies enters `x` (the guard of
    st.lane_enters) — while some highway has priority at `x` and `c` lies on no such highway. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.or
      (.existsRegion (.lit "lane") "c"
        (.and (occupiesEntering "c" "x") (offThroughHighway "c" "x")))
      (.and
        (.not (.existsRegion (.lit "lane") "l" (occupiesEntering "l" "x")))
        (.existsRegion (.lit "travel_region") "c"
          (.and (occupiesEntering "c" "x") (offThroughHighway "c" "x")))))

/-- Obligation, a2 "shall stop" a2b "as required by this Code": LVMC_11_20_040 complied with for `s`
    (compliance composition; not engaged counts as complied with). -/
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
