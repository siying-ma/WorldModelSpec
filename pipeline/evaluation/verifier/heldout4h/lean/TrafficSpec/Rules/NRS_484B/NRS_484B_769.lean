/-
  NRS_484B_769 — NRS-484B-769

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (subject): An operator of a bicycle, an electric bicycle or an electric scooter
    b2 (condition): upon a roadway
    b3 (obligation): shall give all signals by hand and arm
    b4 (reference): in the manner required by NRS 484B.420 [DEF-NRS-484B-420],
    b5 (exception): except that the operator may give a signal for a right turn by extending his or her right hand and arm horizontally and to the right side of the bicycle, electric bicycle or electric scooter.

  Elements (span → atoms, derived):
    b1: atoms ['ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []
    b2: atoms ['rel.occupies', 'st.roadway'], derived []
    b3: atoms ['sig.hand_signal', 'sig.turn_indicator'], derived [], borrowing ['b4']
    b5: atoms ['sig.hand_signal', 'ru.aggregate=DEF-NRS-484A-025::bicycle', 'ru.aggregate=DEF-NRS-484B-017::electric_bicycle', 'ru.aggregate=DEF-NRS-484B-018::electric_scooter'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    b4: DEF-NRS-484B-420: All signals given by hand and arm shall be given by hand and arm extended beyond the left side of the vehicle in the following manner, and shall indicate the turns that follow: 1. Left turn: Hand and arm extended horizontally. 2. Right turn: Hand and arm extended upward. 3. Stop or decrease speed: Hand and arm extended downward.

  How each span is written:
    b1: the binder class is the disjunction of the three `ru_aggregate` atoms, each with its
        aggregate id as the literal argument.
    b2: `existsRegion roadway r (rel_occupies s r)`: the footprint overlaps some roadway region
        (st.roadway carried as the quantifier's kind).
    b3+b4: `(indicator left → hand left) ∧ (indicator right → hand right)`, at the same
        observation, as the record's obligation states (posture reading: the manner of
        NRS 484B.420 is its meanings; the record's own narrowing, not restated).
    b5 (meets_duty): `hand right`, joined beside the duty by `.or`; b5's "the bicycle, electric
        bicycle or electric scooter" (the operator's own device, of the subject's aggregates) is
        carried by the binder class, which holds wherever the rule is engaged.
  No choice beyond the record's was made; `narrowings` stays empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_769

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- b1/b5: membership of one of the three admitted aggregates (bicycle, electric bicycle,
    electric scooter), each written as `ru_aggregate` with its aggregate id. -/
def device : Formula :=
  .or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-025::bicycle"] [])
    (.or (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-017::electric_bicycle"] [])
         (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484B-018::electric_scooter"] []))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-025::bicycle, ru.aggregate=DEF-NRS-484B-017::electric_bicycle, ru.aggregate=DEF-NRS-484B-018::electric_scooter -/
def clsS : Formula := device

/-- Applicability: b2 (condition): upon a roadway — some roadway region the device's footprint
    overlaps. -/
def applicability : Formula :=
  .existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] [])

/-- `s`'s turn indicator shows `k`. -/
def indicator (k : String) : Formula := .atom "sig_turn_indicator" [vS, .lit k] []

/-- `s`'s rider gives a hand signal of meaning `k`. -/
def hand (k : String) : Formula := .atom "sig_hand_signal" [vS, .lit k] []

/-- b3 (with the manner borrowed from b4): every turn signal shown by indicator is given by hand
    and arm with the meaning NRS 484B.420 assigns (left → left, right → right). -/
def duty : Formula :=
  .and (.implies (indicator "left") (hand "left"))
       (.implies (indicator "right") (hand "right"))

/-- b5 (meets_duty): a hand signal of meaning right, given by the operator of the device
    (the permitted right-arm posture included; posture is not modelled). "the bicycle, electric
    bicycle or electric scooter" is `s`'s own device, whose aggregates the binder class `clsS`
    already requires wherever the rule is engaged; restated here it decides nothing (gate:
    VACUOUS), so the class carries those words. -/
def rightArmException : Formula := hand "right"

/-- Obligation: b3 (obligation): shall give all signals by hand and arm; b5 (exception, meets_duty: beside the duty): except that the operator may give a signal for a right turn by extending his or her right hand and arm horizontally and to the right side of the bicycle, electric bicycle or electric scooter. -/
def obligation : Formula := .or duty rightArmException

def rule : Rule :=
  { id := "NRS_484B_769"
    laws := ["NRS-484B-769"]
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

end TrafficSpec.Rules.NRS_484B_769
