/-
  LVMC_11_28_060_o4 — LVMC-11-28-060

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
    s10 (sibling): but such siren shall not be used
    s11 (condition): except when such vehicle is operated in response to an emergency call
    s12 (condition): or in the immediate pursuit of an actual or suspected violator of the law
    s13 (condition): in which said latter events
    s14 (subject): the driver of such vehicle
    s15 (obligation): shall sound such sirens
    s16 (standard): when necessary to warn
    s17 (condition): pedestrians and other drivers
    s18 (condition): of the approach thereof

  Elements (span → atoms, derived):
    s17: atoms ['ru.aggregate=DEF-NRS-484A-165::pedestrian', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s18: atoms ['prim.closest_approach_within'], derived []
    s8: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []
    s9: atoms ['sig.siren'], derived []
    s14: atoms ['ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle'], derived []
    s15: atoms ['sig.siren'], derived []

  How each is written:
    s8, s14 — the class of binder `s`: `ru_aggregate s "DEF-NRS-484A-020::authorized_emergency_vehicle"`
      (the driver read through the vehicle: the record's observable reading).
    s11, s12 — the applicability: `fact.emergency_call_response (s)` or `fact.pursuit_of_violator (s)`.
    s13 — residue (points back to s11/s12).
    s17 — inside the obligation, some road user `u`, not `s` itself, that is a pedestrian
      (`ru_aggregate u DEF-NRS-484A-165::pedestrian`) or a vehicle (`ru_aggregate u DEF-NRS-484A-320::vehicle`).
    s18, s16 — `prim_closest_approach_within s u horizon` and the closest-approach centre distance
      `prim_closest_approach_distance s u horizon` below `p.siren_warning_clearance` (the record's
      operationalization), with `p.siren_warning_horizon` the horizon of both.
    s9, s15 — `sig_siren s`; the audible-range specification is the approved abstraction.
    The obligation is "such a road user exists → the siren sounds", so a scene with no such road
    user (the subject alone included) is compliant, as the record states. No choice of my own.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_28_060_o4

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vU : Arg := .var "u"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSirenWarningClearance : Term := .param "p.siren_warning_clearance"
def pSirenWarningHorizon : Term := .param "p.siren_warning_horizon"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-020::authorized_emergency_vehicle -/
def clsS : Formula :=
  .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-020::authorized_emergency_vehicle"] []

/-- Applicability: s11 / s12 — the vehicle is answering an emergency call or in immediate pursuit. -/
def applicability : Formula :=
  .or (.fact "fact.emergency_call_response" [vS]) (.fact "fact.pursuit_of_violator" [vS])

/-- s17: `u` is a pedestrian or another vehicle. -/
def otherRoadUser : Formula :=
  .or (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-165::pedestrian"] [])
      (.atom "ru_aggregate" [vU, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- s18 / s16: `s` and `u` approach within the horizon to a closest-approach distance below the clearance. -/
def warningNecessary : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vU] [pSirenWarningHorizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vU] [pSirenWarningHorizon])
             .lt pSirenWarningClearance)

/-- Obligation: s15 (shall sound such sirens) when necessary to warn (s16) pedestrians and other
    drivers (s17) of the approach (s18). -/
def obligation : Formula :=
  .implies
    (.existsUser "u" (.and (.not (.same vU vS)) (.and otherRoadUser warningNecessary)))
    (.atom "sig_siren" [vS] [])

def rule : Rule :=
  { id := "LVMC_11_28_060_o4"
    laws := ["LVMC-11-28-060"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := ["fact.emergency_call_response", "fact.pursuit_of_violator"]
    operationalizations :=
      [ { standard := "when necessary to warn pedestrians and other drivers of the approach"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.siren_warning_horizon", "p.siren_warning_clearance"]
          convention := "emergency-vehicle warning: a warning is necessary where some pedestrian (ru.aggregate DEF-NRS-484A-165::pedestrian) or other vehicle (ru.aggregate DEF-NRS-484A-320::vehicle) and the emergency vehicle approach each other, under constant velocities, within the time other road users need to perceive a siren and clear its path, to a closest-approach centre distance within which their paths conflict; the closest-approach time and distance enter the bound, so a nearer or faster approach is judged by its own magnitude"
          surrogate := false } ]
    residues := ["The words point back to the two events of spans s11 and s12, which carry them as declared facts; they add no condition of their own."]
    narrowings := []
    surrogate := false
    abstractions := ["equipment_specification_of_observed_use"] }

end TrafficSpec.Rules.LVMC_11_28_060_o4
