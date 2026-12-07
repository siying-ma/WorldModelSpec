/-
  LVMC_11_28_060_o2 — LVMC-11-28-060

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (sibling): No vehicle
    s2 (sibling): shall be equipped with
    s3 (obligation): nor shall any person use
    s4 (subject): upon a vehicle
    s5 (condition): any siren, whistle, or bell
    s6 (exception): except as otherwise permitted in this Section
    s7 (sibling): It is permissible, but not required, that any commercial vehicle be equipped with a theft alarm signal device which is so arranged that it cannot be used by the driver as an ordinary warning signal
    s8 (exception): Any authorized emergency vehicle
    s9 (sibling): may be equipped with a siren, whistle or bell capable of emitting sound audible under normal conditions from a distance of not less than five hundred feet
    s10 (sibling): but such siren shall not be used
    s11 (exception): except when such vehicle is operated in response to an emergency call
    s12 (exception): or in the immediate pursuit of an actual or suspected violator of the law
    s13 (sibling): in which said latter events
    s14 (sibling): the driver of such vehicle
    s15 (sibling): shall sound such sirens
    s16 (sibling): when necessary to warn pedestrians and other drivers of the approach thereof

  Elements (span → atoms, derived):
    s3: atoms ['sig.siren'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['sig.siren'], derived []
    s8: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []

  How each is written:
    s4: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s8, s11, s12 (lifts_duty): the applicability is the negation of
        `ru_aggregate s "DEF-NRS-484A-020::authorized_emergency_vehicle"` conjoined with
        `fact.emergency_call_response (s)` or `fact.pursuit_of_violator (s)`, as the record's
        applicability states: the class alone lifts nothing.
    s6: a residue (carried by s8, s11, s12); nothing of its own.
    s3, s5: the obligation is `not sig_siren s` — no siren, whistle or bell sounds upon s (the
        record's observable reading of "use" as sounding upon the vehicle).
  No choice was left open by the record.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_28_060_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s8: an authorized emergency vehicle. -/
def authorizedEmergency : Formula :=
  .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] []

/-- s11 or s12: answering an emergency call, or in immediate pursuit of a violator. -/
def emergencyUse : Formula :=
  .or (.fact "fact.emergency_call_response" [vS]) (.fact "fact.pursuit_of_violator" [vS])

/-- Applicability: s8 ∧ (s11 ∨ s12) lifts the duty (negated); s6 is a residue carried by them. -/
def applicability : Formula := .not (.and authorizedEmergency emergencyUse)

/-- Obligation: s3, s5 — no siren, whistle or bell sounds upon s. -/
def obligation : Formula := .not (.atom "sig_siren" [vS] [])

def rule : Rule :=
  { id := "LVMC_11_28_060_o2"
    laws := ["LVMC-11-28-060"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := ["fact.emergency_call_response", "fact.pursuit_of_violator"]
    operationalizations := []
    residues := ["The words point to the permissions this line itself states; the permitted use, by an authorized emergency vehicle answering an emergency call or in pursuit, is carried on spans s8, s11 and s12, so the duty is the same whether or not these words are read."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_28_060_o2
