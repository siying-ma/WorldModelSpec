/-
  NRS_484B_400_3_o2 — NRS-484B-400-3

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
    d10 (sibling): the approach for the left turn must be made in that portion of the right half of the highway nearest the centerline thereof
    d11 (obligation): and the turn must be made by turning from the right of the centerline where it enters the intersection
    d12 (standard): as close as practicable to the left-hand curb of the one-way highway

  Elements (span → atoms, derived):
    d2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d4: atoms ['st.intersection', 'rel.occupies', 'st.lane_enters', 'st.lane'], derived ['drv.position.enters_region', 'drv.position.leaves_region']
    d7: atoms ['kin.yaw_rate'], derived ['drv.motion.heading_change_since_entry']
    d8: atoms ['st.highway', 'st.on_way', 'st.median_or_divider', 'st.one_way_roadway'], derived []
    d9: atoms ['st.highway', 'st.on_way', 'st.one_way_roadway'], derived []
    d11: atoms ['st.centre_line', 'prim.region_lateral_offset', 'st.on_way'], derived ['drv.position.lateral_intrusion']

  How each is written.
    d2: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the class of `s`.
    d4: an intersection `x` (region quantifier of kind `intersection`); the rule is judged where
        `s` leaves `x` (`drv_position_leaves_region`). "The latest observation at which s entered
        x" is `since (not enters) (enters ∧ …)`: the `since` reaches back to an observation at
        which `s` entered `x` with no entry after it, so the entry read is the latest one. The
        approach carrier is a lane `c` (quantifier of kind `lane`) that `s` occupies at that entry
        (`rel_occupies`) and that enters `x` (`st_lane_enters`).
    d3: `intent "int.left_turn" s x`, read at the entry observation, inside the `since`.
    d7: at the leaving observation, `drv_motion_heading_change_since_entry s x` (step
        `p.heading_since_step_carla_scene_graph`) ≥ `p.turn_heading_min` (left positive).
    d8: the lane `c` lies on a highway `h1` (`st_on_way c h1`) on which no `median_or_divider` and
        no `one_way_roadway` lies (both universal quantifiers, each tied to `h1` by `st_on_way`).
    d9: `x` lies on a highway `h2` (`st_on_way x h2`) other than `h1` (`not (same h1 h2)`), on
        which some `one_way_roadway` lies.
    d11: inside the same `since`, at the entry observation, for every approach lane and two-way
        highway so selected, every `centre_line` lying on `h1` has
        `prim_region_lateral_offset s cl > 0` (to `s`'s left) and
        `drv_position_lateral_intrusion s cl ≤ p.lane_intrusion_tolerance`.
    d12 (operationalization): at the leaving observation, for every highway `h2` selected as in
        the applicability (it carries `x`, a one-way roadway lies on it, and it is not the approach
        highway selected at the entry): every lane `l` lying on `h2` that `s` occupies is the
        leftmost lane of its direction — written as "it has no left neighbour lane"
        (`st_lane_adjacency_left l r` false for every lane `r`), which by the contract of
        `st.lane_adjacency` is false exactly on the left of an ordinal-1 lane and true where a left
        neighbour is recorded — and for every lane `r` on its right (`st_lane_adjacency_right l r`)
        `drv_position_lateral_intrusion s r ≤ p.lane_intrusion_tolerance`; where `s` occupies no
        lane lying on `h2`, some `road_edge` lying on `h2` is on `s`'s left
        (`prim_region_lateral_offset s e > 0`) at an offset ≤ `p.pull_over_edge_offset`.

  Choices the record left open (none narrows a span beyond the record's own narrowing on d12):
    - "Leftmost lane (ordinal 1)" is written through the left-neighbour relation of
      `st.lane_adjacency` rather than a comparison of the ordinal with the count 1, which would
      need a literal the node does not declare; the contract makes the two agree.
    - "The left road edge of that one-way roadway" is read as a road edge lying on `h2` that lies
      to `s`'s left (positive lateral offset); the edge on the left is the one the offset places
      there.
    - The obligation repeats the applicability's whole selection of `x`, `c`, `h1` and `h2`
      (rule 3c); the lane duty of d12 is owed through every lane `s` occupies on `h2`.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_3_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vH1 : Arg := .var "h1"
def vH2 : Arg := .var "h2"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pLaneIntrusionTolerance : Term := .param "p.lane_intrusion_tolerance"
def pPullOverEdgeOffset : Term := .param "p.pull_over_edge_offset"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- d4: `s` enters / leaves the intersection `x`. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []

/-- d7: the heading change since the entry into `x` is a left turn. -/
def leftTurnMade : Formula :=
  .cmp (.quantity "drv_motion_heading_change_since_entry" [vS, vX] [pHeadingSinceStepCarlaSceneGraph])
    .ge pTurnHeadingMin

/-- d3: the declared intention at `x`. -/
def intendsLeft : Formula := .intent "int.left_turn" vS vX

/-- d4: lane `c` is an approach carrier of `s` into `x`. -/
def approach : Formula :=
  .and (.atom "rel_occupies" [vS, vC] []) (.atom "st_lane_enters" [vC, vX] [])

/-- d8: the highway `h1` is two-directional: no median or divider and no one-way roadway lies on it. -/
def twoDirectional : Formula :=
  .and
    (.forallRegion (.lit "median_or_divider") "md" (.not (.atom "st_on_way" [.var "md", vH1] [])))
    (.forallRegion (.lit "one_way_roadway") "w1" (.not (.atom "st_on_way" [.var "w1", vH1] [])))

/-- d9: `x` lies on the highway `h2`, other than `h1`, on which a one-way roadway lies. -/
def oneWayHighway : Formula :=
  .and (.atom "st_on_way" [vX, vH2] [])
    (.and (.not (.same vH1 vH2))
      (.existsRegion (.lit "one_way_roadway") "w2" (.atom "st_on_way" [.var "w2", vH2] [])))

/-- The selection at the entry observation: approach lane `c` on two-directional `h1`, and a
    one-way highway `h2` carrying `x`. -/
def entrySelection : Formula :=
  .and entersX
    (.and intendsLeft
      (.existsRegion (.lit "lane") "c"
        (.and approach
          (.existsRegion (.lit "highway") "h1"
            (.and (.atom "st_on_way" [vC, vH1] [])
              (.and twoDirectional
                (.existsRegion (.lit "highway") "h2" oneWayHighway)))))))

/-- The trigger at the judged observation for the intersection `x`. -/
def trigger : Formula :=
  .and leavesX (.and leftTurnMade (.since (.not entersX) entrySelection))

/-- Applicability: d3 (condition): intends to turn; d4 (condition): at an intersection; d7 (condition): The turn is a left turn; d8 (condition): from a two-directional highway; d9 (condition): onto a one-way highway -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" trigger

/-- d11: at the entry, the centre line of `h1` lies to `s`'s left and `s`'s body reaches across it
    by no more than the tolerance. -/
def rightOfCentreLine : Formula :=
  .forallRegion (.lit "centre_line") "cl"
    (.implies (.atom "st_on_way" [.var "cl", vH1] [])
      (.and
        (.cmp (.quantity "prim_region_lateral_offset" [vS, .var "cl"] []) .gt zeroMetres)
        (.cmp (.quantity "drv_position_lateral_intrusion" [vS, .var "cl"] []) .le pLaneIntrusionTolerance)))

/-- (i): at the latest entry into `x`, through every approach lane on a two-directional highway
    selected as in the applicability. -/
def partEntry : Formula :=
  .since (.not entersX)
    (.and entersX
      (.and intendsLeft
        (.forallRegion (.lit "lane") "c"
          (.forallRegion (.lit "highway") "h1"
            (.implies
              (.and approach
                (.and (.atom "st_on_way" [vC, vH1] [])
                  (.and twoDirectional
                    (.existsRegion (.lit "highway") "h2" oneWayHighway))))
              rightOfCentreLine)))))

/-- The selection of `h2` at the judged observation: it carries `x`, a one-way roadway lies on it,
    and it is not the approach highway of the latest entry. -/
def h2Selection : Formula :=
  .and (.atom "st_on_way" [vX, vH2] [])
    (.and (.existsRegion (.lit "one_way_roadway") "w2" (.atom "st_on_way" [.var "w2", vH2] []))
      (.since (.not entersX)
        (.and entersX
          (.and intendsLeft
            (.existsRegion (.lit "lane") "c"
              (.and approach
                (.existsRegion (.lit "highway") "h1"
                  (.and (.atom "st_on_way" [vC, vH1] [])
                    (.and twoDirectional (.not (.same vH1 vH2)))))))))))

/-- d12: `s` occupies lane `l` lying on `h2`. -/
def onLaneOfH2 : Formula :=
  .and (.atom "rel_occupies" [vS, .var "l"] []) (.atom "st_on_way" [.var "l", vH2] [])

/-- d12: lane `l` is the leftmost of its direction, and `s`'s body reaches into the lane on its
    right by no more than the tolerance. -/
def leftmostWholly : Formula :=
  .and
    (.forallRegion (.lit "lane") "lr" (.not (.atom "st_lane_adjacency_left" [.var "l", .var "lr"] [])))
    (.forallRegion (.lit "lane") "rr"
      (.implies (.atom "st_lane_adjacency_right" [.var "l", .var "rr"] [])
        (.cmp (.quantity "drv_position_lateral_intrusion" [vS, .var "rr"] []) .le pLaneIntrusionTolerance)))

/-- d12: where `s` occupies no lane on `h2`, a road edge on `h2` lies to its left within the offset. -/
def nearLeftEdge : Formula :=
  .existsRegion (.lit "road_edge") "e"
    (.and (.atom "st_on_way" [.var "e", vH2] [])
      (.and (.cmp (.quantity "prim_region_lateral_offset" [vS, .var "e"] []) .gt zeroMetres)
        (.cmp (.quantity "prim_region_lateral_offset" [vS, .var "e"] []) .le pPullOverEdgeOffset)))

/-- (ii): as close as practicable to the left-hand curb of the one-way highway. -/
def partLeftCurb : Formula :=
  .forallRegion (.lit "highway") "h2"
    (.implies h2Selection
      (.and
        (.forallRegion (.lit "lane") "l" (.implies onLaneOfH2 leftmostWholly))
        (.implies (.not (.existsRegion (.lit "lane") "l" onLaneOfH2)) nearLeftEdge)))

/-- Obligation: d11 (obligation): and the turn must be made by turning from the right of the centerline where it enters the intersection; d12 (standard): as close as practicable to the left-hand curb of the one-way highway -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies trigger (.and partEntry partLeftCurb))

def rule : Rule :=
  { id := "NRS_484B_400_3_o2"
    laws := ["NRS-484B-400-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "as close as practicable to the left-hand curb of the one-way highway"
          concepts := ["drv.position.lateral_intrusion", "prim.region_lateral_offset", "rel.occupies", "st.lane", "st.lane_adjacency", "st.one_way_roadway", "st.road_edge"]
          params := ["p.lane_intrusion_tolerance", "p.pull_over_edge_offset"]
          convention := "a vehicle completes its turn as close as practicable to the left curb where it takes the lane nearest that curb, wholly (its body reaching into the lane on that lane's right by no more than the width of a lane-line marking plus positioning noise), or, on a roadway without lanes, stands no farther from the left edge than half a passenger car's width plus a curb shy distance"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_400_3_o2
