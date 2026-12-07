/-
  NRS_484B_450_1k — NRS-484B-450-1k

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): 1. A person
    s2 (obligation): shall not stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): or in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or official traffic-control device
    s8 (boilerplate): in any of the following places:
    p1 (condition): (k) Alongside or opposite any highway excavation or obstruction
    p2 (standard): when stopping, standing or parking would obstruct traffic;

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    p1: atoms ['st.obstruction', 'st.highway', 'st.on_way', 'rel.occupies', 'prim.region_gap_along', 'st.travel_region'], derived []

  How each is written:
    s1  `ru_subject s` in the applicability: the vehicle judged is the scene's subject.
    s3  class of `s`: `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    p1  some obstruction `o` (any kind) lying on (`st_on_way`) a highway `h` that `s` occupies, and
        some travel region `c` that `s` occupies with `prim_region_gap_along s o c = 0` (abreast,
        alongside or opposite alike).
    p2  the operationalization: the ground distance from `s` to `o` (`st_region_geometry_distance`)
        below p.free_passage_width, and some road edge `e` whose signed lateral offset from `s`
        (`prim_region_lateral_offset`) is of the sign opposite to `o`'s, at a ground distance below
        p.free_passage_width. "Opposite sign" is written as the two sign pairings joined by `or`
        (o left and e right, or o right and e left); either pairing makes `o`'s offset non-zero.
    s2  duty: neither `drv_motion_at_rest s` nor `drv_motion_standing s` (p.halt_speed_tolerance).
    s4  meets_duty, beside the duty: some road user `t` of DEF-NRS-484A-285::traffic, not `s`, in
        `s`'s path ahead with `rel_surface_gap s t` at most p.queue_standstill_gap, or approaching
        `s` within p.conflict_horizon to a closest-approach distance below p.conflict_clearance.
    s5  meets_duty: `requiredBy halt s` (the record's rule-set operator).
    s6  meets_duty: a human direction of role police_officer, indication stop, governing a travel
        region `s` occupies.
    s7  meets_duty: `drv_position_halted_short_of_entrance_mark s c x` for a travel region `c` and
        an intersection `x`, with a stop sign, or a traffic signal showing circular_red, red_arrow
        (any direction) or flashing_red, governing that `c`; or a railway signal or gate with lights
        flashing or gate lowering or down governing a travel region `s` occupies.
  No choice beyond the record's was needed; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1k

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vO : Arg := .var "o"
def vH : Arg := .var "h"
def vC : Arg := .var "c"
def vE : Arg := .var "e"
def vT : Arg := .var "t"
def vD : Arg := .var "d"
def vR : Arg := .var "r"
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pFreePassageWidth : Term := .param "p.free_passage_width"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The ground distance from `s`'s body outline to a region (st.region_geometry). -/
def distFromS (r : Arg) : Term := .measure "st_region_geometry_distance" [vS, r]

/-- The signed lateral offset of a region from `s` (left positive). -/
def offsetFromS (r : Arg) : Term := .quantity "prim_region_lateral_offset" [vS, r] []

/-- p1: `o` lies on a highway `s` occupies. -/
def onOccupiedHighway : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [vO, vH] []) (.atom "rel_occupies" [vS, vH] []))

/-- p1: `s` is abreast of `o` along a travel region `c` it occupies (alongside or opposite). -/
def abreast : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
          (.cmp (.quantity "prim_region_gap_along" [vS, vO, vC] []) .eq zeroMetres))

/-- p2: the halt would obstruct traffic — less than the free passage width between `s` and `o`,
    and between `s` and a road edge on the side opposite to `o`. -/
def wouldObstruct : Formula :=
  .and (.cmp (distFromS vO) .lt pFreePassageWidth)
    (.existsRegion (.lit "road_edge") "e"
      (.and
        (.or (.and (.cmp (offsetFromS vO) .gt zeroMetres) (.cmp (offsetFromS vE) .lt zeroMetres))
             (.and (.cmp (offsetFromS vO) .lt zeroMetres) (.cmp (offsetFromS vE) .gt zeroMetres)))
        (.cmp (distFromS vE) .lt pFreePassageWidth)))

/-- Applicability: p1 (condition): (k) Alongside or opposite any highway excavation or obstruction;
    p2 (standard): when stopping, standing or parking would obstruct traffic. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "obstruction") "o"
      (.and onOccupiedHighway (.and abreast wouldObstruct)))

/-- s2: `s` is neither at rest nor standing. -/
def notHalted : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
       (.not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

/-- s4: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "t"
    (.and (.atom "ru_aggregate" [vT, .lit "DEF-NRS-484A-285::traffic"] [])
      (.and (.not (.same vS vT))
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vT] [])
                (.cmp (.measure "rel_surface_gap" [vS, vT]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vT] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, vT] [pConflictHorizon])
                      .lt pConflictClearance)))))

/-- s5: in compliance with law. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] [])))))

/-- s7: a signal head displaying a halting indication. -/
def signalShowsHalt : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])
       (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])))))

/-- s7: an official traffic-control device. -/
def deviceCompliance : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "intersection") "x"
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, vC, vX]
                [pHaltSpeedTolerance, pStopPointTolerance])
          (.or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vC] []))
               (.existsDevice (.lit "traffic_signal") "d"
                 (.and (.atom "dev_governs" [vD, vC] []) signalShowsHalt))))))
    (.existsDevice (.lit "railway_signal_or_gate") "d"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [vD, .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "lowering"] [])
               (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "down"] [])))
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] [])))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device; p2 (standard): when stopping, standing or parking would obstruct traffic; -/
def obligation : Formula :=
  .or notHalted
    (.or avoidConflict
      (.or complianceWithLaw
        (.or policeDirection deviceCompliance)))

def rule : Rule :=
  { id := "NRS_484B_450_1k"
    laws := ["NRS-484B-450-1k"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "stopping, standing or parking would obstruct traffic"
          concepts := ["prim.region_lateral_offset", "st.region_geometry", "st.road_edge"]
          params := ["p.free_passage_width"]
          convention := "lane-width design: a passing vehicle needs a design vehicle's width plus lateral clearances to pass a standing vehicle freely; a halt that leaves less than that clear width on both sides of the halted vehicle, between it and the obstruction and between it and the roadway edge on its other side, leaves traffic no free passage there"
          surrogate := false } ]
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1k
