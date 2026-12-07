/-
  NRS_484B_450_1d — NRS-484B-450-1d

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
    p1 (condition): (d) Within 15 feet of a fire hydrant
    p2 (condition): in a place where parallel parking is permitted
    p3 (condition): or within 20 feet of a fire hydrant
    p4 (condition): if angle parking is permitted
    p5 (condition): and a local ordinance requires the greater distance;

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.intersection', 'st.travel_region'], derived ['drv.position.halted_short_of_entrance_mark']
    p1: atoms ['st.fire_hydrant', 'st.region_geometry'], derived []
    p2: atoms ['dev.governs', 'dev.regulatory_sign', 'prim.conditions_hold', 'rel.occupies', 'st.curb_zone', 'st.travel_region', 'dev.governs_parking_space', 'st.parking_space'], derived []
    p3: atoms ['st.fire_hydrant', 'st.region_geometry'], derived []
    p4: atoms ['dev.governs_parking_space', 'dev.regulatory_sign', 'prim.conditions_hold', 'rel.occupies', 'st.parking_space'], derived []

  How each is written:
    s1  `ru_subject s`, conjoined into the applicability: the rule judges the subject's conduct.
    s3  the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s2  the duty: neither `drv_motion_at_rest s` nor `drv_motion_standing s`, both with
        p.halt_speed_tolerance.
    s4  (meets_duty, beside the duty) some road user `t` other than `s`, of the aggregate
        DEF-NRS-484A-285::traffic, either in `s`'s path ahead (`drv_interaction_in_path_ahead s t`)
        with the surface gap between the bodies at most p.queue_standstill_gap, or approaching `s`
        within p.conflict_horizon (`prim_closest_approach_within`) to a closest-approach centre
        distance below p.conflict_clearance (`prim_closest_approach_distance`).
    s5  (meets_duty) `requiredBy .halt "s"`, as the node's rule_sets entry states.
    s6  (meets_duty) a human_direction device of role police_officer and indication stop governing
        a travel region `s` occupies.
    s7  (meets_duty) `s` halted short of the entrance mark of a travel region `c` it occupies into an
        intersection `x`, while a stop sign, or a traffic signal showing circular_red, red_arrow (each
        direction: left, right, straight, u_turn) or flashing_red, governs `c`; or a railway signal or
        gate, lights flashing or gate lowering or down, governing a travel region `s` occupies.
    p1/p3  some fire hydrant `f` whose ground distance from `s`'s body (`st_region_geometry_distance`)
        is at most 15 ft (p1) / 20 ft (p3), written through `Units.feet`.
    p2  parallel parking permitted: no regulatory sign of code no_parking, no_standing or no_stopping
        whose conditions hold for `s` governs a travel region `s` occupies; `s` occupies no curb zone
        of kind no_parking, no_stopping or fire_lane; and angle parking is not permitted (p4).
    p4  `s` occupies a parking space that an angle_parking regulatory sign whose conditions hold
        governs (`dev_governs_parking_space`), or whose angle_marking is true.
    p5  the assumption asm.local_ordinance_greater_hydrant_distance, conjoined to the p3/p4 branch.

  No choice beyond the record's was made; no narrowing is declared.

  Literals the text states (each written through its Units constructor):
    p1: 15 ft — 15 feet
    p3: 20 ft — 20 feet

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

/-- The literals of spans p1 and p3. -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre
def twentyFeet : Term := .lit (Units.feet 20) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- p1 / p3: some fire hydrant within `d` of `s`'s body. -/
def hydrantWithin (d : Term) : Formula :=
  .existsRegion (.lit "fire_hydrant") "f"
    (.cmp (.measure "st_region_geometry_distance" [vS, .var "f"]) .le d)

/-- p4: angle parking is permitted at `s`'s place. -/
def anglePermitted : Formula :=
  .existsRegion (.lit "parking_space") "p"
    (.and (.atom "rel_occupies" [vS, .var "p"] [])
      (.or
        (.existsDevice (.lit "regulatory_sign") "a"
          (.and (.atom "dev_regulatory_sign_code" [.var "a", .lit "angle_parking"] [])
            (.and (.derived "prim_conditions_hold" [.var "a", vS] [])
              (.atom "dev_governs_parking_space" [.var "a", .var "p"] []))))
        (.atom "st_parking_space_angle_marking" [.var "p"] [])))

/-- p2: no prohibiting regulatory sign whose conditions hold governs a travel region `s` occupies. -/
def noProhibitingSign : Formula :=
  .not (.existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "regulatory_sign") "d"
        (.and
          (.or (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_parking"] [])
            (.or (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_standing"] [])
              (.atom "dev_regulatory_sign_code" [.var "d", .lit "no_stopping"] [])))
          (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
            (.atom "dev_governs" [.var "d", .var "r"] []))))))

/-- p2: `s` overlaps no curb zone of kind no_parking, no_stopping or fire_lane. -/
def noProhibitingCurb : Formula :=
  .not (.existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, .var "z"] [])
      (.or (.atom "st_curb_zone_kind" [.var "z", .lit "no_parking"] [])
        (.or (.atom "st_curb_zone_kind" [.var "z", .lit "no_stopping"] [])
          (.atom "st_curb_zone_kind" [.var "z", .lit "fire_lane"] [])))))

/-- p2: parallel parking is permitted at `s`'s place. -/
def parallelPermitted : Formula :=
  .and noProhibitingSign (.and noProhibitingCurb (.not anglePermitted))

/-- Applicability: p1 (condition): (d) Within 15 feet of a fire hydrant; p2 (condition): in a place where parallel parking is permitted; p3 (condition): or within 20 feet of a fire hydrant; p4 (condition): if angle parking is permitted; p5 (condition): and a local ordinance requires the greater distance; -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.or
      (.and (hydrantWithin fifteenFeet) parallelPermitted)
      (.and (hydrantWithin twentyFeet)
        (.and anglePermitted (.asm "asm.local_ordinance_greater_hydrant_distance"))))

/-- s2: neither at rest nor standing. -/
def duty : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
    (.not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

/-- s4: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "t"
    (.and (.not (.same vS (.var "t")))
      (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- s5: in compliance with law. -/
def complianceWithLaw : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def policeDirection : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
          (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
            (.atom "dev_governs" [.var "h", .var "r"] [])))))

/-- s7: a traffic signal head `g` showing a red indication. -/
def signalShowsRed (g : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var g, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var g, .lit "red_arrow(u_turn)"] [])
            (.atom "dev_traffic_signal_shows" [.var g, .lit "flashing_red"] [])))))

/-- s7: an official traffic-control device. -/
def deviceCompliance : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.and (.atom "rel_occupies" [vS, .var "c"] [])
        (.existsRegion (.lit "intersection") "x"
          (.and
            (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
              [pHaltSpeedTolerance, pStopPointTolerance])
            (.or
              (.existsDevice (.lit "stop_sign") "k"
                (.atom "dev_governs" [.var "k", .var "c"] []))
              (.existsDevice (.lit "traffic_signal") "g"
                (.and (.atom "dev_governs" [.var "g", .var "c"] []) (signalShowsRed "g"))))))))
    (.existsRegion (.lit "travel_region") "w"
      (.and (.atom "rel_occupies" [vS, .var "w"] [])
        (.existsDevice (.lit "railway_signal_or_gate") "y"
          (.and (.atom "dev_governs" [.var "y", .var "w"] [])
            (.or (.atom "dev_railway_signal_or_gate_lights" [.var "y", .lit "flashing"] [])
              (.or (.atom "dev_railway_signal_or_gate_gate" [.var "y", .lit "lowering"] [])
                (.atom "dev_railway_signal_or_gate_gate" [.var "y", .lit "down"] [])))))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or duty
    (.or avoidConflict
      (.or complianceWithLaw
        (.or policeDirection deviceCompliance)))

def rule : Rule :=
  { id := "NRS_484B_450_1d"
    laws := ["NRS-484B-450-1d"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.local_ordinance_greater_hydrant_distance"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1d
