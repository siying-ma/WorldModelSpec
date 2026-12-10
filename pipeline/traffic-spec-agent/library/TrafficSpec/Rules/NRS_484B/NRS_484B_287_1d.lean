/-
  NRS_484B_287_1d — NRS-484B-287-1d

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (reference): 1. Except as provided in NRS 484B.290 [NRS-484B-290]
    r2 (subject): (d) A pedestrian
    r3 (obligation): shall not cross an intersection diagonally
    r4 (exception): unless authorized by official traffic-control devices

  Elements (span → atoms, derived):
    r2: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    r3: atoms ['rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters'], derived ['drv.motion.at_rest', 'drv.motion.moves_along_carrier', 'drv.motion.moves_across_carrier']
    r4: atoms ['rel.occupies', 'st.crosswalk'], derived []

  Compositions (span → node, as, map):
    r1: NRS_484B_290_o1 as exception map {'p': 's', 's': 'v'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    r1: NRS_484B_290_o2 disjoint map {'p': 's'} — witnesses no_effect_1_target, no_effect_1_node
    r1: NRS_484B_290_o3 disjoint map {'p': 's'} — witnesses no_effect_2_target, no_effect_2_node

  How each is written:
    r2: the class of s is ru_aggregate(s, "DEF-NRS-484A-165::pedestrian").
    r1: exception, `.not (.existsUser "v" (.ruleApplies "NRS_484B_290_o1" [p ↦ s, s ↦ v]))` in the
        applicability (the driver binder of 484B.290 has no variable here, so it is quantified).
    r3: applicability: s occupies some intersection x. Obligation: for every intersection x s
        occupies (the applicability's whole selection again), s is at rest (drv.motion.at_rest,
        p.halt_speed_tolerance), or some lane c entering x (st.lane quantifier, st_lane_enters c x)
        has s moving along c (moves_along_carrier, p.halt_speed_tolerance as the speed resolution,
        p.pedestrian_along_way_tolerance) or across c (moves_across_carrier,
        p.halt_speed_tolerance, p.crossing_route_angle_tolerance).
    r4: meets_duty, `.or` beside the duty: s occupies a crosswalk whose marked attribute is true.
  Choice left open: the concepts' speed_tolerance formal is filled with p.halt_speed_tolerance, the
  only speed parameter the node names (the same speed resolution its at_rest leaf uses).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_287_1d

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCrossingRouteAngleTolerance : Term := .param "p.crossing_route_angle_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian (r2). -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- r3's place: s's footprint overlaps intersection region `x` (rel.occupies, st.intersection). -/
def inIntersection (x : String) : Formula := .atom "rel_occupies" [vS, .var x] []

/-- r1: NRS 484B.290 applies with s as its protected person p and some road user v as its
    driver s: the exception lifts this duty. -/
def except290 : Formula :=
  .existsUser "v" (.ruleApplies "NRS_484B_290_o1" [("p", "s"), ("s", "v")])

/-- Applicability: s's footprint overlaps an intersection, and NRS_484B_290_o1 applies to no
    vehicle with s as its protected person. -/
def applicability : Formula :=
  .and (.existsRegion (.lit "intersection") "x" (inIntersection "x"))
       (.not except290)

/-- r3: s does not cross intersection `x` diagonally: s is at rest, or for some lane `c` that
    enters `x` its motion is along `c` or at right angles to `c`. -/
def notDiagonal (x : String) : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.existsRegion (.lit "lane") "c"
        (.and (.atom "st_lane_enters" [.var "c", .var x] [])
              (.or (.derived "drv_motion_moves_along_carrier" [vS, .var "c"]
                      [pHaltSpeedTolerance, pPedestrianAlongWayTolerance])
                   (.derived "drv_motion_moves_across_carrier" [vS, .var "c"]
                      [pHaltSpeedTolerance, pCrossingRouteAngleTolerance]))))

/-- r4 (meets_duty): s's footprint overlaps a marked crosswalk. -/
def inMarkedCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "w"
    (.and (.atom "rel_occupies" [vS, .var "w"] [])
          (.atom "st_crosswalk_marked" [.var "w"] []))

/-- Obligation: r4 beside r3; r3 re-binds each intersection s's footprint overlaps (the whole
    selection of the applicability's `x`). -/
def obligation : Formula :=
  .or (.forallRegion (.lit "intersection") "x"
        (.implies (inIntersection "x") (notDiagonal "x")))
      inMarkedCrosswalk

def rule : Rule :=
  { id := "NRS_484B_287_1d"
    laws := ["NRS-484B-287-1d"]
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

end TrafficSpec.Rules.NRS_484B_287_1d
