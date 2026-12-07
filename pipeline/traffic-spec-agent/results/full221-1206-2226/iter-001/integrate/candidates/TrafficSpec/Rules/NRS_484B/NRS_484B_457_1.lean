/-
  NRS_484B_457_1 — NRS-484B-457-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): 1. Except as otherwise provided in this section [(2) and (3) appended below],
    s2 (subject): every vehicle
    s3 (trigger): stopped or parked
    s4 (condition): upon a highway
    s5 (condition): where there are adjacent curbs
    s6 (obligation): must be stopped or parked with the right-hand wheels of the vehicle parallel to and within 18 inches of the right-hand curb.
    s7 (exception): 2. Local authorities may by ordinance permit
    s8 (exception): parking of vehicles with the left-hand wheels adjacent to and within 18 inches of the left-hand curb of a one-way highway.
    s9 (exception): 3. Local authorities may by ordinance permit angle parking on any highway,
    s10 (condition): except that angle parking must not be permitted on any highway constructed and maintained by the Department of Transportation under the authority granted by chapter 408 of NRS unless the Department has determined that the highway is of sufficient width to permit angle parking without interfering with the free movement of traffic.

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['dev.governs', 'dev.human_direction', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.occupies', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'st.intersection', 'st.travel_region'], derived ['drv.interaction.in_path_ahead', 'drv.motion.at_rest', 'drv.position.halted_short_of_entrance_mark']
    s4: atoms ['rel.occupies', 'st.highway'], derived []
    s5: atoms ['st.lane', 'st.lane_marking', 'st.on_way'], derived []
    s6: atoms ['kin.heading', 'prim.region_lateral_offset', 'rel.occupies', 'st.highway', 'st.lane', 'st.lane_direction', 'st.lane_marking', 'st.on_way', 'st.region_geometry', 'st.road_edge'], derived []
    s8: atoms ['kin.heading', 'prim.region_lateral_offset', 'rel.occupies', 'ru.aggregate=DEF-NRS-484A-320::vehicle', 'st.lane', 'st.lane_direction', 'st.lane_marking', 'st.one_way_roadway', 'st.region_geometry', 'st.road_edge'], derived []
    s9: atoms ['dev.governs_parking_space', 'dev.regulatory_sign', 'rel.occupies', 'st.parking_space'], derived []
    s10: atoms ['dev.governs_parking_space', 'dev.regulatory_sign', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'st.parking_space'], derived []

  Literals the text states (each written through its Units constructor):
    s6: 18 in — 18 inches
    s8: 18 in — 18 inches

  How each span is written:
    s2: the class of s is `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s3: `drv_motion_at_rest s` (p.halt_speed_tolerance), conjoined with the negation of each of the
        stop definition's exceptions, as the record's applicability lists them: a road user o (not s,
        of DEF-NRS-484A-285::traffic) whose centre approaches s's within p.conflict_horizon to a
        closest-approach distance below p.conflict_clearance, or that lies in s's path ahead
        (`drv_interaction_in_path_ahead s o`) with a surface gap of at most p.queue_standstill_gap;
        a human_direction device of role police_officer showing stop and governing a travel region
        s occupies; an intersection x and a travel region c with s halted short of the entrance mark
        of c into x (p.halt_speed_tolerance, p.stop_point_tolerance), c governed by a stop sign or by
        a traffic signal head showing circular_red, a red arrow (any direction), flashing_red or
        circular_yellow; a railway signal or gate governing a travel region s occupies with lights
        flashing or the gate lowering or down.
    s4: some highway h that s occupies (`rel_occupies s h`).
    s5: some lane l on h (`st_on_way l h`) whose left or right `st_lane_marking` is of type curb
        (the 3-argument form: type only, any colour).
    s6 (obligation, first limb): inside the same selection of h (a highway s occupies): a lane l
        s occupies, lying on h, whose right marking is of type curb, with heading·direction (both
        read normalised, x·x + y·y) at least p.curb_parallel_heading_tolerance; and a road edge e
        lying on h with `prim_region_lateral_offset s e` below zero and `st_region_geometry_distance
        s e` at most the literal 18 in.
    s7/s8 (meets_duty, second limb): `asm.left_curb_parking_ordinance`, s occupies a one-way
        roadway, and the mirror of the first limb with the left marking of type curb and the road
        edge's lateral offset above zero.
    s9/s10 (meets_duty, third limb): s occupies a parking space q whose angle_marking is true, or
        that a regulatory sign of code angle_parking governs (`dev_governs_parking_space d q`); the
        ordinance and the Department's determination are presumed from the device (the record's
        observable readings). Written outside the selection of h, as the record words it.
    s1: residue (pointer only).
  No choice beyond the record's: no narrowing of my own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_457_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCurbParallelHeadingTolerance : Term := .param "p.curb_parallel_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literal: 18 inches (s6, s8). -/
def eighteenInches : Term := .lit (Units.inches 18) .metre

def vehicleId : String := "DEF-NRS-484A-320::vehicle"
def trafficId : String := "DEF-NRS-484A-285::traffic"

def v (n : String) : Arg := .var n
def l (s : String) : Arg := .lit s

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, l vehicleId] []

/-- s3: at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s3 exception: conflict with other traffic (a closest approach, or a road user directly ahead). -/
def conflictWithTraffic : Formula :=
  .existsUser "o"
    (.and (.not (.same (v "o") vS))
      (.and (.atom "ru_aggregate" [v "o", l trafficId] [])
        (.or
          (.and (.derived "prim_closest_approach_within" [vS, v "o"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, v "o"] [pConflictHorizon]) .lt
                      pConflictClearance))
          (.and (.derived "drv_interaction_in_path_ahead" [vS, v "o"] [])
                (.cmp (.measure "rel_surface_gap" [vS, v "o"]) .le pQueueStandstillGap)))))

/-- s3 exception: a police officer's stop direction governing a travel region s overlaps. -/
def policeStop : Formula :=
  .existsDevice (l "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [v "d", l "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [v "d", l "stop"] [])
        (.existsRegion (l "travel_region") "r"
          (.and (.atom "rel_occupies" [vS, v "r"] [])
                (.atom "dev_governs" [v "d", v "r"] [])))))

/-- A traffic signal head showing a stop indication. -/
def signalShowsStop (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [v d, l "circular_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [v d, l "red_arrow(left)"] [])
  (.or (.atom "dev_traffic_signal_shows" [v d, l "red_arrow(right)"] [])
  (.or (.atom "dev_traffic_signal_shows" [v d, l "red_arrow(straight)"] [])
  (.or (.atom "dev_traffic_signal_shows" [v d, l "red_arrow(u_turn)"] [])
  (.or (.atom "dev_traffic_signal_shows" [v d, l "flashing_red"] [])
       (.atom "dev_traffic_signal_shows" [v d, l "circular_yellow"] []))))))

/-- s3 exception: halted at the stopping place of a carrier governed by a stop sign or a stop signal. -/
def deviceHalt : Formula :=
  .existsRegion (l "intersection") "x"
    (.existsRegion (l "travel_region") "c"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, v "c", v "x"]
               [pHaltSpeedTolerance, pStopPointTolerance])
        (.or (.existsDevice (l "stop_sign") "d" (.atom "dev_governs" [v "d", v "c"] []))
             (.existsDevice (l "traffic_signal") "g"
               (.and (.atom "dev_governs" [v "g", v "c"] []) (signalShowsStop "g"))))))

/-- s3 exception: a flashing railway signal or a lowering or lowered gate governing a region s overlaps. -/
def railwayHalt : Formula :=
  .existsDevice (l "railway_signal_or_gate") "d"
    (.and
      (.existsRegion (l "travel_region") "r"
        (.and (.atom "rel_occupies" [vS, v "r"] [])
              (.atom "dev_governs" [v "d", v "r"] [])))
      (.or (.atom "dev_railway_signal_or_gate_lights" [v "d", l "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [v "d", l "lowering"] [])
             (.atom "dev_railway_signal_or_gate_gate" [v "d", l "down"] []))))

/-- s4, s5: upon a highway h on which some lane has a curb side. -/
def onCurbedHighway : Formula :=
  .existsRegion (l "highway") "h"
    (.and (.atom "rel_occupies" [vS, v "h"] [])
      (.existsRegion (l "lane") "k"
        (.and (.atom "st_on_way" [v "k", v "h"] [])
          (.or (.atom "st_lane_marking" [v "k", l "left", l "curb"] [])
               (.atom "st_lane_marking" [v "k", l "right", l "curb"] [])))))

/-- Applicability: s3 (trigger): stopped or parked; s4 (condition): upon a highway; s5 (condition): where there are adjacent curbs; s10 (condition): except that angle parking must not be permitted on any highway constructed and maintained by the Department of Transportation under the authority granted by chapter 408 of NRS unless the Department has determined that the highway is of sufficient width to permit angle parking without interfering with the free movement of traffic. -/
def applicability : Formula :=
  .and atRest
    (.and (.not conflictWithTraffic)
      (.and (.not policeStop)
        (.and (.not deviceHalt)
          (.and (.not railwayHalt) onCurbedHighway))))

/-- heading · lane direction ≥ tolerance. -/
def alignedWith (lane : String) : Formula :=
  .cmp (.add (.mul (.measure "kin_heading" [vS, l "x"]) (.measure "st_lane_direction" [v lane, l "x"]))
             (.mul (.measure "kin_heading" [vS, l "y"]) (.measure "st_lane_direction" [v lane, l "y"])))
       .ge pCurbParallelHeadingTolerance

/-- A lane s occupies, lying on h, its `side` marked curb, s aligned with it. -/
def curbLane (side : String) : Formula :=
  .existsRegion (l "lane") "k"
    (.and (.atom "rel_occupies" [vS, v "k"] [])
      (.and (.atom "st_on_way" [v "k", v "h"] [])
        (.and (.atom "st_lane_marking" [v "k", l side, l "curb"] [])
              (alignedWith "k"))))

/-- A road edge lying on h, on s's side `op` (lt: right, gt: left), within 18 in of s's body. -/
def nearEdge (op : CmpOp) : Formula :=
  .existsRegion (l "road_edge") "e"
    (.and (.atom "st_on_way" [v "e", v "h"] [])
      (.and (.cmp (.quantity "prim_region_lateral_offset" [vS, v "e"] []) op zeroMetres)
            (.cmp (.measure "st_region_geometry_distance" [vS, v "e"]) .le eighteenInches)))

/-- s6: the right-hand curb, parallel and within 18 in. -/
def rightCurb : Formula := .and (curbLane "right") (nearEdge .lt)

/-- s7, s8: the left-hand curb of a one-way highway, under the ordinance. -/
def leftCurbOneWay : Formula :=
  .and (.asm "asm.left_curb_parking_ordinance")
    (.and (.existsRegion (l "one_way_roadway") "w" (.atom "rel_occupies" [vS, v "w"] []))
      (.and (curbLane "left") (nearEdge .gt)))

/-- s9, s10: angle parking in a space so marked or so signed. -/
def angleParking : Formula :=
  .existsRegion (l "parking_space") "q"
    (.and (.atom "rel_occupies" [vS, v "q"] [])
      (.or (.atom "st_parking_space_angle_marking" [v "q"] [])
           (.existsDevice (l "regulatory_sign") "d"
             (.and (.atom "dev_regulatory_sign_code" [v "d", l "angle_parking"] [])
                   (.atom "dev_governs_parking_space" [v "d", v "q"] [])))))

/-- Obligation: s1 (exception, meets_duty: beside the duty): 1. Except as otherwise provided in this section [(2) and (3) appended below],; s6 (obligation): must be stopped or parked with the right-hand wheels of the vehicle parallel to and within 18 inches of the right-hand curb.; s7 (exception, meets_duty: beside the duty): 2. Local authorities may by ordinance permit; s8 (exception, meets_duty: beside the duty): parking of vehicles with the left-hand wheels adjacent to and within 18 inches of the left-hand curb of a one-way highway.; s9 (exception, meets_duty: beside the duty): 3. Local authorities may by ordinance permit angle parking on any highway, -/
def obligation : Formula :=
  .or
    (.existsRegion (l "highway") "h"
      (.and (.atom "rel_occupies" [vS, v "h"] [])
            (.or rightCurb leftCurbOneWay)))
    angleParking

def rule : Rule :=
  { id := "NRS_484B_457_1"
    laws := ["NRS-484B-457-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.left_curb_parking_ordinance"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The words only point to subsections 2 and 3 of this same line, whose permissions are carried here in full by s7 to s10; the pointer adds no condition of its own."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_457_1
