/-
  NRS_484B_400_5 — NRS-484B-400-5

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (boilerplate): If
    f2 (subject): the driver of a vehicle
    f3 (condition): intends to turn
    f4 (condition): at an intersection
    f5 (boilerplate): and:
    f6 (boilerplate): 5.
    f7 (condition): The turn is a left turn
    f8 (condition): where both intersecting highways are one-way
    f9 (obligation): both the approach for the left turn and the left turn must be made
    f10 (standard): as close as practicable to the left-hand curb or edge of the highway

  Elements (span → atoms, derived):
    f2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f4: atoms ['st.intersection', 'rel.occupies', 'st.lane_enters', 'st.lane'], derived ['drv.position.enters_region', 'drv.position.leaves_region']
    f7: atoms ['kin.yaw_rate'], derived ['drv.motion.heading_change_since_entry']
    f8: atoms ['st.highway', 'st.on_way', 'st.one_way_roadway'], derived []
    f9: atoms ['st.lane', 'st.lane_enters', 'rel.occupies'], derived []

  How each is written.
    f2: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    f4/f8: an intersection x (quantifier over kind `intersection`) lying (st_on_way) on at least two
      distinct highways, every highway it lies on carrying a one-way roadway (a `one_way_roadway`
      region lying on that highway).
    f3/f4/f7: case (A) s enters x here (drv_position_enters_region) with int.left_turn for s at x
      declared here; case (B) s leaves x here (drv_position_leaves_region), int.left_turn declared
      at the latest observation at which s entered x (`since (not entry) (entry and intent)`), and
      s's heading change since that entry (drv_motion_heading_change_since_entry, step the reviewed
      acquisition step) at least p.turn_heading_min (left positive).
    f9/f10: the obligation re-selects x with the applicability's whole selection (rule 3c), for
      every such x. Case (A): every lane c s occupies that enters x (st_lane_enters) is the leftmost
      of its direction and s's body reaches into the lane on c's right (st_lane_adjacency_right) by
      at most p.lane_intrusion_tolerance (drv_position_lateral_intrusion); where s occupies no lane
      entering x, for every one-way roadway w s occupies, a road edge lying on a highway w lies on
      is at a lateral offset (prim_region_lateral_offset) from s in [0, p.pull_over_edge_offset]
      (to its left, within the bound). Case (B): where s occupies a one-way roadway w, the same for
      every lane s occupies, and the same edge bound where it occupies no lane.
    Choices (declared as narrowings on f10): "leftmost lane of its direction (ordinal 1)" is written
      as "no lane is c's left neighbour" (st_lane_adjacency_left), which the st.lane_adjacency
      contract makes false exactly on the left of an ordinal-1 lane: the node declares no literal 1.
      "The left road edge of the one-way roadway" is a road edge lying on a highway that roadway
      lies on, at a non-negative (leftward) lateral offset.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_400_5

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"
def pLaneIntrusionTolerance : Term := .param "p.lane_intrusion_tolerance"
def pPullOverEdgeOffset : Term := .param "p.pull_over_edge_offset"
def pTurnHeadingMin : Term := .param "p.turn_heading_min"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- f4/f8: x lies on at least two highways, and every highway it lies on carries a one-way roadway. -/
def oneWayJunction : Formula :=
  .and
    (.existsRegion (.lit "highway") "h1"
      (.existsRegion (.lit "highway") "h2"
        (.and (.atom "st_on_way" [vX, .var "h1"] [])
          (.and (.atom "st_on_way" [vX, .var "h2"] [])
            (.not (.same (.var "h1") (.var "h2")))))))
    (.forallRegion (.lit "highway") "h"
      (.implies (.atom "st_on_way" [vX, .var "h"] [])
        (.existsRegion (.lit "one_way_roadway") "w"
          (.atom "st_on_way" [.var "w", .var "h"] []))))

def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []
def leavesX : Formula := .derived "drv_position_leaves_region" [vS, vX] []
def intendsLeft : Formula := .intent "int.left_turn" vS vX

/-- Case (A): the approach, s entering x with a left turn declared at x. -/
def caseApproach : Formula := .and entersX intendsLeft

/-- Case (B): the turn, s leaving x, the left turn declared at its latest entry into x, and its
    heading change since that entry at least the turn heading to the left. -/
def caseTurn : Formula :=
  .and leavesX
    (.and (.since (.not entersX) (.and entersX intendsLeft))
      (.cmp (.quantity "drv_motion_heading_change_since_entry" [vS, vX]
                [pHeadingSinceStepCarlaSceneGraph])
            .ge pTurnHeadingMin))

/-- f10: c is the leftmost lane of its direction, taken wholly (s's body reaches into the lane on
    c's right by no more than the tolerance). -/
def leftmostWholly (c : String) : Formula :=
  .and
    (.not (.existsRegion (.lit "lane") "dl" (.atom "st_lane_adjacency_left" [.var c, .var "dl"] [])))
    (.forallRegion (.lit "lane") "dr"
      (.implies (.atom "st_lane_adjacency_right" [.var c, .var "dr"] [])
        (.cmp (.quantity "drv_position_lateral_intrusion" [vS, .var "dr"] []) .le
          pLaneIntrusionTolerance)))

/-- f10, on a roadway without lanes: a road edge of a highway the one-way roadway w lies on is to
    s's left within the edge offset. -/
def nearLeftEdge (w : String) : Formula :=
  .existsRegion (.lit "highway") "he"
    (.and (.atom "st_on_way" [.var w, .var "he"] [])
      (.existsRegion (.lit "road_edge") "e"
        (.and (.atom "st_on_way" [.var "e", .var "he"] [])
          (.and
            (.cmp (.quantity "prim_region_lateral_offset" [vS, .var "e"] []) .ge zeroMetres)
            (.cmp (.quantity "prim_region_lateral_offset" [vS, .var "e"] []) .le
              pPullOverEdgeOffset)))))

/-- The edge fallback: for every one-way roadway s occupies, its left edge is near. -/
def edgeFallback : Formula :=
  .forallRegion (.lit "one_way_roadway") "we"
    (.implies (.atom "rel_occupies" [vS, .var "we"] []) (nearLeftEdge "we"))

/-- Case (A) duty: through each approach lane entering x; the edge where s occupies none. -/
def approachDuty : Formula :=
  .and
    (.forallRegion (.lit "lane") "c"
      (.implies
        (.and (.atom "rel_occupies" [vS, .var "c"] []) (.atom "st_lane_enters" [.var "c", vX] []))
        (leftmostWholly "c")))
    (.implies
      (.not (.existsRegion (.lit "lane") "ca"
        (.and (.atom "rel_occupies" [vS, .var "ca"] []) (.atom "st_lane_enters" [.var "ca", vX] []))))
      edgeFallback)

/-- Case (B) duty: where s occupies a one-way roadway on leaving x, through each lane it occupies;
    the edge where it occupies none. -/
def turnDuty : Formula :=
  .forallRegion (.lit "one_way_roadway") "wt"
    (.implies (.atom "rel_occupies" [vS, .var "wt"] [])
      (.and
        (.forallRegion (.lit "lane") "ct"
          (.implies (.atom "rel_occupies" [vS, .var "ct"] []) (leftmostWholly "ct")))
        (.implies
          (.not (.existsRegion (.lit "lane") "cb" (.atom "rel_occupies" [vS, .var "cb"] [])))
          (nearLeftEdge "wt"))))

/-- Applicability: f3 (condition): intends to turn; f4 (condition): at an intersection; f7 (condition): The turn is a left turn; f8 (condition): where both intersecting highways are one-way -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and oneWayJunction (.or caseApproach caseTurn))

/-- Obligation: f9 (obligation): both the approach for the left turn and the left turn must be made; f10 (standard): as close as practicable to the left-hand curb or edge of the highway -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.and
      (.implies (.and oneWayJunction caseApproach) approachDuty)
      (.implies (.and oneWayJunction caseTurn) turnDuty))

def rule : Rule :=
  { id := "NRS_484B_400_5"
    laws := ["NRS-484B-400-5"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := ["int.left_turn"]
    facts := []
    operationalizations :=
      [ { standard := "as close as practicable to the left-hand curb or edge of the highway"
          concepts := ["drv.position.lateral_intrusion", "prim.region_lateral_offset", "st.lane_adjacency", "st.one_way_roadway", "st.road_edge"]
          params := ["p.lane_intrusion_tolerance", "p.pull_over_edge_offset"]
          convention := "a vehicle approaches and turns as close as practicable to the left curb or edge where it takes the lane nearest that curb or edge, wholly (its body reaching into the lane on that lane's right by no more than the width of a lane-line marking plus positioning noise), or, on a roadway without lanes, keeps no farther from the left edge than half a passenger car's width plus a curb shy distance"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "f10"
          why := "The leftmost lane of its direction (ordinal 1) is written as a lane with no left neighbour of its direction (st_lane_adjacency_left false for every lane), which st.lane_adjacency makes false exactly on the left of an ordinal-1 lane; the left curb or edge of the one-way roadway s occupies is a road edge lying on a highway that roadway lies on, at a non-negative (leftward) lateral offset from s."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_400_5
