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
    f2: class of s, ru_aggregate s DEF-NRS-484A-130::motor_vehicle.
    f3: not drv_motion_at_rest s with p.halt_speed_tolerance.
    f4: some highway h with a roadway, or a shoulder, r lying on h (st_on_way r h) that s occupies
        (rel_occupies s r).
    f5/f6: env_darkness, or env_visibility < p.lamps_required_discernment_distance, or some
        regulatory sign d of code lamps_on with prim_conditions_hold d s governing (dev_governs) a
        travel region s occupies.
    f9/f10/f11: some road user o of DEF-NRS-484A-320::vehicle with rel_oncoming s o
        (p.oncoming_heading_tolerance) and rel_surface_gap s o ≤ 500 ft. s itself is a member of
        the vehicle aggregate through its motor-vehicle class; the aggregate atom is written on o.
    f12/f13/f15: sig_headlamp s low_beam. The duty (no glaring rays, read by the record as not the
        upper beam and not lamps off) and the meets_duty exception (the lower beam) coincide on
        the three-valued headlamp state, so the obligation is the one leaf.
  No reading was chosen beyond the record's: `narrowings` is empty.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484D_215_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pLampsRequiredDiscernmentDistance : Term := .param "p.lamps_required_discernment_distance"
def pOncomingHeadingTolerance : Term := .param "p.oncoming_heading_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- f11: the literal 500 feet. -/
def fiveHundredFeet : Term := .lit (Units.feet 500) .metre

def vO : Arg := .var "o"
def vH : Arg := .var "h"
def vR : Arg := .var "r"
def vD : Arg := .var "d"
def vT : Arg := .var "t"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-130::motor_vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-130::motor_vehicle"] []

/-- f3: being operated — s is not at rest. -/
def operated : Formula :=
  .not (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])

/-- f4: s's footprint overlaps a roadway, or a shoulder, lying on a highway. -/
def onTraveledPortionOrShoulder : Formula :=
  .existsRegion (.lit "highway") "h"
    (.or
      (.existsRegion (.lit "roadway") "r"
        (.and (.atom "rel_occupies" [vS, vR] []) (.atom "st_on_way" [vR, vH] [])))
      (.existsRegion (.lit "shoulder") "r"
        (.and (.atom "rel_occupies" [vS, vR] []) (.atom "st_on_way" [vR, vH] []))))

/-- f5/f6 (c): a lamps_on regulatory sign whose conditions hold governs a travel region s overlaps. -/
def lampsDirectedByDevice : Formula :=
  .existsDevice (.lit "regulatory_sign") "d"
    (.and (.atom "dev_regulatory_sign_code" [vD, .lit "lamps_on"] [])
      (.and (.derived "prim_conditions_hold" [vD, vS] [])
        (.existsRegion (.lit "travel_region") "t"
          (.and (.atom "dev_governs" [vD, vT] []) (.atom "rel_occupies" [vS, vT] [])))))

/-- f5/f6: the times of NRS 484D.100: (a) darkness; (b) visibility below the borrowed distance;
    (c) directed by a lamps_on device. -/
def lampTimes : Formula :=
  .or (.atom "env_darkness" [] [])
    (.or (.cmp (.measure "env_visibility" []) .lt pLampsRequiredDiscernmentDistance)
      lampsDirectedByDevice)

/-- f9/f10/f11: some road user o of the vehicle aggregate is oncoming to s within 500 feet. -/
def oncomingWithin500ft : Formula :=
  .existsUser "o"
    (.and (.atom "ru_aggregate" [vO, .lit "DEF-NRS-484A-320::vehicle"] [])
      (.and (.atom "rel_oncoming" [vS, vO] [pOncomingHeadingTolerance])
        (.cmp (.measure "rel_surface_gap" [vS, vO]) .le fiveHundredFeet)))

/-- Applicability: f3 (trigger): is being operated; f4 (condition): on the traveled portion of the highway, or shoulder adjacent thereto; f5 (condition): during the times specified in; f10 (trigger): approaches an oncoming vehicle; f11 (trigger): within 500 feet -/
def applicability : Formula :=
  .and operated (.and onTraveledPortionOrShoulder (.and lampTimes oncomingWithin500ft))

/-- Obligation: f12 (obligation): the driver shall use a distribution of light, or composite beam, so aimed that the glaring rays are not projected into the eyes of the oncoming driver; f13 (exception, meets_duty: beside the duty): The lowermost distribution of light, or composite beam, specified in; f15 (exception, meets_duty: beside the duty): shall be deemed to avoid glare at all times, regardless of road contour and loading -/
def obligation : Formula :=
  .atom "sig_headlamp" [vS, .lit "low_beam"] []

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
