/-
  NRS_484B_600_1e — NRS-484B-600-1e

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (boilerplate): 1.
    s2 (subject): It is unlawful for any person to drive or operate a vehicle of any kind or character at:
    s3 (boilerplate): (e)
    s4 (condition): In any event,
    s5 (obligation): a rate of speed greater than 80 miles per hour

  Elements (span → atoms, derived):
    s2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.halted']
    s5: atoms ['kin.speed'], derived []

  Literals the text states (each written through its Units constructor):
    s5: 80 mph — 80 miles per hour

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s2: binder class `ru_aggregate(ego, "DEF-NRS-484A-320::vehicle")`; "drive or operate" by the
        record's observable reading: applicability `¬ drv_motion_halted(ego; p.speed_resolution)`.
    s4: residue (the node's); no formula.
    s5: obligation `kin_speed(ego) ≤ Units.mph 80` — "greater than" is the violation, so equal
        to the figure complies.
  No choice beyond the record's was made: no narrowing of this session.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_600_1e

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"

def zeroMetres : Term := .lit Q.zero .metre

/-- The law's figure (s5): 80 miles per hour, through the Units constructor. -/
def limit80mph : Term := .lit (Units.mph 80) .metrePerSecond

/-- Class of `ego` (s2): "a vehicle" — the admitted aggregate DEF-NRS-484A-320::vehicle. -/
def clsEgo : Formula :=
  .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability (s2): "to drive or operate", read (the record's observable reading) as the
    vehicle not at rest: drv.motion.halted(ego) with p.speed_resolution is false. s4 ("In any
    event") is a residue: no condition of the scene. -/
def applicability : Formula :=
  .not (.derived "drv_motion_halted" [vEgo] [pSpeedResolution])

/-- Obligation (s5): the speed is not greater than 80 mph — kin.speed at most the figure. -/
def obligation : Formula :=
  .cmp (.measure "kin_speed" [vEgo]) .le limit80mph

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
    residues := ["\"In any event\" says the stated maximum holds whatever the paragraph's other limits or standards would allow; it names no condition of the scene, so the duty is the same whether or not its words hold."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_600_1e
