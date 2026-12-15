/-
  LVMC_11_52_136 — LVMC-11-52-136

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    q1 (subject): No person
    q2 (obligation): shall park
    q3 (subject): a vehicle
    q4 (condition): in an access aisle

  Elements (span → atoms, derived):
    q1: atoms ['ru.subject'], derived []
    q2: atoms [], derived ['drv.motion.standing']
    q3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    q4: atoms ['st.parking_space', 'rel.occupies'], derived []

  How each span is written:
    q1/q3: the subject binder `s`, its class `ru_subject s` (the road user judged) and the admitted
      aggregate `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    q4: some structure of kind `parking_space` whose designation is `access_aisle` and which the
      subject's footprint overlaps (`rel_occupies s a`); this is the applicability.
    q2: "shall not park" is `not (drv_motion_standing s [p.halt_speed_tolerance])`, judged at every
      observation the rule applies; the obligation names no region, so the applicability's
      selection need not be repeated.
  No choice beyond the record's own observable readings was made.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_136

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: q4 (condition): in an access aisle — the subject's footprint overlaps a
    parking space of designation access_aisle. -/
def applicability : Formula :=
  .existsRegion (.lit "parking_space") "a"
    (.and (.atom "st_parking_space_designation" [.var "a", .lit "access_aisle"] [])
          (.atom "rel_occupies" [vS, .var "a"] []))

/-- Obligation: q2 (obligation): shall park — the subject is not standing. -/
def obligation : Formula :=
  .not (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

def rule : Rule :=
  { id := "LVMC_11_52_136"
    laws := ["LVMC-11-52-136"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_136
