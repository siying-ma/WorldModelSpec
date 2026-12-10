/-
  NRS_484B_560_3_o2 — NRS-484B-560-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (boilerplate): 3.
    f2 (trigger): When stopping is required
    f3 (trigger): at a railroad crossing
    f4 (subject): the driver
    f5 (sibling): shall keep as far to the right of the highway
    f6 (sibling): as possible
    f7 (obligation): and shall not form two lanes of traffic
    f8 (exception): unless the highway is marked for four or more lanes of traffic.

  Elements (span → atoms, derived):
    f3: atoms ['rel.occupies', 'st.railway_crossing', 'st.region_geometry'], derived []
    f4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f7: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.occupies', 'st.region_geometry', 'st.railway_crossing'], derived ['drv.interaction.abreast']
    f8: atoms ['st.lane', 'st.lane_marking', 'st.on_way', 'st.highway', 'rel.occupies'], derived []

  Literals the text states (each written through its Units constructor):
    f8: 4 count — four

  How each span is written:
    f4: the class of `s` is `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    f2: `requiredBy .halt "s"` (the record's rule-set operator).
    f3: some region of kind `railway_crossing` whose crossing kind is `railroad`
        (`st_railway_crossing_kind`), which `s`'s footprint overlaps (`rel_occupies`) or whose
        outline lies within `p.crossing_queue_reach` of `s`'s body (`st_region_geometry_distance`).
    f8 (lifts_duty, negated in the applicability): some `highway` region `s` occupies on which four
        pairwise distinct `lane` regions lie (`st_on_way`), each with a painted marking on its left
        or right side (`st_lane_marking` of type broken, solid, double_solid, solid_broken or
        dotted). "Four or more" is four pairwise distinct lanes, written as four nested lane
        quantifiers with pairwise `not same`: the count 4 is the number of quantifiers, since the
        language counts no regions with a literal.
    f7: no road user `v` other than `s`, of `ru_aggregate DEF-NRS-484A-285::traffic`, at a railroad
        crossing `s` is at (the applicability's whole selection of the crossing restated, rule 3c,
        with `v` overlapping it or within `p.crossing_queue_reach` of it), is abreast of `s`
        (`drv_interaction_abreast s v` with `p.following_heading_tolerance`,
        `p.in_lane_abreast_lateral_gap`).
  No choice beyond the record's mapping was made; no narrowing of my own is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_560_3_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantified variables: the other road user, the crossing, the highway. -/
def vV : Arg := .var "v"
def vC : Arg := .var "c"
def vH : Arg := .var "h"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pInLaneAbreastLateralGap : Term := .param "p.in_lane_abreast_lateral_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- f3/f7: road user `x` is at crossing `c`: its footprint overlaps it, or its body lies within
    `p.crossing_queue_reach` of it. -/
def atCrossing (x : Arg) : Formula :=
  .or (.atom "rel_occupies" [x, vC] [])
      (.cmp (.measure "st_region_geometry_distance" [x, vC]) .le pCrossingQueueReach)

/-- f3: the crossing `c` is a railroad crossing. -/
def railroadCrossing : Formula := .atom "st_railway_crossing_kind" [vC, .lit "railroad"] []

/-- f8: the painted marking types (a curb or none is no painted marking). -/
def paintedTypes : List String := ["broken", "solid", "double_solid", "solid_broken", "dotted"]

def orAll : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (orAll rest)

/-- f8: lane `l` carries a painted marking on a side. -/
def painted (l : String) : Formula :=
  orAll ((["left", "right"].map fun sd =>
    paintedTypes.map fun t => Formula.atom "st_lane_marking" [.var l, .lit sd, .lit t] []).flatten)

/-- f8: lane `l` lies on the highway `h` and carries a painted marking. -/
def markedLaneOn (l : String) : Formula :=
  .and (.atom "st_on_way" [.var l, vH] []) (painted l)

def distinct (a b : String) : Formula := .not (.same (.var a) (.var b))

/-- f8: four pairwise distinct marked lanes lie on the highway `h`. -/
def fourMarkedLanes : Formula :=
  .existsRegion (.lit "lane") "l1" (.and (markedLaneOn "l1")
    (.existsRegion (.lit "lane") "l2" (.and (distinct "l1" "l2") (.and (markedLaneOn "l2")
      (.existsRegion (.lit "lane") "l3"
        (.and (.and (distinct "l1" "l3") (distinct "l2" "l3")) (.and (markedLaneOn "l3")
          (.existsRegion (.lit "lane") "l4"
            (.and (.and (distinct "l1" "l4") (.and (distinct "l2" "l4") (distinct "l3" "l4")))
              (markedLaneOn "l4"))))))))))

/-- f8: the highway `s` is on is marked for four or more lanes of traffic. -/
def highwayMarkedForFour : Formula :=
  .existsRegion (.lit "highway") "h" (.and (.atom "rel_occupies" [vS, vH] []) fourMarkedLanes)

/-- Applicability: f2 (trigger): When stopping is required; f3 (trigger): at a railroad crossing; f8 (exception, lifts_duty: negated): unless the highway is marked for four or more lanes of traffic. -/
def applicability : Formula :=
  .and (.requiredBy .halt "s")
    (.and (.existsRegion (.lit "railway_crossing") "c" (.and railroadCrossing (atCrossing vS)))
      (.not highwayMarkedForFour))

/-- Obligation: f7 (obligation): and shall not form two lanes of traffic -/
def obligation : Formula :=
  .not (.existsUser "v"
    (.and (.not (.same vS vV))
      (.and (.atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.existsRegion (.lit "railway_crossing") "c"
                (.and railroadCrossing (.and (atCrossing vS) (atCrossing vV))))
          (.derived "drv_interaction_abreast" [vS, vV]
            [pFollowingHeadingTolerance, pInLaneAbreastLateralGap])))))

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
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_560_3_o2
