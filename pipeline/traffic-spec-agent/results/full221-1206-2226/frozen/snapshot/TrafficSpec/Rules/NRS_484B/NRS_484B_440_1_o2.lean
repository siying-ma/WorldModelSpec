/-
  NRS_484B_440_1_o2 — NRS-484B-440-1, NRS-484B-440-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): 1. Upon any highway
    s2 (condition): outside of a business or residence district
    s3 (subject): no person
    s4 (sibling): shall stop, park or leave standing
    s5 (subject): any vehicle
    s6 (condition): whether attended or unattended
    s7 (condition): upon the paved or main-traveled part of the highway
    s8 (sibling): when it is practicable to stop, park or so leave such vehicle off such part of the highway
    s9 (boilerplate): but in every event
    s10 (obligation): an unobstructed width of the highway opposite a standing vehicle shall be left
    s11 (standard): for the free passage of other vehicles
    s12 (sibling): and a clear view of such stopped vehicles shall be available from a distance of 200 feet in each direction upon such highway
    s13 (exception): 2. This section shall not apply to the driver of any vehicle which is disabled
    s14 (exception): while on the paved or main-traveled portion of a highway
    s15 (exception): in such manner and to such extent that it is impossible to avoid stopping
    s16 (standard): and temporarily leaving such disabled vehicle in such position

  Elements (span → atoms, derived):
    s1: atoms ['rel.occupies', 'st.highway'], derived []
    s3: atoms ['ru.subject'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s7: atoms ['rel.occupies', 'st.roadway', 'st.on_way'], derived []
    s10: atoms ['drv.motion.standing', 'drv.motion.at_rest', 'prim.region_lateral_offset', 'st.road_edge', 'st.on_way', 'st.region_geometry', 'kin.extent', 'rel.surface_gap', 'rel.longitudinal_overlap', 'rel.bearing', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'drv.interaction.in_path_ahead', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.intersection'], derived ['drv.motion.standing', 'drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    s13: atoms ['ru.disabled', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s14: atoms ['rel.occupies', 'st.roadway', 'st.highway', 'st.on_way'], derived []
    s15: atoms ['ru.disabled'], derived []

  How each is written:
    s5 / class: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s3: `ru_subject s`.
    s2: `not (asm asm.in_business_or_residence_district)`.
    s1 + s7 (+ s14): some highway h that s occupies, with some roadway r that s occupies lying on h
      (`st_on_way r h`). s14 repeats this selection; it is written once, in the applicability,
      since the exception only applies where the rule's own selection holds.
    s10 'a standing vehicle': `drv_motion_standing s` (p.halt_speed_tolerance), with the stop
      definition's exception negated: some other road user u in s's path ahead
      (`drv_interaction_in_path_ahead s u`) with the body gap (`rel_surface_gap s u`, the distance)
      at most p.queue_standstill_gap, or approaching s within p.conflict_horizon
      (`prim_closest_approach_within`) to a centre distance below p.conflict_clearance
      (`prim_closest_approach_distance`); a police officer (`dev_human_direction_role` police_officer)
      directing stop governing a travel region s occupies; s halted at the stopping place of a
      carrier c into an intersection x (`drv_position_halted_short_of_entrance_mark s c x`,
      p.halt_speed_tolerance, p.stop_point_tolerance), s occupying c, c governed by a stop sign or
      by a traffic signal showing circular_red, red_arrow(any direction) or flashing_red; a railway
      signal or gate active (lights flashing, or gate lowering or down) governing a travel region s
      occupies.
    s13/s15 + s16: the exception holds where `ru_disabled s` and s has not been at rest
      (`drv_motion_at_rest`, p.halt_speed_tolerance) at every observation of the time window
      p.disabled_vehicle_removal_time behind; it is negated in the applicability (lifts_duty).
    s10 + s11 obligation: the highway selection repeated (h, r), and on the left or on the right of s:
      every road edge e lying on h on that side (`prim_region_lateral_offset s e` positive for the
      left, negative for the right) is at a clear width of at least p.free_passage_width, the
      width being |offset| less half s's width (`kin_extent s width`), written without division as
      2·|offset| − width ≥ 2·p.free_passage_width; and every other road user u at rest
      (`drv_motion_at_rest u`) abreast of s (`rel_longitudinal_overlap s u` > 0) on that side
      (`rel_bearing s u y` of that sign) has a lateral body gap (`rel_surface_gap s u lateral`) of at
      least p.free_passage_width. Taking every edge and every such user is the "nearer of" the
      record: the least clear width on the side is at least the bound exactly where each is.
      st.region_geometry is read through prim.region_lateral_offset (the edge's outline).
    Choices left open: "active" railway device read as lights flashing or the gate lowering or
      down (the gate's raising, up or none states and the bell are not read as active).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_440_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pDisabledVehicleRemovalTime : Term := .param "p.disabled_vehicle_removal_time"
def pFreePassageWidth : Term := .param "p.free_passage_width"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vH : Arg := .var "h"
def vR : Arg := .var "r"
def vU : Arg := .var "u"
def vE : Arg := .var "e"
def vC : Arg := .var "c"
def vX : Arg := .var "x"
def vD : Arg := .var "d"
def vG : Arg := .var "g"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s1/s7: s occupies a highway `h` and a roadway lying on it. Body of `existsRegion highway h`. -/
def onRoadwayOf : Formula :=
  .and (.atom "rel_occupies" [vS, vH] [])
    (.existsRegion (.lit "roadway") "r"
      (.and (.atom "rel_occupies" [vS, vR] []) (.atom "st_on_way" [vR, vH] [])))

/-- s1/s7: the highway selection. -/
def onHighwayRoadway : Formula := .existsRegion (.lit "highway") "h" onRoadwayOf

/-- s10: s is standing. -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- s10, stop definition's exception: another road user holds s in place or is in conflict with it. -/
def conflictWithOther : Formula :=
  .existsUser "u"
    (.and (.not (.same vU vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, vU] [])
          (.cmp (.measure "rel_surface_gap" [vS, vU]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, vU] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pConflictHorizon]) .lt pConflictClearance))))

/-- s10, stop definition's exception: a police officer's stop direction governing a travel region s occupies. -/
def officerStop : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "g"
          (.and (.atom "rel_occupies" [vS, vG] []) (.atom "dev_governs" [vD, vG] [])))))

def shows (k : String) : Formula := .atom "dev_traffic_signal_shows" [vD, .lit k] []

/-- s10, stop definition's exception: halted at the stopping place of a carrier governed by a stop
    sign or a red / flashing-red signal head. -/
def redShown : Formula :=
  .or (shows "circular_red")
    (.or (shows "flashing_red")
      (.or (shows "red_arrow(left)")
        (.or (shows "red_arrow(right)")
          (.or (shows "red_arrow(straight)") (shows "red_arrow(u_turn)")))))

def deviceGovernsCarrier : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vC] []))
    (.existsDevice (.lit "traffic_signal") "d" (.and (.atom "dev_governs" [vD, vC] []) redShown))

def deviceHalt : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.existsRegion (.lit "intersection") "x"
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, vC, vX] [pHaltSpeedTolerance, pStopPointTolerance])
          deviceGovernsCarrier)))

/-- s10, stop definition's exception: an active railway signal or gate governing a travel region s occupies. -/
def railwayHalt : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "d"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [vD, .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "lowering"] [])
          (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "down"] [])))
      (.existsRegion (.lit "travel_region") "g"
        (.and (.atom "rel_occupies" [vS, vG] []) (.atom "dev_governs" [vD, vG] []))))

/-- The stop definition's exception, as a whole. -/
def stopExcepted : Formula :=
  .or conflictWithOther (.or officerStop (.or deviceHalt railwayHalt))

/-- s13/s15/s16: s disabled and not left at rest throughout the removal window behind. -/
def disabledTemporarily : Formula :=
  .and (.atom "ru_disabled" [vS] [])
    (.not (.holdsFor .time pDisabledVehicleRemovalTime "s"
      (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])))

/-- Applicability: s1 (condition): 1. Upon any highway; s2 (condition): outside of a business or residence district; s6 (condition): whether attended or unattended; s7 (condition): upon the paved or main-traveled part of the highway; s13 (exception, lifts_duty: negated): 2. This section shall not apply to the driver of any vehicle which is disabled; s14 (exception, lifts_duty: negated): while on the paved or main-traveled portion of a highway; s15 (exception, lifts_duty: negated): in such manner and to such extent that it is impossible to avoid stopping -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.not (.asm "asm.in_business_or_residence_district"))
      (.and onHighwayRoadway
        (.and standing
          (.and (.not stopExcepted)
            (.not disabledTemporarily)))))

/-- The lateral offset of edge `e` from s. -/
def edgeOffset : Term := .quantity "prim_region_lateral_offset" [vS, vE] []

/-- s's full width. -/
def widthS : Term := .measure "kin_extent" [vS, .lit "width"]

/-- One side of s clear: `side` is `.gt` for the left, `.lt` for the right (sign of the lateral
    component). Read inside the highway selection (`h` bound). -/
def sideClear (side : CmpOp) : Formula :=
  .and
    (.forallRegion (.lit "road_edge") "e"
      (.implies
        (.and (.atom "st_on_way" [vE, vH] []) (.cmp edgeOffset side zeroMetres))
        (.cmp (.sub (.add (.abs edgeOffset) (.abs edgeOffset)) widthS) .ge
          (.add pFreePassageWidth pFreePassageWidth))))
    (.forallUser "u"
      (.implies
        (.and (.not (.same vU vS))
          (.and (.derived "drv_motion_at_rest" [vU] [pHaltSpeedTolerance])
            (.and (.cmp (.measure "rel_longitudinal_overlap" [vS, vU]) .gt zeroMetres)
              (.cmp (.measure "rel_bearing" [vS, vU, .lit "y"]) side zeroMetres))))
        (.cmp (.measure "rel_surface_gap" [vS, vU, .lit "lateral"]) .ge pFreePassageWidth)))

/-- Obligation: s10 (obligation): an unobstructed width of the highway opposite a standing vehicle shall be left; s11 (standard): for the free passage of other vehicles; s16 (standard): and temporarily leaving such disabled vehicle in such position -/
def obligation : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and onRoadwayOf
      (.or (sideClear .gt) (sideClear .lt)))

def rule : Rule :=
  { id := "NRS_484B_440_1_o2"
    laws := ["NRS-484B-440-1", "NRS-484B-440-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "for the free passage of other vehicles"
          concepts := ["kin.extent", "prim.region_lateral_offset", "rel.surface_gap"]
          params := ["p.free_passage_width"]
          convention := "design vehicle width plus lateral clearances: the width left is enough for free passage where, on at least one side of s, the clear lateral width between s's body and the nearer of the roadway edge and any road user at rest abreast of s on that side is at least p.free_passage_width."
          surrogate := false }
      , { standard := "temporarily leaving such disabled vehicle in such position"
          concepts := ["drv.motion.at_rest"]
          params := ["p.disabled_vehicle_removal_time", "p.halt_speed_tolerance"]
          convention := "incident clearance time: leaving the disabled vehicle is temporary unless s has been at rest at every observation of the window of length p.disabled_vehicle_removal_time behind the observation."
          surrogate := false } ]
    residues := ["'whether attended or unattended' adds no restriction: the duty is the same whether or not anyone is in or with the vehicle."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_440_1_o2
