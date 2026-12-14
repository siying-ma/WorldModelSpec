/-
  NRS_484B_450_1d — NRS-484B-450-1d

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s0 (boilerplate): 1.
    s1 (subject): A person
    s2 (obligation): shall not stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): or in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or official traffic-control device
    s8 (boilerplate): in any of the following places:
    s9 (condition): (d) Within 15 feet of a fire hydrant
    s10 (condition): in a place where parallel parking is permitted
    s11 (condition): or within 20 feet of a fire hydrant
    s12 (condition): if angle parking is permitted
    s13 (condition): and a local ordinance requires the greater distance

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s9: atoms ['st.fire_hydrant', 'st.region_geometry'], derived []
    s10: atoms ['dev.governs_parking_space', 'dev.regulatory_sign', 'prim.conditions_hold', 'rel.occupies', 'st.parking_space'], derived []
    s11: atoms ['st.fire_hydrant', 'st.region_geometry'], derived []
    s12: atoms ['dev.governs_parking_space', 'dev.regulatory_sign', 'prim.conditions_hold', 'rel.occupies', 'st.parking_space'], derived []

  Literals the text states (each written through its Units constructor):
    s9: 15 ft — 15 feet
    s11: 20 ft — 20 feet

  How each span is written:
    s1, s3 (class of s): s is the scene's subject (ru_subject) and a member of the vehicle
      aggregate DEF-NRS-484A-320::vehicle (ru_aggregate).
    s10, s12 (angle parking at s's place, `angleParkingHere`): some parking space s's footprint
      overlaps (rel_occupies) is governed (dev_governs_parking_space) by a regulatory sign of code
      angle_parking whose conditions hold for s (prim_conditions_hold), or carries angle_marking
      true. s10 is its negation: no such space.
    s9 (`within15`): some fire hydrant whose ground distance from s's body
      (st_region_geometry_distance) is at most Units.feet 15.
    s11 (`within20`): the same with Units.feet 20.
    s13: the declared assumption asm.local_ordinance_hydrant_greater_distance.
    Applicability: (¬angle ∧ within15) ∨ (angle ∧ asm ∧ within20), as the record's applicability.
    s2 (duty): s is not at rest (drv_motion_at_rest with p.halt_speed_tolerance).
    s4 (meets_duty): some road user u, not s, of the traffic aggregate, either in s's path ahead
      (drv_interaction_in_path_ahead s u) with the surface gap (rel_surface_gap, distance read) at
      most p.queue_standstill_gap, or approaching s within p.conflict_horizon
      (prim_closest_approach_within) to a closest-approach centre distance below
      p.conflict_clearance (prim_closest_approach_distance).
    s5 (meets_duty): requiredBy halt of s.
    s6 (meets_duty): a human direction of role police_officer and indication stop governs a travel
      region s occupies.
    s7 (meets_duty): s occupies a travel region c that enters an intersection x (st_lane_enters);
      a stop sign, or a traffic signal showing circular_red, red_arrow(any direction) or flashing_red,
      governs c; s's body is within p.stop_point_tolerance of a stop line or crosswalk recorded as
      marking c's entrance (st_entrance_of), or of x; s does not occupy x. Or a railway signal or
      gate whose lights are flashing or whose gate is lowering or down governs a travel region s
      occupies.
    Every exception is joined beside the duty in the obligation (`.or`), as exception_kinds says.
    Choices: none beyond the record; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1d

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literals: s9's 15 feet, s11's 20 feet. -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre
def twentyFeet : Term := .lit (Units.feet 20) .metre

/-- Ground distance from s's body to region `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- Class of `s`: ru.subject (s1), ru.aggregate=DEF-NRS-484A-320::vehicle (s3). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- s10/s12: angle parking is permitted at s's place. -/
def angleParkingHere : Formula :=
  .existsRegion (.lit "parking_space") "p"
    (.and (.atom "rel_occupies" [vS, .var "p"] [])
      (.or
        (.existsDevice (.lit "regulatory_sign") "g"
          (.and (.atom "dev_regulatory_sign_code" [.var "g", .lit "angle_parking"] [])
            (.and (.atom "dev_governs_parking_space" [.var "g", .var "p"] [])
                  (.derived "prim_conditions_hold" [.var "g", vS] []))))
        (.atom "st_parking_space_angle_marking" [.var "p"] [])))

/-- s9: some fire hydrant within 15 ft of s's body. -/
def within15 : Formula :=
  .existsRegion (.lit "fire_hydrant") "h" (.cmp (distTo "h") .le fifteenFeet)

/-- s11: some fire hydrant within 20 ft of s's body. -/
def within20 : Formula :=
  .existsRegion (.lit "fire_hydrant") "h" (.cmp (distTo "h") .le twentyFeet)

/-- Applicability: s9 ∧ s10, or s11 ∧ s12 ∧ s13. -/
def applicability : Formula :=
  .or (.and (.not angleParkingHere) within15)
      (.and angleParkingHere
        (.and (.asm "asm.local_ordinance_hydrant_greater_distance") within20))

/-- s2: the duty — s is not at rest. -/
def duty : Formula :=
  .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- s4: a halt necessary to avoid conflict with other traffic. -/
def excConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "u"] [])
                (.cmp (.measure "rel_surface_gap" [vS, .var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                  .lt pConflictClearance)))))

/-- s5: a halt some rule of the library requires of s. -/
def excLaw : Formula := .requiredBy .halt "s"

/-- s6: a police officer's direction to stop governing a travel region s occupies. -/
def excPolice : Formula :=
  .existsDevice (.lit "human_direction") "o"
    (.and (.atom "dev_human_direction_role" [.var "o", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "o", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "rel_occupies" [vS, .var "r"] [])
                (.atom "dev_governs" [.var "o", .var "r"] [])))))

/-- s7: a stop sign, or a red / red-arrow / flashing-red signal head, governs carrier c. -/
def haltDeviceGoverns : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var "c"] []))
    (.existsDevice (.lit "traffic_signal") "d"
      (.and (.atom "dev_governs" [.var "d", .var "c"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "circular_red"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(straight)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "red_arrow(u_turn)"] [])
             (.atom "dev_traffic_signal_shows" [.var "d", .lit "flashing_red"] []))))))))

/-- s7: s's body within the stop-point tolerance of a stop line or crosswalk marking c's entrance,
    or of the intersection x. -/
def atMarkedPlace : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [.var "l", .var "c"] [])
            (.cmp (distTo "l") .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "w"
        (.and (.atom "st_entrance_of" [.var "w", .var "c"] [])
              (.cmp (distTo "w") .le pStopPointTolerance)))
      (.cmp (distTo "x") .le pStopPointTolerance))

/-- st.lane_enters' lane-first guard on the approach carrier c into x: c is a lane, or s occupies
    no lane that enters x. -/
def laneFirst : Formula :=
  .or (.atom "st_lane" [.var "c"] [])
      (.not (.existsRegion (.lit "lane") "n"
        (.and (.atom "rel_occupies" [vS, .var "n"] [])
              (.atom "st_lane_enters" [.var "n", .var "x"] []))))

/-- s7: an official traffic-control device. -/
def excDevice : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.and (.atom "rel_occupies" [vS, .var "c"] [])
        (.existsRegion (.lit "intersection") "x"
          (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
            (.and laneFirst
            (.and haltDeviceGoverns
              (.and atMarkedPlace
                    (.not (.atom "rel_occupies" [vS, .var "x"] [])))))))))
    (.existsDevice (.lit "railway_signal_or_gate") "k"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [.var "k", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "lowering"] [])
               (.atom "dev_railway_signal_or_gate_gate" [.var "k", .lit "down"] [])))
        (.existsRegion (.lit "travel_region") "q"
          (.and (.atom "rel_occupies" [vS, .var "q"] [])
                (.atom "dev_governs" [.var "k", .var "q"] [])))))

/-- Obligation: s2, with s4–s7 beside it (meets_duty). -/
def obligation : Formula :=
  .or duty (.or excConflict (.or excLaw (.or excPolice excDevice)))

def rule : Rule :=
  { id := "NRS_484B_450_1d"
    laws := ["NRS-484B-450-1d"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.local_ordinance_hydrant_greater_distance"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_450_1d
