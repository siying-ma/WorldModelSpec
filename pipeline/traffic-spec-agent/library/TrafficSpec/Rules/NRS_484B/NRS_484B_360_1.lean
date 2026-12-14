/-
  NRS_484B_360_1 — NRS-484B-360-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    n1 (subject): A school bus
    n2 (obligation): shall not exceed: 1. A speed of 55 miles per hour
    n3 (condition): when transporting pupils to and from school
    n4 (boilerplate): ; or

  Elements (span → atoms, derived):
    n1: atoms ['ru.aggregate=DEF-NRS-484A-230::school_bus'], derived []
    n2: atoms ['kin.speed'], derived []

  Literals the text states (each written through its Units constructor):
    n2: 55 mph — 55 miles per hour

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    n1: class of `s` = ru_aggregate(s, "DEF-NRS-484A-230::school_bus") — the admitted aggregate,
        never its class list.
    n3: applicability = fact.transporting_pupils_to_or_from_school declared of `s`.
    n2: obligation = kin_speed(s) ≤ 55 mph ("shall not exceed": equal to the limit complies).
  No choice was left open: no narrowing is declared.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_360_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- The text's literal (n2): 55 miles per hour, in m/s. -/
def speed55mph : Term := .lit (Units.mph 55) .metrePerSecond

/-- Class of `s` (n1): membership of the admitted aggregate DEF-NRS-484A-230::school_bus. -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-230::school_bus"] []

/-- Applicability (n3): the source declares `s` on a trip carrying pupils to or from school. -/
def applicability : Formula :=
  .fact "fact.transporting_pupils_to_or_from_school" [vS]

/-- Obligation (n2): `s`'s speed does not exceed 55 mph (at most the literal). -/
def obligation : Formula :=
  .cmp (.measure "kin_speed" [vS]) .le speed55mph

def rule : Rule :=
  { id := "NRS_484B_360_1"
    laws := ["NRS-484B-360-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := ["fact.transporting_pupils_to_or_from_school"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_360_1
