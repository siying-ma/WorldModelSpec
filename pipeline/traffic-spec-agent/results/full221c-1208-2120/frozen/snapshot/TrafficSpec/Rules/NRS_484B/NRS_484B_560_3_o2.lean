/-
  NRS_484B_560_3_o2 — NRS-484B-560-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    y1 (boilerplate): 3.
    y2 (trigger): When stopping is required
    y3 (trigger): at a railroad crossing
    y4 (subject): the driver
    y5 (sibling): shall keep as far to the right of the highway
    y6 (sibling): as possible
    y7 (boilerplate): and
    y8 (obligation): shall not form two lanes of traffic
    y9 (exception): unless the highway is marked for four or more lanes of traffic

  Elements (span → atoms, derived):
    y3: atoms ['st.railway_crossing', 'st.region_geometry', 'rel.occupies', 'st.travel_region', 'prim.region_offset_along'], derived []
    y4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    y8: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.abreast']
    y9: atoms ['st.lane', 'st.lane_marking', 'st.lane_direction', 'st.highway', 'st.on_way', 'rel.occupies', 'kin.heading'], derived []

  Literals the text states (each written through its Units constructor):
    y8: 2 count — two
    y9: 4 count — four

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    y4: binder s, class `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    y2: `requiredBy .halt "s"` (rule_sets: required_by, who s, conduct halt).
    y3: some region of kind railway_crossing r with `st_railway_crossing_kind r railroad`, and
        either `rel_occupies s r`, or some travel_region l with `rel_occupies s l`,
        `prim_region_offset_along s r l > 0` and `st_region_geometry_distance s r ≤
        p.crossing_queue_reach`.
    y9 (lifts_duty, negated in the applicability): some highway w with `rel_occupies s w` and four
        lanes l1..l4 whose number (`Term.cond`: the literal four where no two coincide by `.same`,
        zero where two do) is at least the literal four, i.e. pairwise distinct lanes, each `st_on_way l w`, each with
        `st_lane_marking l <left|right> <broken|solid|double_solid|solid_broken|dotted>`, and each
        whose normalised direction (`st_lane_direction`, components x, y) dotted with s's normalised
        heading (`kin_heading`) is ≥ p.following_heading_tolerance or ≤ its negation. The literal
        four is the number of lanes bound (no count over regions exists).
    y8: `count` of road users u with `same u s`, or `ru_aggregate u DEF-NRS-484A-285::traffic`,
        `¬ same u s` and `drv_interaction_abreast s u` (p.following_heading_tolerance,
        p.adjacent_line_lateral_gap), compared below the literal two (violated at two or more).
  No reading of my own: every choice above is the record's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_560_3_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pAdjacentLineLateralGap : Term := .param "p.adjacent_line_lateral_gap"
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The literal two of y8 (count): the road users in one rank that form two lanes of traffic. -/
def twoCount : Term := .lit (Units.ratio 2 1) .count

/-- The literal four of y9 (count): the lanes the highway is marked for. -/
def fourCount : Term := .lit (Units.ratio 4 1) .count

/-- The summand of a count (ignored by `count`, which counts the members). -/
def zeroCount : Term := .lit Q.zero .count

def v (n : String) : Arg := .var n

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- y2: some rule engaged for s requires it to halt here (required_by, conduct halt). -/
def stoppingRequired : Formula := .requiredBy .halt "s"

/-- y3, for the railway crossing `r`: s's footprint overlaps r, or r lies ahead of s along a travel
    region l s's footprint overlaps (offset of r from s along l above zero) and the ground distance
    from s's body to r is at most p.crossing_queue_reach. -/
def atCrossing (r : String) : Formula :=
  .or (.atom "rel_occupies" [vS, v r] [])
    (.existsRegion (.lit "travel_region") "l"
      (.and (.atom "rel_occupies" [vS, v "l"] [])
        (.and (.cmp (.quantity "prim_region_offset_along" [vS, v r, v "l"] []) .gt zeroMetres)
              (.cmp (.measure "st_region_geometry_distance" [vS, v r]) .le pCrossingQueueReach))))

/-- y3: some railway crossing of kind railroad that s is at. -/
def atRailroadCrossing : Formula :=
  .existsRegion (.lit "railway_crossing") "r"
    (.and (.atom "st_railway_crossing_kind" [v "r", .lit "railroad"] []) (atCrossing "r"))

/-- y9: lane `l` carries a painted lane marking (broken, solid, double_solid, solid_broken or
    dotted) on its left or right side; curb and none are no painted marking. -/
def paintedMarking (l : String) : Formula :=
  let mk : String → String → Formula := fun sd t => .atom "st_lane_marking" [v l, .lit sd, .lit t] []
  let side : String → Formula := fun sd =>
    .or (mk sd "broken") (.or (mk sd "solid") (.or (mk sd "double_solid")
      (.or (mk sd "solid_broken") (mk sd "dotted"))))
  .or (side "left") (side "right")

/-- y9: the dot product of lane `l`'s designated direction with s's heading, both read normalised. -/
def dirDot (l : String) : Term :=
  .add (.mul (.measure "st_lane_direction" [v l, .lit "x"]) (.measure "kin_heading" [vS, .lit "x"]))
       (.mul (.measure "st_lane_direction" [v l, .lit "y"]) (.measure "kin_heading" [vS, .lit "y"]))

/-- y9: lane `l` runs along s's line of travel, in either sense. -/
def alongLine (l : String) : Formula :=
  .or (.cmp (dirDot l) .ge pFollowingHeadingTolerance)
      (.cmp (dirDot l) .le (.neg pFollowingHeadingTolerance))

/-- y9: the number the four bound lanes stand for: four where they are pairwise distinct, zero
    where two of them coincide (then they make no four lanes); compared with the literal four. -/
def laneNumber (l1 l2 l3 l4 : String) : Term :=
  let coincide : Formula :=
    .or (.same (v l1) (v l2)) (.or (.same (v l1) (v l3)) (.or (.same (v l1) (v l4))
      (.or (.same (v l2) (v l3)) (.or (.same (v l2) (v l4)) (.same (v l3) (v l4))))))
  .cond coincide zeroCount fourCount

/-- y9: lane `l` is one of the highway `w`'s marked lanes of traffic. -/
def markedLane (w l : String) : Formula :=
  .and (.atom "st_on_way" [v l, v w] []) (.and (paintedMarking l) (alongLine l))

/-- y9: the highway `w` is marked for four or more lanes: four pairwise distinct marked lanes on it
    (the formula language has no count over regions; the literal four is the number of lanes bound). -/
def fourMarkedLanes (w : String) : Formula :=
  .existsRegion (.lit "lane") "l1" (.and (markedLane w "l1")
    (.existsRegion (.lit "lane") "l2" (.and (markedLane w "l2")
      (.existsRegion (.lit "lane") "l3" (.and (markedLane w "l3")
        (.existsRegion (.lit "lane") "l4" (.and (markedLane w "l4")
          (.cmp (laneNumber "l1" "l2" "l3" "l4") .ge fourCount))))))))

/-- y9: some highway s's footprint overlaps is marked for four or more lanes of traffic. -/
def highwayFourLanes : Formula :=
  .existsRegion (.lit "highway") "w" (.and (.atom "rel_occupies" [vS, v "w"] []) (fourMarkedLanes "w"))

/-- Applicability: y2 (trigger): When stopping is required; y3 (trigger): at a railroad crossing; y9 (exception, lifts_duty: negated): unless the highway is marked for four or more lanes of traffic -/
def applicability : Formula :=
  .and stoppingRequired (.and atRailroadCrossing (.not highwayFourLanes))

/-- y8: u is in s's rank: s itself, or a road user of traffic other than s abreast of s. -/
def inRank : Formula :=
  .or (.same (v "u") vS)
    (.and (.atom "ru_aggregate" [v "u", .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same (v "u") vS))
        (.derived "drv_interaction_abreast" [vS, v "u"] [pFollowingHeadingTolerance, pAdjacentLineLateralGap])))

/-- Obligation: y8 (obligation): shall not form two lanes of traffic — fewer than two road users in
    s's rank (violated where the count is at least two). -/
def obligation : Formula :=
  .cmp (.aggregate .count "u" inRank zeroCount) .lt twoCount

def rule : Rule :=
  { id := "NRS_484B_560_3_o2"
    laws := ["NRS-484B-560-3"]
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

end TrafficSpec.Rules.NRS_484B_560_3_o2
