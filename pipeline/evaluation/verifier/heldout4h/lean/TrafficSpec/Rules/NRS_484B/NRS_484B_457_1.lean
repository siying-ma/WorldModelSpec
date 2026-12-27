/-
  NRS_484B_457_1 — NRS-484B-457-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (boilerplate): 1. Except as otherwise provided in this section [(2) and (3) appended below],
    a2 (subject): every vehicle
    a3 (trigger): stopped or parked
    a4 (condition): upon a highway
    a5 (condition): where there are adjacent curbs
    a6 (obligation): must be stopped or parked with the right-hand wheels of the vehicle parallel to and within 18 inches of the right-hand curb.
    a8 (exception): 2. Local authorities may by ordinance permit
    a9 (exception): parking of vehicles with the left-hand wheels adjacent to and within 18 inches of the left-hand curb of a one-way highway.
    a10 (exception): 3. Local authorities may by ordinance permit angle parking on any highway,
    a11 (condition): except that angle parking must not be permitted on any highway constructed and maintained by the Department of Transportation under the authority granted by chapter 408 of NRS unless the Department has determined that the highway is of sufficient width to permit angle parking without interfering with the free movement of traffic.

  Elements (span → atoms, derived):
    a2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a3: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    a4: atoms ['rel.occupies', 'st.highway'], derived []
    a5: atoms ['st.road_edge', 'st.on_way', 'st.region_geometry'], derived []
    a6: atoms ['kin.heading', 'st.lane_direction', 'st.lane', 'st.travel_region', 'rel.occupies', 'st.on_way', 'st.road_edge', 'st.region_geometry', 'prim.region_lateral_offset'], derived []
    a9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.one_way_roadway', 'st.road_edge', 'st.on_way', 'st.region_geometry', 'prim.region_lateral_offset'], derived []
    a10: atoms ['rel.occupies', 'st.parking_space', 'st.on_way', 'dev.regulatory_sign', 'dev.governs_parking_space', 'prim.conditions_hold'], derived []
    a11: atoms ['st.parking_space', 'dev.regulatory_sign', 'dev.governs_parking_space'], derived []

  Literals the text states (each written through its Units constructor):
    a6: 18 in — 18 inches
    a9: 18 in — 18 inches

  How each span is written:
    a2  class of s: ru_aggregate s DEF-NRS-484A-320::vehicle.
    a3  `atRest` (drv_motion_at_rest, p.halt_speed_tolerance) and not `excepted`, the three
        exceptions of DEF-NRS-484A-260 carried whole:
        - `conflictHalt`: some road user b other than s (`same` negated), of the traffic aggregate,
          in s's path ahead (drv_interaction_in_path_ahead) with body gap (rel_surface_gap, the
          gap's length) at most p.queue_standstill_gap, or whose centre approaches s's within
          p.conflict_horizon (prim_closest_approach_within) to a closest-approach distance below
          p.conflict_clearance (prim_closest_approach_distance);
        - `policeHalt`: a human_direction device, role police_officer and indication stop,
          governing (dev_governs) a travel region s occupies;
        - `deviceHalt`: a travel region c s occupies that enters (st_lane_enters) an intersection
          x s does not occupy, taken lanes first as st.lane_enters directs (c a lane, or no lane s
          occupies entering x), governed by a stop sign or by a traffic signal showing
          circular_red, a red_arrow (any direction) or flashing_red, with s's body within
          p.stop_point_tolerance (st_region_geometry_distance) of a stop line or crosswalk
          marking c's entrance (st_entrance_of) or of x.
    a4  some highway h s occupies (rel_occupies).
    a5  some road edge lying on h (st_on_way).
    a6  `rightCurbDuty h`: some road edge e on h with prim_region_lateral_offset(s, e) < 0 and
        st_region_geometry_distance(s, e) ≤ 18 in; and `parallel h`: at least one carrier on h
        s occupies, and for every such carrier (a lane, or any travel region on h only where s
        occupies no lane on h) kin_heading · st_lane_direction ≥ p.curb_parallel_heading_tolerance.
    a8/a9 (meets_duty) `leftCurb h` beside the duty, under asm.local_ordinance_left_curb_parking:
        s occupies a one-way roadway on h and some road edge e on h has lateral offset > 0 and
        body distance ≤ 18 in.
    a10/a11 (meets_duty) `angleParking h` beside the duty: s occupies a parking space on h whose
        angle_marking is true, or which an angle_parking regulatory sign governs
        (dev_governs_parking_space) with its conditions holding for s (prim_conditions_hold).
    Each obligation branch repeats the applicability's selection of h (a highway s occupies with
    a road edge lying on it), as the region the applicability selected.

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

/-- The text's "18 inches" (spans a6 and a9). -/
def eighteenInches : Term := .lit (Units.inches 18) .metre

/-- s's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []
/-- Region `r` lies on the way `h`. -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []
/-- Ground distance from s's body to region `r`. -/
def dist (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]
/-- Signed lateral offset (left positive) of region `r` from s. -/
def latOffset (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- a3: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- a3, DEF-NRS-484A-260 "except when necessary to avoid conflict with other traffic". -/
def conflictHalt : Formula :=
  .existsUser "b"
    (.and (.not (.same vS (.var "b")))
      (.and (.atom "ru_aggregate" [.var "b", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "b"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "b"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "b"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "b"] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- a3, DEF-NRS-484A-260 "in compliance with the directions of a police officer". -/
def policeHalt : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (occ "r") (.atom "dev_governs" [.var "d", .var "r"] [])))))

/-- A traffic signal head `g` displays a stop indication: circular red, a red arrow, flashing red. -/
def stopDisplay (g : String) : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var g, .lit i] []
  .or (shows "circular_red")
    (.or (shows "red_arrow(left)")
      (.or (shows "red_arrow(right)")
        (.or (shows "red_arrow(straight)")
          (.or (shows "red_arrow(u_turn)") (shows "flashing_red")))))

/-- Carrier `c` governed by a stop sign, or by a traffic signal displaying a stop indication. -/
def controlsCarrier (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var c] []))
    (.existsDevice (.lit "traffic_signal") "q"
      (.and (.atom "dev_governs" [.var "q", .var c] []) (stopDisplay "q")))

/-- s's body within the stop-point tolerance of a stop line or a crosswalk marking `c`'s entrance,
    or of the intersection `x`. -/
def nearMark (c x : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "l"
        (.and (.atom "st_entrance_of" [.var "l", .var c] []) (.cmp (dist "l") .le pStopPointTolerance)))
    (.or (.existsRegion (.lit "crosswalk") "w"
          (.and (.atom "st_entrance_of" [.var "w", .var c] []) (.cmp (dist "w") .le pStopPointTolerance)))
      (.cmp (dist x) .le pStopPointTolerance))

/-- a3, DEF-NRS-484A-260 "or official traffic-control device": an approach carrier s occupies,
    taken lanes first (st.lane_enters), controlled by a stop sign or a red signal, s short of the
    intersection and at the mark. -/
def deviceHalt : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ "c")
      (.existsRegion (.lit "intersection") "x"
        (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
          (.and (.or (.atom "st_lane" [.var "c"] [])
                  (.not (.existsRegion (.lit "lane") "l2"
                    (.and (occ "l2") (.atom "st_lane_enters" [.var "l2", .var "x"] [])))))
            (.and (.not (occ "x"))
              (.and (controlsCarrier "c") (nearMark "c" "x")))))))

/-- a4 + a5: some highway s occupies, with a road edge lying on it; `body` speaks of it as `h`. -/
def onCurbedHighway (body : Formula) : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (occ "h")
      (.and (.existsRegion (.lit "road_edge") "e0" (onWay "e0" "h")) body))

/-- Applicability: a3 (trigger): stopped or parked; a4 (condition): upon a highway; a5 (condition): where there are adjacent curbs; a11 (condition): except that angle parking must not be permitted on any highway constructed and maintained by the Department of Transportation under the authority granted by chapter 408 of NRS unless the Department has determined that the highway is of sufficient width to permit angle parking without interfering with the free movement of traffic. -/
def applicability : Formula :=
  .and atRest
    (.and (onCurbedHighway .tt)
      (.not (.or conflictHalt (.or policeHalt deviceHalt))))

/-- a6: some road edge on `h` to s's right, s's body within 18 inches of it. -/
def rightCurb (h : String) : Formula :=
  .existsRegion (.lit "road_edge") "e"
    (.and (onWay "e" h)
      (.and (.cmp (latOffset "e") .lt zeroMetres) (.cmp (dist "e") .le eighteenInches)))

/-- A carrier `c` on `h` s occupies whose direction is read: a lane, or any carrier where s
    occupies no lane on `h` (st.lane_direction, lanes first). -/
def carrierOn (c h : String) : Formula :=
  .and (occ c)
    (.and (onWay c h)
      (.or (.atom "st_lane" [.var c] [])
        (.not (.existsRegion (.lit "lane") "l" (.and (occ "l") (onWay "l" h))))))

/-- s's heading aligned with carrier `c`'s direction. -/
def aligned (c : String) : Formula :=
  .cmp
    (.add (.mul (.measure "kin_heading" [vS, .lit "x"]) (.measure "st_lane_direction" [.var c, .lit "x"]))
          (.mul (.measure "kin_heading" [vS, .lit "y"]) (.measure "st_lane_direction" [.var c, .lit "y"])))
    .ge pCurbParallelHeadingTolerance

/-- a6 "parallel": at least one carrier on `h` read, and every one read aligned with s. -/
def parallel (h : String) : Formula :=
  .and (.existsRegion (.lit "travel_region") "c" (carrierOn "c" h))
    (.forallRegion (.lit "travel_region") "c2" (.implies (carrierOn "c2" h) (aligned "c2")))

/-- a9: s on a one-way roadway on `h`, its body within 18 inches of a road edge on `h` to its left. -/
def leftCurb (h : String) : Formula :=
  .existsRegion (.lit "one_way_roadway") "o"
    (.and (occ "o")
      (.and (onWay "o" h)
        (.existsRegion (.lit "road_edge") "e1"
          (.and (onWay "e1" h)
            (.and (.cmp (latOffset "e1") .gt zeroMetres) (.cmp (dist "e1") .le eighteenInches))))))

/-- a10/a11: s in a parking space on `h` marked for angle parking, or governed by an angle_parking
    sign whose conditions hold for s. -/
def angleParking (h : String) : Formula :=
  .existsRegion (.lit "parking_space") "p"
    (.and (occ "p")
      (.and (onWay "p" h)
        (.or (.atom "st_parking_space_angle_marking" [.var "p"] [])
          (.existsDevice (.lit "regulatory_sign") "a"
            (.and (.atom "dev_regulatory_sign_code" [.var "a", .lit "angle_parking"] [])
              (.and (.atom "dev_governs_parking_space" [.var "a", .var "p"] [])
                (.derived "prim_conditions_hold" [.var "a", vS] [])))))))

/-- Obligation: a6 (obligation): must be stopped or parked with the right-hand wheels of the vehicle parallel to and within 18 inches of the right-hand curb.; a8 (exception, meets_duty: beside the duty): 2. Local authorities may by ordinance permit; a9 (exception, meets_duty: beside the duty): parking of vehicles with the left-hand wheels adjacent to and within 18 inches of the left-hand curb of a one-way highway.; a10 (exception, meets_duty: beside the duty): 3. Local authorities may by ordinance permit angle parking on any highway, -/
def obligation : Formula :=
  .or (onCurbedHighway (.and (rightCurb "h") (parallel "h")))
    (.or (.and (.asm "asm.local_ordinance_left_curb_parking") (onCurbedHighway (leftCurb "h")))
      (onCurbedHighway (angleParking "h")))

def rule : Rule :=
  { id := "NRS_484B_457_1"
    laws := ["NRS-484B-457-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.local_ordinance_left_curb_parking"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_457_1
