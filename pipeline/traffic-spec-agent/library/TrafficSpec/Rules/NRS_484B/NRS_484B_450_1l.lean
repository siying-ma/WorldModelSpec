/-
  NRS_484B_450_1l — NRS-484B-450-1l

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
    s9 (condition): (l) On the highway side of
    s10 (condition): any vehicle
    s11 (condition): stopped or parked
    s12 (condition): at the edge of or curb of a highway;

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    s9: atoms ['rel.longitudinal_overlap', 'rel.surface_gap', 'st.region_geometry'], derived []
    s10: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s11: atoms [], derived ['drv.motion.at_rest']
    s12: atoms ['st.highway', 'st.on_way', 'st.region_geometry', 'st.road_edge'], derived []

  How each span is written:
    s1, s3: the class of `s` — `s` is the judged road user (ru_subject) and a member of the
      aggregate DEF-NRS-484A-320::vehicle (ru_aggregate).
    s2: the prohibited conduct is `s` at rest (drv_motion_at_rest) or standing (drv_motion_standing,
      a halt the stop already covers), both with p.halt_speed_tolerance; the duty is its negation.
    s4: some road user `o` other than `s`, of DEF-NRS-484A-285::traffic, whose centre approaches
      `s`'s within p.conflict_horizon (prim_closest_approach_within) to a closest-approach centre
      distance below p.conflict_clearance (prim_closest_approach_distance), or that lies in `s`'s
      path ahead (drv_interaction_in_path_ahead) with the surface gap (rel_surface_gap, read
      without a component: the distance) at most p.queue_standstill_gap.
    s5: `.requiredBy .halt "s"` (the node's rule_sets entry).
    s6: a human_direction device with role police_officer and indication stop governing a
      travel region `s`'s footprint overlaps.
    s7: for a travel region `c` `s` occupies and an intersection `x`, `s` is halted short of the
      entrance mark of its approach through `c` into `x` (drv_position_halted_short_of_entrance_mark,
      p.halt_speed_tolerance, p.stop_point_tolerance), and `c` is governed by a stop sign or by a
      traffic signal head showing circular_red, a red arrow (any direction), flashing_red or
      circular_yellow; or a railway signal or gate governing a travel region `s` occupies shows its
      lights flashing or its gate lowering or down.
    s9–s12 (applicability): some road user `v` other than `s`, of DEF-NRS-484A-320::vehicle, at rest
      (drv_motion_at_rest), and a road edge `e` lying on a highway `h` (st_on_way) with `v`'s body
      within p.curb_adjacency_reach of `e` (st_region_geometry_distance); `s` abreast of `v`
      (rel_longitudinal_overlap above zero), the lateral component of the surface gap at most
      p.double_parking_lateral_gap, and `s`'s body farther from `e` than `v`'s.
  Exceptions s4–s7 are meets_duty: disjoined beside the duty in the obligation.
  The carrier `c` of s7 is quantified over the kind the record names, travel_region.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1l

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCurbAdjacencyReach : Term := .param "p.curb_adjacency_reach"
def pDoubleParkingLateralGap : Term := .param "p.double_parking_lateral_gap"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAgg : String := "DEF-NRS-484A-320::vehicle"
def trafficAgg : String := "DEF-NRS-484A-285::traffic"

def atRest (x : String) : Formula :=
  .derived "drv_motion_at_rest" [.var x] [pHaltSpeedTolerance]

/-- Class of `s`: s1 the judged road user; s3 ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit vehicleAgg] [])

/-- s12: road edge `e` lying on a highway, `v`'s body within the curb adjacency reach of it;
    s9: `s` on the highway side of `v`. -/
def besideAtEdge : Formula :=
  .existsRegion (.lit "road_edge") "e"
    (.and (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [.var "e", .var "h"] []))
    (.and (.cmp (.measure "st_region_geometry_distance" [.var "v", .var "e"]) .le pCurbAdjacencyReach)
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "e"]) .gt
                (.measure "st_region_geometry_distance" [.var "v", .var "e"]))))

/-- Applicability: s9 (condition): (l) On the highway side of; s10 (condition): any vehicle; s11 (condition): stopped or parked; s12 (condition): at the edge of or curb of a highway; -/
def applicability : Formula :=
  .existsUser "v"
    (.and (.not (.same (.var "v") vS))
    (.and (.atom "ru_aggregate" [.var "v", .lit vehicleAgg] [])
    (.and (atRest "v")
    (.and (.cmp (.measure "rel_longitudinal_overlap" [vS, .var "v"]) .gt zeroMetres)
    (.and (.cmp (.measure "rel_surface_gap" [vS, .var "v", .lit "lateral"]) .le pDoubleParkingLateralGap)
          besideAtEdge)))))

/-- s2: stop, stand or park. -/
def halts : Formula :=
  .or (atRest "s") (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

/-- s4: conflict with other traffic. -/
def conflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
    (.and (.atom "ru_aggregate" [.var "o", .lit trafficAgg] [])
          (.or (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
                     (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
                           .lt pConflictClearance))
               (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
                     (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap)))))

/-- s5: in compliance with law. -/
def law : Formula := .requiredBy .halt "s"

/-- s6: directions of a police officer. -/
def police : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "dev_governs" [.var "d", .var "r"] [])
      (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])))))

def showsHalt (d : String) : Formula :=
  let sh (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []
  .or (sh "circular_red")
  (.or (sh "red_arrow(left)")
  (.or (sh "red_arrow(right)")
  (.or (sh "red_arrow(straight)")
  (.or (sh "red_arrow(u_turn)")
  (.or (sh "flashing_red") (sh "circular_yellow"))))))

/-- s7: official traffic-control device. -/
def device : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "intersection") "x"
        (.and (.atom "rel_occupies" [vS, .var "c"] [])
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                [pHaltSpeedTolerance, pStopPointTolerance])
              (.or (.existsDevice (.lit "stop_sign") "d"
                      (.atom "dev_governs" [.var "d", .var "c"] []))
                   (.existsDevice (.lit "traffic_signal") "g"
                      (.and (.atom "dev_governs" [.var "g", .var "c"] []) (showsHalt "g"))))))))
    (.existsDevice (.lit "railway_signal_or_gate") "k"
      (.existsRegion (.lit "travel_region") "q"
        (.and (.atom "dev_governs" [.var "k", .var "q"] [])
        (.and (.atom "rel_occupies" [vS, .var "q"] [])
              (.or (.atom "dev_railway_signal_or_gate_lights" [.var "k", .lit "flashing"] [])
              (.or (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "lowering"] [])
                   (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "down"] [])))))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not halts) (.or conflict (.or law (.or police device)))

def rule : Rule :=
  { id := "NRS_484B_450_1l"
    laws := ["NRS-484B-450-1l"]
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

end TrafficSpec.Rules.NRS_484B_450_1l
