/-
  NRS_484B_220_1 — NRS-484B-220-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (condition): 1. Upon a highway designated and signposted for one-way traffic
    h2 (subject): a vehicle
    h3 (obligation): shall be driven only in the direction designated.

  Elements (span → atoms, derived):
    h1: atoms ['st.one_way_roadway', 'rel.occupies', 'dev.regulatory_sign', 'dev.governs'], derived []
    h2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    h3: atoms [], derived ['drv.motion.moves_against_carrier']

  How each span is written:
    h2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    h1: some region `r` of kind `one_way_roadway` that `s` occupies (`rel_occupies s r`) and that a
        device `d` of kind `regulatory_sign` with code `one_way` (`dev_regulatory_sign_code d one_way`)
        governs (`dev_governs d r`).
    h3: for every region `r` selected as in h1 (the whole selection restated: one-way roadway,
        occupied by `s`, governed by a one_way regulatory sign), `s` does not move against `r`'s
        designated direction: `not (drv_motion_moves_against_carrier s r)` with speed_tolerance
        `p.halt_speed_tolerance` and alignment_tolerance `p.following_heading_tolerance`, the
        record's parameters in the concept's order.

  No choice beyond the record's own narrowings was taken.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_220_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pFollowingHeadingTolerance : Term := .param "p.following_heading_tolerance"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- h1: the roadway `r` is signposted one-way: a regulatory sign of code one_way governs it. -/
def signposted (r : String) : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "one_way"] [])
          (.atom "dev_governs" [.var "d", .var r] []))

/-- h1: `s` is upon the one-way roadway `r`, which is signposted one-way. -/
def upon (r : String) : Formula :=
  .and (.atom "rel_occupies" [vS, .var r] []) (signposted r)

/-- Applicability: h1 (condition): 1. Upon a highway designated and signposted for one-way traffic -/
def applicability : Formula :=
  .existsRegion (.lit "one_way_roadway") "r" (upon "r")

/-- Obligation: h3 (obligation): shall be driven only in the direction designated. -/
def obligation : Formula :=
  .forallRegion (.lit "one_way_roadway") "r"
    (.implies (upon "r")
      (.not (.derived "drv_motion_moves_against_carrier" [vS, .var "r"]
        [pHaltSpeedTolerance, pFollowingHeadingTolerance])))

def rule : Rule :=
  { id := "NRS_484B_220_1"
    laws := ["NRS-484B-220-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_220_1
