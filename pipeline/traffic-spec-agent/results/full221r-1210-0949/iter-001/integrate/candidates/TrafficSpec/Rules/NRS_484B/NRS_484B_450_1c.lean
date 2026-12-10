/-
  NRS_484B_450_1c — NRS-484B-450-1c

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
    s10 (boilerplate): (c)
    s11 (condition): Within an intersection

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.at_rest']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s7: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s8: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.intersection', 'st.lane_enters'], derived []
    s11: atoms ['rel.occupies', 'st.intersection'], derived []

  How each span is written:
    s2, s4: the class of `s` is membership of the aggregate DEF-NRS-484A-320::vehicle; `s` is the
      judged road user (`ru_subject`), conjoined into the applicability.
    s11: applicability — some intersection region `i` that `s`'s footprint overlaps.
    s3: the duty — `s` is not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance).
    s5, s6, s7, s8: `meets_duty` exceptions, each a disjunct beside the duty:
      s5: some road user `o`, not `s`, of the aggregate DEF-NRS-484A-285::traffic, either in `s`'s
          path ahead (`drv_interaction_in_path_ahead s o`) with the body gap (`rel_surface_gap`,
          the distance read) at most p.queue_standstill_gap, or approaching `s` within
          p.conflict_horizon (`prim_closest_approach_within`) to a centre distance at closest
          approach (`prim_closest_approach_distance`) below p.conflict_clearance.
      s6: `.requiredBy .halt "s"` (the node's rule-set operator).
      s7: a human direction of role police_officer and indication stop governing a travel region
          `s` occupies.
      s8: a travel region `c` `s` occupies, governed by a stop sign or by a traffic signal showing
          circular_red, a red arrow (any of its four directions, one leaf) or flashing_red; `s`
          overlaps no intersection `c` enters and no crosswalk marking `c`'s entrance; and `s`'s
          body lies within p.stop_point_tolerance (`st_region_geometry_distance`) of a stop line
          or a crosswalk marking `c`'s entrance, or of the intersection `c` enters.
    Purpose: standing_or_parking.
  Choices the record left open: none beyond the spelling of "red_arrow" as its four directions
  (one enumeration, one leaf), and the gap of s5 read as its distance (no component named).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (the judged road user); s11 (condition): Within an intersection. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "intersection") "i" (.atom "rel_occupies" [vS, .var "i"] []))

/-- s3: the halt the duty forbids. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: a halt necessary to avoid conflict with other traffic. -/
def conflictException : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- s6: a halt in compliance with law. -/
def lawException : Formula := .requiredBy .halt "s"

/-- s7: a police officer's stop direction governing a travel region `s` occupies. -/
def policeException : Formula :=
  .existsDevice (.lit "human_direction") "p"
    (.and (.atom "dev_human_direction_role" [.var "p", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "p", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "p", .var "r"] [])
            (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- s8: a device directing a halt over carrier `c`. -/
def haltDeviceGoverns : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "ss" (.atom "dev_governs" [.var "ss", .var "c"] []))
    (.existsDevice (.lit "traffic_signal") "g"
      (.and (.atom "dev_governs" [.var "g", .var "c"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "circular_red"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(left)"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(right)"] [])
              (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(straight)"] [])
                (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(u_turn)"] [])
                  (.atom "dev_traffic_signal_shows" [.var "g", .lit "flashing_red"] []))))))))

/-- s8: `s` overlaps the intersection `c` enters. -/
def overlapsEnteredIntersection : Formula :=
  .existsRegion (.lit "intersection") "j"
    (.and (.atom "st_lane_enters" [.var "c", .var "j"] [])
      (.atom "rel_occupies" [vS, .var "j"] []))

/-- s8: `s` overlaps a crosswalk marking `c`'s entrance. -/
def overlapsEntranceCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "w"
    (.and (.atom "st_entrance_of" [.var "w", .var "c"] [])
      (.atom "rel_occupies" [vS, .var "w"] []))

/-- s8: `s`'s body within the stop-point tolerance of the place the device fixes. -/
def atStopPoint : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [.var "l", .var "c"] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "l"]) .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "x"
        (.and (.atom "st_entrance_of" [.var "x", .var "c"] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "x"]) .le pStopPointTolerance)))
      (.existsRegion (.lit "intersection") "k"
        (.and (.atom "st_lane_enters" [.var "c", .var "k"] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "k"]) .le pStopPointTolerance))))

/-- s8: a halt an official traffic-control device directs. -/
def deviceException : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and haltDeviceGoverns
        (.and (.not overlapsEnteredIntersection)
          (.and (.not overlapsEntranceCrosswalk) atStopPoint))))

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s6 (exception, meets_duty: beside the duty): or in compliance with law; s7 (exception, meets_duty: beside the duty): or the directions of a police officer; s8 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or conflictException
      (.or lawException
        (.or policeException deviceException)))

def rule : Rule :=
  { id := "NRS_484B_450_1c"
    laws := ["NRS-484B-450-1c"]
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
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1c
