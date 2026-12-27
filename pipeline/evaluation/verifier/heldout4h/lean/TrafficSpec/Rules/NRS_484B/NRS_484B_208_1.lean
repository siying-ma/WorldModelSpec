/-
  NRS_484B_208_1 — NRS-484B-208-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1. Except as otherwise provided in subsection 2,
    s2 (condition): on a controlled-access highway
    s3 (condition): which has two or more clearly marked lanes for traveling in the same direction,
    s4 (obligation): a driver may not continue to operate
    s5 (subject): a motor vehicle
    s6 (condition): in the extreme left lane
    s7 (condition): if the driver knows, or reasonably should know,
    s8 (condition): that he or she is traveling at a rate of speed which is less than the posted speed limit
    s9 (condition): for that portion of the controlled-access highway
    s10 (condition): and is being overtaken in that lane from the rear
    s11 (condition): by a motor vehicle traveling at a higher rate of speed.
    s12 (boilerplate): 2. The requirements of subsection 1 do not apply: (a) To a driver operating a motor vehicle that is:
    s13 (exception): (1) Overtaking another vehicle proceeding in the same direction;
    s14 (exception): (2) Preparing for a left turn
    s15 (exception): at an intersection;
    s16 (exception): (3) Traveling in a lane designated for the use of high-occupancy vehicles pursuant to NRS 484A.460,
    s17 (exception): if the driver complies with the requirements to travel in such a lane
    s17r (reference): [DEF-NRS-484A-460-2, NRS-484B-323-1];
    s18 (exception): or (4) Engaged in the construction, maintenance or repair of the highway, including, without limitation, the removal of snow.
    s19 (standard): (b) When traffic conditions, inclement weather, obstructions or hazards make it necessary to drive in the extreme left lane.
    s20 (exception): (c) When compliance with an official traffic control device or the directions given by a peace officer makes it necessary to drive in the extreme left lane.
    s21 (exception): (d) To the driver of an authorized emergency vehicle
    s22 (exception): in the course of his or her official duties.
    s23 (exception): (e) To a driver operating a motor vehicle within the geographical limits of a city or town.

  Elements (span → atoms, derived):
    s2: atoms ['st.controlled_access', 'st.highway', 'st.on_way', 'rel.occupies', 'st.lane'], derived []
    s3: atoms ['st.lane', 'st.lane_adjacency', 'st.lane_marking'], derived []
    s4: atoms ['rel.occupies', 'st.lane', 'kin.time'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    s6: atoms ['rel.occupies', 'st.lane', 'st.lane_adjacency'], derived []
    s7: atoms ['kin.speed'], derived ['drv.interaction.follows']
    s8: atoms ['kin.speed', 'dev.speed_limit_sign', 'dev.speed_limit_beacon', 'dev.governs'], derived []
    s9: atoms ['dev.governs', 'rel.occupies', 'st.lane'], derived []
    s10: atoms ['rel.occupies'], derived ['drv.interaction.follows']
    s11: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle', 'kin.speed'], derived []
    s13: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.interaction.passes_alongside']
    s15: atoms ['st.intersection', 'st.on_way', 'rel.occupies'], derived []
    s17: atoms ['dev.zone_sign', 'dev.governs', 'prim.conditions_hold'], derived [], borrowing ['s17r']
    s16: atoms ['rel.occupies', 'st.reserved_lane', 'ru.aggregate=DEF-NRS-484A-460-2::high_occupancy_vehicle'], derived [], borrowing ['s17r']
    s20: atoms ['dev.lane_control_signal', 'dev.regulatory_sign', 'dev.temporary_traffic_control', 'dev.human_direction', 'dev.governs', 'st.lane', 'st.lane_adjacency'], derived []
    s21: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    s17r: DEF-NRS-484A-460-2: Identify the lane as designated for the use of high-occupancy vehicles
    s17r: DEF-NRS-484A-460-2: Determine the conditions for use of the lane, including, without limitation: (1) The number of occupants required per vehicle; and (2) The hours of the day that the use of the lane is restricted

  Literals the text states (each written through its Units constructor):
    s3: 2 count — two

  How each part is written.
    The situation C(s) (`situation`) is the applicability; the obligation is that C(s) has not held
    at every observation of the time window p.left_lane_continuation_time behind the judged one
    (`.not (.holdsFor .time … "s" situation)`, s4 "continue", kin.time through the time window).
    s5: the binder's class, ru_aggregate s DEF-NRS-484A-130::motor_vehicle.
    s6/s9/s4: some lane L (st_lane) that s occupies (rel_occupies) whose ordinal
      (st_lane_adjacency … ordinal) is below the stated two, i.e. ordinal 1, the leftmost.
    s3: L's count of lanes in its direction (st_lane_adjacency … count) is at least two (the
      literal); the right side of L carries a painted marking (st_lane_marking right ∈ {broken,
      solid, double_solid, solid_broken, dotted}).
    s2: L lies on (st_on_way) a highway region h (st_highway) and on (st_on_way) a
      controlled-access region c (st_controlled_access). Core's kinds `highway` and
      `controlled_access` are disjoint (neither refines the other), so the one region "a highway h
      that is controlled-access" cannot be both kinds at once; the controlled-access highway is
      read as the two ways L lies on — the public way h and its controlled-access region c. This
      is recorded as a doubt for review (node_report.json).
    s8: a speed limit sign d (dev_speed_limit_sign) of kind maximum governs L (dev_governs), s's
      speed is below its value, and its limit is in effect: every speed limit beacon governing L
      flashes, defined (else unknown) only where d is the only speed limit sign governing L.
    s7/s10/s11: some road user b, a motor vehicle (ru_aggregate), occupies L, follows s
      (drv_interaction_follows b s, heading tolerance p.following_heading_tolerance), faster than s.
    s13: some vehicle v (ru_aggregate DEF-NRS-484A-320::vehicle) s passes alongside
      (drv_interaction_passes_alongside s v, p.following_heading_tolerance, p.halt_speed_tolerance).
    s14/s15: the declared intention int.left_turn of s at some intersection x lying on h.
    s16/s17: L is a reserved lane of class high_occupancy, s a high-occupancy vehicle, and a zone
      sign of kind high_occupancy_lane governing L has conditions that hold for s.
    s18: fact.highway_works_on_region of s and h.
    s19 (operationalization): the right neighbour L2 (st_lane_adjacency L right L2) is blocked:
      a road user w other than s occupies L2 and is abreast of s (rel_longitudinal_overlap > 0) or
      its surface gap (rel_surface_gap) is below kin_speed(s)·p.lane_change_critical_gap; or an
      obstruction o of kind debris, excavation, barrier, stalled_vehicle_wreckage or other, or a
      hose not protected, lies to s's right (prim_region_lateral_offset negative, its magnitude at
      most st_lane_width(L2) plus half kin_extent width of s — written doubled on both sides so
      that no figure enters) at a ground distance (st_region_geometry_distance) below the same
      bound.
    s20: L2 closed by a lane control signal showing red_x or yellow_x, a regulatory sign coded
      closed_to_traffic or do_not_enter, a temporary traffic control device, or a police officer
      indicating stop, each governing L2.
    s21/s22: s an authorized emergency vehicle and fact.on_official_business of s.
    s23: the assumption asm.within_city_or_town_limits.
    Every exception is lifts_duty: negated in C(s).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_208_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantified variables. -/
def vL : Arg := .var "L"
def vL2 : Arg := .var "L2"
def vH : Arg := .var "h"
def vC : Arg := .var "c"
def vX : Arg := .var "x"
def vB : Arg := .var "b"
def vV : Arg := .var "v"
def vW : Arg := .var "w"
def vO : Arg := .var "o"
def vD : Arg := .var "d"
def vD2 : Arg := .var "d2"
def vE : Arg := .var "e"
def vZ : Arg := .var "z"
def vQ : Arg := .var "q"
def vR : Arg := .var "r"
def vT : Arg := .var "tc"
def vP : Arg := .var "p"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLaneChangeCriticalGap : Term := .param "p.lane_change_critical_gap"
def pLeftLaneContinuationTime : Term := .param "p.left_lane_continuation_time"

def zeroMetres : Term := .lit Q.zero .metre

/-- s3: the literal "two" (lanes), a count. -/
def two : Term := .lit (Q.ofInt 2) .count

/-- Aggregates the node admits. -/
def motorVehicle : Arg := .lit "DEF-NRS-484A-130::motor_vehicle"
def vehicle : Arg := .lit "DEF-NRS-484A-320::vehicle"
def highOccupancyVehicle : Arg := .lit "DEF-NRS-484A-460-2::high_occupancy_vehicle"
def authorizedEmergencyVehicle : Arg := .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"

def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

def speedS : Term := .measure "kin_speed" [vS]

/-- s19: the distance the subject covers over the critical gap. -/
def gapBound : Term := .mul speedS pLaneChangeCriticalGap

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, motorVehicle] []

/-- s14/s15: s's declared intention to turn left at an intersection x lying on h. -/
def leftTurnAtIntersection : Formula :=
  .existsRegion (.lit "intersection") "x"
    (allOf [ .atom "st_intersection" [vX] []
           , .atom "st_on_way" [vX, vH] []
           , .intent "int.left_turn" vS vX ])

/-- s18: s engaged in works on the highway h. -/
def worksOnHighway : Formula := .fact "fact.highway_works_on_region" [vS, vH]

/-- s2 (with s14/s15 and s18, which speak of h): L lies on a highway h and on a controlled-access
    region c. -/
def onControlledAccessHighway : Formula :=
  .and
    (.existsRegion (.lit "highway") "h"
      (allOf [ .atom "st_highway" [vH] []
             , .atom "st_on_way" [vL, vH] []
             , .not leftTurnAtIntersection
             , .not worksOnHighway ]))
    (.existsRegion (.lit "controlled_access") "c"
      (.and (.atom "st_controlled_access" [vC] []) (.atom "st_on_way" [vL, vC] [])))

/-- s3: the side L shares with its right neighbour carries a painted marking. -/
def paintedRightMarking : Formula :=
  anyOf (["broken", "solid", "double_solid", "solid_broken", "dotted"].map fun ty =>
    Formula.atom "st_lane_marking" [vL, .lit "right", .lit ty] [])

/-- s8: d is the only speed limit sign governing L. -/
def onlySpeedLimitSign : Formula :=
  .forallDevice (.lit "speed_limit_sign") "d2"
    (.implies (.atom "dev_governs" [vD2, vL] []) (.same vD2 vD))

/-- s8: d's limit is in effect: every speed limit beacon governing L flashes (unknown where
    another speed limit sign governs L). -/
def limitInEffect : Formula :=
  .forallDevice (.lit "speed_limit_beacon") "e"
    (.implies
      (.and (.atom "dev_speed_limit_beacon" [vE] []) (.atom "dev_governs" [vE, vL] []))
      (.definedWhen onlySpeedLimitSign (.atom "dev_speed_limit_beacon_flashing" [vE] [])))

/-- s8/s9: s below the posted maximum governing L. -/
def belowPostedLimit : Formula :=
  .existsDevice (.lit "speed_limit_sign") "d"
    (allOf [ .atom "dev_speed_limit_sign" [vD] []
           , .atom "dev_governs" [vD, vL] []
           , .atom "dev_speed_limit_sign_kind" [vD, .lit "maximum"] []
           , limitInEffect
           , .cmp speedS .lt (.measure "dev_speed_limit_sign_value" [vD]) ])

/-- s7/s10/s11: a faster motor vehicle follows s in L. -/
def overtakenFromRear : Formula :=
  .existsUser "b"
    (allOf [ .atom "ru_aggregate" [vB, motorVehicle] []
           , .atom "rel_occupies" [vB, vL] []
           , .derived "drv_interaction_follows" [vB, vS] [pFollowingHeadingTolerance]
           , .cmp (.measure "kin_speed" [vB]) .gt speedS ])

/-- s16/s17: L a high-occupancy lane whose posted conditions hold for s. -/
def inHighOccupancyLaneComplying : Formula :=
  allOf [ .atom "st_reserved_lane" [vL] []
        , .atom "st_reserved_lane_class" [vL, .lit "high_occupancy"] []
        , .atom "ru_aggregate" [vS, highOccupancyVehicle] []
        , .existsDevice (.lit "zone_sign") "z"
            (allOf [ .atom "dev_zone_sign" [vZ] []
                   , .atom "dev_governs" [vZ, vL] []
                   , .atom "dev_zone_sign_kind" [vZ, .lit "high_occupancy_lane"] []
                   , .derived "prim_conditions_hold" [vZ, vS] [] ]) ]

/-- s19: the lateral offset of obstruction o from s. -/
def lateralOffset : Term := .quantity "prim_region_lateral_offset" [vS, vO] []

/-- s19: L2 blocked by traffic or an obstruction. -/
def rightLaneBlocked : Formula :=
  .or
    (.existsUser "w"
      (allOf [ .not (.same vW vS)
             , .atom "rel_occupies" [vW, vL2] []
             , .or (.cmp (.measure "rel_longitudinal_overlap" [vS, vW]) .gt zeroMetres)
                   (.cmp (.measure "rel_surface_gap" [vS, vW]) .lt gapBound) ]))
    (.existsRegion (.lit "obstruction") "o"
      (allOf [ .atom "st_obstruction" [vO] []
             , anyOf ((["debris", "excavation", "barrier", "stalled_vehicle_wreckage", "other"].map fun k =>
                        Formula.atom "st_obstruction_kind" [vO, .lit k] [])
                      ++ [.and (.atom "st_obstruction_kind" [vO, .lit "hose"] [])
                               (.not (.atom "st_obstruction_protected" [vO] []))])
             , .cmp lateralOffset .lt zeroMetres
             , .cmp (.add (.abs lateralOffset) (.abs lateralOffset)) .le
                 (.add (.add (.measure "st_lane_width" [vL2]) (.measure "st_lane_width" [vL2]))
                       (.measure "kin_extent" [vS, .lit "width"]))
             , .cmp (.measure "st_region_geometry_distance" [vS, vO]) .lt gapBound ]))

/-- s20: L2 closed to s by a device or a peace officer. -/
def rightLaneClosed : Formula :=
  anyOf
    [ .existsDevice (.lit "lane_control_signal") "q"
        (allOf [ .atom "dev_lane_control_signal" [vQ] []
               , .atom "dev_governs" [vQ, vL2] []
               , .or (.atom "dev_lane_control_signal_state" [vQ, .lit "red_x"] [])
                     (.atom "dev_lane_control_signal_state" [vQ, .lit "yellow_x"] []) ])
    , .existsDevice (.lit "regulatory_sign") "r"
        (allOf [ .atom "dev_regulatory_sign" [vR] []
               , .atom "dev_governs" [vR, vL2] []
               , .or (.atom "dev_regulatory_sign_code" [vR, .lit "closed_to_traffic"] [])
                     (.atom "dev_regulatory_sign_code" [vR, .lit "do_not_enter"] []) ])
    , .existsDevice (.lit "temporary_traffic_control") "tc"
        (.and (.atom "dev_temporary_traffic_control" [vT] [])
              (.atom "dev_governs" [vT, vL2] []))
    , .existsDevice (.lit "human_direction") "p"
        (allOf [ .atom "dev_human_direction" [vP] []
               , .atom "dev_governs" [vP, vL2] []
               , .atom "dev_human_direction_role" [vP, .lit "police_officer"] []
               , .atom "dev_human_direction_indication" [vP, .lit "stop"] [] ]) ]

/-- s19/s20: the right neighbour L2 of L is blocked or closed. -/
def rightNeighbourUnavailable : Formula :=
  .existsRegion (.lit "lane") "L2"
    (.and (.atom "st_lane_adjacency" [vL, .lit "right", vL2] [])
          (.or rightLaneBlocked rightLaneClosed))

/-- s13: s passes alongside another vehicle travelling the same way. -/
def overtakingAnotherVehicle : Formula :=
  .existsUser "v"
    (.and (.atom "ru_aggregate" [vV, vehicle] [])
          (.derived "drv_interaction_passes_alongside" [vS, vV]
            [pFollowingHeadingTolerance, pHaltSpeedTolerance]))

/-- s21/s22: an authorized emergency vehicle on official business. -/
def emergencyOnDuty : Formula :=
  .and (.atom "ru_aggregate" [vS, authorizedEmergencyVehicle] [])
       (.fact "fact.on_official_business" [vS])

/-- C(s): the situation of subsection 1 with no exception of subsection 2. -/
def situation : Formula :=
  allOf
    [ .existsRegion (.lit "lane") "L"
        (allOf [ .atom "st_lane" [vL] []
               , .atom "rel_occupies" [vS, vL] []
               , .cmp (.measure "st_lane_adjacency" [vL, .lit "ordinal"]) .lt two
               , .cmp (.measure "st_lane_adjacency" [vL, .lit "count"]) .ge two
               , onControlledAccessHighway
               , paintedRightMarking
               , belowPostedLimit
               , overtakenFromRear
               , .not inHighOccupancyLaneComplying
               , .not rightNeighbourUnavailable ])
    , .not overtakingAnotherVehicle
    , .not emergencyOnDuty
    , .not (.asm "asm.within_city_or_town_limits") ]

/-- Applicability: C(s) at the judged observation. -/
def applicability : Formula := situation

/-- Obligation (s4): s does not continue in the extreme left lane under C: C(s) has not held at
    every observation of the window p.left_lane_continuation_time behind. -/
def obligation : Formula :=
  .not (.holdsFor .time pLeftLaneContinuationTime "s" situation)

def rule : Rule :=
  { id := "NRS_484B_208_1"
    laws := ["NRS-484B-208-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_or_town_limits"]
    intentions := ["int.left_turn"]
    facts := ["fact.highway_works_on_region", "fact.on_official_business"]
    operationalizations :=
      [ { standard := "traffic conditions, inclement weather, obstructions or hazards make it necessary to drive in the extreme left lane"
          concepts := ["kin.extent", "kin.speed", "prim.region_lateral_offset", "rel.longitudinal_overlap", "rel.occupies", "rel.surface_gap", "st.lane", "st.lane_adjacency", "st.lane_width", "st.obstruction", "st.region_geometry"]
          params := ["p.lane_change_critical_gap"]
          convention := "lane-change gap acceptance: moving right is not possible where a road user in the right neighbour lane is abreast of the subject or nearer than the distance the subject covers over the critical gap, or where an obstruction on the pavement to the subject's right, within the right lane's width beyond its half-width, is that near; the bound moves with the subject's speed"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_208_1
