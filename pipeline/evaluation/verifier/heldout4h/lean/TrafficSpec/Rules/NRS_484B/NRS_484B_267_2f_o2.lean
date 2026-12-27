/-
  NRS_484B_267_2f_o2 — NRS-484B-267-2f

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
    t10 (sibling): (1) Approaches the driver’s vehicle,
    t11 (sibling): proceed
    t12 (sibling): as required pursuant to subsection 1 [NRS-484B-267-1a, NRS-484B-267-1b, NRS-484B-267-1c]
    t13 (condition): or (2) Stops,
    t14 (obligation): proceed
    t15 (reference): as required pursuant to NRS 484B.607 [NRS-484B-607-1a, NRS-484B-607-1b, NRS-484B-607-1c, NRS-484B-607-1d]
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
    t13: atoms [], derived ['drv.motion.at_rest']
    t14: atoms ['ru.subject'], derived []
    t16: atoms ['rel.visible', 'sig.turn_indicator'], derived []
    t17: atoms [], derived ['drv.motion.at_rest']
    t18: atoms ['sig.hand_signal'], derived []

  Compositions (span → node, as, map):
    t15: NRS_484B_607_1a as compliance map {'s': 's'}
    t15: NRS_484B_607_1b as compliance map {'s': 's'}
    t15: NRS_484B_607_1c as compliance map {'s': 's'}
    t15: NRS_484B_607_1d as compliance map {'s': 's'}

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    t6: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each is written:
    t7: the class of s, ru_aggregate DEF-NRS-484A-320::vehicle; "any other": e is not s (.same negated).
    t2/t9: e (one existential road user) is of ru_aggregate DEF-NRS-484A-020::authorized_emergency_vehicle,
      or ru_official_vehicle with ru_official_vehicle_kind regulatory_agency.
    t5/t6: sig_warning_lamp of e, red, flashing, front.
    t1: prim_closest_approach_within(s, e, p.siren_warning_horizon) and
      prim_closest_approach_distance(s, e, p.siren_warning_horizon) < p.siren_warning_clearance.
    t13: drv_motion_at_rest(e, p.halt_speed_tolerance) at the observation.
    t3/t16/t17/t18: since(approach, approach and (not at rest(e) or (rel_visible(s, e) and
      (turn indicator left or right, or hand signal other than no_signal)))): at some observation
      since the approach last began e was moving, or showed s a visible indication that it was
      about to move. The visibility of t16 ("any indication that is visible to an approaching
      driver") qualifies both the turn indicator and the hand signal; movement is t3's own limb.
    t8 (lifts_duty): negated in the applicability: some human_direction device of role
      police_officer governs some travel_region s occupies.
    t14: ru_subject(s) beside the compliance compositions: the conduct is the judged road user's.
    t15: .rule NRS_484B_607_1a … 1d, each {s ↦ s}, conjoined.
    t4: residue (the record's).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_2f_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- The road user e the clause speaks of (a quantifier variable of the applicability). -/
def vE : Arg := .var "e"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (t7, "any other vehicle"). -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t2/t9: e is of the authorized emergency vehicle aggregate, or an official vehicle of kind
    regulatory_agency. -/
def eClass : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- t5 (borrowing t6): a lit warning lamp of e, red, flashing, facing front. -/
def eLamp : Formula := .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- t1: s and e approach each other within the horizon to below the clearance. -/
def approach : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vE] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vE] [pSirenWarningHorizon]) .lt
             pSirenWarningClearance)

/-- t13 (and, negated, t3/t17): e at rest at the observation. -/
def eAtRest : Formula := .derived "drv_motion_at_rest" [vE] [pHaltSpeedTolerance]

/-- t16/t18: an indication visible from s that e is about to move: its turn indicator left or
    right, or a hand signal other than no_signal. -/
def preparing : Formula :=
  .and (.atom "rel_visible" [vS, vE] [])
       (.or (.or (.atom "sig_turn_indicator" [vE, .lit "left"] [])
                 (.atom "sig_turn_indicator" [vE, .lit "right"] []))
            (.not (.atom "sig_hand_signal" [vE, .lit "no_signal"] [])))

/-- t3: moving (not at rest) or preparing to move. -/
def movingOrPreparing : Formula := .or (.not eAtRest) preparing

/-- t8: a police officer's direction governs a travel region s occupies. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "rel_occupies" [vS, .var "r"] [])
                  (.atom "dev_governs" [.var "d", .var "r"] []))))

/-- Applicability: some e other than s, of t2's classes, its lamp lit (t5), approached by s (t1),
    at rest now (t13), and, since s's approach to it last began, moving or preparing to move at
    some observation of the approach (t3, t16–t18); not where a police officer directs (t8). -/
def applicability : Formula :=
  .and
    (.existsUser "e"
      (.and (.not (.same vS vE))
        (.and eClass
          (.and eLamp
            (.and approach
              (.and eAtRest
                (.since approach (.and approach movingOrPreparing))))))))
    (.not officerDirects)

/-- Obligation: t14/t15: s, the judged road user, proceeds as NRS 484B.607 requires: it complies
    with NRS_484B_607_1a to NRS_484B_607_1d, each with s mapped to s. -/
def obligation : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.rule "NRS_484B_607_1a" [("s", "s")])
      (.and (.rule "NRS_484B_607_1b" [("s", "s")])
        (.and (.rule "NRS_484B_607_1c" [("s", "s")])
              (.rule "NRS_484B_607_1d" [("s", "s")]))))

def rule : Rule :=
  { id := "NRS_484B_267_2f_o2"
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

end TrafficSpec.Rules.NRS_484B_267_2f_o2
