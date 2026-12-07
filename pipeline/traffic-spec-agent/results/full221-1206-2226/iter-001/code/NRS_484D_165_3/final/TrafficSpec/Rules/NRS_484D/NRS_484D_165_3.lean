/-
  NRS_484D_165_3 — NRS-484D-165-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (boilerplate): 3. Whenever
    c2 (subject): a vehicle
    c3 (trigger): is parked or stopped
    c4 (condition): upon the traveled portion of a highway or shoulder adjacent thereto
    c5 (condition): whether attended or unattended
    c6 (condition): during the times mentioned in
    c7 (reference): NRS 484D.100 [NRS-484D-100-1]
    c8 (condition): and there is insufficient light to reveal any person or object within a distance of 1,000 feet upon such highway or roadway
    c9 (subject): such vehicle
    c10 (obligation): shall display lighted lamps meeting the requirements of
    c11 (reference): subsection 1 [DEF-NRS-484D-165-1]

  Elements (span → atoms, derived):
    c2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c3: atoms [], derived ['drv.motion.at_rest']
    c4: atoms ['rel.occupies', 'st.roadway', 'st.shoulder', 'st.highway', 'st.on_way'], derived []
    c6: atoms ['env.darkness', 'env.visibility', 'dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived [], borrowing ['c7']
    c8: atoms ['env.darkness', 'env.visibility'], derived []
    c9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c10: atoms ['sig.position_lamp'], derived [], borrowing ['c11']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    c7: NRS-484D-100-1: (a) At any time from one-half hour after sunset to one-half hour before sunrise; (b) At any other time when, because of insufficient light or unfavorable atmospheric conditions, persons and vehicles on the highway are not clearly discernible at a distance of 1,000 feet ahead; and (c) When directed by an official traffic control device.
    c11: DEF-NRS-484D-165-1: one or more lamps which, when lighted, shall display a white or amber light visible from a distance of 500 feet to the front of the vehicle, and one or more lamps which, when lighted, shall display a red light visible from a distance of 500 feet to the rear of the vehicle

  Literals the text states (each written through its Units constructor):
    c8: 1000 ft — 1,000 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    c2/c9: ru_aggregate s "DEF-NRS-484A-320::vehicle" (class of s).
    c3: drv_motion_at_rest s [p.halt_speed_tolerance].
    c4: some roadway r, or some shoulder r, s overlaps (rel_occupies) lying on some highway h
        (st_on_way r h).
    c6/c7: env_darkness ∨ env_visibility < 1,000 ft ∨ some regulatory_sign d of code lamps_on whose
        conditions hold for s (prim_conditions_hold) governing a travel_region g s overlaps.
    c8: env_darkness ∨ env_visibility < 1,000 ft.
    c10/c11: sig_position_lamp s.
  Since the record joins c6 and c8 with `and`, and c8 is limbs (a)/(b) of c6, the lamps_on limb (c)
  can never decide the applicability; the gate reports it VACUOUS (see task_result.md).
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484D_165_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- c8 literal: 1,000 feet. -/
def thousandFeet : Term := .lit (Units.feet 1000) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c3: parked or stopped — the vehicle at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- c4: the footprint of `s` overlaps a region of `kind` (roadway, or shoulder) lying on a highway. -/
def onPartOfHighway (kind : String) : Formula :=
  .existsRegion (.lit kind) "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
          (.existsRegion (.lit "highway") "h" (.atom "st_on_way" [.var "r", .var "h"] [])))

/-- c4: upon the traveled portion of a highway (its roadway) or the shoulder adjacent thereto. -/
def upon : Formula := .or (onPartOfHighway "roadway") (onPartOfHighway "shoulder")

/-- Darkness, or visibility below the literal 1,000 feet (c8; limbs (a)/(b) of c7). -/
def insufficientLight : Formula :=
  .or (.atom "env_darkness" [] [])
      (.cmp (.measure "env_visibility" []) .lt thousandFeet)

/-- c6/c7 (c): a lamps_on regulatory sign whose conditions hold, governing a travel region `s`
    overlaps. -/
def directedByDevice : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [.var "d", .lit "lamps_on"] [])
      (.and (.derived "prim_conditions_hold" [.var "d", vS] [])
        (.existsRegion (.lit "travel_region") "g"
          (.and (.atom "dev_governs" [.var "d", .var "g"] [])
                (.atom "rel_occupies" [vS, .var "g"] [])))))

/-- c6/c7: the times of NRS 484D.100: (a) darkness; (b) visibility below 1,000 feet; (c) directed
    by an official traffic control device. -/
def times : Formula :=
  .or (.atom "env_darkness" [] [])
    (.or (.cmp (.measure "env_visibility" []) .lt thousandFeet)
         directedByDevice)

/-- Applicability: c3 (trigger): is parked or stopped; c4 (condition): upon the traveled portion of a highway or shoulder adjacent thereto; c5 (condition): whether attended or unattended; c6 (condition): during the times mentioned in; c8 (condition): and there is insufficient light to reveal any person or object within a distance of 1,000 feet upon such highway or roadway -/
def applicability : Formula :=
  .and atRest (.and upon (.and times insufficientLight))

/-- Obligation: c10 (obligation): shall display lighted lamps meeting the requirements of -/
def obligation : Formula := .atom "sig_position_lamp" [vS] []

def rule : Rule :=
  { id := "NRS_484D_165_3"
    laws := ["NRS-484D-165-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["Attended or unattended, the vehicle is bound alike: the words name both, so whether anyone is in or by it does not change the duty."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484D_165_3
