/-
  NRS_484B_450_1k — NRS-484B-450-1k

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): A person
    s3 (obligation): shall not stop, stand or park
    s4 (subject): a vehicle
    s5 (exception): except when necessary to avoid conflict with other traffic
    s6 (exception): or in compliance with law
    s7 (exception): or the directions of a police officer
    s8 (exception): or official traffic-control device
    s9 (boilerplate): in any of the following places:
    s10 (boilerplate): (k)
    s11 (condition): Alongside or opposite any highway excavation or obstruction
    s12 (standard): when stopping, standing or parking would obstruct traffic

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s11: atoms ['st.obstruction', 'st.highway', 'st.on_way', 'rel.occupies', 'st.travel_region', 'st.lane', 'prim.region_gap_along', 'st.region_geometry'], derived []

  How each span is written:
    s2+s4: class of s = ru_subject s ∧ ru_aggregate s DEF-NRS-484A-320::vehicle.
    s11+s12 (applicability): ∃ highway h occupied by s, ∃ obstruction o (any kind, no kind atom read)
      with st_on_way o h, s abreast o (prim_region_gap_along s o c = 0) along a lane c s occupies,
      or, where s occupies no lane, along another travel region c it occupies; and the clear width
      −drv_position_lateral_intrusion(s, o) < p.free_passage_width.
    s3: drv_motion_at_rest s (p.halt_speed_tolerance), negated: the duty.
    s5: ∃ u ≠ s of DEF-NRS-484A-285::traffic with (in_path_ahead s u ∧ rel_surface_gap ≤
      p.queue_standstill_gap) ∨ (closest_approach_within s u ∧ closest_approach_distance <
      p.conflict_clearance), horizon p.conflict_horizon.
    s6: requiredBy halt s.
    s7: ∃ human_direction d, role police_officer, indication stop, governing a travel region s occupies.
    s8: ∃ travel region c s occupies, governed by a stop sign or a signal head showing circular_red,
      any red_arrow(dir) (all four directions) or flashing_red, entering an intersection x
      (st_lane_enters c x), s not occupying x, and s within p.stop_point_tolerance (ground distance,
      st_region_geometry_distance) of a stop line or crosswalk recorded as marking c's entrance, or of x.
    The exceptions are meets_duty: disjoined beside the duty in the obligation.
  Choices: the carrier in s8 ranges over travel_region as the record names it, with no lane-first
    guard (the record states none); "a red_arrow" is read for every arrow direction.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1k

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pFreePassageWidth : Term := .param "p.free_passage_width"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Variables the formulas bind. -/
def vH : Arg := .var "h"
def vO : Arg := .var "o"
def vC : Arg := .var "c"
def vC' : Arg := .var "c'"
def vU : Arg := .var "u"
def vD : Arg := .var "d"
def vR : Arg := .var "r"
def vX : Arg := .var "x"
def vL : Arg := .var "l"
def vW : Arg := .var "w"

/-- s2 + s4: the ego, a member of the vehicle aggregate. -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- s11 "alongside or opposite": the gap along carrier `c` between s's body and o is zero. -/
def abreastAlong (c : Arg) : Formula :=
  .cmp (.quantity "prim_region_gap_along" [vS, vO, c] []) .eq zeroMetres

/-- s11: s abreast o along a carrier it occupies: a lane, or where it occupies no lane another
    travel region. -/
def abreast : Formula :=
  .or (.existsRegion (.lit "lane") "c" (.and (.atom "rel_occupies" [vS, vC] []) (abreastAlong vC)))
      (.and (.not (.existsRegion (.lit "lane") "c'" (.atom "rel_occupies" [vS, vC'] [])))
            (.existsRegion (.lit "travel_region") "c"
              (.and (.atom "rel_occupies" [vS, vC] []) (abreastAlong vC))))

/-- s12 (operationalization): the clear width across s's heading between its body side and o,
    minus drv.position.lateral_intrusion, is below the free passage width. -/
def wouldObstruct : Formula :=
  .cmp (.neg (.quantity "drv_position_lateral_intrusion" [vS, vO] [])) .lt pFreePassageWidth

/-- Applicability: s on a highway h, some obstruction o (any kind) on h, s abreast o, and the halt
    there would leave less than the free passage width (s11, s12). -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, vH] [])
      (.existsRegion (.lit "obstruction") "o"
        (.and (.atom "st_on_way" [vO, vH] [])
          (.and abreast wouldObstruct))))

/-- s3: at rest at the observation. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: some other road user of the traffic aggregate holds s in place directly ahead, or is on a
    conflicting course with it. -/
def excConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same vU vS))
      (.and (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, vU] [])
                (.cmp (.measure "rel_surface_gap" [vS, vU]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon])
                      .lt pConflictClearance)))))

/-- s6: some rule of the library requires s to halt here. -/
def excLaw : Formula := .requiredBy .halt "s"

/-- s7: a police officer directing stop governs a travel region s occupies. -/
def excPolice : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] [])))))

/-- s8: a red display of a signal head. -/
def showsRed : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])
       (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])))))

/-- s8: a stop sign, or a signal head showing red, governs carrier c. -/
def deviceHalts : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vC] []))
      (.existsDevice (.lit "traffic_signal") "d"
        (.and (.atom "dev_governs" [vD, vC] []) showsRed))

/-- s8: s within the stop-point tolerance of a stop line or crosswalk marking c's entrance, or of
    the intersection x itself. -/
def atStopPoint : Formula :=
  .or (.existsRegion (.lit "stop_line") "l"
        (.and (.atom "st_entrance_of" [vL, vC] [])
              (.cmp (.measure "st_region_geometry_distance" [vS, vL]) .le pStopPointTolerance)))
  (.or (.existsRegion (.lit "crosswalk") "w"
        (.and (.atom "st_entrance_of" [vW, vC] [])
              (.cmp (.measure "st_region_geometry_distance" [vS, vW]) .le pStopPointTolerance)))
       (.cmp (.measure "st_region_geometry_distance" [vS, vX]) .le pStopPointTolerance))

/-- s8: an official traffic-control device requiring a halt governs a carrier s occupies that
    enters an intersection x; s outside x at the stop point. -/
def excDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.and deviceHalts
        (.existsRegion (.lit "intersection") "x"
          (.and (.atom "st_lane_enters" [vC, vX] [])
            (.and (.not (.atom "rel_occupies" [vS, vX] [])) atStopPoint)))))

/-- Obligation: not at rest, unless an exception (s5, s6, s7, s8; all meets_duty) holds. -/
def obligation : Formula :=
  .or (.not atRest)
    (.or excConflict (.or excLaw (.or excPolice excDevice)))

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
      [ { standard := "when stopping, standing or parking would obstruct traffic"
          concepts := ["drv.position.lateral_intrusion", "prim.region_gap_along"]
          params := ["p.free_passage_width"]
          convention := "Free passage width beside a standing vehicle (a design passenger vehicle's width plus lateral clearances, a narrow lane width): a halt abreast the excavation or obstruction that leaves less than this clear width between the halted body and the object, measured across the vehicle's heading (the clearance being minus drv.position.lateral_intrusion of s and the object), leaves traffic passing the narrowed way no free passage, and so would obstruct it. The width moves with the vehicle's width, its lateral position and the object's outline."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1k
