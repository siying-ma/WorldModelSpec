/-
  NRS_484B_710_o2 — NRS-484B-710

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    i1 (subject): The driver of any motor vehicle
    i2 (exception): other than an authorized emergency vehicle
    i3 (exception): on official business
    i4 (sibling): shall not follow
    i5 (sibling): any fire apparatus
    i6 (sibling): traveling
    i7 (sibling): in response to a fire alarm
    i8 (sibling): closer than 500 feet
    i9 (obligation): or driving to or park such vehicle
    i10 (condition): within 500 feet
    i11 (trigger): of fire apparatus
    i12 (trigger): which stopped
    i13 (trigger): in answer to a fire alarm.

  Elements (span → atoms, derived):
    i1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    i2: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []
    i9: atoms [], derived ['drv.motion.standing', 'drv.motion.at_rest']
    i10: atoms ['rel.surface_gap'], derived []
    i11: atoms ['ru.fire_apparatus'], derived []
    i12: atoms [], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    i10: 500 ft — 500 feet

  How each span is written:
    i1  — class of s: `ru_aggregate s DEF-NRS-484A-130::motor_vehicle`.
    i2, i3 (lifts_duty, joined as the record's applicability joins them: both together lift the
          duty) — `not (ru_aggregate s DEF-NRS-484A-020::authorized_emergency_vehicle ∧
          fact.on_official_business s)` in the applicability.
    i11, i12, i13, i10 — `nearFire f`: f is another road user (`not (same s f)`), `ru_fire_apparatus f`,
          `drv_motion_at_rest f` (p.halt_speed_tolerance), `fact.answering_fire_alarm f`, and the
          surface gap between s and f below `Units.feet 500`. The applicability asks for some such f;
          the obligation states the duty for every such f (the record's "for every such fire
          apparatus f").
    i9  — "park": `not drv_motion_standing s`; "driving to … within 500 feet": not (s moving here —
          `not drv_motion_at_rest s` — while at the previous observation f was at rest, answering
          the alarm and at a gap of at least 500 ft). The previous observation is read through
          `rises (not ψ)` with ψ = f at rest ∧ answering ∧ gap ≥ 500 ft: under the antecedent
          `nearFire f` ψ fails here (the gap is below 500 ft), so `rises (not ψ)` there is exactly ψ at
          the previous observation, and false at the first observation (no previous one recorded).

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_710_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The fire apparatus quantified over. -/
def vF : Arg := .var "f"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- i10: the text's distance, 500 feet. -/
def fiveHundredFeet : Term := .lit (Units.feet 500) .metre

/-- i10: the gap between the bodies of s and f. -/
def gapSF : Term := .measure "rel_surface_gap" [vS, vF]

/-- i12: f at rest. -/
def fAtRest : Formula := .derived "drv_motion_at_rest" [vF] [pHaltSpeedTolerance]

/-- i13: f declared answering a fire alarm. -/
def fAnswering : Formula := .fact "fact.answering_fire_alarm" [vF]

/-- i11, i12, i13, i10: f is a fire apparatus other than s, at rest, answering a fire alarm, with
    the gap between the bodies below 500 ft. -/
def nearFire : Formula :=
  .and (.not (.same vS vF))
    (.and (.atom "ru_fire_apparatus" [vF] [])
      (.and fAtRest
        (.and fAnswering
          (.cmp gapSF .lt fiveHundredFeet))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- i2 ∧ i3: an authorized emergency vehicle on official business. -/
def exempt : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] [])
    (.fact "fact.on_official_business" [vS])

/-- Applicability: i2 (exception, lifts_duty: negated): other than an authorized emergency vehicle; i3 (exception, lifts_duty: negated): on official business; i10 (condition): within 500 feet; i11 (trigger): of fire apparatus; i12 (trigger): which stopped; i13 (trigger): in answer to a fire alarm. -/
def applicability : Formula :=
  .and (.not exempt) (.existsUser "f" nearFire)

/-- ψ: f at rest, answering the alarm, and the gap at least 500 ft (the situation before s drove in). -/
def outsideArea : Formula :=
  .and fAtRest (.and fAnswering (.cmp gapSF .ge fiveHundredFeet))

/-- i9 "driving to … within 500 feet": s moving here, having been at least 500 ft from the
    stopped, answering apparatus at the previous observation. -/
def droveIn : Formula :=
  .and (.not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]))
    (.rises (.not outsideArea))

/-- Obligation: i9 (obligation): or driving to or park such vehicle -/
def obligation : Formula :=
  .forallUser "f"
    (.implies nearFire
      (.and (.not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))
        (.not droveIn)))

def rule : Rule :=
  { id := "NRS_484B_710_o2"
    laws := ["NRS-484B-710"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := ["fact.on_official_business", "fact.answering_fire_alarm"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_710_o2
