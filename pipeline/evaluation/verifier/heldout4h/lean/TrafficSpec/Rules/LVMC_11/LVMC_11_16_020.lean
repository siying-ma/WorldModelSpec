/-
  LVMC_11_16_020 — LVMC-11-16-020

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (obligation): The prima facie speed limit shall be fifteen miles per hour
    s2 (condition): when in a school zone
    s3 (condition): during school hours
    s4 (condition): on days on which such school is in session
    s5 (boilerplate): and
    s6 (condition): upon the grounds or parking lots thereof
    s7 (condition): at all times

  Elements (span → atoms, derived):
    s1: atoms ['kin.speed', 'ru.subject'], derived []
    s2: atoms ['dev.zone_sign', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []

  Literals the text states (each written through its Units constructor):
    s1: 15 mph — fifteen miles per hour

  How each span is written:
    class of s (ru.subject): `ru_subject s`.
    s2: some device of kind `zone_sign` whose `dev_zone_sign_kind` is `school` governs
        (`dev_governs`) some region of kind `travel_region` that s's footprint overlaps
        (`rel_occupies`). The region is anchored to s by `rel_occupies`, the device to the region
        by `dev_governs`. No restriction on the sign's `end` attribute is added: the record states
        none.
    s3, s4: `asm.pupils_in_class_hours` and `asm.school_session_day`, conjoined with s2 (limb a).
    s6 (with s7 a residue): `asm.on_school_grounds_or_parking_lot`, alone (limb b).
    Applicability: limb (a) or limb (b), as the record states.
    s1: `kin_speed s ≤ 15 mph` (the literal, through `Units.mph`); "prima facie" read as a
        maximum, the record's own narrowing.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_16_020

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- s1: fifteen miles per hour. -/
def limit : Term := .lit (Units.mph 15) .metrePerSecond

/-- Class of `s`: ru.subject -/
def clsS : Formula := .atom "ru_subject" [vS] []

/-- s2: s's footprint overlaps a travel region governed by a zone sign of kind school. -/
def inSchoolZone : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "zone_sign") "d"
        (.and (.atom "dev_zone_sign_kind" [.var "d", .lit "school"] [])
          (.atom "dev_governs" [.var "d", .var "r"] []))))

/-- Limb (a): s2 ∧ s3 ∧ s4. -/
def schoolZoneDuringHours : Formula :=
  .and inSchoolZone
    (.and (.asm "asm.pupils_in_class_hours") (.asm "asm.school_session_day"))

/-- Limb (b): s6 (s7 a residue). -/
def onGrounds : Formula := .asm "asm.on_school_grounds_or_parking_lot"

/-- Applicability: s2 (condition): when in a school zone; s3 (condition): during school hours; s4 (condition): on days on which such school is in session; s6 (condition): upon the grounds or parking lots thereof; s7 (condition): at all times -/
def applicability : Formula := .or schoolZoneDuringHours onGrounds

/-- Obligation: s1 (obligation): The prima facie speed limit shall be fifteen miles per hour -/
def obligation : Formula := .cmp (.measure "kin_speed" [vS]) .le limit

def rule : Rule :=
  { id := "LVMC_11_16_020"
    laws := ["LVMC-11-16-020"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.pupils_in_class_hours", "asm.school_session_day", "asm.on_school_grounds_or_parking_lot"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["'at all times' states that the grounds condition carries no hours or days; it adds no restriction: the duty on the grounds is the same whether or not the words are there."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_16_020
