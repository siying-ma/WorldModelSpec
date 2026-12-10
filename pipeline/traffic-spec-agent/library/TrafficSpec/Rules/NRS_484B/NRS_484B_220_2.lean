/-
  NRS_484B_220_2 — NRS-484B-220-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    i1 (subject): 2. A vehicle
    i2 (trigger): passing around a rotary traffic island
    i3 (obligation): shall be driven only to the right of such island.

  Elements (span → atoms, derived):
    i1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    i2: atoms ['rel.occupies', 'st.roundabout'], derived []
    i3: atoms [], derived ['drv.motion.circulates_clockwise_about']

  How each is written:
    i1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the subject's class.
    i2: some region of kind `roundabout` (st.roundabout, through the quantifier's kind) that the
        subject occupies (rel.occupies).
    i3: for every roundabout the subject occupies (the applicability's whole selection, written
        again), the subject does not circulate clockwise about its reference point:
        `drv_motion_circulates_clockwise_about s r` with speed_tolerance p.halt_speed_tolerance is
        false. The record states the duty for every such roundabout; it is written so.
  No choice beyond the record's own narrowings was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_220_2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The roundabout variable bound by the region quantifiers. -/
def vR : Arg := .var "r"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The subject occupies roundabout `r` (i2). -/
def onRoundabout : Formula := .atom "rel_occupies" [vS, vR] []

/-- Applicability: i2 (trigger): passing around a rotary traffic island -/
def applicability : Formula := .existsRegion (.lit "roundabout") "r" onRoundabout

/-- Obligation: i3 (obligation): shall be driven only to the right of such island. -/
def obligation : Formula :=
  .forallRegion (.lit "roundabout") "r"
    (.implies onRoundabout
      (.not (.derived "drv_motion_circulates_clockwise_about" [vS, vR] [pHaltSpeedTolerance])))

def rule : Rule :=
  { id := "NRS_484B_220_2"
    laws := ["NRS-484B-220-2"]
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

end TrafficSpec.Rules.NRS_484B_220_2
