/-
  NRS_484D_205_4 — NRS-484D-205-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (boilerplate): 4.
    d2 (subject): Any motor vehicle
    d3 (condition): may be equipped with one or more backup lamps either separately or in combination with other lamps
    d4 (obligation): Backup lamps shall not be lighted
    d5 (condition): when the vehicle is in forward motion

  Elements (span → atoms, derived):
    d2: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    d4: atoms ['sig.reverse_lamp'], derived []
    d5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.moving_forward']

  How each span is written:
    d2: binder class `ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
    d3: residue (the node's); nothing written.
    d4: obligation `¬ sig_reverse_lamp s`.
    d5: applicability `ru_aggregate s "DEF-NRS-484A-320::vehicle"` ∧
        `drv_motion_moving_forward(s; p.halt_speed_tolerance)`.
  No choice was left open; no narrowing.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484D_205_4

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s` (d2): ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- Applicability (d5): the vehicle (ru.aggregate DEF-NRS-484A-320::vehicle) is in forward motion
    (drv.motion.moving_forward with p.halt_speed_tolerance). d3 is a residue. -/
def applicability : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])
       (.derived "drv_motion_moving_forward" [vS] [pHaltSpeedTolerance])

/-- Obligation (d4): the backup lamps of `s` are not lit. -/
def obligation : Formula := .not (.atom "sig_reverse_lamp" [vS] [])

def rule : Rule :=
  { id := "NRS_484D_205_4"
    laws := ["NRS-484D-205-4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The permission to equip a motor vehicle with backup lamps, separately or combined with other lamps, imposes nothing a trace can violate; a vehicle whose backup lamps are lit carries them, so the duty is the same whether or not the words are read."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484D_205_4
