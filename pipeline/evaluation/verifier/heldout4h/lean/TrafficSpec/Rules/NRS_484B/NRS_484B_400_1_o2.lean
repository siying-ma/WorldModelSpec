/-
  NRS_484B_400_1_o2 — NRS-484B-400-1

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
    o1 (sibling): both the approach for the right turn and the right turn must be made from the right turn lane
    c1 (condition): if the highway has a right turn lane
    ref (reference): as set forth in subsection 4 of NRS 484B.223 [NRS-484B-223-4a, NRS-484B-223-4b]
    o2 (obligation): or must be made from the extreme right lane

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t2: atoms ['st.intersection', 'rel.occupies'], derived ['drv.position.enters_region']
    c1: atoms ['st.turn_lane', 'st.lane_enters', 'st.lane_direction'], derived [], borrowing ['ref']
    o2: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency', 'st.lane_enters'], derived ['drv.position.enters_region']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    ref: NRS-484B-223-4a: a single right lane to be used only for turning
    ref: NRS-484B-223-4b: a single right lane to be used only for turning

  How each span is written:
    s1: ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    t2: an intersection x (region quantifier of kind `intersection`) that s enters at the judged
        observation (drv_position_enters_region(s, x), which reads rel.occupies).
    t1/t3: intent int.right_turn of s at x, read at the judged observation.
    c1 (borrowing ref): some region of kind `turn_lane` t with st_turn_lane_side(t, right) and
        st_lane_enters(t, x), whose st_lane_direction has a dot product (both read as unit
        vectors, component by component) of at least p.following_heading_tolerance with that of an
        approach lane a of s (a `lane`, turn lanes included, that s occupies and that enters x).
        The rule applies where this is false: this node carries the alternative o2.
    o2: at that observation s occupies a `lane` c entering x whose st_lane_adjacency ordinal
        equals its count. The obligation restates the applicability's whole selection of x
        (rule 3c) and requires this for every selected x.
  No reading beyond the record's was chosen: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- An approach lane `c` of `s` to intersection `x`: a lane (turn lanes refine it) that `s`'s
    footprint overlaps and that enters `x` (st.lane_enters). -/
def approachLane (c x : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var c] []) (.atom "st_lane_enters" [.var c, .var x] [])

/-- The dot product of the designated directions (unit vectors) of two carriers. -/
def directionDot (a b : String) : Term :=
  .add (.mul (.measure "st_lane_direction" [.var a, .lit "x"]) (.measure "st_lane_direction" [.var b, .lit "x"]))
       (.mul (.measure "st_lane_direction" [.var a, .lit "y"]) (.measure "st_lane_direction" [.var b, .lit "y"]))

/-- c1: the highway has a right turn lane on `s`'s approach to `x`: some turn lane of side right
    enters `x` with a designated direction whose dot product with that of an approach lane of `s`
    to `x` is at least p.following_heading_tolerance. -/
def rightTurnLaneOnApproach (x : String) : Formula :=
  .existsRegion (.lit "turn_lane") "t"
    (.and (.atom "st_turn_lane_side" [.var "t", .lit "right"] [])
      (.and (.atom "st_lane_enters" [.var "t", .var x] [])
        (.existsRegion (.lit "lane") "a"
          (.and (approachLane "a" x)
            (.cmp (directionDot "t" "a") .ge pFollowingHeadingTolerance)))))

/-- The selection of intersection `x`: t2 (s enters x), t1/t3 (the declaration current here states
    that s intends a right turn at x), c1 false (no right turn lane on the approach). -/
def selection (x : String) : Formula :=
  .and (.derived "drv_position_enters_region" [vS, .var x] [])
    (.and (.intent "int.right_turn" vS (.var x))
      (.not (rightTurnLaneOnApproach x)))

/-- Applicability: t1 (trigger): intends to turn; t2 (trigger): at an intersection; t3 (trigger): The turn is a right turn; c1 (condition): if the highway has a right turn lane -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (selection "x")

/-- Obligation: o2 (obligation): or must be made from the extreme right lane. For every intersection
    the applicability selects (its whole selection restated), s's footprint overlaps an approach lane
    whose ordinal equals its lane count (st.lane_adjacency). -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies (selection "x")
      (.existsRegion (.lit "lane") "c"
        (.and (approachLane "c" "x")
          (.cmp (.measure "st_lane_adjacency" [.var "c", .lit "ordinal"]) .eq
                (.measure "st_lane_adjacency" [.var "c", .lit "count"])))))

def rule : Rule :=
  { id := "NRS_484B_400_1_o2"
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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_400_1_o2
