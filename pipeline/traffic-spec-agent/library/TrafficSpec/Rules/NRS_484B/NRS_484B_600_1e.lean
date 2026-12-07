/-
  NRS_484B_600_1e — NRS-484B-600-1e

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e0 (boilerplate): 1. It is unlawful for
    e9 (subject): any person
    e1 (trigger): to drive or operate
    e2 (subject): a vehicle of any kind or character
    e3 (boilerplate): at:
    e4 (obligation): (e) In any event, a rate of speed greater than 80 miles per hour.

  Elements (span → atoms, derived):
    e9: atoms ['ru.subject'], derived []
    e1: atoms ['kin.speed'], derived []
    e2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e4: atoms ['kin.speed'], derived []

  Literals the text states (each written through its Units constructor):
    e4: 80 mph — 80 miles per hour

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_600_1e

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    e2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"` ("of any kind or
        character" adds no class beyond the aggregate).
    e9: the applicability is `ru_subject s`: s is the judged road user (the person read through the
        vehicle's controlled motion, the record's agency reading).
    e1 + e4: driving or operating at a rate of speed is `kin_speed s`; "unlawful … at a rate of
        speed greater than 80 miles per hour" is the duty `kin_speed s ≤ 80 mph`, the literal
        written through `Units.mph 80` (m/s). "In any event" adds no condition.
  No choice beyond the record's own reading was made: no narrowing of this file's own.
-/

/-- The literal of e4: 80 miles per hour, in m/s. -/
def limit80mph : Term := .lit (Units.mph 80) .metrePerSecond

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: e9 (the judged road user); e1 is read through the speed in the obligation. -/
def applicability : Formula := .atom "ru_subject" [vS] []

/-- Obligation: e4 (obligation): (e) In any event, a rate of speed greater than 80 miles per hour. -/
def obligation : Formula := .cmp (.measure "kin_speed" [vS]) .le limit80mph

def rule : Rule :=
  { id := "NRS_484B_600_1e"
    laws := ["NRS-484B-600-1e"]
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

end TrafficSpec.Rules.NRS_484B_600_1e
