/-
  NRS_486_251_1 — NRS-486-251-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    m1 (subject): 1. Every motorcycle or moped
    m2 (condition): operated
    m3 (condition): upon a highway of this State
    m4 (condition): at any time from one-half hour after sunset to one-half hour before sunrise
    m5 (condition): and at any other time when, because of insufficient light or unfavorable atmospheric conditions
    m6 (condition): persons and vehicles on the highway are not clearly discernible at a distance of 1,000 feet ahead
    m7 (obligation): must display lighted lamps and illuminating devices

  Elements (span → atoms, derived):
    m1: atoms ['ru.aggregate=DEF-NRS-486-041::motorcycle', 'ru.aggregate=DEF-NRS-486-038::moped'], derived []
    m2: atoms [], derived ['drv.motion.at_rest']
    m3: atoms ['rel.occupies', 'st.highway'], derived []
    m4: atoms ['env.darkness'], derived []
    m5: atoms ['env.darkness', 'env.visibility'], derived []
    m6: atoms ['env.visibility'], derived []
    m7: atoms ['sig.headlamp', 'sig.position_lamp'], derived []

  Literals the text states (each written through its Units constructor):
    m6: 1000 ft — 1,000 feet

  How each span is written:
    m1: ru_aggregate s motorcycle ∨ ru_aggregate s moped (the class of s).
    m2: ¬ drv_motion_at_rest s (p.halt_speed_tolerance): s moving (the record's observable reading).
    m3: some highway region h with rel_occupies s h; "of this State" adds no condition (record).
    m4: env_darkness (the half-hour boundaries are the reading's).
    m5/m6: env_darkness ∨ env_visibility < 1,000 ft (Units.feet 1000); m4 and m5/m6 joined by `or`.
    m7: (sig_headlamp s low_beam ∨ sig_headlamp s high_beam) ∧ sig_position_lamp s.
  No choice beyond the record's was made; no narrowing of this file's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_486_251_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- m6: the literal 1,000 feet the text states. -/
def discernibleDistance : Term := .lit (Units.feet 1000) .metre

/-- Class of `s` (m1): a member of the motorcycle aggregate or of the moped aggregate. -/
def clsS : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-486-041::motorcycle"] [])
      (.atom "ru_aggregate" [vS, .lit "DEF-NRS-486-038::moped"] [])

/-- m2: operated — s moving, drv.motion.at_rest failing. -/
def operated : Formula :=
  .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- m3: upon a highway — s's footprint overlaps some highway region. -/
def uponHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- m4 / m5: insufficient light (env.darkness, its sunset/sunrise boundary the reading's). -/
def dark : Formula := .atom "env_darkness" [] []

/-- m5 / m6: unfavorable atmospheric conditions read through the visibility distance below 1,000 ft. -/
def poorVisibility : Formula :=
  .cmp (.measure "env_visibility" []) .lt discernibleDistance

/-- Applicability: m2 ∧ m3 ∧ (m4/m5 darkness ∨ m5/m6 visibility below 1,000 ft). -/
def applicability : Formula :=
  .and operated (.and uponHighway (.or dark poorVisibility))

/-- Obligation (m7): headlamp low_beam or high_beam, and the position lamps lit. -/
def obligation : Formula :=
  .and (.or (.atom "sig_headlamp" [vS, .lit "low_beam"] [])
            (.atom "sig_headlamp" [vS, .lit "high_beam"] []))
       (.atom "sig_position_lamp" [vS] [])

def rule : Rule :=
  { id := "NRS_486_251_1"
    laws := ["NRS-486-251-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_486_251_1
