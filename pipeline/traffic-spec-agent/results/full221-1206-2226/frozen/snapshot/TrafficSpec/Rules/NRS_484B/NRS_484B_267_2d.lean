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
    d2: atoms [], derived ['drv.motion.at_rest']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    t6: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each span is written:
    t7: the class of s is ru_aggregate DEF-NRS-484A-320::vehicle; 'other' is `not (same s e)`.
    t2/x1: e is ru_aggregate DEF-NRS-484A-020::authorized_emergency_vehicle, or ru_official_vehicle
        with ru_official_vehicle_kind regulatory_agency.
    t5/t6: sig_warning_lamp e red flashing front (one lit lamp showing all three values).
    t1: prim_closest_approach_within s e (horizon p.siren_warning_horizon) and
        prim_closest_approach_distance s e < p.siren_warning_clearance.
    t3/d2/x1: not drv_motion_at_rest e (p.halt_speed_tolerance) and rel_same_direction s e
        (p.following_heading_tolerance).
    t8 (lifts_duty): negated in the applicability: some human_direction device of role
        police_officer giving any indication (stop, proceed, slow, turn(any direction)) governs a
        travel region s occupies. It speaks of the road user s, so it is not repeated in the obligation.
    x0: for every e of the same selection (repeated whole in the obligation): not (s not at rest and
        rel_longitudinal_overlap s e > 0), and not drv_interaction_passes_from_behind s e
        (heading_tolerance p.following_heading_tolerance).
    t4, d1, d3: residues of the node (scope none).
  No choice beyond the record's reading was needed: no narrowing of this file's own.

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

/-- Quantifier variables: `e` the emergency / regulatory-agency vehicle, `d` a directing person,
    `r` a travel region. -/
def vE : Arg := .var "e"
def vD : Arg := .var "d"
def vR : Arg := .var "r"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t2 / x1: `e` is an authorized emergency vehicle, or an official vehicle of kind regulatory_agency. -/
def emergencyOrRegulatory : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- t5 (with t6's borrowed words): a lit warning lamp, red, flashing, facing front. -/
def flashingRedFront : Formula :=
  .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- t1: s approaches e: the centres approach within the horizon, closer than the clearance. -/
def approaching : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vE] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vE] [pSirenWarningHorizon]) .lt
             pSirenWarningClearance)

/-- t3 / d2 / x1: e is moving (not at rest) in the same direction of travel as s. -/
def movingSameDirection : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vE] [pHaltSpeedTolerance]))
       (.atom "rel_same_direction" [vS, vE] [pFollowingHeadingTolerance])

/-- The selection of `e`: other than s (t7 'other'), of the class (t2), lamp (t5), approached (t1),
    moving in s's direction (x1). Written whole in the applicability and again in the obligation. -/
def selected : Formula :=
  .and (.not (.same vS vE))
    (.and emergencyOrRegulatory
      (.and flashingRedFront
        (.and approaching movingSameDirection)))

/-- t8: a person of role police_officer, giving any indication, governs a travel region s occupies. -/
def anyIndication : Formula :=
  .or (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])
    (.or (.atom "dev_human_direction_indication" [vD, .lit "proceed"] [])
      (.or (.atom "dev_human_direction_indication" [vD, .lit "slow"] [])
        (.or (.atom "dev_human_direction_indication" [vD, .lit "turn(left)"] [])
          (.or (.atom "dev_human_direction_indication" [vD, .lit "turn(right)"] [])
            (.or (.atom "dev_human_direction_indication" [vD, .lit "turn(straight)"] [])
                 (.atom "dev_human_direction_indication" [vD, .lit "turn(u_turn)"] []))))))

def directedByOfficer : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
      (.and anyIndication
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [vD, vR] [])
                (.atom "rel_occupies" [vS, vR] [])))))

/-- Applicability: t1 (trigger): 2. Upon approaching; t2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; t3 (trigger): which is moving or preparing to move in any direction; t4 (trigger): including, without limitation, arriving at or leaving the scene of a crash or other incident; t5 (trigger): and making use of flashing lights meeting the requirements of; t8 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer; x1 (condition): (d) If the authorized emergency vehicle or official vehicle of a regulatory agency is moving in the same direction of travel as the driver; d1 (condition): 4. As used in this section, “preparing to move” means any indication that is visible to an approaching driver that an authorized emergency vehicle or an official vehicle of a regulatory agency is about to move, including, without limitation:; d2 (condition): (a) A movement of the vehicle;; d3 (condition): or (b) The use of hand signals by the driver of the vehicle. -/
def applicability : Formula :=
  .and (.existsUser "e" selected) (.not directedByOfficer)

/-- Obligation: x0 (obligation): not drive abreast of or overtake the authorized emergency vehicle or official vehicle of a regulatory agency -/
def obligation : Formula :=
  .forallUser "e"
    (.implies selected
      (.and
        -- drive abreast: s driving (not at rest) while the bodies overlap along s's heading
        (.not (.and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
                    (.cmp (.measure "rel_longitudinal_overlap" [vS, vE]) .gt zeroMetres)))
        -- overtake: s passes e from behind
        (.not (.derived "drv_interaction_passes_from_behind" [vS, vE] [pFollowingHeadingTolerance]))))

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
    residues := ["examples of a vehicle moving in any direction: a vehicle arriving at or leaving a scene is moving, so the duty is the same whether or not these words hold", "the definition of 'preparing to move' (any visible indication that the vehicle is about to move) widens only the alternative 'or preparing to move' of t3; item (d) applies only where the vehicle is moving in the same direction of travel as the driver (x1), and a moving vehicle already satisfies 'moving or preparing to move', so the duty of item (d) is the same whether or not any such indication is shown", "hand signals by the emergency vehicle's driver are an instance of 'preparing to move', which widens only the alternative 'or preparing to move' of t3; item (d) requires the vehicle to be moving in the same direction of travel (x1), which already satisfies 'moving or preparing to move', so the duty of item (d) is the same whether or not a hand signal is given"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_2d
