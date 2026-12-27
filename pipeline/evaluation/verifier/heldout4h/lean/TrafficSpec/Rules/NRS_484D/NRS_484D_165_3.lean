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
    c6: atoms ['env.darkness', 'env.visibility'], derived [], borrowing ['c7']
    c8: atoms ['env.darkness', 'env.visibility'], derived []
    c9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c10: atoms ['sig.position_lamp'], derived [], borrowing ['c11']

  How each is written:
    c2/c9: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    c3: `drv_motion_at_rest s` with p.halt_speed_tolerance (parked and stopped alike).
    c4: some highway region `h` and some region `r` of kind roadway, or of kind shoulder, with
        `r` lying on `h` (`st_on_way r h`) and the footprint of `s` overlapping `r`
        (`rel_occupies s r`). The kinds are the quantifiers' spellings (`roadway`, `shoulder`,
        `highway`); the two kinds are written as two disjuncts with the same relations.
    c6 + c8: one element, joined by 'and' in the text and read alike by the record:
        `env_darkness` or `env_visibility < 1,000 ft` (the literal, through `Units.feet`).
        Time (c) of NRS 484D.100 adds no case (the record's reasoning); no device is read.
    c10/c11: `sig_position_lamp s` — the lamps are lit; colour, distance and location are the
        record's abstraction `equipment_specification_of_observed_use`.
    c5: the record's residue.

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    c7: NRS-484D-100-1: (a) At any time from one-half hour after sunset to one-half hour before sunrise; (b) At any other time when, because of insufficient light or unfavorable atmospheric conditions, persons and vehicles on the highway are not clearly discernible at a distance of 1,000 feet ahead; and (c) When directed by an official traffic control device.
    c11: DEF-NRS-484D-165-1: one or more lamps which, when lighted, shall display a white or amber light visible from a distance of 500 feet to the front of the vehicle, and one or more lamps which, when lighted, shall display a red light visible from a distance of 500 feet to the rear of the vehicle

  Literals the text states (each written through its Units constructor):
    c8: 1000 ft — 1,000 feet

  No choice was left open beyond the record's mapping; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484D_165_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- c8: the literal 1,000 feet. -/
def thousandFeet : Term := .lit (Units.feet 1000) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c3: parked or stopped — at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- c4: the footprint of `s` on a region of `kind` lying on a highway. -/
def uponPartOfHighway (kind : String) : Formula :=
  .existsRegion (.lit "highway") "h"
    (.existsRegion (.lit kind) "r"
      (.and (.atom "rel_occupies" [vS, .var "r"] [])
            (.atom "st_on_way" [.var "r", .var "h"] [])))

/-- c4: upon the traveled portion of a highway (its roadway) or the shoulder adjacent thereto. -/
def uponHighway : Formula :=
  .or (uponPartOfHighway "roadway") (uponPartOfHighway "shoulder")

/-- c6 + c8: insufficient light to reveal a person or object within 1,000 feet. -/
def insufficientLight : Formula :=
  .or (.atom "env_darkness" [] [])
      (.cmp (.measure "env_visibility" []) .lt thousandFeet)

/-- Applicability: c3, c4, c6/c8 (c5 is a residue). -/
def applicability : Formula :=
  .and atRest (.and uponHighway insufficientLight)

/-- Obligation: c10/c11: lighted position lamps. -/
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
    narrowings := []
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484D_165_3
