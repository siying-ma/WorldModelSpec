/-
  NRS_484B_400_4_o2 — NRS-484B-400-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (boilerplate): If
    e2 (subject): the driver of a vehicle
    e3 (condition): intends to turn
    e4 (condition): at an intersection
    e5 (boilerplate): and:
    e6 (boilerplate): 4.
    e7 (condition): The turn is a left turn
    e8 (condition): from a one-way highway
    e9 (condition): onto a two-directional highway
    e10 (sibling): the left turn must be made by passing to the right of the centerline of the highway being entered upon leaving the intersection
    e11 (obligation): and the approach for the left turn must be made
    e12 (standard): as close as practicable to the left-hand curb of the one-way highway

  Elements (span → atoms, derived):
    e2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e4: atoms ['st.intersection', 'rel.occupies', 'st.lane_enters', 'st.lane'], derived ['drv.position.enters_region']
    e7: atoms [], derived []
    e8: atoms ['st.highway', 'st.on_way', 'st.one_way_roadway'], derived []
    e9: atoms ['st.highway', 'st.on_way', 'st.median_or_divider', 'st.one_way_roadway'], derived []
    e11: atoms ['st.lane', 'st.lane_enters', 'rel.occupies'], derived []

  How each is written:
    e2  `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the class of s).
    e4  an intersection x (quantifier of kind `intersection`) that s enters at the observation
        (`drv_position_enters_region s x`); the approach is a carrier s occupies (`rel_occupies`)
        whose entrance is x (`st_lane_enters`), lanes first: a lane, or, only where s occupies no
        lane entering x, a one-way roadway recorded as an approach segment entering x.
    e3/e7 `intent "int.left_turn" s x`, at the judged observation (the entry).
    e8  a highway h1 on which the approach carrier lies (`st_on_way c h1`) and on which a one-way
        roadway lies (`st_on_way w h1`).
    e9  a highway h2 on which x lies, on which no median or divider and no one-way roadway lies.
        "h2 other than h1" is not written as a separate leaf: h1 carries a one-way roadway and h2
        carries none, so h2 is never h1 (the leaf would be redundant and move no witness).
    e11 the obligation restates the whole selection (x, the intention, h1, h2) and owes the duty
        through each lane c that s occupies and that enters x.
    e12 (operationalization) through each such lane c: c has no left neighbour of its direction
        (`st_lane_adjacency_left c n` false for every lane n: c is the lane of ordinal 1, the
        leftmost), and s's body reaches into each lane on c's right (`st_lane_adjacency_right c r`)
        by no more than p.lane_intrusion_tolerance (`drv_position_lateral_intrusion s r`). Where s
        occupies no lane entering x, some road edge lying on h1 lies on s's left
        (`prim_region_lateral_offset s e` ≥ 0, left positive) at an offset of at most
        p.pull_over_edge_offset.

  Choices the record left open (written as above, no narrowing declared):
    - "ordinal 1" is written as "no left neighbour of the same direction", which the
      st.lane_adjacency contract equates with ordinal 1 (false on the left of a lane of ordinal 1);
      a literal 1 is no declared literal of the node.
    - "its left road edge lies to s's left": some road edge on h1 with a non-negative lateral offset
      (left positive; zero where s's reference point lies on the edge region).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_4_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLaneIntrusionTolerance : Term := .param "p.lane_intrusion_tolerance"
def pPullOverEdgeOffset : Term := .param "p.pull_over_edge_offset"

def zeroMetres : Term := .lit Q.zero .metre

/-- Region quantifiers over a kind spelling. -/
def exR (kind v : String) (φ : Formula) : Formula := .existsRegion (.lit kind) v φ
def allR (kind v : String) (φ : Formula) : Formula := .forallRegion (.lit kind) v φ

/-- s's footprint overlaps region `r` (rel.occupies). -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []
/-- Carrier `c` enters intersection `x` at its entrance end (st.lane_enters). -/
def entersInto (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
/-- Region `r` lies on highway `h` (st.on_way). -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []

/-- e4: s enters the intersection x at the observation. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, .var "x"] []
/-- e3/e7: the declared intention to turn left at x, current at the observation. -/
def declaresLeft : Formula := .intent "int.left_turn" vS (.var "x")

/-- s occupies some lane entering x (the lanes-first guard of st.lane_enters). -/
def occupiesApproachLane : Formula :=
  exR "lane" "l" (.and (occ "l") (entersInto "l" "x"))

/-- e4/e8: s's approach carrier into x lies on highway h1: a lane it occupies entering x, or, where
    it occupies no such lane, a one-way roadway it occupies recorded as entering x. -/
def approachOnH1 : Formula :=
  .or (exR "lane" "c" (.and (occ "c") (.and (entersInto "c" "x") (onWay "c" "h1"))))
      (.and (.not occupiesApproachLane)
        (exR "one_way_roadway" "q" (.and (occ "q") (.and (entersInto "q" "x") (onWay "q" "h1")))))

/-- e8: a one-way roadway lies on h1. -/
def oneWayH1 : Formula := exR "one_way_roadway" "w" (onWay "w" "h1")

/-- e9: x lies on a highway h2 on which no median or divider and no one-way roadway lies. -/
def twoDirectionalH2 : Formula :=
  exR "highway" "h2"
    (.and (onWay "x" "h2")
      (.and (.not (exR "median_or_divider" "m" (onWay "m" "h2")))
            (.not (exR "one_way_roadway" "w2" (onWay "w2" "h2")))))

/-- The selection of h1 given x (e8, e9, and the approach of e4). -/
def selectionH1 : Formula := .and oneWayH1 (.and approachOnH1 twoDirectionalH2)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: e3 (condition): intends to turn; e4 (condition): at an intersection; e7 (condition): The turn is a left turn; e8 (condition): from a one-way highway; e9 (condition): onto a two-directional highway -/
def applicability : Formula :=
  exR "intersection" "x" (.and entersX (.and declaresLeft (exR "highway" "h1" selectionH1)))

/-- e12, through lane c: c is the leftmost lane of its direction (no left neighbour). -/
def leftmost (c : String) : Formula :=
  allR "lane" "n" (.not (.atom "st_lane_adjacency_left" [.var c, .var "n"] []))

/-- e12, through lane c: s's body reaches into each lane on c's right by at most the tolerance. -/
def notIntoRight (c : String) : Formula :=
  allR "lane" "r"
    (.implies (.atom "st_lane_adjacency_right" [.var c, .var "r"] [])
      (.cmp (.quantity "drv_position_lateral_intrusion" [vS, .var "r"] []) .le pLaneIntrusionTolerance))

/-- e11/e12: through each approach lane s occupies entering x. -/
def laneDuty : Formula :=
  allR "lane" "a"
    (.implies (.and (occ "a") (entersInto "a" "x"))
      (.and (leftmost "a") (notIntoRight "a")))

/-- e12, on a roadway without lanes: a road edge lying on h1 lies on s's left, within the offset. -/
def edgeDuty : Formula :=
  .implies (.not occupiesApproachLane)
    (exR "road_edge" "e"
      (.and (onWay "e" "h1")
        (.and (.cmp (.quantity "prim_region_lateral_offset" [vS, .var "e"] []) .ge zeroMetres)
              (.cmp (.quantity "prim_region_lateral_offset" [vS, .var "e"] []) .le pPullOverEdgeOffset))))

/-- Obligation: e11 (obligation): and the approach for the left turn must be made; e12 (standard): as close as practicable to the left-hand curb of the one-way highway -/
def obligation : Formula :=
  allR "intersection" "x"
    (.implies (.and entersX declaresLeft)
      (allR "highway" "h1" (.implies selectionH1 (.and laneDuty edgeDuty))))

def rule : Rule :=
  { id := "NRS_484B_400_4_o2"
    laws := ["NRS-484B-400-4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "as close as practicable to the left-hand curb of the one-way highway"
          concepts := ["drv.position.lateral_intrusion", "prim.region_lateral_offset", "st.lane_adjacency", "st.one_way_roadway", "st.road_edge"]
          params := ["p.lane_intrusion_tolerance", "p.pull_over_edge_offset"]
          convention := "a vehicle approaches as close as practicable to the left curb where it takes the lane nearest that curb, wholly (its body reaching into the lane on that lane's right by no more than the width of a lane-line marking plus positioning noise), or, on a roadway without lanes, keeps no farther from the left edge than half a passenger car's width plus a curb shy distance"
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_400_4_o2
