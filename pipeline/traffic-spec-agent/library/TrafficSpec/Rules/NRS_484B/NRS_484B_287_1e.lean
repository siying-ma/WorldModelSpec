/-
  NRS_484B_287_1e — NRS-484B-287-1e

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (reference): 1. Except as provided in NRS 484B.290 [NRS-484B-290]
    r2 (trigger): (e) When authorized to cross diagonally
    r3 (subject): pedestrians
    r4 (obligation): shall cross only in accordance with the official traffic-control devices pertaining to such crossing movements

  Elements (span → atoms, derived):
    r2: atoms ['rel.occupies', 'st.intersection', 'st.crosswalk', 'st.lane', 'st.lane_enters'], derived ['drv.motion.at_rest', 'drv.motion.moves_along_carrier', 'drv.motion.moves_across_carrier']
    r3: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian'], derived []
    r4: atoms ['dev.governs_crossing', 'dev.pedestrian_signal', 'dev.traffic_signal'], derived ['drv.position.enters_region']

  Compositions (span → node, as, map):
    r1: NRS_484B_290_o1 as exception map {'p': 's', 's': 'v'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    r1: NRS_484B_290_o2 disjoint map {'p': 's'} — witnesses no_effect_1_target, no_effect_1_node
    r1: NRS_484B_290_o3 disjoint map {'p': 's'} — witnesses no_effect_2_target, no_effect_2_node

  How each span is written:
    r3: `ru_aggregate s "DEF-NRS-484A-165::pedestrian"`.
    r2: `selection x w` — s's footprint overlaps an intersection x (kind `intersection`) and a
        crosswalk w (kind `crosswalk`) whose marked attribute is true (`st_crosswalk_marked`);
        s is not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance); and for every lane c
        (kind `lane`) entering x (`st_lane_enters c x`) s moves neither along c
        (`drv_motion_moves_along_carrier`, p.pedestrian_along_way_tolerance) nor across c
        (`drv_motion_moves_across_carrier`, p.crossing_route_angle_tolerance). The applicability is
        `∃ x ∃ w, selection x w`.
        Choice: the two motion concepts take a speed formal the record does not name; it is
        filled with the node's only speed parameter, p.halt_speed_tolerance, the same resolution
        at_rest reads, so "moving" means the same thing in the three concepts.
    r1: exception — `¬ ∃ v, ruleApplies NRS_484B_290_o1 {p ↦ s, s ↦ v}` in the applicability.
    r4: the obligation re-binds the applicability's whole selection (`selection x w`, for every
        intersection x and crosswalk w) and, where s enters w here (`drv_position_enters_region`),
        requires every pedestrian signal head directing crossing on w (`dev_governs_crossing`)
        to show walk (`dev_pedestrian_signal_state … walk`) and every traffic signal head directing
        crossing on w to show circular_green (`dev_traffic_signal_shows … circular_green`). Where s
        does not enter w, or no head directs w, the duty is met.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_287_1e

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCrossingRouteAngleTolerance : Term := .param "p.crossing_route_angle_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPedestrianAlongWayTolerance : Term := .param "p.pedestrian_along_way_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-165::pedestrian -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-165::pedestrian"] []

/-- s's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- s moves diagonally through intersection `x`: moving, and for every lane entering `x`, neither
    along it nor at right angles to it. -/
def diagonalThrough (x : String) : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
    (.forallRegion (.lit "lane") "c"
      (.implies (.atom "st_lane_enters" [.var "c", .var x] [])
        (.and
          (.not (.derived "drv_motion_moves_along_carrier" [vS, .var "c"]
                  [pHaltSpeedTolerance, pPedestrianAlongWayTolerance]))
          (.not (.derived "drv_motion_moves_across_carrier" [vS, .var "c"]
                  [pHaltSpeedTolerance, pCrossingRouteAngleTolerance])))))

/-- r2's whole selection of the intersection `x` and the marked crosswalk `w`. -/
def selection (x w : String) : Formula :=
  .and (occ x)
    (.and (occ w)
      (.and (.atom "st_crosswalk_marked" [.var w] [])
        (diagonalThrough x)))

/-- r1: NRS 484B.290 applies to some vehicle v with s as its protected person. -/
def exception290 : Formula :=
  .existsUser "v" (.ruleApplies "NRS_484B_290_o1" [("p", "s"), ("s", "v")])

/-- Applicability: r2 (trigger): (e) When authorized to cross diagonally; r1's exception. -/
def applicability : Formula :=
  .and
    (.existsRegion (.lit "intersection") "x"
      (.existsRegion (.lit "crosswalk") "w" (selection "x" "w")))
    (.not exception290)

/-- Every head of the devices pertaining to crossing on `w` shows the indication that permits it. -/
def devicesPermit (w : String) : Formula :=
  .and
    (.forallDevice (.lit "pedestrian_signal") "d"
      (.implies (.atom "dev_governs_crossing" [.var "d", .var w] [])
        (.atom "dev_pedestrian_signal_state" [.var "d", .lit "walk"] [])))
    (.forallDevice (.lit "traffic_signal") "e"
      (.implies (.atom "dev_governs_crossing" [.var "e", .var w] [])
        (.atom "dev_traffic_signal_shows" [.var "e", .lit "circular_green"] [])))

/-- Obligation: r4 (obligation): shall cross only in accordance with the official traffic-control devices pertaining to such crossing movements -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "crosswalk") "w"
      (.implies (selection "x" "w")
        (.implies (.derived "drv_position_enters_region" [vS, .var "w"] [])
          (devicesPermit "w"))))

def rule : Rule :=
  { id := "NRS_484B_287_1e"
    laws := ["NRS-484B-287-1e"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_287_1e
