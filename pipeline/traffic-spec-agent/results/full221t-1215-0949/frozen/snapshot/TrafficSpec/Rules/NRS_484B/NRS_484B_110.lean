/-
  NRS_484B_110 — NRS-484B-110

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    x1 (subject): No vehicle
    x2 (obligation): shall at any time be driven
    x3 (condition): through or within a safety zone

  Elements (span → atoms, derived):
    x1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    x2: atoms [], derived ['drv.motion.at_rest']
    x3: atoms ['rel.occupies', 'st.safety_zone'], derived []

  Writing:
    x1 → binder class: ru_aggregate s "DEF-NRS-484A-320::vehicle".
    x3 → applicability: some region of kind safety_zone that s occupies (rel_occupies s z).
    x2 → obligation: drv_motion_at_rest s (p.halt_speed_tolerance); 'at any time' adds no
         condition: the obligation is judged at every observation.
    Case within_safety_zone (requires halt): when = tt (the situation is the whole
    applicability), shown = the obligation.
  No choice beyond the record's own narrowings was made; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_110

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s` (x1): ru.aggregate=DEF-NRS-484A-320::vehicle, the admitted aggregate. -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability (x3): the vehicle's footprint overlaps some safety zone region
    (st.safety_zone, the quantifier kind; rel.occupies, its anchoring relation). -/
def applicability : Formula :=
  .existsRegion (.lit "safety_zone") "z" (.atom "rel_occupies" [vS, .var "z"] [])

/-- Obligation (x2): the vehicle is at rest at that observation (drv.motion.at_rest with the
    reading's halt speed tolerance); any motion there is driving through or within the zone. -/
def obligation : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Case `within_safety_zone` (x2): requires a halt wherever the rule applies; shown as the
    obligation reads it. -/
def caseWithinSafetyZone : RuleCase :=
  { name := "within_safety_zone", kind := .requires .halt, shown := obligation, when := .tt }

def rule : Rule :=
  { id := "NRS_484B_110"
    laws := ["NRS-484B-110"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases := [caseWithinSafetyZone]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_110
