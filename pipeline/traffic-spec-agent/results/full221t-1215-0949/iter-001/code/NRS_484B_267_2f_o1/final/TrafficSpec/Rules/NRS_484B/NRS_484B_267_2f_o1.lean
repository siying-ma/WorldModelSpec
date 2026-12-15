/-
  NRS_484B_267_2f_o1 — NRS-484B-267-2f

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): 2. Upon approaching
    t2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency
    t3 (condition): which is moving or preparing to move in any direction
    t4 (condition): including, without limitation, arriving at or leaving the scene of a crash or other incident
    t5 (condition): and making use of flashing lights meeting the requirements of
    t6 (reference): subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3]
    t7 (subject): the driver of any other vehicle shall
    t8 (exception): except when otherwise directed by a law enforcement officer
    t9 (condition): (f) If the authorized emergency vehicle or official vehicle of a regulatory agency:
    t10 (condition): (1) Approaches the driver’s vehicle,
    t11 (obligation): proceed
    t12 (reference): as required pursuant to subsection 1 [NRS-484B-267-1a, NRS-484B-267-1b, NRS-484B-267-1c]
    t13 (sibling): or (2) Stops,
    t14 (sibling): proceed
    t15 (sibling): as required pursuant to NRS 484B.607 [NRS-484B-607-1a, NRS-484B-607-1b, NRS-484B-607-1c, NRS-484B-607-1d]
    t16 (condition): 4. As used in this section, “preparing to move” means any indication that is visible to an approaching driver that an authorized emergency vehicle or an official vehicle of a regulatory agency is about to move, including, without limitation:
    t17 (condition): (a) A movement of the vehicle
    t18 (condition): or (b) The use of hand signals by the driver of the vehicle

  Elements (span → atoms, derived):
    t1: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance'], derived []
    t2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    t3: atoms [], derived ['drv.motion.at_rest']
    t5: atoms ['sig.warning_lamp'], derived [], borrowing ['t6']
    t7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t8: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    t9: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    t10: atoms ['rel.bearing'], derived ['drv.motion.at_rest']
    t11: atoms ['ru.subject'], derived []
    t16: atoms ['rel.visible', 'sig.turn_indicator'], derived []
    t17: atoms [], derived ['drv.motion.at_rest']
    t18: atoms ['sig.hand_signal'], derived []

  Compositions (span → node, as, map):
    t12: NRS_484B_267_1a as compliance map {'s': 's'}
    t12: NRS_484B_267_1b_o1 as compliance map {'s': 's'}
    t12: NRS_484B_267_1b_o2 as compliance map {'s': 's'}
    t12: NRS_484B_267_1c as compliance map {'s': 's'}

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    t6: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_2f_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    t7: `s` is of ru.aggregate DEF-NRS-484A-320::vehicle; "any other vehicle" is `e` other than `s`
        (`.not (.same s e)`) inside the quantifier over `e`.
    t2/t9: one road user `e`, of ru.aggregate DEF-NRS-484A-020::authorized_emergency_vehicle, or of
        the class ru.official_vehicle with ru_official_vehicle_kind regulatory_agency.
    t5 (borrowing t6): sig_warning_lamp of e, red, flashing, front.
    t1: prim_closest_approach_within s e (p.siren_warning_horizon), and the
        prim_closest_approach_distance s e (same horizon) below p.siren_warning_clearance.
    t3/t16/t17/t18: e moving (not drv_motion_at_rest e, p.halt_speed_tolerance) or preparing to move:
        rel_visible s e and (sig_turn_indicator e left or right, or sig_hand_signal e other than
        no_signal); t17's movement is the "moving" limb.
    t10: e not at rest and rel_bearing of s from e "ahead" (longitudinal component positive).
    t8 (lifts_duty): negated in the applicability: some travel region s occupies is governed by a
        human_direction device of role police_officer.
    t11/t12: the subject (ru_subject s) and compliance with NRS_484B_267_1a, _1b_o1, _1b_o2, _1c,
        each with s ↦ s.
  No choice beyond the record's mapping was needed; no narrowing of this file's own.
-/

def vE : Arg := .var "e"
def vR : Arg := .var "r"
def vD : Arg := .var "d"
def mapS : List (String × String) := [("s", "s")]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- e at rest (drv.motion.at_rest). -/
def eAtRest : Formula := .derived "drv_motion_at_rest" [vE] [pHaltSpeedTolerance]

/-- t2/t9: an authorized emergency vehicle or an official vehicle of a regulatory agency. -/
def specialVehicle : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- t5 (t6): a lit warning lamp, red, flashing, facing front. -/
def flashingLights : Formula :=
  .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- t1: s and e approach each other within the horizon to below the clearance. -/
def approaching : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vE] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vE] [pSirenWarningHorizon])
             .lt pSirenWarningClearance)

/-- t16/t18: an indication visible from s that e is about to move. -/
def preparingToMove : Formula :=
  .and (.atom "rel_visible" [vS, vE] [])
       (.or (.or (.atom "sig_turn_indicator" [vE, .lit "left"] [])
                 (.atom "sig_turn_indicator" [vE, .lit "right"] []))
            (.not (.atom "sig_hand_signal" [vE, .lit "no_signal"] [])))

/-- t3/t17: e moving or preparing to move. -/
def movingOrPreparing : Formula := .or (.not eAtRest) preparingToMove

/-- t10: e approaches s's vehicle: e moves and s lies ahead of e along e's heading. -/
def approachesDriver : Formula :=
  .and (.not eAtRest) (.atom "rel_bearing" [vE, vS, .lit "ahead"] [])

/-- t8: a police officer's direction governs a travel region s occupies. -/
def officerDirects : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, vR] [])
          (.existsDevice (.lit "human_direction") "d"
            (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
                  (.atom "dev_governs" [vD, vR] []))))

/-- Applicability: t1 (trigger): 2. Upon approaching; t2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; t3 (condition): which is moving or preparing to move in any direction; t4 (condition): including, without limitation, arriving at or leaving the scene of a crash or other incident; t5 (condition): and making use of flashing lights meeting the requirements of; t8 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer; t9 (condition): (f) If the authorized emergency vehicle or official vehicle of a regulatory agency:; t10 (condition): (1) Approaches the driver’s vehicle,; t16 (condition): 4. As used in this section, “preparing to move” means any indication that is visible to an approaching driver that an authorized emergency vehicle or an official vehicle of a regulatory agency is about to move, including, without limitation:; t17 (condition): (a) A movement of the vehicle; t18 (condition): or (b) The use of hand signals by the driver of the vehicle -/
def applicability : Formula :=
  .and
    (.existsUser "e"
      (.and (.not (.same vS vE))
        (.and specialVehicle
          (.and flashingLights
            (.and approaching
              (.and movingOrPreparing approachesDriver))))))
    (.not officerDirects)

/-- Obligation: t11 (obligation): proceed -/
def obligation : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.rule "NRS_484B_267_1a" mapS)
      (.and (.rule "NRS_484B_267_1b_o1" mapS)
        (.and (.rule "NRS_484B_267_1b_o2" mapS)
              (.rule "NRS_484B_267_1c" mapS))))

def rule : Rule :=
  { id := "NRS_484B_267_2f_o1"
    laws := ["NRS-484B-267-2f"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The arrival at or departure from a crash or other incident is named only as an instance of moving or preparing to move (“including, without limitation”); the duty is the same whether or not the vehicle's movement has that purpose."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_2f_o1
