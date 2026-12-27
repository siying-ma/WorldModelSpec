/-
  NRS_484B_600_1c — NRS-484B-600-1c

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c0 (boilerplate): 1. It is unlawful for
    c9 (subject): any person
    c1 (trigger): to drive or operate
    c2 (subject): a vehicle of any kind or character
    c3 (boilerplate): at:
    c4 (obligation): (c) A rate of speed greater than that posted
    c5 (condition): by a public authority
    c6 (condition): for the particular portion of highway being traversed.

  Elements (span → atoms, derived):
    c9: atoms ['ru.subject'], derived []
    c1: atoms ['kin.speed'], derived []
    c2: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c4: atoms ['kin.speed', 'dev.speed_limit_sign', 'dev.speed_limit_beacon', 'dev.governs'], derived []
    c5: atoms ['dev.speed_limit_sign'], derived []
    c6: atoms ['dev.governs', 'rel.occupies', 'st.travel_region'], derived []

  How each is written:
    c9: `ru_subject s` conjoined into the applicability (the judged road user is the ego).
    c2: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    c6: a travel region `r` (quantifier over `travel_region`, which covers every kind refining it)
        that `s` occupies (`rel_occupies s r`), governed by the sign `d` (`dev_governs d r`).
    c5: the sign's presence: `d` ranges over the scene's `speed_limit_sign` devices.
    c4: the sign's kind is maximum, structure_maximum or zone (`dev_speed_limit_sign_kind`); its limit
        is in effect at `r` (`inEffect d r`): no `speed_limit_beacon` governs `r`, or — read only
        where `d` is the only speed limit sign governing `r` (`definedWhen`, so with two or more
        signs and a beacon the reading is unknown) — every beacon governing `r` flashes
        (`dev_speed_limit_beacon_flashing`). The obligation repeats the whole selection of `r` and
        `d` and requires, for every such pair, `kin_speed s ≤ dev_speed_limit_sign_value d`.
    c1: driving or operating at a rate of speed is `kin_speed s`, read in the obligation.

  No choice beyond the record's was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_600_1c

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def vR : Arg := .var "r"
def vD : Arg := .var "d"
def vB : Arg := .var "b"
def vD2 : Arg := .var "d2"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- c4: the sign states a maximum (maximum, structure_maximum or zone; a minimum is no limit). -/
def maxKind : Formula :=
  .or (.atom "dev_speed_limit_sign_kind" [vD, .lit "maximum"] [])
    (.or (.atom "dev_speed_limit_sign_kind" [vD, .lit "structure_maximum"] [])
      (.atom "dev_speed_limit_sign_kind" [vD, .lit "zone"] []))

/-- No speed limit beacon governs `r`. -/
def noBeacon : Formula :=
  .forallDevice (.lit "speed_limit_beacon") "b"
    (.not (.atom "dev_governs" [vB, vR] []))

/-- Every speed limit beacon governing `r` flashes. -/
def beaconsFlash : Formula :=
  .forallDevice (.lit "speed_limit_beacon") "b"
    (.implies (.atom "dev_governs" [vB, vR] [])
      (.atom "dev_speed_limit_beacon_flashing" [vB] []))

/-- `d` is the only speed limit sign governing `r`. -/
def signAlone : Formula :=
  .forallDevice (.lit "speed_limit_sign") "d2"
    (.implies (.atom "dev_governs" [vD2, vR] []) (.same vD2 vD))

/-- c4: the limit of `d` is in effect at `r` (the ontology's beacon reading). -/
def inEffect : Formula :=
  .or noBeacon (.definedWhen signAlone beaconsFlash)

/-- c6 + c5 + c4: `r` is a travel region `s` occupies, governed by the speed limit sign `d` of a
    maximum kind whose limit is in effect there. -/
def selection : Formula :=
  .and (.atom "rel_occupies" [vS, vR] [])
    (.and (.atom "dev_governs" [vD, vR] [])
      (.and maxKind inEffect))

/-- Applicability: c1 (trigger): to drive or operate; c5 (condition): by a public authority; c6 (condition): for the particular portion of highway being traversed. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "travel_region") "r"
      (.existsDevice (.lit "speed_limit_sign") "d" selection))

/-- Obligation: c4 (obligation): (c) A rate of speed greater than that posted -/
def obligation : Formula :=
  .forallRegion (.lit "travel_region") "r"
    (.forallDevice (.lit "speed_limit_sign") "d"
      (.implies selection
        (.cmp (.measure "kin_speed" [vS]) .le (.measure "dev_speed_limit_sign_value" [vD]))))

def rule : Rule :=
  { id := "NRS_484B_600_1c"
    laws := ["NRS-484B-600-1c"]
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

end TrafficSpec.Rules.NRS_484B_600_1c
