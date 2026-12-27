/-
  LVMC_11_38_030 — LVMC-11-38-030

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (subject): No motorcycle
    f2 (subject): or motor scooter
    f3 (obligation): shall be ridden
    f4 (condition): upon any sidewalk
    f5 (condition): of the City

  Elements (span → atoms, derived):
    f1: atoms ['ru.aggregate=DEF-NRS-484A-135::motorcycle'], derived []
    f2: atoms ['ru.moped'], derived []
    f3: atoms [], derived ['drv.motion.at_rest']
    f4: atoms ['rel.occupies', 'st.sidewalk'], derived []

  How each span is written:
    f1, f2 — the class of `s`: `ru_aggregate s "DEF-NRS-484A-135::motorcycle"` or `ru_moped s`.
    f5     — the applicability: the declared assumption `asm.within_city_limits`.
    f4     — `onSidewalk`: some region of kind `sidewalk` that is a sidewalk (`st_sidewalk w`) and
             that the subject's footprint overlaps (`rel_occupies s w`). "any sidewalk" is the
             existential over every sidewalk of the scene, anchored to `s` by `rel_occupies`.
    f3     — the duty: wherever `onSidewalk` holds, `s` is at rest (`drv_motion_at_rest s` with
             `p.halt_speed_tolerance`). The record places the sidewalk condition in the obligation
             (its applicability is the class and the assumption only), so the obligation is
             `onSidewalk → at rest`, and an observation off every sidewalk complies.
    case `ridden_on_sidewalk` (requires halt): `when` is `onSidewalk`, `shown` the at-rest reading.

  No choice beyond the record's mapping was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_38_030

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-135::motorcycle (f1), ru.moped (f2) -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-135::motorcycle"] [])
      (.atom "ru_moped" [vS] [])

/-- f4: the subject's footprint overlaps some sidewalk. -/
def onSidewalk : Formula :=
  .existsRegion (.lit "sidewalk") "w"
    (.and (.atom "st_sidewalk" [.var "w"] [])
          (.atom "rel_occupies" [vS, .var "w"] []))

/-- f3: the subject is at rest (not ridden). -/
def atRest : Formula :=
  .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Applicability: f5 (condition): of the City -/
def applicability : Formula := .asm "asm.within_city_limits"

/-- Obligation: f3 (obligation): shall be ridden, f4 (condition): upon any sidewalk -/
def obligation : Formula := .implies onSidewalk atRest

def rule : Rule :=
  { id := "LVMC_11_38_030"
    laws := ["LVMC-11-38-030"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "ridden_on_sidewalk"
          kind := .requires .halt
          shown := atRest
          when := onSidewalk } ]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_38_030
