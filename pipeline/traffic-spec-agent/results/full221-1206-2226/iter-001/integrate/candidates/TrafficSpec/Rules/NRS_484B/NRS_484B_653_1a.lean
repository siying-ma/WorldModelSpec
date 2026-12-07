/-
  NRS_484B_653_1a — NRS-484B-653-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    r1 (subject): 1. It is unlawful for a person to:
    r2 (obligation): (a) Drive a vehicle
    r3 (standard): in willful or wanton disregard of the safety of persons or property
    r4 (condition): on a highway
    r5 (condition): or premises to which the public has access.
    r6 (definitional): A violation of paragraph (a), (b) or (d) of this subsection or subsection 1 of NRS 484B.550 constitutes reckless driving.

  Elements (span → atoms, derived):
    r1: atoms ['ru.subject'], derived []
    r2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.at_rest']
    r4: atoms ['rel.occupies', 'st.highway'], derived []

  How each span is written:
    r1: `ru_subject s` in the applicability: the judged road user is the one the rule binds.
    r2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; "Drive" is
        `¬ drv_motion_at_rest s (p.halt_speed_tolerance)` in the applicability.
    r4: some region of kind `highway` whose footprint `s` overlaps (`rel_occupies s h`).
    r5: the declared assumption `asm.on_premises_open_to_public`, disjoined with r4.
    r3 (surrogate, the operationalization): a conflict is
          some road user u, u not s, with `prim_closest_approach_within s u (p.conflict_horizon)`
          and `prim_closest_approach_distance s u (p.conflict_horizon) < p.conflict_clearance`,
          or `rel_contact s u`;
        or some region of kind `obstruction`, or of kind `fire_hydrant`, whose outline s's body
          touches: `rel_contact_structure s o`, conjoined with the outline's ground distance from
          st.region_geometry (`st_region_geometry_distance s o ≤ 0`) — the contract's "the outline
          from st.region_geometry", which also ties the region to `s`.
        The duty is violated where a conflict holds while `kin_accel_longitudinal s` is above
        `-p.conflict_response_deceleration` (no braking response).
    r6: residue (the record's).
  Choices the text did not dictate: none beyond the record; the closest-approach distance is read
  only where the approach lies within the horizon (the distance is undefined otherwise), so the two
  primitive leaves are conjoined.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_653_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pConflictResponseDeceleration : Term := .param "p.conflict_response_deceleration"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- r2: "Drive": the vehicle is not at rest. -/
def driving : Formula := .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- r4: on a highway: s's footprint overlaps a highway region. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- r5: or premises to which the public has access. -/
def onPublicPremises : Formula := .asm "asm.on_premises_open_to_public"

/-- Applicability: r4 (condition): on a highway; r5 (condition): or premises to which the public has access. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and driving (.or onHighway onPublicPremises))

/-- r3: a serious conflict with, or contact with, another road user u. -/
def conflictWithUser : Formula :=
  .existsUser "u"
    (.and (.not (.same (.var "u") vS))
      (.or
        (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon]) .lt
            pConflictClearance))
        (.atom "rel_contact" [vS, .var "u"] [])))

/-- r3: s's body touches the outline of a region of the kind (obstruction, fire hydrant). -/
def contactWithStructure (kind var : String) : Formula :=
  .existsRegion (.lit kind) var
    (.and (.cmp (.measure "st_region_geometry_distance" [vS, .var var]) .le zeroMetres)
      (.atom "rel_contact_structure" [vS, .var var] []))

/-- r3: no braking response: longitudinal acceleration above the negative response deceleration. -/
def noBrakingResponse : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [vS]) .gt (.neg pConflictResponseDeceleration)

/-- Obligation: r2 (obligation): (a) Drive a vehicle; r3 (standard): in willful or wanton disregard of the safety of persons or property -/
def obligation : Formula :=
  .not
    (.and
      (.or conflictWithUser
        (.or (contactWithStructure "obstruction" "o") (contactWithStructure "fire_hydrant" "f")))
      noBrakingResponse)

def rule : Rule :=
  { id := "NRS_484B_653_1a"
    laws := ["NRS-484B-653-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.on_premises_open_to_public"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "willful or wanton disregard of the safety of persons or property"
          concepts := ["kin.accel_longitudinal", "prim.closest_approach_distance", "prim.closest_approach_within", "rel.contact", "st.fire_hydrant", "st.obstruction", "st.region_geometry"]
          params := ["p.conflict_horizon", "p.conflict_clearance", "p.conflict_response_deceleration"]
          convention := "Traffic-conflict technique: the moving vehicle disregards the safety of persons or property where another road user approaches it within p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance (a serious conflict with a person), or its body touches another road user or an obstruction or fire hydrant (rel.contact, rel_contact_structure, the outline from st.region_geometry: harm to persons or property), and it does not respond by decelerating at least p.conflict_response_deceleration (kin.accel_longitudinal at most its negative). A state of mind: the operationalization is a surrogate."
          surrogate := true } ]
    residues := ["Names the offence a violation of paragraph (a) constitutes; it states no condition on the conduct the rule checks."]
    narrowings := []
    surrogate := true
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_653_1a
