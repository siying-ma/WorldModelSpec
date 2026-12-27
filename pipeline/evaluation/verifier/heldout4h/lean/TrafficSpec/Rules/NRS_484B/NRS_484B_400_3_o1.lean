/-
  NRS_484B_400_3_o1 — NRS-484B-400-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (boilerplate): If
    d2 (subject): the driver of a vehicle
    d3 (condition): intends to turn
    d4 (condition): at an intersection
    d5 (boilerplate): and:
    d6 (boilerplate): 3.
    d7 (condition): The turn is a left turn
    d8 (condition): from a two-directional highway
    d9 (condition): onto a one-way highway
    d10 (obligation): the approach for the left turn must be made in that portion of the right half of the highway nearest the centerline thereof
    d11 (sibling): and the turn must be made by turning from the right of the centerline where it enters the intersection
    d12 (sibling): as close as practicable to the left-hand curb of the one-way highway

  Elements (span → atoms, derived):
    d2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d4: atoms ['st.intersection', 'rel.occupies', 'st.lane_enters', 'st.lane', 'st.travel_region'], derived ['drv.position.enters_region']
    d8: atoms ['st.highway', 'st.on_way', 'st.median_or_divider', 'st.one_way_roadway'], derived []
    d9: atoms ['st.highway', 'st.on_way', 'st.one_way_roadway'], derived []
    d10: atoms ['st.lane', 'st.lane_adjacency', 'st.lane_enters', 'rel.occupies', 'st.centre_line', 'prim.region_lateral_offset', 'st.travel_region'], derived ['drv.position.lateral_intrusion']

  How each span is written:
    One `selection x c h1` (intersection x, approach carrier c, highway h1) is stated once and read
    twice: the applicability is "some x, c, h1 satisfy it"; the obligation is "through every x, c,
    h1 that satisfy it, the duty holds" (met through every carrier, violated through any).
    d2: the class of s, the vehicle aggregate (ru_aggregate).
    d3, d7: the declared intentions int.turn and int.left_turn of s at x, read at the observation.
    d4: s enters x here (drv.position.enters_region), x of kind intersection; the carrier c is a
      travel region (quantifier kind travel_region) that is no intersection (st_intersection), that s
      occupies (rel_occupies) and that enters x (st_lane_enters), lanes first: c is a lane (st_lane)
      or no lane s occupies enters x.
    d8: c lies on highway h1 (st_on_way); h1 is two-directional: no region of kind
      median_or_divider and none of kind one_way_roadway lies on it.
    d9: x lies on a highway h2 other than h1 on which some one_way_roadway lies.
    d10: where c is a lane, no lane is its left neighbour of the same direction
      (st_lane_adjacency_left: ordinal 1); where c is no lane, some centre line lying on h1 lies at
      a lateral offset from s (prim.region_lateral_offset) positive and at most
      p.pull_over_edge_offset, and s's body reaches across it (drv.position.lateral_intrusion) by
      at most p.lane_intrusion_tolerance.
    d11, d12: siblings, other nodes' content; not written here.
  No narrowing is declared beyond the record's own (d10): every choice above is the record's wording.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_3_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pLaneIntrusionTolerance : Term := .param "p.lane_intrusion_tolerance"
def pPullOverEdgeOffset : Term := .param "p.pull_over_edge_offset"

def zeroMetres : Term := .lit Q.zero .metre

/-- The admitted aggregate of the node's claims (d2). -/
def aggVehicle : String := "DEF-NRS-484A-320::vehicle"

/-- Footprint overlap (rel.occupies). -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []
/-- Carrier `c` is an approach to intersection `x` (st.lane_enters). -/
def entersX (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
/-- Region `r` lies on way `h` (st.on_way). -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []
/-- Region `c` is a lane (st.lane). -/
def isLane (c : String) : Formula := .atom "st_lane" [.var c] []
/-- Region `c` is an intersection (st.intersection). -/
def isIntersection (c : String) : Formula := .atom "st_intersection" [.var c] []

/-- d4: s enters x at the observation (drv.position.enters_region). -/
def entersRegion (x : String) : Formula := .derived "drv_position_enters_region" [vS, .var x] []

/-- d3, d7: the declared intentions of s at x, current at the observation. -/
def intendsLeftTurn (x : String) : Formula :=
  .and (.intent "int.turn" vS (.var x)) (.intent "int.left_turn" vS (.var x))

/-- d4: `c` is an approach carrier of s into `x`: a travel region (bound by the caller) that is no
    intersection, that s occupies and that enters `x`, lanes first (c is a lane, or s occupies no
    lane entering `x`). -/
def approach (c x : String) : Formula :=
  .and (.not (isIntersection c))
    (.and (occ "s" c)
      (.and (entersX c x)
        (.or (isLane c)
             (.not (.existsRegion (.lit "lane") "la" (.and (occ "s" "la") (entersX "la" x)))))))

/-- d8: highway `h1` is two-directional: no median or divider and no one-way roadway lies on it. -/
def twoDirectional (h1 : String) : Formula :=
  .and (.forallRegion (.lit "median_or_divider") "md" (.not (onWay "md" h1)))
       (.forallRegion (.lit "one_way_roadway") "ow" (.not (onWay "ow" h1)))

/-- d9: `x` lies on a highway h2 other than `h1` on which a one-way roadway lies. -/
def ontoOneWay (x h1 : String) : Formula :=
  .existsRegion (.lit "highway") "h2"
    (.and (.not (.same (.var "h2") (.var h1)))
      (.and (onWay x "h2")
            (.existsRegion (.lit "one_way_roadway") "w" (onWay "w" "h2"))))

/-- The whole selection of intersection `x`, approach carrier `c` and highway `h1`: stated once,
    read in the applicability and again in the obligation. -/
def selection (x c h1 : String) : Formula :=
  .and (entersRegion x)
    (.and (intendsLeftTurn x)
      (.and (approach c x)
        (.and (onWay c h1)
          (.and (twoDirectional h1) (ontoOneWay x h1)))))

/-- d10, laned approach: `c` is the leftmost lane of its direction (no lane is its left neighbour). -/
def leftmostLane (c : String) : Formula :=
  .not (.existsRegion (.lit "lane") "ln" (.atom "st_lane_adjacency_left" [.var c, .var "ln"] []))

/-- d10, approach without lanes: a centre line lying on `h1` lies to s's left at a lateral offset
    positive and at most p.pull_over_edge_offset, s's body reaching across it by at most
    p.lane_intrusion_tolerance. -/
def nearCentreLine (h1 : String) : Formula :=
  .existsRegion (.lit "centre_line") "cl"
    (.and (onWay "cl" h1)
      (.and (.cmp (.quantity "prim_region_lateral_offset" [vS, .var "cl"] []) .gt zeroMetres)
        (.and (.cmp (.quantity "prim_region_lateral_offset" [vS, .var "cl"] []) .le pPullOverEdgeOffset)
              (.cmp (.quantity "drv_position_lateral_intrusion" [vS, .var "cl"] []) .le pLaneIntrusionTolerance))))

/-- d10: the duty owed through carrier `c` on highway `h1`. -/
def duty (c h1 : String) : Formula :=
  .or (.and (isLane c) (leftmostLane c))
      (.and (.not (isLane c)) (nearCentreLine h1))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit aggVehicle] []

/-- Applicability: d3 (condition): intends to turn; d4 (condition): at an intersection; d7 (condition): The turn is a left turn; d8 (condition): from a two-directional highway; d9 (condition): onto a one-way highway -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "highway") "h1" (selection "x" "c" "h1")))

/-- Obligation: d10 (obligation): the approach for the left turn must be made in that portion of the right half of the highway nearest the centerline thereof -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.forallRegion (.lit "highway") "h1"
        (.implies (selection "x" "c" "h1") (duty "c" "h1"))))

def rule : Rule :=
  { id := "NRS_484B_400_3_o1"
    laws := ["NRS-484B-400-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.turn", "int.left_turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_400_3_o1
