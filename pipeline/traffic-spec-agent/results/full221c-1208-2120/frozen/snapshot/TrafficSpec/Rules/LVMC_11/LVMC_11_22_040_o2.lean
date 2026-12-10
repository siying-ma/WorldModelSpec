/-
  LVMC_11_22_040_o2 — LVMC-11-22-040

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): The driver of a vehicle
    o1 (sibling): shall not drive within any sidewalk area
    e1 (sibling): except at a permanent or temporary driveway
    o2 (obligation): or permit such vehicle to stand thereon

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o2: atoms ['st.sidewalk', 'rel.occupies'], derived ['drv.motion.standing']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_22_040_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"` — the admitted aggregate, by its id.
    o2 ('thereon'): the applicability selects a sidewalk region the subject's footprint overlaps,
        `existsRegion "sidewalk" w (rel_occupies s w)` (st.sidewalk as the quantifier's kind,
        rel.occupies anchoring w to s), as the record's applicability states.
    o2 ('stand'): the obligation is `not (drv_motion_standing s [p.halt_speed_tolerance])`; the
        concept carries the definition's passenger exception (an open door) whole. The region
        is not restated in the obligation: the record's obligation speaks of the standing only,
        and the rule is judged only where the applicability holds.
  No choice beyond the record's mapping; no narrowing declared.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s's footprint overlaps a sidewalk region w. -/
def applicability : Formula :=
  .existsRegion (.lit "sidewalk") "w" (.atom "rel_occupies" [vS, .var "w"] [])

/-- Obligation: o2 (obligation): or permit such vehicle to stand thereon — s is not standing. -/
def obligation : Formula :=
  .not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

def rule : Rule :=
  { id := "LVMC_11_22_040_o2"
    laws := ["LVMC-11-22-040"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_22_040_o2
