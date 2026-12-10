/-
  NRS_484B_460 — NRS-484B-460

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (condition): Upon those highways which have official traffic-control devices permitting angle parking,
    s2 (subject): a person
    s3 (obligation): shall not stop, stand or park
    s4 (subject): a vehicle
    s5 (exception): other than at the angle to the curb or edge of the highway indicated by such devices.

  Elements (span → atoms, derived):
    s1: atoms ['dev.governs_parking_space', 'dev.regulatory_sign', 'rel.occupies', 'st.highway', 'st.on_way', 'st.parking_space'], derived []
    s2: atoms ['ru.subject'], derived []
    s3: atoms ['dev.governs', 'dev.human_direction', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.occupies', 'rel.surface_gap', 'st.intersection', 'st.travel_region'], derived ['drv.interaction.in_path_ahead', 'drv.motion.at_rest', 'drv.motion.standing', 'drv.position.halted_short_of_entrance_mark']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['dev.governs_parking_space', 'dev.regulatory_sign', 'kin.heading', 'rel.occupies', 'st.on_way', 'st.parking_space'], derived []

  How each span is written:
    s2, s4 (subject): the class of `s` is the judged road user (ru_subject) that is a member of the
      admitted aggregate DEF-NRS-484A-320::vehicle (one ru_aggregate atom, never expanded).
    s1 (condition): some highway h (a region of kind `highway`) that s's footprint overlaps
      (rel_occupies), on which (st_on_way) lies some parking space q (kind `parking_space`) whose
      angle is indicated by a device: its angle_marking is true, or some regulatory sign of code
      angle_parking governs it (dev_governs_parking_space).
    s3 (obligation): the prohibited halt is "at rest" (drv.motion.at_rest) or "standing"
      (drv.motion.standing), both with p.halt_speed_tolerance; the duty is that neither holds.
      The exceptions the word "stop" carries (DEF-NRS-484A-260) are disjuncts beside it:
        - conflict with other traffic: some road user o other than s whose centre approaches s's
          within p.conflict_horizon (prim_closest_approach_within) to a closest-approach centre
          distance below p.conflict_clearance (prim_closest_approach_distance), or that lies in s's
          path ahead (drv.interaction.in_path_ahead) at a surface gap (rel_surface_gap, the
          distance) of at most p.queue_standstill_gap;
        - a police officer's direction: a human_direction device of role police_officer and
          indication stop governing (dev_governs) a travel region s's footprint overlaps;
        - a device's direction to halt: s at rest at the stopping place of its approach through a
          travel region c into an intersection x (drv.position.halted_short_of_entrance_mark with
          p.halt_speed_tolerance, p.stop_point_tolerance) where c is governed by a stop sign, or by a
          traffic signal head showing circular_red, a red_arrow (any direction), flashing_red or
          circular_yellow;
        - a railway signal or gate governing a travel region s overlaps, its lights flashing or its
          gate lowering or down.
    s5 (exception, meets_duty, beside the duty): the s1 selection is written again (highway h that s
      overlaps, a parking space q lying on h), with s's footprint overlapping q, and q's angle
      indicated: by angle_marking true, with s's heading parallel to q's axis; or by an
      angle_parking regulatory sign governing q, the axis standing for the legend's angle where the
      legend states none or its stated angle differs from q's angle attribute by at most
      p.parking_angle_tolerance (definedWhen: unknown otherwise), with s's heading parallel to q's
      axis. Parallel: |heading · axis| ≥ p.stall_axis_heading_tolerance, both read normalised, so
      nose-in and backed-in alike.

  No reading of my own is declared: every choice above is the record's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_460

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vH : Arg := .var "h"
def vQ : Arg := .var "q"
def vG : Arg := .var "g"
def vO : Arg := .var "o"
def vD : Arg := .var "d"
def vR : Arg := .var "r"
def vC : Arg := .var "c"
def vX : Arg := .var "x"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pParkingAngleTolerance : Term := .param "p.parking_angle_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStallAxisHeadingTolerance : Term := .param "p.stall_axis_heading_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.subject (s2) and ru.aggregate=DEF-NRS-484A-320::vehicle (s4). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- An angle_parking regulatory sign `g` governs parking space `q`. -/
def angleSignGoverns (g q : Arg) : Formula :=
  .and (.atom "dev_regulatory_sign_code" [g, .lit "angle_parking"] [])
       (.atom "dev_governs_parking_space" [g, q] [])

/-- s1: the angle of parking space `q` is indicated by a device: an official angle marking, or an
    angle_parking sign governing it. -/
def angleIndicated (q : Arg) : Formula :=
  .or (.atom "st_parking_space_angle_marking" [q] [])
      (.existsDevice (.lit "regulatory_sign") "g" (angleSignGoverns vG q))

/-- Applicability (s1): s overlaps a highway h on which some parking space has its angle indicated. -/
def applicability : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, vH] [])
      (.existsRegion (.lit "parking_space") "q"
        (.and (.atom "st_on_way" [vQ, vH] []) (angleIndicated vQ))))

/-- s3: s halted — at rest, or standing. -/
def halted : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
      (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

/-- s3, stop's exception: halting necessary to avoid conflict with other traffic. -/
def conflictException : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.or
        (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt pConflictClearance))
        (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
              (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))))

/-- s3, stop's exception: in compliance with the directions of a police officer. -/
def policeException : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
                (.atom "dev_human_direction_indication" [vD, .lit "stop"] []))
      (.existsRegion (.lit "travel_region") "r"
        (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] []))))

/-- A traffic signal head shows an indication directing a halt. -/
def signalShowsHalt (g : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [g, .lit "circular_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(left)"] [])
  (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(right)"] [])
  (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(straight)"] [])
  (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(u_turn)"] [])
  (.or (.atom "dev_traffic_signal_shows" [g, .lit "flashing_red"] [])
       (.atom "dev_traffic_signal_shows" [g, .lit "circular_yellow"] []))))))

/-- s3, stop's exception: in compliance with a stop sign or a signal directing a halt at the
    stopping place of s's approach. -/
def deviceStopException : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, vC, vX]
              [pHaltSpeedTolerance, pStopPointTolerance])
        (.or (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [vG, vC] []))
             (.existsDevice (.lit "traffic_signal") "g"
               (.and (.atom "dev_governs" [vG, vC] []) (signalShowsHalt vG))))))

/-- s3, stop's exception: in compliance with a railway signal or gate. -/
def railwayException : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "g"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [vG, .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [vG, .lit "lowering"] [])
             (.atom "dev_railway_signal_or_gate_gate" [vG, .lit "down"] [])))
      (.existsRegion (.lit "travel_region") "r"
        (.and (.atom "dev_governs" [vG, vR] []) (.atom "rel_occupies" [vS, vR] []))))

/-- s5: s's heading parallel to space q's axis (either sense). -/
def parallelToAxis (q : Arg) : Formula :=
  .cmp (.abs (.add (.mul (.measure "kin_heading" [vS, .lit "x"]) (.measure "st_parking_space_axis" [q, .lit "x"]))
                   (.mul (.measure "kin_heading" [vS, .lit "y"]) (.measure "st_parking_space_axis" [q, .lit "y"]))))
       .ge pStallAxisHeadingTolerance

/-- s5: the sign's legend angle, where stated, agrees with the space's angle attribute. -/
def legendAgrees (g q : Arg) : Formula :=
  .or (.not (.atom "dev_regulatory_sign_legend_angle_stated" [g] []))
      (.cmp (.abs (.sub (.measure "dev_regulatory_sign_legend_angle" [g]) (.measure "st_parking_space_angle" [q])))
            .le pParkingAngleTolerance)

/-- s5 (meets_duty): s stands at the angle indicated, in a space q on the highway h it overlaps. -/
def atIndicatedAngle : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "rel_occupies" [vS, vH] [])
      (.existsRegion (.lit "parking_space") "q"
        (.and (.and (.atom "st_on_way" [vQ, vH] []) (.atom "rel_occupies" [vS, vQ] []))
          (.or (.and (.atom "st_parking_space_angle_marking" [vQ] []) (parallelToAxis vQ))
               (.existsDevice (.lit "regulatory_sign") "g"
                 (.and (angleSignGoverns vG vQ)
                       (.definedWhen (legendAgrees vG vQ) (parallelToAxis vQ))))))))

/-- Obligation: s3 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): other than at the angle to the curb or edge of the highway indicated by such devices. -/
def obligation : Formula :=
  .or (.not halted)
  (.or conflictException
  (.or policeException
  (.or deviceStopException
  (.or railwayException
       atIndicatedAngle))))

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
