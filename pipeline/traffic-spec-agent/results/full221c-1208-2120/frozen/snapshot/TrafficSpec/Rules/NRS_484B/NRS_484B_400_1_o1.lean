/-
  NRS_484B_400_1_o1 — NRS-484B-400-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b0 (boilerplate): If
    s1 (subject): the driver of a vehicle
    t1 (trigger): intends to turn
    t2 (trigger): at an intersection
    b1 (boilerplate): and:
    b2 (boilerplate): 1.
    t3 (trigger): The turn is a right turn
    o1 (obligation): both the approach for the right turn and the right turn must be made from the right turn lane
    c1 (condition): if the highway has a right turn lane
    ref (reference): as set forth in subsection 4 of NRS 484B.223 [NRS-484B-223-4a, NRS-484B-223-4b]
    o2 (sibling): or must be made from the extreme right lane

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['st.intersection', 'rel.occupies'], derived ['drv.position.enters_region']
    o1: atoms ['rel.occupies', 'st.turn_lane', 'st.lane_enters', 'st.lane_direction', 'st.lane'], derived ['drv.position.enters_region'], borrowing ['ref']
    c1: atoms ['st.turn_lane', 'st.lane_enters', 'st.lane_direction'], derived [], borrowing ['ref']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    ref: NRS-484B-223-4a: a single right lane to be used only for turning
    ref: NRS-484B-223-4b: a single right lane to be used only for turning

  How each span is written:
    s1  `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder's class).
    t1, t3  `intent int.right_turn s x`, read at the judged observation, x the intersection entered.
    t2  x ranges over the scene's `intersection` regions; s enters it here
        (`drv_position_enters_region s x`, a rise of rel.occupies).
    c1  `hasRightTurnLane x`: some lane c (kind `lane`, turn lanes included by refinement) that s's
        footprint overlaps (rel_occupies) and that enters x (st_lane_enters) — an approach lane of
        s — and some `turn_lane` l of side right that enters x with a designated direction whose dot
        product with c's (st_lane_direction, x and y components) is at least
        p.following_heading_tolerance.
    o1  At that observation, s's footprint overlaps (rel_occupies) a right turn lane of the approach:
        a `turn_lane` l of side right entering x, aligned as above with an approach lane c of s.
    The obligation re-selects x by the applicability's whole selection (entry, declared intention,
    a right turn lane on the approach) for every intersection, so it speaks of the same region.
    ref  borrowed words only: "right turn lane" is st.turn_lane with side right; no rule is composed.
    o2  sibling, carried by NRS_484B_400_1_o2.

  No choice beyond the record's reading was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables: the intersection, an approach lane, a right turn lane. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vL : Arg := .var "l"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The dot product of the designated directions of lanes `a` and `b` (st.lane_direction, read
    normalised). -/
def dirDot (a b : Arg) : Term :=
  .add (.mul (.measure "st_lane_direction" [a, .lit "x"]) (.measure "st_lane_direction" [b, .lit "x"]))
       (.mul (.measure "st_lane_direction" [a, .lit "y"]) (.measure "st_lane_direction" [b, .lit "y"]))

/-- l is a right turn lane (st.turn_lane, side right) entering x. -/
def rightTurnLaneInto (l x : Arg) : Formula :=
  .and (.atom "st_turn_lane_side" [l, .lit "right"] [])
       (.atom "st_lane_enters" [l, x] [])

/-- c is an approach lane of s into x: s's footprint overlaps it and it enters x. -/
def approachLane (c x : Arg) : Formula :=
  .and (.atom "rel_occupies" [vS, c] [])
       (.atom "st_lane_enters" [c, x] [])

/-- Aligned: the directions of l and c agree within the tolerance. -/
def aligned (l c : Arg) : Formula :=
  .cmp (dirDot l c) .ge pFollowingHeadingTolerance

/-- t1, t2, t3: s enters x here and the declaration current here states a right turn at x. -/
def entersIntending (x : Arg) : Formula :=
  .and (.derived "drv_position_enters_region" [vS, x] [])
       (.intent "int.right_turn" vS x)

/-- c1: s's approach into x has a right turn lane. -/
def hasRightTurnLane (x : Arg) : Formula :=
  .existsRegion (.lit "lane") "c"
    (.and (approachLane vC x)
      (.existsRegion (.lit "turn_lane") "l"
        (.and (rightTurnLaneInto vL x) (aligned vL vC))))

/-- o1: s's footprint overlaps a right turn lane of its approach into x. -/
def inRightTurnLane (x : Arg) : Formula :=
  .existsRegion (.lit "turn_lane") "l"
    (.and (rightTurnLaneInto vL x)
      (.and (.atom "rel_occupies" [vS, vL] [])
        (.existsRegion (.lit "lane") "c"
          (.and (approachLane vC x) (aligned vL vC)))))

/-- Applicability: t1 (trigger): intends to turn; t2 (trigger): at an intersection; t3 (trigger): The turn is a right turn; c1 (condition): if the highway has a right turn lane -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (entersIntending vX) (hasRightTurnLane vX))

/-- Obligation: o1 (obligation): both the approach for the right turn and the right turn must be made from the right turn lane -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (.and (entersIntending vX) (hasRightTurnLane vX))
      (inRightTurnLane vX))

def rule : Rule :=
  { id := "NRS_484B_400_1_o1"
    laws := ["NRS-484B-400-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.right_turn"]
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_400_1_o1
