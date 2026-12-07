/-
  NRS_484D_215_1_o2 — NRS-484D-215-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    f1 (boilerplate): Whenever
    f2 (subject): a motor vehicle
    f3 (trigger): is being operated
    f4 (condition): on the traveled portion of the highway, or shoulder adjacent thereto
    f5 (condition): during the times specified in
    f6 (reference): NRS 484D.100 [NRS-484D-100-1]
    f7 (sibling): the driver shall use a distribution of light, or composite beam, directed high enough and of sufficient intensity to reveal persons and vehicles at a safe distance in advance of the vehicle
    f8 (boilerplate): subject to the following requirements and limitations:
    f9 (subject): 1. Whenever a driver of a vehicle
    f10 (trigger): approaches an oncoming vehicle
    f11 (trigger): within 500 feet
    f12 (obligation): the driver shall use a distribution of light, or composite beam, so aimed that the glaring rays are not projected into the eyes of the oncoming driver
    f13 (exception): The lowermost distribution of light, or composite beam, specified in
    f14 (reference): subsection 2 of NRS 484D.210 [DEF-NRS-484D-210-1-2]
    f15 (exception): shall be deemed to avoid glare at all times, regardless of road contour and loading

  Elements (span → atoms, derived):
    f2: atoms ['ru.aggregate=DEF-NRS-484A-130::motor_vehicle'], derived []
    f3: atoms [], derived ['drv.motion.at_rest']
    f4: atoms ['rel.occupies', 'st.roadway', 'st.shoulder', 'st.highway', 'st.on_way'], derived []
    f5: atoms ['env.darkness', 'env.visibility', 'dev.regulatory_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived [], borrowing ['f6']
    f9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f10: atoms ['rel.oncoming', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    f11: atoms ['rel.surface_gap'], derived []
    f12: atoms ['sig.headlamp'], derived []
    f13: atoms ['sig.headlamp'], derived [], borrowing ['f14']
    f15: atoms ['sig.headlamp'], derived []

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    f6: NRS-484D-100-1: (a) At any time from one-half hour after sunset to one-half hour before sunrise; (b) At any other time when, because of insufficient light or unfavorable atmospheric conditions, persons and vehicles on the highway are not clearly discernible at a distance of 1,000 feet ahead; and (c) When directed by an official traffic control device.
    f14: DEF-NRS-484D-210-1-2: There shall be a lowermost distribution of light, or composite beam, so aimed and of sufficient intensity to reveal persons and vehicles at a distance of at least 100 feet ahead

  Literals the text states (each written through its Units constructor):
    f11: 500 ft — 500 feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    f2: the binder class, ru_aggregate s DEF-NRS-484A-130::motor_vehicle.
    f3: not drv_motion_at_rest s (p.halt_speed_tolerance) — the record's observable reading.
    f4: some highway h with a roadway, or a shoulder, r on it (st_on_way r h) that s occupies.
    f5/f6: env_darkness, or env_visibility below the borrowed 1,000 feet (NRS 484D.100(1)(b),
      written through Units.feet), or a regulatory sign of code lamps_on whose conditions hold for s
      (prim_conditions_hold) governing a travel region s occupies.
    f9/f10: some road user o, not s, of the aggregate DEF-NRS-484A-320::vehicle, oncoming to s
      (rel_oncoming, p.oncoming_heading_tolerance); the driver is read through s itself.
    f11: rel_surface_gap s o (the distance, no component) at most the literal 500 feet.
    f12/f13/f15: sig_headlamp s = low_beam. Under the record's reading of f12 (upper beam = glare,
      off = no distribution used) the duty and the deemed-compliant lower beam coincide: one leaf.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484D_215_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The quantified variables: `o` the oncoming vehicle, `h` the highway, `r` the region occupied,
    `d` a lamps_on sign. -/
def vO : Arg := .var "o"
def vH : Arg := .var "h"
def vR : Arg := .var "r"
def vD : Arg := .var "d"

/-- f11: the literal 500 feet. -/
def fiveHundredFeet : Term := .lit (Units.feet 500) .metre
/-- f5 borrowing f6 (NRS 484D.100(1)(b)): the literal 1,000 feet. -/
def thousandFeet : Term := .lit (Units.feet 1000) .metre

/-- Class of `s` (f2): ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- f3: being operated, read through motion: s is not at rest. -/
def operated : Formula :=
  .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- f4: s's footprint on a roadway, or on a shoulder, lying on a highway. -/
def onTraveledPortionOrShoulder : Formula :=
  .existsRegion (.lit "highway") "h"
    (.or
      (.existsRegion (.lit "roadway") "r"
        (.and (.atom "st_on_way" [vR, vH] []) (.atom "rel_occupies" [vS, vR] [])))
      (.existsRegion (.lit "shoulder") "r"
        (.and (.atom "st_on_way" [vR, vH] []) (.atom "rel_occupies" [vS, vR] []))))

/-- f5 (borrowing f6): (a) darkness; (b) visibility below the borrowed 1,000 feet; (c) a lamps_on
    regulatory sign whose conditions hold for s governing a travel region s occupies. -/
def lampTimes : Formula :=
  .or (.atom "env_darkness" [] [])
    (.or (.cmp (.measure "env_visibility" []) .lt thousandFeet)
      (.existsDevice (.lit "regulatory_sign") "d"
        (.and (.atom "dev_regulatory_sign_code" [vD, .lit "lamps_on"] [])
          (.and (.derived "prim_conditions_hold" [vD, vS] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] [])))))))

/-- f10, f11: another vehicle o, oncoming to s, the gap between their bodies at most 500 feet. -/
def oncomingWithin : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-320::vehicle"] [])
        (.and (.atom "rel_oncoming" [vS, vO] [pOncomingHeadingTolerance])
          (.cmp (.measure "rel_surface_gap" [vS, vO]) .le fiveHundredFeet))))

/-- Applicability: f3 (trigger): is being operated; f4 (condition): on the traveled portion of the highway, or shoulder adjacent thereto; f5 (condition): during the times specified in; f10 (trigger): approaches an oncoming vehicle; f11 (trigger): within 500 feet -/
def applicability : Formula :=
  .and operated (.and onTraveledPortionOrShoulder (.and lampTimes oncomingWithin))

/-- Obligation: f12 (obligation): the driver shall use a distribution of light, or composite beam, so aimed that the glaring rays are not projected into the eyes of the oncoming driver; f13 (exception, meets_duty: beside the duty): The lowermost distribution of light, or composite beam, specified in; f15 (exception, meets_duty: beside the duty): shall be deemed to avoid glare at all times, regardless of road contour and loading

    Under the record's narrowing of f12 the upper beam projects glare and headlamps off use no
    distribution of light, so the only beam that meets f12 is the lower beam that f13/f15 deem to
    avoid glare: duty and exception are both the one leaf sig.headlamp = low_beam. -/
def obligation : Formula := .atom "sig_headlamp" [vS, .lit "low_beam"] []

def rule : Rule :=
  { id := "NRS_484D_215_1_o2"
    laws := ["NRS-484D-215-1"]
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

end TrafficSpec.Rules.NRS_484D_215_1_o2
