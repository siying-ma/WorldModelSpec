/-
  NRS_484B_267_2c — NRS-484B-267-2c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 2. Upon approaching
    t2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency
    t3 (trigger): which is moving or preparing to move in any direction
    t4 (trigger): including, without limitation, arriving at or leaving the scene of a crash or other incident
    t5 (trigger): and making use of flashing lights meeting the requirements of
    t6 (reference): subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3]
    t7 (subject): the driver of any other vehicle shall
    t8 (exception): except when otherwise directed by a law enforcement officer
    c1 (standard): (c) Be prepared
    c0 (obligation): to stop
    d1 (condition): 4. As used in this section, “preparing to move” means any indication that is visible to an approaching driver that an authorized emergency vehicle or an official vehicle of a regulatory agency is about to move, including, without limitation:
    d2 (condition): (a) A movement of the vehicle;
    d3 (condition): or (b) The use of hand signals by the driver of the vehicle.

  Elements (span → atoms, derived):
    t1: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance'], derived []
    t2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    t3: atoms [], derived ['drv.motion.at_rest']
    t5: atoms ['sig.warning_lamp'], derived [], borrowing ['t6']
    t7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t8: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    c0: atoms [], derived ['drv.motion.at_rest']
    d1: atoms ['rel.visible', 'ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle', 'sig.turn_indicator'], derived []
    d2: atoms [], derived ['drv.motion.at_rest']
    d3: atoms ['sig.hand_signal'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    t6: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each is written:
    t7: s's class is ru_aggregate DEF-NRS-484A-320::vehicle; 'other' is `not (same s e)`.
    t2/d1: e carries ru_aggregate DEF-NRS-484A-020::authorized_emergency_vehicle, or the class
        atom ru_official_vehicle with ru_official_vehicle_kind regulatory_agency.
    t5/t6: sig_warning_lamp e red flashing front.
    t3/d2: not drv_motion_at_rest e (p.halt_speed_tolerance); or preparing to move (d1, d3):
        rel_visible s e and (hand signal other than no_signal, or turn indicator left / right).
    t1: prim_closest_approach_within s e (p.siren_warning_horizon) and
        prim_closest_approach_distance s e (same horizon) < p.siren_warning_clearance.
    t8 (lifts_duty): applicability negates: some human_direction device of role police_officer,
        giving any indication (each spelling of HumanIndication, turn(dir) for every ArrowDir),
        governs a travel_region that s occupies. It speaks of s, not of e: applicability only.
    c1/c0 (surrogate): for every e of the same selection lying in s's path ahead
        (drv_interaction_in_path_ahead s e): drv_motion_at_rest s, or
        speed·speed ≤ (decel + decel)·(rel_surface_gap s e − speed·p.perception_reaction_time);
        the gap is the distance between the bodies (no component selector); "2 times" written as
        a sum so that no bare literal enters.
  No choices beyond the record: no narrowings of this session.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_2c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPerceptionReactionTime : Term := .param "p.perception_reaction_time"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"
def pStoppingDecelerationDry : Term := .param "p.stopping_deceleration_dry"

def zeroMetres : Term := .lit Q.zero .metre

/-- The other road user `e` (the emergency or regulatory vehicle) and the officer device `d`, region `r`. -/
def vE : Arg := .var "e"
def vD : Arg := .var "d"
def vR : Arg := .var "r"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (t7). -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t2 / d1: an authorized emergency vehicle, or an official vehicle of kind regulatory_agency. -/
def emergencyOrRegulatory : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- t5 + t6 (borrowed): at least one flashing red warning lamp visible from the front, lit. -/
def flashingRedFront : Formula :=
  .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- d1 / d3: an indication visible to s that e is about to move: a hand signal given on e, or its
    turn indicator showing left or right. -/
def preparingToMove : Formula :=
  .and (.atom "rel_visible" [vS, vE] [])
       (.or (.not (.atom "sig_hand_signal" [vE, .lit "no_signal"] []))
            (.or (.atom "sig_turn_indicator" [vE, .lit "left"] [])
                 (.atom "sig_turn_indicator" [vE, .lit "right"] [])))

/-- t3 / d2: e moving (not at rest), or preparing to move. -/
def movingOrPreparing : Formula :=
  .or (.not (.derived "drv_motion_at_rest" [vE] [pHaltSpeedTolerance])) preparingToMove

/-- t1: s approaching e: the centres approach within the horizon, to below the clearance. -/
def approaching : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vE] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vE] [pSirenWarningHorizon]) .lt
             pSirenWarningClearance)

/-- The selection of e (t1, t2, t3, t5, d1–d3), e other than s (t7 'other'). -/
def emergencySelection : Formula :=
  .and (.not (.same vS vE))
    (.and emergencyOrRegulatory
      (.and flashingRedFront
        (.and movingOrPreparing approaching)))

/-- t8: a police officer, giving any indication, directs traffic in a travel region s occupies. -/
def directedByOfficer : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and (.or (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
             (.or (.atom "dev_human_direction_indication" [vD, .lit "proceed"] [])
             (.or (.atom "dev_human_direction_indication" [vD, .lit "slow"] [])
             (.or (.atom "dev_human_direction_indication" [vD, .lit "turn(left)"] [])
             (.or (.atom "dev_human_direction_indication" [vD, .lit "turn(right)"] [])
             (.or (.atom "dev_human_direction_indication" [vD, .lit "turn(straight)"] [])
                  (.atom "dev_human_direction_indication" [vD, .lit "turn(u_turn)"] [])))))))
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] [])))))

/-- Applicability: t1 (trigger): 2. Upon approaching; t2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; t3 (trigger): which is moving or preparing to move in any direction; t4 (trigger): including, without limitation, arriving at or leaving the scene of a crash or other incident; t5 (trigger): and making use of flashing lights meeting the requirements of; t8 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer; d1 (condition): 4. As used in this section, “preparing to move” means any indication that is visible to an approaching driver that an authorized emergency vehicle or an official vehicle of a regulatory agency is about to move, including, without limitation:; d2 (condition): (a) A movement of the vehicle;; d3 (condition): or (b) The use of hand signals by the driver of the vehicle. -/
def applicability : Formula :=
  .and (.existsUser "e" emergencySelection) (.not directedByOfficer)

/-- c1 surrogate: speed² ≤ 2·decel·(gap − speed·reaction time); "2·decel" written as decel + decel. -/
def speedS : Term := .measure "kin_speed" [vS]
def preparedToStop : Formula :=
  .cmp (.mul speedS speedS) .le
       (.mul (.add pStoppingDecelerationDry pStoppingDecelerationDry)
             (.sub (.measure "rel_surface_gap" [vS, vE]) (.mul speedS pPerceptionReactionTime)))

/-- Obligation: c1 (standard): (c) Be prepared; c0 (obligation): to stop -/
def obligation : Formula :=
  .forallUser "e"
    (.implies (.and emergencySelection (.derived "drv_interaction_in_path_ahead" [vS, vE] []))
      (.or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]) preparedToStop))

def rule : Rule :=
  { id := "NRS_484B_267_2c"
    laws := ["NRS-484B-267-2c"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "Be prepared"
          concepts := ["drv.interaction.in_path_ahead", "kin.speed", "rel.surface_gap"]
          params := ["p.perception_reaction_time", "p.stopping_deceleration_dry"]
          convention := "stopping-distance model: a vehicle is prepared to stop for an emergency vehicle lying in its path ahead (drv.interaction.in_path_ahead s e) where the distance it travels during a perception-reaction time at its speed (kin.speed) plus its braking distance at a firm dry-pavement deceleration does not exceed the gap between the bodies (rel.surface_gap); written without division: speed squared at most twice the deceleration times (gap minus speed times the reaction time). An emergency vehicle not in the path ahead calls for no stop."
          surrogate := true } ]
    residues := ["examples of a vehicle moving in any direction: a vehicle arriving at or leaving a scene is moving, so the duty is the same whether or not these words hold"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_2c
