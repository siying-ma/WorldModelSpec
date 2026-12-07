/-
  LVMC_11_52_300 — LVMC-11-52-300

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): Except for a motor vehicle
    s2 (subject): no person
    s3 (obligation): shall park
    s4 (subject): any vehicle
    s5 (condition): on any
    s6 (condition): street
    s7 (condition): for a period of time longer than thirty minutes
    s8 (condition): between the hours of one a.m. and six a.m. of any day

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    s2: atoms ['ru.subject'], derived []
    s3: atoms [], derived ['drv.motion.standing']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['rel.occupies', 'st.highway'], derived []
    s7: atoms ['kin.time'], derived ['drv.motion.standing']

  How each is written:
    s4: the class of `s`, `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s1: lifts_duty, in the applicability negated: `¬ ru_aggregate s "DEF-NRS-484A-130::motor_vehicle"`.
    s2: `ru_subject s` in the applicability.
    s3: `drv_motion_standing s [p.halt_speed_tolerance]` in the applicability (the vehicle is parked
        at the judged observation) and inside the counted period of the obligation.
    s5: some region of kind `highway` that `s` occupies (`rel_occupies s h`), in the applicability
        and again, as the same selection, inside the counted period of the obligation.
    s6: the assumption `asm.within_city_limits`; s8: the assumption `asm.between_one_am_and_six_am`.
    s7: the time since standing on a highway last became true (`Term.sinceRise`, read from the
        observations' instants, kin.time), compared strictly greater than the literal thirty
        minutes (`Units.minutes 30`): violated where greater, compliant where not.

  No choice beyond the record's narrowings was made.

  Literals the text states (each written through its Units constructor):
    s7: 30 min — thirty minutes

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_300

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s7: the text's thirty minutes. -/
def thirtyMinutes : Term := .lit (Units.minutes 30) .second

/-- s3: `s` is standing (parked) at the observation. -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- s5/s6: `s`'s footprint is on some highway (the street). -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s1 (exception, lifts_duty: negated): Except for a motor vehicle; s5 (condition): on any; s6 (condition): street; s7 (condition): for a period of time longer than thirty minutes; s8 (condition): between the hours of one a.m. and six a.m. of any day -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.not (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []))
      (.and standing
        (.and onHighway
          (.and (.asm "asm.within_city_limits") (.asm "asm.between_one_am_and_six_am")))))

/-- Obligation: s3 (obligation): shall park — the current period of standing on a highway has not
    lasted longer than thirty minutes (s7). -/
def obligation : Formula :=
  .not (.cmp (.sinceRise (.and standing onHighway)) .gt thirtyMinutes)

def rule : Rule :=
  { id := "LVMC_11_52_300"
    laws := ["LVMC-11-52-300"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.within_city_limits", "asm.between_one_am_and_six_am"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_300
