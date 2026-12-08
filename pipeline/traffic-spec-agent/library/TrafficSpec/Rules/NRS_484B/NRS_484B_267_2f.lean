/-
  NRS_484B_267_2f — NRS-484B-267-2f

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
    f0 (condition): (f) If the authorized emergency vehicle or official vehicle of a regulatory agency
    f1 (condition): (1) Approaches the driver’s vehicle
    f2 (obligation): proceed
    f3 (reference): as required pursuant to subsection 1 [NRS-484B-267-1a, NRS-484B-267-1b, NRS-484B-267-1c]
    f4 (boilerplate): or
    f5 (exception): (2) Stops
    f6 (reference): proceed as required pursuant to NRS 484B.607 [NRS-484B-607-1a, NRS-484B-607-1b, NRS-484B-607-1c, NRS-484B-607-1d]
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
    f0: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    f1: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest']
    f2: atoms [], derived ['drv.motion.at_rest']
    f5: atoms [], derived ['drv.motion.at_rest']

  Compositions (span → node, as, map):
    f3: NRS_484B_267_1a as compliance map {'s': 's'}
    f3: NRS_484B_267_1b_o1 as compliance map {'s': 's'}
    f3: NRS_484B_267_1b_o2 as compliance map {'s': 's'}
    f3: NRS_484B_267_1c as compliance map {'s': 's'}

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    t6: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_2f

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each element is written (coding notes):
    t7  : class of s — `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; 'other' is `not (same e s)`.
    t2/f0: e is `ru_aggregate e "DEF-NRS-484A-020::authorized_emergency_vehicle"` or
          (`ru_official_vehicle e` and `ru_official_vehicle_kind e regulatory_agency`).
    t5/t6: `sig_warning_lamp e red flashing front` (the borrowed words of NRS 484A.480(3)).
    t3/f1/f5: one leaf, `not (drv_motion_at_rest e)` with p.halt_speed_tolerance: e is moving
          (t3), approaches by its own motion (f1), and has not stopped (f5, lifts_duty, negated).
    t1/f1: `prim_closest_approach_within s e` (p.siren_warning_horizon) and
          `prim_closest_approach_distance s e` (same horizon) at most p.siren_warning_clearance.
    t8  : lifts_duty, negated in the applicability: no `human_direction` device of role
          police_officer giving any indication (stop, proceed, slow, turn(any direction)) governs
          (`dev_governs`) a travel region (`st_travel_region`) s occupies (`rel_occupies`).
    f2/f3: the obligation is the conjunction of the four compliance compositions with s ↦ s.
  No choice beyond the record's mapping was needed; no narrowing is declared.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

def vE : Arg := .var "e"

/-- t2/f0: an authorized emergency vehicle, or an official vehicle of a regulatory agency. -/
def emergencyOrRegulatory : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- t5/t6: a lit flashing red warning lamp visible from the front. -/
def flashingRedFront : Formula :=
  .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- t3/f1/f5: e is moving (not at rest), so it has not stopped. -/
def eMoving : Formula :=
  .not (.derived "drv_motion_at_rest" [vE] [pHaltSpeedTolerance])

/-- t1/f1: s and e close on each other within the horizon to within the clearance. -/
def approaching : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vE] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vE] [pSirenWarningHorizon])
             .le pSirenWarningClearance)

/-- t8: any direction given by a police officer. -/
def anyIndication : Formula :=
  let ind (v : String) : Formula := .atom "dev_human_direction_indication" [.var "d", .lit v] []
  .or (ind "stop") (.or (ind "proceed") (.or (ind "slow")
    (.or (ind "turn(left)") (.or (ind "turn(right)") (.or (ind "turn(straight)") (ind "turn(u_turn)"))))))

/-- t8: a police officer directing traffic on a travel region s occupies. -/
def directedByOfficer : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction" [.var "d"] [])
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
    (.and anyIndication
      (.existsRegion (.lit "travel_region") "r"
        (.and (.atom "st_travel_region" [.var "r"] [])
        (.and (.atom "dev_governs" [.var "d", .var "r"] [])
              (.atom "rel_occupies" [vS, .var "r"] [])))))))

/-- Applicability: t1 (trigger): 2. Upon approaching; t2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; t3 (trigger): which is moving or preparing to move in any direction; t4 (trigger): including, without limitation, arriving at or leaving the scene of a crash or other incident; t5 (trigger): and making use of flashing lights meeting the requirements of; t8 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer; f0 (condition): (f) If the authorized emergency vehicle or official vehicle of a regulatory agency; f1 (condition): (1) Approaches the driver’s vehicle; f5 (exception, lifts_duty: negated): (2) Stops; d1 (condition): 4. As used in this section, “preparing to move” means any indication that is visible to an approaching driver that an authorized emergency vehicle or an official vehicle of a regulatory agency is about to move, including, without limitation:; d2 (condition): (a) A movement of the vehicle;; d3 (condition): or (b) The use of hand signals by the driver of the vehicle. -/
def applicability : Formula :=
  .and
    (.existsUser "e"
      (.and (.not (.same vE vS))
      (.and emergencyOrRegulatory
      (.and flashingRedFront
      (.and eMoving approaching)))))
    (.not directedByOfficer)

/-- Obligation: f2 (obligation): proceed — f3: as subsection 1 requires. -/
def obligation : Formula :=
  .and (.rule "NRS_484B_267_1a" [("s", "s")])
  (.and (.rule "NRS_484B_267_1b_o1" [("s", "s")])
  (.and (.rule "NRS_484B_267_1b_o2" [("s", "s")])
        (.rule "NRS_484B_267_1c" [("s", "s")])))

def rule : Rule :=
  { id := "NRS_484B_267_2f"
    laws := ["NRS-484B-267-2f"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["examples of a vehicle moving in any direction: a vehicle arriving at or leaving a scene is moving, so the duty is the same whether or not these words hold", "the duty of item (f)(2), owed once the emergency vehicle stops, is the conduct NRS 484B.607 requires; NRS 484B.607 is outside this run's corpus (its lines NRS-484B-607-1a to NRS-484B-607-1d are neither accepted nor planned in the run), so no rule can be composed for it and the duty is not expressible here: it is recorded as not captured, never restated or weakened", "the definition of 'preparing to move' adds no restriction in item (f)(1): that item engages only where the emergency vehicle approaches the driver's vehicle, which it does only while moving (f1), and a moving vehicle already meets 'moving' in t3; a vehicle that shows only that it is about to move, at rest, does not approach and is governed by item (f)(2) (f5). Whether an indication that it is about to move is visible to s therefore never changes whether this node applies or its verdict", "a movement of the vehicle, the first listed indication of preparing to move, is the motion item (f)(1) already requires of the emergency vehicle (f1): the duty is the same whether or not these words hold", "the use of hand signals by the driver of the emergency vehicle is an indication of preparing to move; in item (f)(1) the emergency vehicle must be moving to approach the driver's vehicle (f1), so whether a hand signal is given never changes whether this node applies or its verdict"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_2f
