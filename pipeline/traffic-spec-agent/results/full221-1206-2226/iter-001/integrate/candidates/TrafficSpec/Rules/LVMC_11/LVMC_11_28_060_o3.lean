/-
  LVMC_11_28_060_o3 — LVMC-11-28-060

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (sibling): No vehicle
    s2 (sibling): shall be equipped with
    s3 (sibling): nor shall any person use
    s4 (sibling): upon a vehicle
    s5 (sibling): any siren, whistle, or bell
    s6 (sibling): except as otherwise permitted in this Section
    s7 (sibling): It is permissible, but not required, that any commercial vehicle be equipped with a theft alarm signal device which is so arranged that it cannot be used by the driver as an ordinary warning signal
    s8 (subject): Any authorized emergency vehicle
    s9 (condition): may be equipped with a siren, whistle or bell capable of emitting sound audible under normal conditions from a distance of not less than five hundred feet
    s10 (obligation): but such siren shall not be used
    s11 (exception): except when such vehicle is operated in response to an emergency call
    s12 (exception): or in the immediate pursuit of an actual or suspected violator of the law
    s13 (sibling): in which said latter events
    s14 (sibling): the driver of such vehicle
    s15 (sibling): shall sound such sirens
    s16 (sibling): when necessary to warn pedestrians and other drivers of the approach thereof

  Elements (span → atoms, derived):
    s8: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []
    s9: atoms ['sig.siren'], derived []
    s10: atoms ['sig.siren'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_28_060_o3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    s8 (subject): the class of `s` is `ru_aggregate s DEF-NRS-484A-020::authorized_emergency_vehicle`.
    s9 (condition): a permission to be equipped; its device is the one whose use s10 judges, so its
      atom sig.siren is read in the obligation (the device sounding), not as a trigger — the record's
      applicability names only the class and the two facts. Its audible-range specification is the
      approved abstraction equipment_specification_of_observed_use.
    s10 (obligation): `not (sig_siren s)` — no siren, whistle or bell sounding upon s.
    s11, s12 (exceptions, lifts_duty): each declared fact negated in the applicability,
      `not (fact.emergency_call_response s)` and `not (fact.pursuit_of_violator s)`, conjoined.
  No choice beyond the record's own readings was needed: no narrowing is declared.
-/

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle -/
def clsS : Formula :=
  .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] []

/-- Applicability: s11, s12 (exceptions, lifts_duty: negated): neither answering an emergency call
    nor in immediate pursuit of a violator. -/
def applicability : Formula :=
  .and (.not (.fact "fact.emergency_call_response" [vS]))
       (.not (.fact "fact.pursuit_of_violator" [vS]))

/-- Obligation: s9/s10: such siren (siren, whistle or bell) shall not be used — none sounds upon s. -/
def obligation : Formula := .not (.atom "sig_siren" [vS] [])

def rule : Rule :=
  { id := "LVMC_11_28_060_o3"
    laws := ["LVMC-11-28-060"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := ["fact.emergency_call_response", "fact.pursuit_of_violator"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_28_060_o3
