/-
  LVMC_11_43_010_A — LVMC-11-43-010-A

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a1 (boilerplate): The following regulations pertain to the operation of
    a2 (subject): vehicles
    a3 (condition): within a roundabout
    a4 (subject): (A) All vehicular travel
    a5 (obligation): shall be in a counterclockwise direction

  Elements (span → atoms, derived):
    a2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a3: atoms ['rel.occupies', 'st.roundabout'], derived []
    a4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    a5: atoms [], derived ['drv.motion.circulates_clockwise_about']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_43_010_A

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    a2, a4: the subject's class, `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the admitted
            aggregate, claimed whole).
    a3: `existsRegion roundabout r (rel_occupies s r)`: some st.roundabout region the subject's
        footprint overlaps.
    a5: the record's obligation: for every roundabout region the subject occupies (the
        applicability's whole selection, written again), drv.motion.circulates_clockwise_about(s, r)
        with speed_tolerance p.halt_speed_tolerance does not hold. Violated where it holds for some
        such r, compliant where false for all, unknown otherwise (the three-valued forall).
  No choice beyond the record's was made: no narrowing of this file's own.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: a3 (condition): within a roundabout -/
def applicability : Formula :=
  .existsRegion (.lit "roundabout") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- Obligation: a5 (obligation): shall be in a counterclockwise direction -/
def obligation : Formula :=
  .forallRegion (.lit "roundabout") "r"
    (.implies (.atom "rel_occupies" [vS, .var "r"] [])
      (.not (.derived "drv_motion_circulates_clockwise_about" [vS, .var "r"] [pHaltSpeedTolerance])))

def rule : Rule :=
  { id := "LVMC_11_43_010_A"
    laws := ["LVMC-11-43-010-A"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_43_010_A
