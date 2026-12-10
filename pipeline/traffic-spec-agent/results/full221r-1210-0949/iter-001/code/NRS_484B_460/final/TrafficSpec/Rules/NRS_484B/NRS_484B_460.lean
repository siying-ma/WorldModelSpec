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
    b2: `ru_subject s`, conjoined into the applicability.
    b1: `angleSpace p` — s's footprint overlaps parking space p (rel_occupies), p lies on a highway h
        (st_on_way p h) whose extent s's footprint overlaps (rel_occupies s h), and p's
        angle_marking is true, or an angle_parking regulatory sign governs p
        (dev_governs_parking_space) with its conditions holding for s (prim_conditions_hold). The
        applicability is that some parking space so selected exists.
    b3: violated only where s is at rest (drv.motion.at_rest, p.halt_speed_tolerance) and none of
        the halt exceptions DEF-NRS-484A-260 carries holds:
        - conflict: some other road user o lies in s's path ahead (drv.interaction.in_path_ahead)
          with the body gap (rel_surface_gap, the distance read) at most p.queue_standstill_gap, or
          approaches s within p.conflict_horizon (prim_closest_approach_within) to a closest-approach
          centre distance below p.conflict_clearance (prim_closest_approach_distance);
        - police: a human_direction device of role police_officer showing stop governs a travel
          region s occupies;
        - device: a stop sign, or a traffic signal showing circular_red, a red_arrow (any of its four
          directions, one atom's values in one disjunction) or flashing_red, governs a travel region
          c s occupies that enters an intersection x (st_lane_enters c x), s does not occupy x, and
          s's body lies within p.stop_point_tolerance (st_region_geometry_distance) of x, or of a
          stop line or crosswalk marking c's entrance (st_entrance_of).
    b5 (meets_duty, beside the duty): for every parking space p the applicability's whole selection
        selects (restated in the obligation, `angleSpace p`), defined only where p's angle_marking
        is true (definedWhen), |heading(s)·axis(p)| ≥ p.stall_axis_heading_tolerance.

  Choices the record left open:
    - b5 is written for every selected space (forallRegion … implies), not for some: the duty is
      owed through each angle-parking space s occupies, never through the one favouring s.
    - The lane-first guard of st.lane_enters (a roadway is an approach carrier only where no
      occupied lane enters the intersection) is not written: st.lane is not claimed; the carrier
      ranges over st.travel_region as the record maps it.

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

def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- b1: parking space `p` is one the devices permitting angle parking mark or govern, on a highway s
    is on, and s's footprint overlaps it. -/
def angleSpace (p : String) : Formula :=
  .and (occ "s" p)
    (.and
      (.existsRegion (.lit "highway") "h"
        (.and (occ "s" "h") (.atom "st_on_way" [.var p, .var "h"] [])))
      (.or (.atom "st_parking_space_angle_marking" [.var p] [])
        (.existsDevice (.lit "regulatory_sign") "dap"
          (.and (.atom "dev_regulatory_sign_code" [.var "dap", .lit "angle_parking"] [])
            (.and (.atom "dev_governs_parking_space" [.var "dap", .var p] [])
              (.derived "prim_conditions_hold" [.var "dap", vS] []))))))

/-- Applicability: b1 (condition): Upon those highways which have official traffic-control devices permitting angle parking, -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "parking_space") "p" (angleSpace "p"))

/-- b3: s halted. -/
def halted : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- b3, DEF-NRS-484A-260: necessary to avoid conflict with other traffic. -/
def conflictException : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
            .lt pConflictClearance))))

/-- b3, DEF-NRS-484A-260: in compliance with the directions of a police officer. -/
def policeException : Formula :=
  .existsDevice (.lit "human_direction") "dh"
    (.and (.atom "dev_human_direction_role" [.var "dh", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "dh", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "rp"
          (.and (.atom "dev_governs" [.var "dh", .var "rp"] []) (occ "s" "rp")))))

def shows (d i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []

/-- A signal head showing a red indication. -/
def redShown (d : String) : Formula :=
  .or (shows d "circular_red")
    (.or (shows d "flashing_red")
      (.or (shows d "red_arrow(left)")
        (.or (shows d "red_arrow(right)")
          (.or (shows d "red_arrow(straight)") (shows d "red_arrow(u_turn)")))))

def nearMark (c x : String) : Formula :=
  .or (.cmp (.measure "st_region_geometry_distance" [vS, .var x]) .le pStopPointTolerance)
    (.or
      (.existsRegion (.lit "stop_line") "sl"
        (.and (.atom "st_entrance_of" [.var "sl", .var c] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "sl"]) .le pStopPointTolerance)))
      (.existsRegion (.lit "crosswalk") "cw"
        (.and (.atom "st_entrance_of" [.var "cw", .var c] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "cw"]) .le pStopPointTolerance))))

/-- b3, DEF-NRS-484A-260: in compliance with an official traffic-control device. -/
def deviceException : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ "s" "c")
      (.existsRegion (.lit "intersection") "x"
        (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
          (.and (.not (occ "s" "x"))
            (.and
              (.or
                (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var "c"] []))
                (.existsDevice (.lit "traffic_signal") "dt"
                  (.and (.atom "dev_governs" [.var "dt", .var "c"] []) (redShown "dt"))))
              (nearMark "c" "x"))))))

/-- b5: s stands at the angle the markings of every selected space indicate. -/
def atIndicatedAngle : Formula :=
  .forallRegion (.lit "parking_space") "p"
    (.implies (angleSpace "p")
      (.definedWhen (.atom "st_parking_space_angle_marking" [.var "p"] [])
        (.cmp
          (.abs (.add
            (.mul (.measure "kin_heading" [vS, .lit "x"]) (.measure "st_parking_space_axis" [.var "p", .lit "x"]))
            (.mul (.measure "kin_heading" [vS, .lit "y"]) (.measure "st_parking_space_axis" [.var "p", .lit "y"]))))
          .ge pStallAxisHeadingTolerance)))

/-- Obligation: b3 (obligation): shall not stop, stand or park; b5 (exception, meets_duty: beside the duty): other than at the angle to the curb or edge of the highway indicated by such devices. -/
def obligation : Formula :=
  .or (.not halted)
    (.or conflictException
      (.or policeException
        (.or deviceException atIndicatedAngle)))

def rule : Rule :=
  { id := "NRS_484B_460"
    laws := ["NRS-484B-460"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction, .standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_460
