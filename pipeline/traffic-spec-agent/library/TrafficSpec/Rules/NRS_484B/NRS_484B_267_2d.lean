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
    d12: atoms [], derived ['drv.motion.at_rest']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    d6: DEF-NRS-484A-480-3: Every authorized emergency vehicle must be equipped with at least one flashing red warning lamp visible from the front

  How each span is written:
    d1: approachNow = prim_closest_approach_within s e (horizon) ∧ prim_closest_approach_distance
        s e (horizon) < clearance; approached = onceWithin time horizon (approachNow) ∨
        since (rel_longitudinal_overlap s e > 0) (approachNow).
    d2/d9: ru_aggregate e authorized_emergency_vehicle ∨ ru_official_vehicle_kind e regulatory_agency.
    d3/d9/d12: ¬ drv_motion_at_rest e (halt tolerance); d9 heading: rel_same_direction s e.
    d5 (d6 borrowed): sig_warning_lamp e red flashing front.
    d7: ru_aggregate s vehicle; "any other": ¬ same s e.
    d8 (lifts_duty, negated in the applicability): some human_direction device of role
        police_officer (any indication) dev_governs a travel_region r with rel_occupies s r.
    d10: ¬(¬ at_rest s ∧ overlap s e > 0) ∧ ¬ drv_interaction_draws_ahead_from_behind s e.
    "For every such e": the obligation quantifies over every road user and restates e's whole
    selection (eSelected) as the antecedent; the applicability asks that some such e exist.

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

/-- The other road user, bound by the applicability's and the obligation's own quantifiers. -/
def vE : Arg := .var "e"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- d8 (lifts_duty): a person directing traffic of role police_officer, with any indication,
    governs a travel region whose footprint s overlaps. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.existsRegion (.lit "travel_region") "r"
        (.and (.atom "dev_governs" [.var "d", .var "r"] [])
          (.atom "rel_occupies" [vS, .var "r"] []))))

/-- d2/d9: e is of the authorized emergency vehicle aggregate, or an official vehicle of kind
    regulatory_agency. -/
def eKind : Formula :=
  .or (.atom "ru_aggregate" [vE, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
    (.atom "ru_official_vehicle_kind" [vE, .lit "regulatory_agency"] [])

/-- d5 (borrowing d6): a lit warning lamp of colour red, mode flashing, facing front, on e. -/
def eLamp : Formula := .atom "sig_warning_lamp" [vE, .lit "red", .lit "flashing", .lit "front"] []

/-- d3/d9/d12: e moving, not at rest. -/
def eMoving : Formula := .not (.derived "drv_motion_at_rest" [vE] [pHaltSpeedTolerance])

/-- d9: e's heading aligned with s's. -/
def sameDir : Formula := .atom "rel_same_direction" [vS, vE] [pFollowingHeadingTolerance]

/-- The bodies of s and e overlap along s's heading (abreast). -/
def abreast : Formula := .cmp (.measure "rel_longitudinal_overlap" [vS, vE]) .gt zeroMetres

/-- d1: the centres of s and e approach within the horizon to a closest-approach centre distance
    below the clearance. -/
def approachNow : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vE] [pSirenWarningHorizon])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, vE] [pSirenWarningHorizon]) .lt
      pSirenWarningClearance)

/-- d1: the approach at some observation within the horizon behind, or at an observation since
    which the bodies have been abreast at every observation. -/
def approached : Formula :=
  .or (.onceWithin .time pSirenWarningHorizon "s" approachNow)
    (.since abreast approachNow)

/-- The selection of e (d1, d2, d3, d5, d7 "any other", d9), stated whole in both formulas. -/
def eSelected : Formula :=
  .and (.not (.same vS vE))
    (.and eKind (.and eLamp (.and eMoving (.and sameDir approached))))

/-- Applicability: d1 (trigger): 2. Upon approaching; d2 (trigger): an authorized emergency vehicle or an official vehicle of a regulatory agency; d3 (trigger): which is moving or preparing to move in any direction; d4 (trigger): including, without limitation, arriving at or leaving the scene of a crash or other incident; d5 (trigger): and making use of flashing lights meeting the requirements of; d8 (exception, lifts_duty: negated): except when otherwise directed by a law enforcement officer; d9 (condition): (d) If the authorized emergency vehicle or official vehicle of a regulatory agency is moving in the same direction of travel as the driver -/
def applicability : Formula :=
  .and (.not officerDirects) (.existsUser "e" eSelected)

/-- Obligation: d10 (obligation): not drive abreast of or overtake the authorized emergency vehicle or official vehicle of a regulatory agency -/
def obligation : Formula :=
  .forallUser "e"
    (.implies eSelected
      (.and (.not (.and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])) abreast))
        (.not (.derived "drv_interaction_draws_ahead_from_behind" [vS, vE] []))))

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
    residues := ["the words give examples of a vehicle moving or preparing to move, which d3 already reads; the duty is the same whether or not the vehicle is arriving at or leaving a scene", "the definition of \"preparing to move\" (an indication visible to the approaching driver that the vehicle is about to move) widens d3 only for a vehicle not yet moving; paragraph (d) applies only where the vehicle is moving in the same direction of travel as the driver (d9), so under (d) the duty is the same whether or not such an indication is shown", "the use of hand signals by the vehicle's driver is an indication of preparing to move, which under paragraph (d) adds nothing: d9 already requires the vehicle to be moving, so the duty is the same whether or not a hand signal is given"]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_267_2d
