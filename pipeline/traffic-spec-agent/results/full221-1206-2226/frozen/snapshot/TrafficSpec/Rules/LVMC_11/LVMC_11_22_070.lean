/-
  LVMC_11_22_070 — LVMC-11-22-070

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): No vehicle
    s2 (obligation): shall at any time be driven
    s3 (condition): through or within a safety zone

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['st.safety_zone', 'rel.occupies'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_22_070

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` as the class of `s`.
    s3: some region of kind `safety_zone` (st.safety_zone, the quantifier's kind) whose region the
        footprint of `s` overlaps (`rel_occupies s z`), judged at each observation.
    s2: "shall not be driven" there is the subject at rest (`drv_motion_at_rest s` with
        p.halt_speed_tolerance), judged at every observation ("at any time": no time exception).
  Case `within_safety_zone` (requires halt): its situation is the applicability itself, so `when`
  is `.tt`; `shown` is the at-rest concept as the obligation reads it.
  No choice was left open by the record: no narrowing of this session's own.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s3 (condition): through or within a safety zone -/
def applicability : Formula :=
  .existsRegion (.lit "safety_zone") "z" (.atom "rel_occupies" [vS, .var "z"] [])

/-- The subject at rest (drv.motion.at_rest, with the halt tolerance). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: s2 (obligation): shall at any time be driven -/
def obligation : Formula := atRest

def rule : Rule :=
  { id := "LVMC_11_22_070"
    laws := ["LVMC-11-22-070"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "within_safety_zone", kind := .requires .halt, shown := atRest, when := .tt } ]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_22_070
