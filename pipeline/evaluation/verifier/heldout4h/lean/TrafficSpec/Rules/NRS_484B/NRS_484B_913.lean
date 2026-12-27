/-
  NRS_484B_913 — NRS-484B-913

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (subject): A vehicle
    a2 (obligation): shall not be driven over
    a3 (condition): any unprotected hose
    a4 (condition): of a fire department
    a5 (condition): when laid down on any highway or private way or place
    a6 (condition): for use at any fire or alarm of fire or practice runs
    a7 (exception): without the consent of the fire department official in command

  Elements (span → atoms, derived):
    a1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a2: atoms ['rel.contact', 'st.region_geometry'], derived ['drv.motion.at_rest']
    a3: atoms ['st.obstruction', 'st.region_geometry'], derived []
    a4: atoms ['st.obstruction'], derived []
    a5: atoms ['st.obstruction', 'st.region_geometry'], derived []
    a6: atoms ['st.obstruction'], derived []

  How each span is written:
    a1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the admitted aggregate, never expanded.
    a3–a6: a region `h` of kind `obstruction` (st.obstruction) whose kind attribute is `hose` and
        whose protected attribute is false (never read from the kind); its outline
        (st.region_geometry) is what `rel_contact_structure` reads. a4, a6 (status, purpose) and the
        place list of a5 add no condition beyond the hose lying there (the plan's observable
        readings).
    a2: driving over = s's body touching or overlapping h's outline (`rel_contact_structure s h`,
        rel.contact read against a structure, through st.region_geometry) while s is not at rest
        (`drv_motion_at_rest s` with p.halt_speed_tolerance). The duty, at every such hose, is: s
        at rest. st.region_geometry, the outline the contact reads, is written as the precondition
        of the contact: `definedWhen (st_region_geometry_distance s h ≥ 0) (rel_contact_structure
        s h)` — the contact, read where the ground distance from s's body to h's outline is
        recorded. A distance is never negative, so the precondition is never false: it adds no
        condition, and leaves the contact unknown, for want of the hose's geometry, where that
        geometry is not recorded.
    a7 (meets_duty): `.fact "fact.consent_to_drive_over_hose" [s, h]` disjoined beside the duty.
    The obligation re-states the applicability's whole selection of h (kind hose, not protected,
    in contact) for every such hose. The case `on_unprotected_hose` requires a halt where some such
    hose is in contact and the consent is declared false.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_913

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The hose region a quantifier binds. -/
def vH : Arg := .var "h"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- a3–a6: `h` is a hose obstruction lying bare (protected false). -/
def unprotectedHose : Formula :=
  .and (.atom "st_obstruction_kind" [vH, .lit "hose"] [])
       (.not (.atom "st_obstruction_protected" [vH] []))

/-- a2: s's body touches or overlaps h's outline (rel.contact against a structure), read where the
    ground distance from s's body to h's outline (st.region_geometry) is recorded. -/
def onHose : Formula :=
  .definedWhen (.cmp (.measure "st_region_geometry_distance" [vS, vH]) .ge zeroMetres)
    (.atom "rel_contact_structure" [vS, vH] [])

/-- The selection of the hose: unprotected, and under s's body. -/
def hoseSelection : Formula := .and unprotectedHose onHose

/-- a2: s at rest (not being driven). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- a7: the consent of the official in command, for s and h. -/
def consent : Formula := .fact "fact.consent_to_drive_over_hose" [vS, vH]

/-- Applicability: a3 (condition): any unprotected hose; a4 (condition): of a fire department; a5 (condition): when laid down on any highway or private way or place; a6 (condition): for use at any fire or alarm of fire or practice runs -/
def applicability : Formula :=
  .existsRegion (.lit "obstruction") "h" hoseSelection

/-- Obligation: a2 (obligation): shall not be driven over; a7 (exception, meets_duty: beside the duty): without the consent of the fire department official in command -/
def obligation : Formula :=
  .forallRegion (.lit "obstruction") "h"
    (.implies hoseSelection (.or atRest consent))

/-- Case `on_unprotected_hose`: on an unprotected hose with consent declared false, s must halt. -/
def caseOnUnprotectedHose : RuleCase :=
  { name := "on_unprotected_hose"
    kind := .requires .halt
    shown := atRest
    when := .existsRegion (.lit "obstruction") "h" (.and hoseSelection (.not consent)) }

def rule : Rule :=
  { id := "NRS_484B_913"
    laws := ["NRS-484B-913"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [caseOnUnprotectedHose]
    assumptions := []
    intentions := []
    facts := ["fact.consent_to_drive_over_hose"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_913
