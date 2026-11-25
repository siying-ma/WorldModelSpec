/-
  NRS_484B_600_1e — NRS-484B-600-1e

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): It is unlawful for any person to drive or operate a vehicle of any kind or character at:
    s2 (condition): In any event,
    s3 (obligation): a rate of speed greater than 80 miles per hour.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
        → the class of `ego`: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`. 'Drive or operate'
          is the record's observable reading (agency): the vehicle's own motion, so no further
          atom; it is not restated in `narrowings`.
    s2: residue (no condition) → the applicability is `tt`: the duty holds for every member of
        the class, whatever the posted limit or the conditions.
    s3: atoms ['kin.speed'], derived []
        → the obligation `kin_speed ego ≤ 80 mph` (the duty forbids "greater than", so equal is
          compliant), the literal through `Units.mph 80` in m/s. Unknown where speed is unobserved.

  Literals the text states (each written through its Units constructor):
    s3: 80 mph — 80 miles per hour

  No choice beyond the record's was needed: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_600_1e

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

def zeroMetres : Term := .lit Q.zero .metre

/-- s3: the text's literal, 80 miles per hour, in m/s. -/
def ceiling : Term := .lit (Units.mph 80) .metrePerSecond

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (condition): In any event, — a residue: it adds no condition. -/
def applicability : Formula := .tt

/-- Obligation: s3 (obligation): a rate of speed greater than 80 miles per hour — forbidden, so
    the speed is at most 80 mph. -/
def obligation : Formula := .cmp (.measure "kin_speed" [vEgo]) .le ceiling

def rule : Rule :=
  { id := "NRS_484B_600_1e"
    laws := ["NRS-484B-600-1e"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["'In any event' says the ceiling holds whatever the posted limit or the conditions; it adds no condition, so the duty is the same with or without these words."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_600_1e
