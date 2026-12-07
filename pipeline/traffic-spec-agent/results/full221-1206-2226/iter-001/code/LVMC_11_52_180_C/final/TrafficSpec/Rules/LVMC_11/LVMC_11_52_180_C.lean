/-
  LVMC_11_52_180_C — LVMC-11-52-180-C

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (C) A vehicle
    s2 (condition): otherwise lawfully
    s3 (condition): parked in an alley
    s4 (obligation): shall not park for a greater period than thirty minutes within any one-hour period

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s3: atoms ['rel.occupies', 'st.alley'], derived ['drv.motion.standing']
    s4: atoms ['rel.occupies', 'st.alley'], derived ['drv.motion.standing']

  Literals the text states (each written through its Units constructor):
    s4: 30 min — thirty minutes
    s4: 1 h — one-hour

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_180_C

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pHeadingSinceStepCarlaSceneGraph : Term := .param "p.heading_since_step_carla_scene_graph"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written.
    s1: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`, the admitted aggregate id.
    s2: a residue (the node's): no formula.
    s3: "parked" is `drv_motion_standing s` with p.halt_speed_tolerance (the concept carries the
        exception of loading or unloading through an open door, the node's observable reading);
        "in an alley" is some region of kind `alley` (st.alley, the quantifier's kind) that the
        vehicle's footprint overlaps (`rel_occupies s a`), the anchoring relation.
    s4: the time `s` stood with its footprint on some alley (the same conjunction as s3, the
        record's whole selection written again, since the obligation is its own formula), as the
        samples show it over the one-hour window behind the judged observation (literal 1 h), is
        greater than thirty minutes (literal 30 min): `durationWithin` with the run's reviewed step
        parameter p.heading_since_step_carla_scene_graph, compared by `gt` (strict, "greater
        period than"). The obligation is the negation of that comparison: violated where the
        sampled time exceeds thirty minutes.
  No reading of my own beyond the record's: `narrowings` is empty.
-/

/-- The literals the text states. -/
def thirtyMinutes : Term := .lit (Units.minutes 30) .second
def oneHour : Term := .lit (Units.hours 1) .second

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- `s` is standing (parked, read through drv.motion.standing). -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- `s`'s footprint overlaps some alley. -/
def onAlley : Formula := .existsRegion (.lit "alley") "a" (.atom "rel_occupies" [vS, .var "a"] [])

/-- Applicability: s2 (condition): otherwise lawfully (residue); s3 (condition): parked in an alley -/
def applicability : Formula := .and standing onAlley

/-- Obligation: s4 (obligation): shall not park for a greater period than thirty minutes within any one-hour period -/
def obligation : Formula :=
  .not (.durationWithin oneHour pHeadingSinceStepCarlaSceneGraph (.and standing onAlley) .gt thirtyMinutes)

def rule : Rule :=
  { id := "LVMC_11_52_180_C"
    laws := ["LVMC-11-52-180-C"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["'otherwise lawfully' concedes that the vehicle's parking may comply with every other rule and says that this compliance does not excuse the time limit; it exempts no unlawfully parked vehicle from the limit, so the duty is the same whether or not the vehicle is otherwise lawfully parked, and the other parking rules judge the other grounds on their own"]  -- the node's, verbatim; not yours to change
    purposes := [.standingOrParking]
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_180_C
