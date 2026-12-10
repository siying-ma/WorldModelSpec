/-
  NRS_484B_450_1j — NRS-484B-450-1j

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
    s10 (boilerplate): (j)
    s11 (condition): Within 20 feet of a driveway entrance to any fire station
    s12 (condition): and, on the side of a highway opposite the entrance to any fire station,
    s13 (condition): within 75 feet of that entrance

  How each span is written:
    s2  `ru_subject s`, conjoined into the applicability: the rule judges the ego.
    s4  the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the aggregate whole.
    s3  the duty: `¬ drv_motion_at_rest s (p.halt_speed_tolerance)`: no halt at the place.
    s5  (meets_duty, beside the duty) some road user `u`, not `s`, of the aggregate
        DEF-NRS-484A-285::traffic, either in s's path ahead (`drv_interaction_in_path_ahead s u`)
        with the gap between the bodies (`rel_surface_gap s u`, the distance read) at most
        p.queue_standstill_gap, or approaching s within p.conflict_horizon
        (`prim_closest_approach_within`) to a closest-approach centre distance
        (`prim_closest_approach_distance`) below p.conflict_clearance.
    s6  (meets_duty) `requiredBy .halt "s"`: some rule of the library requires s to be at rest here.
    s7  (meets_duty) some travel region `r` s occupies (`rel_occupies`) governed (`dev_governs`) by a
        human direction (`human_direction` devices) of role police_officer and indication stop.
    s8  (meets_duty) some travel region `c` s occupies that enters (`st_lane_enters`) an
        intersection `x` s does not occupy; `c` governed by a stop sign, or by a traffic signal
        showing circular_red, flashing_red or a red_arrow (each direction); and s's body within
        p.stop_point_tolerance (`st_region_geometry_distance`) of a stop line or crosswalk recorded
        as marking c's entrance (`st_entrance_of`), or of `x` itself.
    s11 some fire_station_entrance region `f` whose ground distance from s's body
        (`st_region_geometry_distance`) is at most the literal 20 ft.
    s12 some highway `h` s occupies, a fire_station_entrance `f` lying on `h` (`st_on_way`), and a
        centre_line region `k` lying on `h` whose lateral offset from s
        (`prim_region_lateral_offset`) has the sign of f's and a smaller magnitude: written as
        (off k > 0 ∧ off f > off k) ∨ (off k < 0 ∧ off f < off k).
    s13 the same `f` bound in s12: its ground distance from s's body at most the literal 75 ft.

  The applicability is s2 ∧ (s11 ∨ (s12 ∧ s13)); the obligation is s3 ∨ s5 ∨ s6 ∨ s7 ∨ s8.
  No choice beyond the record's was made: no narrowing is declared.

  Literals the text states (each written through its Units constructor):
    s11: 20 ft — 20 feet
    s13: 75 ft — 75 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1j

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals: s11 "20 feet", s13 "75 feet". -/
def twentyFeet : Term := .lit (Units.feet 20) .metre
def seventyFiveFeet : Term := .lit (Units.feet 75) .metre

/-- The ground distance from s's body to region `r` (st.region_geometry). -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- The signed lateral offset of region `r` from s (prim.region_lateral_offset). -/
def offsetOf (r : String) : Term := .quantity "prim_region_lateral_offset" [vS, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s11: within 20 feet of a fire station's driveway entrance. -/
def nearEntrance : Formula :=
  .existsRegion (.lit "fire_station_entrance") "f"
    (.cmp (distTo "f") .le twentyFeet)

/-- s12 (the centre line lies between s and the entrance, across s's heading) with s13 (within
    75 feet of that same entrance). -/
def oppositeEntrance : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, .var "h"] [])
      (.existsRegion (.lit "fire_station_entrance") "f"
        (.and (.atom "st_on_way" [.var "f", .var "h"] [])
          (.and
            (.existsRegion (.lit "centre_line") "k"
              (.and (.atom "st_on_way" [.var "k", .var "h"] [])
                (.or
                  (.and (.cmp (offsetOf "k") .gt zeroMetres) (.cmp (offsetOf "f") .gt (offsetOf "k")))
                  (.and (.cmp (offsetOf "k") .lt zeroMetres) (.cmp (offsetOf "f") .lt (offsetOf "k"))))))
            (.cmp (distTo "f") .le seventyFiveFeet)))))

/-- Applicability: s2 (subject); s11 (condition): Within 20 feet of a driveway entrance to any fire station; s12 (condition): and, on the side of a highway opposite the entrance to any fire station,; s13 (condition): within 75 feet of that entrance -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) (.or nearEntrance oppositeEntrance)

/-- s3: s at rest at the observation. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: to avoid conflict with other traffic. -/
def excTraffic : Formula :=
  .existsUser "u"
    (.and (.not (.same vS (.var "u")))
      (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- s6: in compliance with law. -/
def excLaw : Formula := .requiredBy .halt "s"

/-- s7: the directions of a police officer. -/
def excPolice : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "human_direction") "o"
        (.and (.atom "dev_human_direction_role" [.var "o", .lit "police_officer"] [])
          (.and (.atom "dev_human_direction_indication" [.var "o", .lit "stop"] [])
            (.atom "dev_governs" [.var "o", .var "r"] [])))))

/-- s8: a traffic signal head displays a red indication requiring a halt. -/
def redShown (g : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var g, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(straight)"] [])
            (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(u_turn)"] [])))))

/-- s8: a stop sign, or a signal showing red, governs carrier `c`. -/
def haltDevice (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var c] []))
    (.existsDevice (.lit "traffic_signal") "g"
      (.and (.atom "dev_governs" [.var "g", .var c] []) (redShown "g")))

/-- s8: s within the stop-point tolerance of a stop line or crosswalk marking c's entrance, or of
    the intersection `x` c enters. -/
def haltPlace (c x : String) : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [.var "l", .var c] [])
        (.cmp (distTo "l") .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "w"
        (.and (.atom "st_entrance_of" [.var "w", .var c] [])
          (.cmp (distTo "w") .le pStopPointTolerance)))
      (.cmp (distTo x) .le pStopPointTolerance))

/-- s8: official traffic-control device. -/
def excDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.existsRegion (.lit "intersection") "x"
        (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
          (.and (.not (.atom "rel_occupies" [vS, .var "x"] []))
            (.and (haltDevice "c") (haltPlace "c" "x"))))))

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s6 (exception, meets_duty: beside the duty): or in compliance with law; s7 (exception, meets_duty: beside the duty): or the directions of a police officer; s8 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or excTraffic (.or excLaw (.or excPolice excDevice)))

def rule : Rule :=
  { id := "NRS_484B_450_1j"
    laws := ["NRS-484B-450-1j"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1j
