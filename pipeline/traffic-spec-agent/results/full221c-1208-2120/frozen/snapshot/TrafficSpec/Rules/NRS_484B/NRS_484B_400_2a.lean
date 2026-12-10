/-
  NRS_484B_400_2a — NRS-484B-400-2a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b0 (boilerplate): If
    s1 (subject): the driver of a vehicle
    t1 (trigger): intends to turn
    t2 (trigger): at an intersection
    b1 (boilerplate): and:
    b2 (boilerplate): 2.
    c1 (condition): Both intersecting highways are two-directional:
    b3 (boilerplate): (a)
    o1 (obligation): The approach for a left turn must be made in that portion of the right half of the highway nearest the centerline thereof

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['st.intersection', 'rel.occupies'], derived ['drv.position.enters_region']
    c1: atoms ['st.highway', 'st.on_way', 'st.intersection', 'st.median_or_divider', 'st.one_way_roadway'], derived []
    o1: atoms ['rel.occupies', 'st.lane', 'st.lane_enters', 'st.lane_adjacency'], derived ['drv.position.enters_region']

  How each span is written:
    s1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder's class).
    t1 + t2: for an intersection x (quantifier over kind `intersection`), s enters x at the
        observation (`drv_position_enters_region s x`, which reads rel.occupies) and the declaration
        current there states that s intends a left turn at x (`intent int.left_turn s x`).
    c1: every highway h on which x lies (`forallRegion highway h`, `st_on_way x h`) is
        two-directional: no median or divider lies on h (`existsRegion median_or_divider`,
        `st_on_way m h`, negated) and no one-way roadway lies on h (`existsRegion one_way_roadway`,
        `st_on_way w h`, negated).
    o1: for every intersection x selected as in the applicability (the whole selection repeated:
        entry, intention, two-directional highways), s's footprint overlaps a lane c
        (`existsRegion lane c`, `rel_occupies s c`) that enters x (`st_lane_enters c x`) and is the
        leftmost lane of its direction (ordinal 1).

  Choice the record left open (declared in `narrowings`):
    o1: "ordinal 1" is written through the st.lane_adjacency relation, not by comparing the
        ordinal measure with a literal 1 the node does not declare: no lane c' is c's left
        neighbour of the same direction (`st_lane_adjacency c "left" c'` false for every lane c').
        The atom's contract makes this the leftmost lane (ordinal 1 is the leftmost lane; the
        left-neighbour pair is false on the left of a lane of ordinal 1), and it is unknown where
        the neighbours and ordinal are unobserved.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_2a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vH : Arg := .var "h"
def vM : Arg := .var "m"
def vW : Arg := .var "w"
def vC : Arg := .var "c"
def vL : Arg := .var "cl"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c1: every highway on which `x` lies is two-directional: no median or divider and no one-way
    roadway lies on it. -/
def twoDirectional : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (.atom "st_on_way" [vX, vH] [])
      (.and
        (.not (.existsRegion (.lit "median_or_divider") "m" (.atom "st_on_way" [vM, vH] [])))
        (.not (.existsRegion (.lit "one_way_roadway") "w" (.atom "st_on_way" [vW, vH] [])))))

/-- t1, t2, c1: the selection of intersection `x`: s enters it here, the declaration current here
    states that s intends a left turn at it, and both its intersecting highways are two-directional. -/
def selection : Formula :=
  .and (.derived "drv_position_enters_region" [vS, vX] [])
    (.and (.intent "int.left_turn" vS vX) twoDirectional)

/-- Applicability: t1 (trigger): intends to turn; t2 (trigger): at an intersection; c1 (condition): Both intersecting highways are two-directional: -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" selection

/-- o1: s overlaps a lane that enters `x` and has no lane of its direction on its left (ordinal 1). -/
def approachInLeftmostLane : Formula :=
  .existsRegion (.lit "lane") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.and (.atom "st_lane_enters" [vC, vX] [])
        (.not (.existsRegion (.lit "lane") "cl" (.atom "st_lane_adjacency" [vC, .lit "left", vL] [])))))

/-- Obligation: o1 (obligation): The approach for a left turn must be made in that portion of the right half of the highway nearest the centerline thereof -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x" (.implies selection approachInLeftmostLane)

def rule : Rule :=
  { id := "NRS_484B_400_2a"
    laws := ["NRS-484B-400-2a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "o1"
          why := "The lane of ordinal 1 is written as the lane with no lane of its direction on its left (st_lane_adjacency c \"left\" c' false for every lane c'), which st.lane_adjacency's contract makes the leftmost lane (ordinal 1 is the leftmost lane; the left pair is false on the left of a lane of ordinal 1); the node declares no literal 1 to compare the ordinal measure with."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_400_2a
