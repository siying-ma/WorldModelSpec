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
    t17: atoms [], derived ['drv.motion.at_rest']

  Compositions (span → node, as, map):
    t12: NRS_484B_267_1a as compliance map {'s': 's'}
    t12: NRS_484B_267_1b_o1 as compliance map {'s': 's'}
    t12: NRS_484B_267_1b_o2 as compliance map {'s': 's'}
    t12: NRS_484B_267_1c as compliance map {'s': 's'}

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    t6: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each is written:
    t7: the class of s, `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t2/t9: one road user e (`existsUser "e"`, `.not (.same e s)` for "any other vehicle"), of
      `ru_aggregate e "DEF-NRS-484A-020::authorized_emergency_vehicle"` or `ru_official_vehicle e`
      with `ru_official_vehicle_kind e regulatory_agency`; t9's "the" re-reads the same e.
    t5 (t6's borrowed words): `sig_warning_lamp e red flashing front`.
    t1: `prim_closest_approach_within e s [p.siren_warning_horizon]` and
      `prim_closest_approach_distance e s [p.siren_warning_horizon] < p.siren_warning_clearance`.
    t3 / t10 / t17: e not at rest, `.not (drv_motion_at_rest e [p.halt_speed_tolerance])`, written
      once: the record names it as the same fact on the three spans.
    t10: `rel_bearing e s ahead` (s lies ahead of e, longitudinal component positive).
    t8 (lifts_duty): negated in the applicability: some `human_direction` device of role
      police_officer governs (`dev_governs`) a `travel_region` r that s occupies (`rel_occupies`).
    t11: `ru_subject s` conjoined with the compositions: the conduct judged is s's.
    t12: `.rule` of NRS_484B_267_1a, _1b_o1, _1b_o2, _1c, each with s ↦ s, conjoined.
  No choice beyond the record's mapping was made; no narrowing of this file's own.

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

/-- The emergency or regulatory vehicle, a road user of the scene other than `s`. -/
def vE : Arg := .var "e"
def vD : Arg := .var "d"
def vR : Arg := .var "r"

/-- Class of `s` (t7): ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t2/t9: `e` is of the authorized emergency vehicle aggregate, or an official vehicle of kind
    regulatory_agency. -/
def eClass : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- t5 (borrowing t6): a lit warning lamp of `e`, red, flashing, facing front. -/
def eLamp : Formula := .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- t1: `e` and `s` approach each other within the horizon to a closest-approach centre distance
    below the clearance. -/
def approaching : Formula :=
  .and (.derived "prim_closest_approach_within" [vE, vS] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vE, vS] [pSirenWarningHorizon]) .lt
             pSirenWarningClearance)

/-- t3 / t10 / t17: `e` is moving (not at rest). One fact, written once. -/
def eMoving : Formula := .not (.derived "drv_motion_at_rest" [vE] [pHaltSpeedTolerance])

/-- t10: `s` lies ahead of `e` along `e`'s heading (bearing of `s` from `e`, longitudinal > 0). -/
def sAheadOfE : Formula := .atom "rel_bearing" [vE, vS, .lit "ahead"] []

/-- t8: a police officer's direction governs a travel region `s` occupies. -/
def policeDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] []))))

/-- Applicability: t1 (trigger): 2. Upon approaching; t2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; t3 (condition): which is moving or preparing to move in any direction; t4 (condition): including, without limitation, arriving at or leaving the scene of a crash or other incident; t5 (condition): and making use of flashing lights meeting the requirements of; t8 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer; t9 (condition): (f) If the authorized emergency vehicle or official vehicle of a regulatory agency:; t10 (condition): (1) Approaches the driver’s vehicle,; t16 (condition): 4. As used in this section, “preparing to move” means any indication that is visible to an approaching driver that an authorized emergency vehicle or an official vehicle of a regulatory agency is about to move, including, without limitation:; t17 (condition): (a) A movement of the vehicle; t18 (condition): or (b) The use of hand signals by the driver of the vehicle -/
def applicability : Formula :=
  .and
    (.existsUser "e"
      (.and (.not (.same vE vS))
        (.and eClass
          (.and eLamp
            (.and approaching
              (.and eMoving sAheadOfE))))))
    (.not policeDirects)

/-- Obligation: t11 (obligation): proceed — the conduct of `s` (ru.subject) as t12's rules of
    subsection 1 require it, each read through its verdict with `s` mapped to `s`. -/
def obligation : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.rule "NRS_484B_267_1a" [("s", "s")])
      (.and (.rule "NRS_484B_267_1b_o1" [("s", "s")])
        (.and (.rule "NRS_484B_267_1b_o2" [("s", "s")])
              (.rule "NRS_484B_267_1c" [("s", "s")]))))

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
    residues := ["The arrival at or departure from a crash or other incident is named only as an instance of moving or preparing to move (“including, without limitation”); the duty is the same whether or not the vehicle's movement has that purpose.", "The definition of “preparing to move” (an indication visible to an approaching driver that the vehicle is about to move) fills only the second limb of t3's “moving or preparing to move”. Clause (1) applies only where the vehicle approaches the driver's vehicle (t10), which requires the vehicle itself to be moving; wherever this node can apply the “moving” limb already holds, so the duty of this node is the same whether or not any such indication is given or visible.", "“The use of hand signals by the driver of the vehicle” is one indication of preparing to move; as for t16, clause (1) requires the vehicle to be approaching and so moving, so whether its driver gives a hand signal never changes whether this node applies or what it requires."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_2f_o1
