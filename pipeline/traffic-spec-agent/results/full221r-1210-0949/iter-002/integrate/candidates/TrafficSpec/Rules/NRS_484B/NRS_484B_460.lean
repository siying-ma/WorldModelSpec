/-
  NRS_484B_460 — NRS-484B-460

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (condition): Upon those highways which have official traffic-control devices permitting angle parking,
    b2 (subject): a person
    b3 (obligation): shall not stop, stand or park
    b4 (subject): a vehicle
    b5 (exception): other than at the angle to the curb or edge of the highway indicated by such devices.

  Elements (span → atoms, derived):
    b1: atoms ['rel.occupies', 'st.highway', 'st.on_way', 'st.parking_space', 'dev.regulatory_sign', 'dev.governs_parking_space', 'prim.conditions_hold'], derived []
    b2: atoms ['ru.subject'], derived []
    b3: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    b4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b5: atoms ['kin.heading', 'st.parking_space', 'rel.occupies'], derived []

  How each span is written:
    b4: the class of `s` is `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    b2: `ru_subject s`, conjoined into the applicability (s is the road user judged).
    b1: `angleSpace p` — s occupies a parking space p that lies (`st_on_way`) on a highway h s
        occupies, p's `angle_marking` true or an `angle_parking` regulatory sign governing p
        (`dev_governs_parking_space`) with its conditions holding for s (`prim_conditions_hold`).
        The applicability is `ru_subject s ∧ ∃ parking_space p. angleSpace p`.
    b3: the duty is `¬(at_rest s ∧ ¬haltExcepted)`, `at_rest` the concept `drv.motion.at_rest` at
        p.halt_speed_tolerance. `haltExcepted` carries the exceptions of DEF-NRS-484A-260 as the
        record maps them:
          · another road user o (`¬ same o s`) in s's path ahead (`drv.interaction.in_path_ahead`)
            with body gap (`rel_surface_gap`, the distance) at most p.queue_standstill_gap, or
            whose centre approaches s's within p.conflict_horizon (`prim_closest_approach_within`)
            to a closest-approach distance below p.conflict_clearance;
          · a police officer's `stop` direction (`dev_human_direction` role/indication) governing
            (`dev_governs`) a travel region s occupies;
          · a stop sign, or a traffic signal showing circular_red, red_arrow(any direction) or
            flashing_red, governing a travel region c s occupies that enters (`st_lane_enters`)
            an intersection x s does not occupy, s's body within p.stop_point_tolerance
            (`st_region_geometry_distance`) of a stop line or a crosswalk marking c's entrance
            (`st_entrance_of`) or of x.
    b5 (meets_duty, beside the duty): `atAngle` — for every parking space p selected by the whole
        selection `angleSpace p` again, defined only where p's angle_marking is true, the absolute
        dot product of s's heading and p's axis is at least p.stall_axis_heading_tolerance.
    The obligation is `duty ∨ atAngle`.

  Choices: the red arrow the record names without a direction is written for every arrow
  direction (one leaf of one enumeration); no further reading was chosen.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_460

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStallAxisHeadingTolerance : Term := .param "p.stall_axis_heading_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vP : Arg := .var "p"
def vH : Arg := .var "h"
def vD : Arg := .var "d"
def vO : Arg := .var "o"
def vR : Arg := .var "r"
def vC : Arg := .var "c"
def vX : Arg := .var "x"
def vL : Arg := .var "l"
def vW : Arg := .var "w"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- b1: the parking space `p` (bound by the caller) is one the devices mark or govern for angle
    parking, lying on a highway s's footprint overlaps, and s's footprint overlaps it. -/
def angleSpace : Formula :=
  .and (.atom "rel_occupies" [vS, vP] [])
    (.and
      (.existsRegion (.lit "highway") "h"
        (.and (.atom "rel_occupies" [vS, vH] []) (.atom "st_on_way" [vP, vH] [])))
      (.or (.atom "st_parking_space_angle_marking" [vP] [])
        (.existsDevice (.lit "regulatory_sign") "d"
          (.and (.atom "dev_regulatory_sign_code" [vD, .lit "angle_parking"] [])
            (.and (.atom "dev_governs_parking_space" [vD, vP] [])
              (.derived "prim_conditions_hold" [vD, vS] []))))))

/-- Applicability: b1 (condition): Upon those highways which have official traffic-control devices permitting angle parking, -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "parking_space") "p" angleSpace)

/-- b3: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- b3 exception: conflict with other traffic. -/
def conflictExcepted : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
          (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt
            pConflictClearance))))

/-- b3 exception: a police officer's stop direction governing a travel region s occupies. -/
def officerExcepted : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] [])))))

/-- b3 exception: the device `d` (bound by the caller) governs a carrier c s occupies that enters an
    intersection x, s off x and within the stop-point tolerance of c's stop line or crosswalk or of x. -/
def deviceHaltAt : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.and (.atom "dev_governs" [vD, vC] [])
        (.existsRegion (.lit "intersection") "x"
          (.and (.atom "st_lane_enters" [vC, vX] [])
            (.and (.not (.atom "rel_occupies" [vS, vX] []))
              (.or
                (.existsRegion (.lit "stop_line") "l"
                  (.and (.atom "st_entrance_of" [vL, vC] [])
                    (.cmp (.measure "st_region_geometry_distance" [vS, vL]) .le pStopPointTolerance)))
                (.or
                  (.existsRegion (.lit "crosswalk") "w"
                    (.and (.atom "st_entrance_of" [vW, vC] [])
                      (.cmp (.measure "st_region_geometry_distance" [vS, vW]) .le pStopPointTolerance)))
                  (.cmp (.measure "st_region_geometry_distance" [vS, vX]) .le pStopPointTolerance))))))))

def redShown : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
            (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])))))

/-- b3 exception: an official traffic-control device directing the halt. -/
def deviceExcepted : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" deviceHaltAt)
    (.existsDevice (.lit "traffic_signal") "d" (.and redShown deviceHaltAt))

def haltExcepted : Formula :=
  .or conflictExcepted (.or officerExcepted deviceExcepted)

/-- b3: the prohibited halt. -/
def duty : Formula := .not (.and atRest (.not haltExcepted))

/-- b5: s stands at the angle indicated, at every angle-parking space selected as in b1. -/
def atAngle : Formula :=
  .forallRegion (.lit "parking_space") "p"
    (.implies angleSpace
      (.definedWhen (.atom "st_parking_space_angle_marking" [vP] [])
        (.cmp
          (.abs (.add
            (.mul (.measure "kin_heading" [vS, .lit "x"]) (.measure "st_parking_space_axis" [vP, .lit "x"]))
            (.mul (.measure "kin_heading" [vS, .lit "y"]) (.measure "st_parking_space_axis" [vP, .lit "y"]))))
          .ge pStallAxisHeadingTolerance)))

/-- Obligation: b3 (obligation): shall not stop, stand or park; b5 (exception, meets_duty: beside the duty): other than at the angle to the curb or edge of the highway indicated by such devices. -/
def obligation : Formula := .or duty atAngle

def rule : Rule :=
  { id := "NRS_484B_460"
    laws := ["NRS-484B-460"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_460
