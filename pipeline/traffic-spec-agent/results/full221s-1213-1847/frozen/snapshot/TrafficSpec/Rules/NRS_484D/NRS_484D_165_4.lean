/-
  NRS_484D_165_4 — NRS-484D-165-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (condition): 4. Any lighted headlamps
    d2 (boilerplate): upon a
    d3 (trigger): parked
    d4 (subject): vehicle
    d5 (obligation): shall be depressed or dimmed

  Elements (span → atoms, derived):
    d1: atoms ['sig.headlamp'], derived []
    d3: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    d4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d5: atoms ['sig.headlamp'], derived []

  How each span is written:
    d4: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    d3: `drv_motion_at_rest s ∧ drv_motion_standing s`, both with `p.halt_speed_tolerance` as
        their speed tolerance. The record claims both concepts on d3; standing already entails at
        rest, so the conjunction denotes exactly standing (the record's applicability), and the
        at_rest call states the claim explicitly (the gate requires every claim called directly).
    d1: lighted headlamps are `sig_headlamp s` at a state other than `off`: `.not (sig_headlamp s off)`.
    d5: depressed or dimmed is `sig_headlamp s low_beam`.
  No choice was left open by the record; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484D_165_4

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- d3: the vehicle is parked, read as at rest and standing (at rest, no door open). -/
def parked : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
       (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

/-- d1: its headlamps are lighted (any state other than off). -/
def headlampsLighted : Formula := .not (.atom "sig_headlamp" [vS, .lit "off"] [])

/-- Applicability: d1 (condition): 4. Any lighted headlamps; d3 (trigger): parked -/
def applicability : Formula := .and parked headlampsLighted

/-- Obligation: d5 (obligation): shall be depressed or dimmed -/
def obligation : Formula := .atom "sig_headlamp" [vS, .lit "low_beam"] []

def rule : Rule :=
  { id := "NRS_484D_165_4"
    laws := ["NRS-484D-165-4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484D_165_4
