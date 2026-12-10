/-
  NRS_484B_267_2d — NRS-484B-267-2d

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (trigger): 2. Upon approaching
    d2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency
    d3 (trigger): which is moving or preparing to move in any direction
    d4 (trigger): including, without limitation, arriving at or leaving the scene of a crash or other incident
    d5 (trigger): and making use of flashing lights meeting the requirements of
    d6 (reference): subsection 3 of NRS 484A.480 [DEF-NRS-484A-480-3]
    d7 (subject): the driver of any other vehicle shall
    d8 (exception): except when otherwise directed by a law enforcement officer
    d9 (condition): (d) If the authorized emergency vehicle or official vehicle of a regulatory agency is moving in the same direction of travel as the driver
    d10 (obligation): not drive abreast of or overtake the authorized emergency vehicle or official vehicle of a regulatory agency
    d11 (definitional): 4. As used in this section, “preparing to move” means any indication that is visible to an approaching driver that an authorized emergency vehicle or an official vehicle of a regulatory agency is about to move, including, without limitation
    d12 (definitional): (a) A movement of the vehicle
    d13 (definitional): or (b) The use of hand signals by the driver of the vehicle

  Elements (span → atoms, derived):
    d1: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.longitudinal_overlap'], derived []
    d2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived []
    d3: atoms [], derived ['drv.motion.at_rest']
    d5: atoms ['sig.warning_lamp'], derived [], borrowing ['d6']
    d7: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d8: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    d9: atoms ['rel.same_direction', 'ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle'], derived ['drv.motion.at_rest']
    d10: atoms ['rel.longitudinal_overlap'], derived ['drv.motion.at_rest', 'drv.interaction.draws_ahead_from_behind']
    d11: atoms ['rel.visible', 'ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle', 'ru.official_vehicle', 'sig.turn_indicator'], derived []
    d12: atoms [], derived ['drv.motion.at_rest']
    d13: atoms ['sig.hand_signal'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    d6: DEF-NRS-484A-480-3: Every authorized emergency vehicle must be equipped with at least one flashing red warning lamp visible from the front

  How each span is written:
    d7: s is of the aggregate DEF-NRS-484A-320::vehicle (class); "any other": e is not s
        (`.not (.same s e)`).
    d2/d9/d11: e is of the aggregate DEF-NRS-484A-020::authorized_emergency_vehicle, or of class
        ru.official_vehicle with kind regulatory_agency.
    d5 (with d6): `sig_warning_lamp e red flashing front`: one lit lamp showing all three.
    d3/d12/d11/d13: moving (not drv.motion.at_rest, p.halt_speed_tolerance) or preparing to move
        (e visible from s, and e showing a turn indicator left, right or both, or a hand signal other
        than no_signal).
    d9: e not at rest and rel.same_direction of s and e with p.following_heading_tolerance.
    d1: the approach A is prim.closest_approach_within of s and e over p.siren_warning_horizon with
        prim.closest_approach_distance below p.siren_warning_clearance; the duty is engaged where A
        held at some observation within p.siren_warning_horizon behind (`onceWithin .time`), or where
        A held at an observation since which rel.longitudinal_overlap of s and e has stayed above
        zero (`since`).
    d8 (lifts_duty): no device of kind human_direction with role police_officer (any indication)
        governs a travel region s's footprint overlaps; negated in the applicability only, as it
        speaks of the subject, not of e.
    d10: for every e selected as in the applicability (the whole selection repeated, since the
        obligation is a separate formula): not (s not at rest and rel.longitudinal_overlap of s and e
        above zero), and not drv.interaction.draws_ahead_from_behind of s and e.
  No choice beyond the record's own mapping was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_267_2d

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
/-- The other road user (the emergency or regulatory-agency vehicle), a quantifier variable. -/
def vE : Arg := .var "e"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Conjunction of a non-empty list, right-nested. -/
def conj : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (conj rest)

/-- drv.motion.at_rest of a road user. -/
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- d2/d9/d11: e is an authorized emergency vehicle or an official vehicle of a regulatory agency. -/
def eKind : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
      (.and (.atom "ru_official_vehicle" [vE] [])
            (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] []))

/-- d5 (d6): a lit flashing red warning lamp facing front. -/
def eLamp : Formula := .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- d3, d11–d13: moving, or preparing to move (an indication visible from s). -/
def eMovingOrPreparing : Formula :=
  .or (.not (atRest vE))
      (.and (.atom "rel_visible" [vS, vE] [])
            (.or (.or (.atom "sig_turn_indicator" [vE, .lit "left"] [])
                      (.or (.atom "sig_turn_indicator" [vE, .lit "right"] [])
                           (.atom "sig_turn_indicator" [vE, .lit "both"] [])))
                 (.not (.atom "sig_hand_signal" [vE, .lit "no_signal"] []))))

/-- d9: e moving in the same direction of travel as s. -/
def eSameDirection : Formula :=
  .and (.not (atRest vE)) (.atom "rel_same_direction" [vS, vE] [pFollowingHeadingTolerance])

/-- The bodies of s and e overlap along s's heading. -/
def abreast : Formula := .cmp (.measure "rel_longitudinal_overlap" [vS, vE]) .gt zeroMetres

/-- d1: the approach — the centres approach within the horizon to below the clearance. -/
def approach : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vE] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vE] [pSirenWarningHorizon]) .lt
             pSirenWarningClearance)

/-- d1: the approach engages the duty for the horizon after it, or while the bodies stay abreast. -/
def approached : Formula :=
  .or (.onceWithin .time pSirenWarningHorizon "s" approach)
      (.since abreast approach)

/-- The whole selection of e (d1, d2, d3, d5, d7 "other", d9, d11–d13). -/
def selected : Formula :=
  conj [ .not (.same vS vE), eKind, eLamp, eMovingOrPreparing, eSameDirection, approached ]

/-- d8: a police officer directing traffic governs a travel region s's footprint overlaps. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.existsRegion (.lit "travel_region") "r"
      (conj [ .atom "dev_human_direction_role" [.var "d", .lit "police_officer"] []
            , .atom "dev_governs" [.var "d", .var "r"] []
            , .atom "rel_occupies" [vS, .var "r"] [] ]))

/-- Applicability: d1 (trigger): 2. Upon approaching; d2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; d3 (trigger): which is moving or preparing to move in any direction; d4 (trigger): including, without limitation, arriving at or leaving the scene of a crash or other incident; d5 (trigger): and making use of flashing lights meeting the requirements of; d8 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer; d9 (condition): (d) If the authorized emergency vehicle or official vehicle of a regulatory agency is moving in the same direction of travel as the driver -/
def applicability : Formula :=
  .and (.not officerDirects) (.existsUser "e" selected)

/-- d10: s does not drive abreast of e and does not overtake it. -/
def duty : Formula :=
  .and (.not (.and (.not (atRest vS)) abreast))
       (.not (.derived "drv_interaction_draws_ahead_from_behind" [vS, vE] []))

/-- Obligation: d10 (obligation): not drive abreast of or overtake the authorized emergency vehicle or official vehicle of a regulatory agency -/
def obligation : Formula :=
  .forallUser "e" (.implies selected duty)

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
    residues := ["the words give examples of a vehicle moving or preparing to move, which d3 already reads; the duty is the same whether or not the vehicle is arriving at or leaving a scene"]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_2d
