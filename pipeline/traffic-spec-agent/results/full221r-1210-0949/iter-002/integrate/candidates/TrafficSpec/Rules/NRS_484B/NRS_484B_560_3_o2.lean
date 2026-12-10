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

  How each is written:
    f4: the class of s is ru_aggregate s "DEF-NRS-484A-320::vehicle".
    f2: `.requiredBy .halt "s"` (rule_sets: required_by, conduct halt, who s).
    f3: some region of kind railway_crossing c with st_railway_crossing_kind c railroad, and s at
        it: rel_occupies s c, or st_region_geometry_distance s c ≤ p.crossing_queue_reach.
    f8 (lifts_duty, negated in the applicability; it speaks of the highway, not of the selected
        crossing): some highway h that s occupies (rel_occupies s h) on which four pairwise
        distinct lanes lie (st_on_way l h, `.not (.same …)`), each with a painted marking on its
        left or its right (st_lane_marking of type broken, solid, double_solid, solid_broken or
        dotted). "Four or more" is the four nested lane quantifiers.
    f7: for every road user v other than s, of ru_aggregate DEF-NRS-484A-285::traffic, at a
        railroad crossing s is at (the applicability's whole selection of the crossing restated,
        with v at it by the same occupancy-or-reach test), not drv_interaction_abreast s v with
        p.following_heading_tolerance and p.in_lane_abreast_lateral_gap.
  No choice beyond the record's own readings was needed: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_560_3_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pInLaneAbreastLateralGap : Term := .param "p.in_lane_abreast_lateral_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s` (f4): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Road user `x` is at railroad crossing `c` (f3): its footprint overlaps `c`, or its body lies
    within p.crossing_queue_reach of it. -/
def atCrossing (x c : String) : Formula :=
  .or (.atom "rel_occupies" [.var x, .var c] [])
      (.cmp (.measure "st_region_geometry_distance" [.var x, .var c]) .le pCrossingQueueReach)

/-- `c` is a railway crossing of kind railroad (f3). -/
def railroadKind (c : String) : Formula :=
  .atom "st_railway_crossing_kind" [.var c, .lit "railroad"] []

/-- f3: some railway crossing of kind railroad that `s` is at. -/
def sAtRailroadCrossing : Formula :=
  .existsRegion (.lit "railway_crossing") "c" (.and (railroadKind "c") (atCrossing "s" "c"))

/-- Lane `l` carries a painted marking on a side (f8): type broken, solid, double_solid,
    solid_broken or dotted on its left or its right (a curb or none is no painted marking). -/
def paintedOn (l side : String) : Formula :=
  let mk (ty : String) : Formula := .atom "st_lane_marking" [.var l, .lit side, .lit ty] []
  .or (mk "broken") (.or (mk "solid") (.or (mk "double_solid") (.or (mk "solid_broken") (mk "dotted"))))

def painted (l : String) : Formula := .or (paintedOn l "left") (paintedOn l "right")

/-- Lane `l` lies on highway `h` and carries a painted marking. -/
def markedLaneOn (l h : String) : Formula :=
  .and (.atom "st_on_way" [.var l, .var h] []) (painted l)

def distinct (a b : String) : Formula := .not (.same (.var a) (.var b))

/-- f8: the highway `s` is on is marked for four or more lanes: four pairwise distinct lanes lying
    on it, each with a painted lane marking. -/
def fourMarkedLanes : Formula :=
  .existsRegion (.lit "highway") "h" (.and (.atom "rel_occupies" [vS, .var "h"] [])
    (.existsRegion (.lit "lane") "l1" (.and (markedLaneOn "l1" "h")
      (.existsRegion (.lit "lane") "l2" (.and (markedLaneOn "l2" "h") (.and (distinct "l1" "l2")
        (.existsRegion (.lit "lane") "l3" (.and (markedLaneOn "l3" "h")
          (.and (.and (distinct "l1" "l3") (distinct "l2" "l3"))
            (.existsRegion (.lit "lane") "l4" (.and (markedLaneOn "l4" "h")
              (.and (distinct "l1" "l4") (.and (distinct "l2" "l4") (distinct "l3" "l4"))))))))))))))

/-- Applicability: f2 (trigger): When stopping is required; f3 (trigger): at a railroad crossing; f8 (exception, lifts_duty: negated): unless the highway is marked for four or more lanes of traffic. -/
def applicability : Formula :=
  .and (.requiredBy .halt "s") (.and sAtRailroadCrossing (.not fourMarkedLanes))

/-- Obligation: f7 (obligation): and shall not form two lanes of traffic — no road user `v` other
    than `s`, a member of the traffic, at the railroad crossing `s` is at (the applicability's
    selection restated), is abreast of `s`. -/
def obligation : Formula :=
  .forallUser "v" (.implies
    (.and (distinct "s" "v")
      (.and (.atom "ru_aggregate" [.var "v", .lit "DEF-NRS-484A-285::traffic"] [])
        (.existsRegion (.lit "railway_crossing") "c"
          (.and (railroadKind "c") (.and (atCrossing "s" "c") (atCrossing "v" "c"))))))
    (.not (.derived "drv_interaction_abreast" [vS, .var "v"]
      [pFollowingHeadingTolerance, pInLaneAbreastLateralGap])))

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
