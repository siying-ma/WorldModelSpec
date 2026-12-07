/-
  NRS_484B_267_2d — NRS-484B-267-2d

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
    x1 (condition): (d) If the authorized emergency vehicle or official vehicle of a regulatory agency is moving in the same direction of travel as the driver
    x0 (obligation): not drive abreast of or overtake the authorized emergency vehicle or official vehicle of a regulatory agency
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
    x1: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle', 'rel.same_direction'], derived ['drv.motion.at_rest']
    x0: atoms ['rel.longitudinal_overlap'], derived ['drv.motion.at_rest', 'drv.interaction.passes_from_behind']
    d1: atoms ['rel.visible', 'ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle', 'sig.turn_indicator'], derived []
    d2: atoms [], derived ['drv.motion.at_rest']
    d3: atoms ['sig.hand_signal'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    t6: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each span is written (coding session):
    t7: class of s, ru_aggregate s DEF-NRS-484A-320::vehicle; 'other' is `not (same s e)`.
    t2: e carries the authorized-emergency-vehicle aggregate, or ru_official_vehicle with
        ru_official_vehicle_kind regulatory_agency.
    t5/t6: sig_warning_lamp e red flashing front.
    t1: prim_closest_approach_within s e (horizon) and prim_closest_approach_distance s e below
        the clearance.
    t3/d1–d3: not at_rest e, or (rel_visible s e and (hand signal other than no_signal, or turn
        indicator left or right)).
    x1: not at_rest e and rel_same_direction s e.
    t8 (lifts_duty): negated in the applicability: a human_direction device of role police_officer
        giving any indication (every HumanIndication spelling) governs a travel region s occupies.
    x0: for every e of the same selection (restated in the obligation), not (s not at rest and
        rel_longitudinal_overlap s e > 0), and not passes_from_behind s e.
  Gate run 1: VACUOUS on the d1/d3 leaves: given x1 (e moving), the 'preparing to move' disjunct
  of t3 can never decide anything. Reported as a defect of the node in task_result.md.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_2d

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- The emergency or regulatory-agency vehicle the duty speaks of: a quantifier variable. -/
def vE : Arg := .var "e"

/-- d2, t3, x1, x0: `drv.motion.at_rest` of a road user, with the halt speed tolerance. -/
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t2 (and the vehicle named in x1, d1): an authorized emergency vehicle, or an official vehicle
    of kind regulatory_agency. -/
def emergencyOrRegulatory : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- t5 with t6's borrowed words: a lit warning lamp, red, flashing, facing front. -/
def flashingRedFront : Formula :=
  .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- t1: s approaches e — the centres approach within the horizon, to within the clearance. -/
def approaching : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vE] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vE] [pSirenWarningHorizon]) .lt
             pSirenWarningClearance)

/-- t3 with d1–d3: e is moving (not at rest), or preparing to move: visible from s, with a hand
    signal given on it or its turn indicator showing left or right. -/
def movingOrPreparing : Formula :=
  .or (.not (atRest vE))
      (.and (.atom "rel_visible" [vS, vE] [])
            (.or (.not (.atom "sig_hand_signal" [vE, .lit "no_signal"] []))
                 (.or (.atom "sig_turn_indicator" [vE, .lit "left"] [])
                      (.atom "sig_turn_indicator" [vE, .lit "right"] []))))

/-- x1: e is moving in the same direction of travel as s. -/
def movingSameDirection : Formula :=
  .and (.not (atRest vE)) (.atom "rel_same_direction" [vS, vE] [pFollowingHeadingTolerance])

/-- The whole selection of e (t2, t5, t1, t3/d1–d3, x1), written once and read in both the
    applicability and the obligation so that both denote the same road users. `other` (t7) is
    e not being s. -/
def selection : Formula :=
  .and (.not (.same vS vE))
    (.and emergencyOrRegulatory
      (.and flashingRedFront
        (.and approaching
          (.and movingOrPreparing movingSameDirection))))

/-- t8 (lifts_duty): a police officer giving any indication governs a travel region s occupies. -/
def anyIndication (d : Arg) : Formula :=
  .or (.atom "dev_human_direction_indication" [d, .lit "stop"] [])
    (.or (.atom "dev_human_direction_indication" [d, .lit "proceed"] [])
      (.or (.atom "dev_human_direction_indication" [d, .lit "slow"] [])
        (.or (.atom "dev_human_direction_indication" [d, .lit "turn(left)"] [])
          (.or (.atom "dev_human_direction_indication" [d, .lit "turn(right)"] [])
            (.or (.atom "dev_human_direction_indication" [d, .lit "turn(straight)"] [])
                 (.atom "dev_human_direction_indication" [d, .lit "turn(u_turn)"] []))))))

def directedByOfficer : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (anyIndication (.var "d"))
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- Applicability: t1 (trigger): 2. Upon approaching; t2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; t3 (trigger): which is moving or preparing to move in any direction; t4 (trigger): including, without limitation, arriving at or leaving the scene of a crash or other incident; t5 (trigger): and making use of flashing lights meeting the requirements of; t8 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer; x1 (condition): (d) If the authorized emergency vehicle or official vehicle of a regulatory agency is moving in the same direction of travel as the driver; d1 (condition): 4. As used in this section, “preparing to move” means any indication that is visible to an approaching driver that an authorized emergency vehicle or an official vehicle of a regulatory agency is about to move, including, without limitation:; d2 (condition): (a) A movement of the vehicle;; d3 (condition): or (b) The use of hand signals by the driver of the vehicle. -/
def applicability : Formula :=
  .and (.existsUser "e" selection) (.not directedByOfficer)

/-- x0: s does not drive abreast of e (not at rest while the bodies overlap along s's heading) and
    does not overtake it (drv.interaction.passes_from_behind). -/
def duty : Formula :=
  .and (.not (.and (.not (atRest vS))
                   (.cmp (.measure "rel_longitudinal_overlap" [vS, vE]) .gt zeroMetres)))
       (.not (.derived "drv_interaction_passes_from_behind" [vS, vE] [pFollowingHeadingTolerance]))

/-- Obligation: x0 (obligation): not drive abreast of or overtake the authorized emergency vehicle or official vehicle of a regulatory agency -/
def obligation : Formula :=
  .forallUser "e" (.implies selection duty)

def rule : Rule :=
  { id := "NRS_484B_267_2d"
    laws := ["NRS-484B-267-2d"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["examples of a vehicle moving in any direction: a vehicle arriving at or leaving a scene is moving, so the duty is the same whether or not these words hold"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_2d
