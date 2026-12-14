/-
  NRS_484D_220_1 — NRS-484D-220-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    h1 (condition): 1. At all times specified in
    h2 (reference): NRS 484D.100 [NRS-484D-100-1]
    h3 (obligation): a lighted headlamp or headlamps shall be displayed
    h4 (subject): on a motor vehicle
    h5 (exception): except when the vehicle is parked

  Elements (span → atoms, derived):
    h1: atoms ['env.darkness', 'env.visibility', 'dev.governs', 'dev.regulatory_sign', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived [], borrowing ['h2']
    h3: atoms ['sig.headlamp'], derived []
    h4: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    h5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.standing']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    h2: NRS-484D-100-1: (a) At any time from one-half hour after sunset to one-half hour before sunrise; (b) At any other time when, because of insufficient light or unfavorable atmospheric conditions, persons and vehicles on the highway are not clearly discernible at a distance of 1,000 feet ahead; and (c) When directed by an official traffic control device.

  How each span is written:
    h1/h2 (a)/(b): `env_darkness`, or the visibility distance (`env_visibility`) strictly below
      p.lamps_required_discernment_distance ("not clearly discernible at a distance of 1,000 feet").
    h1/h2 (c): some regulatory sign (device quantifier of kind regulatory_sign) whose code is
      lamps_on (`dev_regulatory_sign_code`), whose conditions hold for s (`prim_conditions_hold`),
      and which governs (`dev_governs`) a travel region (region quantifier of kind travel_region)
      that s occupies (`rel_occupies`): the record's observable reading of an official device.
    h3: s's headlamp state (`sig_headlamp`) low_beam or high_beam.
    h4: binder class `ru_aggregate s DEF-NRS-484A-130::motor_vehicle`.
    h5 (lifts_duty): negated in the applicability: s, a vehicle (`ru_aggregate` DEF-NRS-484A-320),
      standing (`drv_motion_standing` with p.halt_speed_tolerance).
  No choice beyond the record's was made; no narrowing of this session's own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484D_220_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLampsRequiredDiscernmentDistance : Term := .param "p.lamps_required_discernment_distance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- h2 (a): one-half hour after sunset to one-half hour before sunrise. -/
def timeDark : Formula := .atom "env_darkness" [] []

/-- h2 (b): persons and vehicles not clearly discernible at the borrowed distance. -/
def timeLowVisibility : Formula :=
  .cmp (.measure "env_visibility" []) .lt pLampsRequiredDiscernmentDistance

/-- h2 (c): directed by an official traffic control device: a lamps_on regulatory sign whose
    conditions hold for s and which governs a travel region s occupies. -/
def timeDirected : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "lamps_on"] [])
      (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- h5: the vehicle parked, read as the vehicle standing. -/
def parked : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])
       (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

/-- Applicability: h1 (condition): 1. At all times specified in; h5 (exception, lifts_duty: negated): except when the vehicle is parked -/
def applicability : Formula :=
  .and (.or timeDark (.or timeLowVisibility timeDirected)) (.not parked)

/-- Obligation: h3 (obligation): a lighted headlamp or headlamps shall be displayed -/
def obligation : Formula :=
  .or (.atom "sig_headlamp" [vS, .lit "low_beam"] [])
      (.atom "sig_headlamp" [vS, .lit "high_beam"] [])

def rule : Rule :=
  { id := "NRS_484D_220_1"
    laws := ["NRS-484D-220-1"]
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
    abstractions := [] }

end TrafficSpec.Rules.NRS_484D_220_1
