/-
  NRS_484B_400_2a — NRS-484B-400-2a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): If
    s2 (subject): the driver of a vehicle
    s3 (condition): intends to turn
    s4 (condition): at an intersection
    s5 (boilerplate): and: 2.
    s6 (condition): Both intersecting highways are two-directional
    s7 (boilerplate): (a)
    s8 (obligation): The approach for a left turn must be made in that portion of the right half of the highway nearest the centerline thereof

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['st.intersection', 'rel.occupies', 'st.lane_enters', 'st.travel_region'], derived []
    s6: atoms ['st.on_way', 'st.highway', 'st.median_or_divider', 'st.lane_enters', 'st.travel_region'], derived ['drv.road.opposed_directions']
    s8: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency', 'st.lane_enters', 'st.travel_region', 'st.on_way', 'st.highway'], derived ['drv.road.opposed_directions']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_2a

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pOpposedDirectionTolerance : Term := .param "p.opposed_direction_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How the record is written.

  s2: the ego's class is `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.

  s3/s4 (the entry and the declared intention): x ranges over the intersections (st.intersection),
  c over the travel regions (st.travel_region). The entry is `rises (rel_occupies ego x)`. "At the
  observation before the entry" is written `since (rel_occupies ego x) (¬ rel_occupies ego x ∧ P)`
  conjoined with that rise: the past `since` is ψ ∨ (φ ∧ since at the previous observation), so
  where the ego occupies x now and did not at the previous observation it reduces exactly to P at
  the previous observation. P there is: the ego occupied c (rel_occupies), c enters x
  (st_lane_enters), and the declared intention int.left_turn of the ego at x is true. The intention
  is read at the previous observation, never ahead.

  s6 (two-directional): every highway h x lies on (st.highway quantifier, st_on_way x h) has no
  median or divider lying on it (st.median_or_divider quantifier, st_on_way m h), and two travel
  regions a, b lying on it carry opposite designated directions (drv_road_opposed_directions with
  p.opposed_direction_tolerance). Read at the entry observation.

  s8 (the obligation): the selection of x and c (entry, the carrier at the previous observation
  entering x, the intention, the two-directional highways) is written again in the obligation
  (rule 3c), and for every such c (the duty owed through each carrier), at the previous observation
  (the same `since` reduction):
    (ii) right half: for every highway h c lies on, the ego occupies no travel region d lying on h
         whose designated direction is opposite to c's (¬ drv_road_opposed_directions c d);
    (i)  nearest the centre line, for c a lane (c ranges over st.lane in that conjunct): no lane l
         is c's neighbour of the same direction on its left (st_lane_adjacency c "left" l). Core's
         reading of that atom is decided false for every l exactly where c is first from the left
         (ordinal 1), true for the recorded left neighbour otherwise, and unknown where neither the
         neighbour nor the ordinal is observed: the record's "its ordinal is 1", written without a
         numeric literal.
  No narrowing of my own: every choice above is the record's reading written with its atoms.
-/

def occ (r : String) : Formula := .atom "rel_occupies" [vEgo, .var r] []
def enters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []
def leftTurnAt (x : String) : Formula := .intent "int.left_turn" vEgo (.var x)
def opposed (a b : String) : Formula :=
  .derived "drv_road_opposed_directions" [.var a, .var b] [pOpposedDirectionTolerance]

/-- φ at the observation before the ego's entry into x, read at the entry. -/
def beforeEntry (x : String) (φ : Formula) : Formula :=
  .since (occ x) (.and (.not (occ x)) φ)

/-- s3/s4: the ego enters x now, having occupied carrier c entering x at the observation before,
    with its declared int.left_turn at x true there. -/
def entry (x c : String) : Formula :=
  .and (.rises (occ x))
    (beforeEntry x (.and (occ c) (.and (enters c x) (leftTurnAt x))))

/-- s6: every highway x lies on is undivided and carries two opposite designated directions. -/
def twoDirectional (x : String) : Formula :=
  .forallRegion (.lit "highway") "h"
    (.implies (onWay x "h")
      (.and
        (.not (.existsRegion (.lit "median_or_divider") "m" (onWay "m" "h")))
        (.existsRegion (.lit "travel_region") "a"
          (.existsRegion (.lit "travel_region") "b"
            (.and (onWay "a" "h") (.and (onWay "b" "h") (opposed "a" "b")))))))

/-- The record's selection of x and c. -/
def selected (x c : String) : Formula := .and (entry x c) (twoDirectional x)

/-- s8 (ii): the ego occupies no carrier on c's highway of the direction opposite to c's. -/
def rightHalf (c : String) : Formula :=
  .forallRegion (.lit "highway") "hc"
    (.implies (onWay c "hc")
      (.forallRegion (.lit "travel_region") "d"
        (.implies (.and (onWay "d" "hc") (occ "d")) (.not (opposed c "d")))))

/-- s8 (i): lane c has no lane of its direction to its left: ordinal 1, nearest the centre line. -/
def nearestCentre (c : String) : Formula :=
  .not (.existsRegion (.lit "lane") "l" (.atom "st_lane_adjacency" [.var c, .lit "left", .var "l"] []))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s3 (condition): intends to turn; s4 (condition): at an intersection; s6 (condition): Both intersecting highways are two-directional -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (.existsRegion (.lit "travel_region") "c" (entry "x" "c")) (twoDirectional "x"))

/-- Obligation: s8 (obligation): The approach for a left turn must be made in that portion of the right half of the highway nearest the centerline thereof -/
def obligation : Formula :=
  .and
    (.forallRegion (.lit "intersection") "x"
      (.forallRegion (.lit "travel_region") "c"
        (.implies (selected "x" "c")
          (beforeEntry "x" (.and (occ "c") (rightHalf "c"))))))
    (.forallRegion (.lit "intersection") "x"
      (.forallRegion (.lit "lane") "c"
        (.implies (selected "x" "c")
          (beforeEntry "x" (.and (occ "c") (nearestCentre "c"))))))

def rule : Rule :=
  { id := "NRS_484B_400_2a"
    laws := ["NRS-484B-400-2a"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_400_2a
