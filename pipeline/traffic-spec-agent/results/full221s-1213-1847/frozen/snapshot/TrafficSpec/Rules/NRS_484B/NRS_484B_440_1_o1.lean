/-
  NRS_484B_440_1_o1 — NRS-484B-440-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (boilerplate): 1.
    g2 (condition): Upon any highway
    g3 (condition): outside of a business or residence district
    g4 (subject): no person
    g5 (obligation): shall stop, park or leave standing
    g6 (subject): any vehicle
    g7 (condition): whether attended or unattended
    g8 (condition): upon the paved or main-traveled part of the highway
    g9 (standard): when it is practicable to stop, park or so leave such vehicle off such part of the highway
    g10 (boilerplate): but in every event
    g11 (sibling): an unobstructed width of the highway opposite a standing vehicle shall be left
    g12 (sibling): for the free passage of other vehicles
    g13 (sibling): and a clear view of such stopped vehicles shall be available from a distance of 200 feet in each direction upon such highway
    g14 (boilerplate): 2.
    g15 (exception): This section shall not apply to the driver of any vehicle which is disabled while on the paved or main-traveled portion of a highway in such manner and to such extent that it is impossible to avoid stopping and temporarily leaving such disabled vehicle in such position

  Elements (span → atoms, derived):
    g2: atoms ['rel.occupies', 'st.highway'], derived []
    g4: atoms ['ru.subject'], derived []
    g5: atoms ['dev.governs', 'dev.human_direction', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.occupies', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    g6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g8: atoms ['rel.occupies', 'st.on_way', 'st.roadway'], derived []
    g15: atoms ['rel.occupies', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'ru.disabled', 'st.highway', 'st.on_way', 'st.roadway'], derived []

  How each span is written:
    g6  the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    g4  `ru_subject s` in the applicability.
    g2/g8/g9  one selection, in the applicability as the record's applicability states it: some
        highway `h` whose region `s` occupies, some roadway `r` lying on `h` (`st_on_way r h`) that
        `s` occupies, and some shoulder lying on the same `h` within `p.offroad_refuge_reach` of
        `s`'s body (`st_region_geometry_distance`), the operationalization of g9.
    g3  `.not (.asm "asm.in_business_or_residence_district")`: unknown where undeclared.
    g15 (lifts_duty) negated in the applicability: `s` a vehicle recorded disabled while it
        occupies a roadway lying on a highway. It speaks of the road user, not of a selected region,
        so it carries its own quantifiers.
    g5  the obligation: `s` not at rest (drv.motion.at_rest, p.halt_speed_tolerance), or the halt
        is one the definition of stopping excepts:
        - conflict with other traffic: some road user `u` (not `s`, a member of
          DEF-NRS-484A-285::traffic) in `s`'s path ahead (drv.interaction.in_path_ahead) with the
          surface gap at most p.queue_standstill_gap, or approaching `s` within p.conflict_horizon
          (prim.closest_approach_within) to a closest-approach centre distance below
          p.conflict_clearance (prim.closest_approach_distance);
        - a police officer's direction: a human_direction device with role police_officer and
          indication stop governing a travel region `s` occupies;
        - an official traffic-control device: a travel region `c` `s` occupies that enters an
          intersection `i` (`st_lane_enters c i`), governed by a stop sign, by a traffic signal
          showing circular_red, flashing_red or a red_arrow (any direction), or by a railway signal
          or gate with lights flashing or gate not up; and `s`'s body within
          p.stop_point_tolerance of a stop line or crosswalk recorded as marking `c`
          (`st_entrance_of`), or of `i` where neither a stop line nor a crosswalk is recorded as
          marking `c`.
    g7  residue (the node's).
    Choices: "short of" the mark is read as the ground distance from the body to the mark (the
    only geometry claimed); the approach carrier is a travel region `s` occupies that enters the
    intersection, under the lane-first guard `st.lane_enters`'s contract states (`c` a lane, or no
    lane `s` occupies enters `i`), which the gate requires; it reads `st_lane`, which the node does
    not list among its atoms. The railway gate is read as the obligation words it: "gate not up".

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_440_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOffroadRefugeReach : Term := .param "p.offroad_refuge_reach"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- `x`'s footprint overlaps region `r`. -/
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
/-- Region `r` lies on highway `w`. -/
def onWay (r w : String) : Formula := .atom "st_on_way" [.var r, .var w] []
/-- Ground distance from `s`'s body to region `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit aggVehicle] []

/-- g2, g8, g9: some highway `s` is upon, a roadway of it `s` occupies, and a shoulder of the same
    highway within the refuge reach of `s`'s body. -/
def onRoadwayWithRefuge : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (occ "s" "h")
      (.and (.existsRegion (.lit "roadway") "r" (.and (occ "s" "r") (onWay "r" "h")))
        (.existsRegion (.lit "shoulder") "sh"
          (.and (onWay "sh" "h") (.cmp (distTo "sh") .le pOffroadRefugeReach)))))

/-- g15: `s`, a vehicle, recorded disabled while on the roadway of a highway. -/
def disabledOnRoadway : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit aggVehicle] [])
    (.and (.atom "ru_disabled" [vS] [])
      (.existsRegion (.lit "highway") "hd"
        (.existsRegion (.lit "roadway") "rd" (.and (occ "s" "rd") (onWay "rd" "hd")))))

/-- Applicability: g2 (condition): Upon any highway; g3 (condition): outside of a business or residence district; g7 (condition): whether attended or unattended; g8 (condition): upon the paved or main-traveled part of the highway; g15 (exception, lifts_duty: negated): This section shall not apply to the driver of any vehicle which is disabled while on the paved or main-traveled portion of a highway in such manner and to such extent that it is impossible to avoid stopping and temporarily leaving such disabled vehicle in such position -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.not (.asm "asm.in_business_or_residence_district"))
      (.and onRoadwayWithRefuge (.not disabledOnRoadway)))

/-- `s` at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Halt necessary to avoid conflict with other traffic. -/
def conflictWithTraffic : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.atom "ru_aggregate" [.var "u", .lit aggTraffic] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- Halt in compliance with the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "dp"
    (.and (.atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "dp", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "tp"
          (.and (occ "s" "tp") (.atom "dev_governs" [.var "dp", .var "tp"] [])))))

def governs (d c : String) : Formula := .atom "dev_governs" [.var d, .var c] []
def shows (d i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []

/-- A device requiring a halt governs carrier `c`. -/
def haltDevice (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "ds" (governs "ds" c))
    (.or
      (.existsDevice (.lit "traffic_signal") "dt"
        (.and (governs "dt" c)
          (.or (shows "dt" "circular_red")
            (.or (shows "dt" "flashing_red")
              (.or (shows "dt" "red_arrow(left)")
                (.or (shows "dt" "red_arrow(right)")
                  (.or (shows "dt" "red_arrow(straight)") (shows "dt" "red_arrow(u_turn)"))))))))
      (.existsDevice (.lit "railway_signal_or_gate") "dr"
        (.and (governs "dr" c)
          (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
            (.not (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "up"] []))))))

def marks (l c : String) : Formula := .atom "st_entrance_of" [.var l, .var c] []

/-- `s`'s body within the stop-point tolerance of the mark of carrier `c` into intersection `i`:
    a stop line or crosswalk recorded as marking `c`, or `i` where none is recorded. -/
def atMark (c i : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "l"
        (.and (marks "l" c) (.cmp (distTo "l") .le pStopPointTolerance)))
    (.or (.existsRegion (.lit "crosswalk") "w"
          (.and (marks "w" c) (.cmp (distTo "w") .le pStopPointTolerance)))
      (.and (.not (.existsRegion (.lit "stop_line") "l2" (marks "l2" c)))
        (.and (.not (.existsRegion (.lit "crosswalk") "w2" (marks "w2" c)))
          (.cmp (distTo i) .le pStopPointTolerance))))

/-- The lane-first guard of `st.lane_enters` on carrier `c` into intersection `i`: `c` is a lane,
    or `s` occupies no lane that enters `i`. -/
def laneFirst : Formula :=
  .or (.atom "st_lane" [.var "c"] [])
    (.not (.existsRegion (.lit "lane") "ln"
      (.and (occ "s" "ln") (.atom "st_lane_enters" [.var "ln", .var "i"] []))))

/-- Halt in compliance with an official traffic-control device. -/
def deviceCompliance : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ "s" "c")
      (.existsRegion (.lit "intersection") "i"
        (.and (.atom "st_lane_enters" [.var "c", .var "i"] [])
          (.and laneFirst (.and (haltDevice "c") (atMark "c" "i"))))))

/-- Obligation: g5 (obligation): shall stop, park or leave standing; g9 (standard): when it is practicable to stop, park or so leave such vehicle off such part of the highway -/
def obligation : Formula :=
  .or (.not atRest)
    (.or conflictWithTraffic (.or policeDirection deviceCompliance))

def rule : Rule :=
  { id := "NRS_484B_440_1_o1"
    laws := ["NRS-484B-440-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.in_business_or_residence_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "practicable to stop, park or so leave such vehicle off such part of the highway"
          concepts := ["st.highway", "st.on_way", "st.region_geometry", "st.shoulder"]
          params := ["p.offroad_refuge_reach"]
          convention := "Off-roadway refuge reach: a shoulder (st.shoulder) lying on the same highway (st.on_way) within p.offroad_refuge_reach of the subject's body (st.region_geometry distance), about one lane width, the lateral move a driver makes to leave the traveled way; where such a shoulder lies at hand, halting off the roadway is practicable."
          surrogate := false } ]
    residues := ["The halting is prohibited whether the vehicle is attended or not; the duty is the same whatever the occupancy."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_440_1_o1
