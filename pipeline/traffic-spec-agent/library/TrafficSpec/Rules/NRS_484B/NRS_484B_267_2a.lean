/-
  NRS_484B_267_2a — NRS-484B-267-2a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    q1 (trigger): 2. Upon approaching
    q2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency
    q3 (trigger): which is moving or preparing to move in any direction
    q4 (trigger): including, without limitation, arriving at or leaving the scene of a crash or other incident
    q5 (trigger): and making use of flashing lights meeting the requirements of
    q6 (reference): subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3]
    q7 (subject): the driver of any other vehicle shall
    q8 (exception): except when otherwise directed by a law enforcement officer
    q9 (obligation): (a) Decrease the speed of his or her vehicle
    q10 (reference): to a speed that is reasonable and proper, pursuant to the criteria set forth in subsection 1 of NRS 484B.600 [NRS-484B-600-1a]
    sup1 (definitional): 4. As used in this section, “preparing to move” means any indication that is visible to an approaching driver that an authorized emergency vehicle or an official vehicle of a regulatory agency is about to move, including, without limitation:
    sup2 (definitional): (a) A movement of the vehicle;
    sup3 (definitional): or (b) The use of hand signals by the driver of the vehicle.

  Elements (span → atoms, derived):
    q1: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance'], derived []
    q2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    q3: atoms [], derived ['drv.motion.at_rest']
    q5: atoms ['sig.warning_lamp'], derived [], borrowing ['q6']
    q7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    q8: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    q9: atoms ['kin.speed', 'kin.accel_longitudinal'], derived []
    sup1: atoms ['rel.visible', 'sig.turn_indicator', 'ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    sup2: atoms [], derived ['drv.motion.at_rest']
    sup3: atoms ['sig.hand_signal'], derived []

  Compositions (span → node, as, map):
    q10: NRS_484B_600_1a as compliance map {'s': 's'}

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    q6: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each is written:
    q7: class of s is ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    q2/sup1: a road user e (existsUser, not the same as s) with ru_aggregate(e,
      DEF-NRS-484A-020::authorized_emergency_vehicle), or ru_official_vehicle(e) and
      ru_official_vehicle_kind(e, regulatory_agency). sup1 names the same e, so it is one quantifier.
    q5 (q6): sig_warning_lamp(e, red, flashing, front).
    q3/sup2: not drv_motion_at_rest(e) with p.halt_speed_tolerance.
    sup1/sup3: rel_visible(s, e) and (sig_hand_signal(e) ≠ no_signal, or sig_turn_indicator(e)
      left or right).
    q1: prim_closest_approach_within(s, e, horizon) and prim_closest_approach_distance(s, e,
      horizon) ≤ p.siren_warning_clearance.
    q8 (lifts_duty, negated in the applicability): some human_direction device d with role
      police_officer, governing (dev_governs) a travel_region r that s occupies (rel_occupies),
      whose indication is neither stop nor slow. The record's "proceed or turn" is written as the
      complement of the indications it calls consistent with the duty (stop, slow): HumanIndication
      has exactly stop, proceed, slow and turn(dir), so the two agree wherever the indication is
      observed and are unknown alike where it is not; no reading is chosen.
    q9/q10: .rule NRS_484B_600_1a {s ↦ s}, or kin_accel_longitudinal(s) ≤ −p.deceleration_resolution.
      kin.speed is read through drv.motion.at_rest.
  No reading beyond the record's was chosen: `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_2a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- The emergency or official vehicle approached, bound by the applicability's quantifier. -/
def vE : Arg := .var "e"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- q2 / sup1: e is an authorized emergency vehicle, or an official vehicle of kind regulatory_agency. -/
def emergencyOrRegulatory : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- q5 (borrowing q6, DEF-NRS-484A-480-3): a lit warning lamp of e, red, flashing, facing front. -/
def flashingRedFront : Formula :=
  .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- q3 / sup2: e is moving — not at rest. -/
def eMoving : Formula := .not (.derived "drv_motion_at_rest" [vE] [pHaltSpeedTolerance])

/-- q3 / sup1 / sup3: e is preparing to move — visible from s and showing a hand signal of its
    driver, or its turn indicator left or right. -/
def ePreparing : Formula :=
  .and (.atom "rel_visible" [vS, vE] [])
       (.or (.not (.atom "sig_hand_signal" [vE, .lit "no_signal"] []))
            (.or (.atom "sig_turn_indicator" [vE, .lit "left"] [])
                 (.atom "sig_turn_indicator" [vE, .lit "right"] [])))

/-- q1: s approaches e within the horizon, to a closest centre distance within the clearance. -/
def approaching : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vE] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vE] [pSirenWarningHorizon])
             .le pSirenWarningClearance)

/-- q8 (lifts_duty): a person in the role police_officer governing a travel region s occupies
    indicates proceed or turn — written as an indication that is neither stop nor slow. -/
def directedOtherwise : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.existsRegion (.lit "travel_region") "r"
               (.and (.atom "rel_occupies" [vS, .var "r"] [])
                     (.atom "dev_governs" [.var "d", .var "r"] [])))
            (.not (.or (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
                       (.atom "dev_human_direction_indication" [.var "d", .lit "slow"] [])))))

/-- Applicability: q1 (trigger): 2. Upon approaching; q2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; q3 (trigger): which is moving or preparing to move in any direction; q4 (trigger): including, without limitation, arriving at or leaving the scene of a crash or other incident; q5 (trigger): and making use of flashing lights meeting the requirements of; q8 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer -/
def applicability : Formula :=
  .and
    (.existsUser "e"
      (.and (.not (.same vE vS))
        (.and emergencyOrRegulatory
          (.and flashingRedFront
            (.and (.or eMoving ePreparing)
                  approaching)))))
    (.not directedOtherwise)

/-- Obligation: q9 (obligation): (a) Decrease the speed of his or her vehicle; q10 (compliance
    with NRS_484B_600_1a): compliant where s's speed is reasonable and proper, or where s is
    decreasing its speed (longitudinal acceleration at most minus the resolution). -/
def obligation : Formula :=
  .or (.rule "NRS_484B_600_1a" [("s", "s")])
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pDecelerationResolution))

def rule : Rule :=
  { id := "NRS_484B_267_2a"
    laws := ["NRS-484B-267-2a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The words are examples ('including, without limitation') of an emergency vehicle moving or preparing to move: arriving at or leaving a scene is moving, so the duty is the same whether or not they hold."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_2a
