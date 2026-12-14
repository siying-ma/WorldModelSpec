/-
  NRS_484B_267_2b — NRS-484B-267-2b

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
    b0 (obligation): (b) Proceed
    b1 (standard): with caution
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
    d1: atoms ['rel.visible', 'ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle', 'sig.turn_indicator'], derived []
    d2: atoms [], derived ['drv.motion.at_rest']
    d3: atoms ['sig.hand_signal'], derived []
    b0: atoms [], derived ['drv.motion.at_rest']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    t6: DEF-NRS-484A-480-3: at least one flashing red warning lamp visible from the front

  How each span is written:
    t7: class of s, ru_aggregate s "DEF-NRS-484A-320::vehicle"; 'other' is `not (same s e)`.
    t2/d1: e carries the authorized-emergency-vehicle aggregate, or ru_official_vehicle with
        ru_official_vehicle_kind regulatory_agency.
    t5 (t6): sig_warning_lamp e red flashing front (one lit lamp showing all three values).
    t3/d2: e moving = not drv_motion_at_rest e (p.halt_speed_tolerance).
    d1/d3: preparing to move = rel_visible s e and (sig_hand_signal e is not no_signal, or
        sig_turn_indicator e is left or right); joined to t3 by `or`.
    t1: prim_closest_approach_within s e (p.siren_warning_horizon) and
        prim_closest_approach_distance s e (same horizon) < p.siren_warning_clearance.
    t8 (lifts_duty): negated in the applicability: some human_direction device of role
        police_officer, giving any indication (every HumanIndication spelling, disjoined), governs a
        travel_region s occupies.
    b0/b1 (surrogate): where s is not at rest, for every e of the same selection (selectsE, written
        again in the obligation), not (prim_closest_approach_within s e (p.conflict_horizon) and its
        distance < p.conflict_clearance).
    t4: residue.
  No choice beyond the record's mapping was made; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_2b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- The emergency vehicle, a road user other than `s`. -/
def vE : Arg := .var "e"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (t7). -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- t2 / d1: an authorized emergency vehicle, or an official vehicle of kind regulatory_agency. -/
def emergencyOrRegulatory : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- t5 (borrowing t6): a lit flashing red warning lamp facing front. -/
def flashingRedFront : Formula :=
  .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- t3 / d2: e moving (not at rest). -/
def eMoving : Formula := .not (.derived "drv_motion_at_rest" [vE] [pHaltSpeedTolerance])

/-- d1 / d3: preparing to move: an indication visible from s — a hand signal given on e, or e's
    turn indicator showing left or right. -/
def ePreparing : Formula :=
  .and (.atom "rel_visible" [vS, vE] [])
       (.or (.not (.atom "sig_hand_signal" [vE, .lit "no_signal"] []))
            (.or (.atom "sig_turn_indicator" [vE, .lit "left"] [])
                 (.atom "sig_turn_indicator" [vE, .lit "right"] [])))

/-- t1: s approaching e: closest approach within the siren-warning horizon below the clearance. -/
def approaching : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vE] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vE] [pSirenWarningHorizon])
             .lt pSirenWarningClearance)

/-- The selection of the emergency vehicle `e` (t1, t2, t3, t5, d1–d3). -/
def selectsE : Formula :=
  .and (.not (.same vS vE))
    (.and emergencyOrRegulatory
      (.and flashingRedFront
        (.and (.or eMoving ePreparing) approaching)))

/-- t8: a police officer, giving any indication, governs a travel region s occupies. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.or (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
              (.or (.atom "dev_human_direction_indication" [.var "d", .lit "proceed"] [])
                (.or (.atom "dev_human_direction_indication" [.var "d", .lit "slow"] [])
                  (.or (.atom "dev_human_direction_indication" [.var "d", .lit "turn(left)"] [])
                    (.or (.atom "dev_human_direction_indication" [.var "d", .lit "turn(right)"] [])
                      (.or (.atom "dev_human_direction_indication" [.var "d", .lit "turn(straight)"] [])
                           (.atom "dev_human_direction_indication" [.var "d", .lit "turn(u_turn)"] [])))))))
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- Applicability: t1 (trigger): 2. Upon approaching; t2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; t3 (trigger): which is moving or preparing to move in any direction; t4 (trigger): including, without limitation, arriving at or leaving the scene of a crash or other incident; t5 (trigger): and making use of flashing lights meeting the requirements of; t8 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer; d1 (condition): 4. As used in this section, “preparing to move” means any indication that is visible to an approaching driver that an authorized emergency vehicle or an official vehicle of a regulatory agency is about to move, including, without limitation:; d2 (condition): (a) A movement of the vehicle;; d3 (condition): or (b) The use of hand signals by the driver of the vehicle. -/
def applicability : Formula :=
  .and (.existsUser "e" selectsE) (.not officerDirects)

/-- Obligation: b0 (obligation): (b) Proceed; b1 (standard): with caution.
    Where s proceeds (not at rest), for every e the applicability selects, no serious conflict:
    not (closest approach within the conflict horizon at a distance below the conflict clearance). -/
def obligation : Formula :=
  .implies (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
    (.forallUser "e"
      (.implies selectsE
        (.not (.and (.derived "prim_closest_approach_within" [vS, vE] [pConflictHorizon])
                    (.cmp (.quantity "prim_closest_approach_distance" [vS, vE] [pConflictHorizon])
                          .lt pConflictClearance)))))

def rule : Rule :=
  { id := "NRS_484B_267_2b"
    laws := ["NRS-484B-267-2b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "with caution"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_clearance", "p.conflict_horizon"]
          convention := "traffic-conflict technique: an approach of two road users to the conflict clearance within the conflict horizon (time to collision) is a serious conflict; proceeding with caution is read as proceeding without such a conflict with the emergency vehicle"
          surrogate := true } ]
    residues := ["examples of a vehicle moving in any direction: a vehicle arriving at or leaving a scene is moving, so the duty is the same whether or not these words hold"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := true
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_2b
