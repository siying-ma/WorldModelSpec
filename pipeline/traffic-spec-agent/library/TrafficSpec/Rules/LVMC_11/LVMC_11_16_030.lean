/-
  LVMC_11_16_030 — LVMC-11-16-030

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (obligation): The prima facie speed limit shall be fifteen miles per hour
    s2 (trigger): when traversing a grade crossing
    s3 (trigger): of a steam, electric or any other motor railway
    s4 (condition): if during the last one hundred feet of the approach to such crossing
    s5 (subject): the driver
    s6 (condition): does not have a clear and unobstructed view of such crossing
    s7 (condition): and of any traffic on such railway for a distance of four hundred feet in both directions along such railway
    s8 (exception): This Section shall not apply in the case of any railway grade crossing where a human flagman is on duty
    s9 (standard): or clearly visible
    s10 (exception): electrical or mechanical railway crossing signal device is installed
    s11 (exception): but does not then indicate the immediate approach of a railway train or car

  Elements (span → atoms, derived):
    s1: atoms ['kin.speed'], derived []
    s2: atoms ['rel.occupies', 'st.railway_crossing'], derived []
    s4: atoms ['st.region_geometry', 'st.railway_crossing', 'rel.occupies'], derived []
    s5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s6: atoms ['st.sight_distance', 'st.region_geometry'], derived []
    s7: atoms ['st.sight_along_way', 'st.railway_track', 'rel.occupies'], derived []
    s8: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s10: atoms ['dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s11: atoms ['dev.railway_signal_or_gate'], derived []

  Literals the text states (each written through its Units constructor):
    s1: 15 mph — fifteen miles per hour
    s4: 100 ft — one hundred feet
    s7: 400 ft — four hundred feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each is written:
    s5: class `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s2: some railway_crossing x that s occupies, and a railway_track t that s occupies (s7's
        "such railway"), at the judged observation.
    s4/s6/s7: `since (dist(s,x) ≤ 100 ft ∨ occupies s x)
                     (¬occupies s x ∧ dist(s,x) ≤ 100 ft ∧ (s6 ∨ s7))`, dist being
        st_region_geometry_distance s x.
    s6: some travel region r that s occupies ("s's place") whose st_sight_distance is below dist(s,x).
        Choice: "s's place" is read as a travel region s occupies, the record naming no region.
    s7: st_sight_along_way s t < 400 ft.
    s8 (lifts_duty, negated): some human_direction device of role railroad_flagger governing a
        travel region s occupies.
    s10+s9+s11 (lifts_duty, negated): some railway_signal_or_gate device governing a travel region
        s occupies, env_visibility ≥ p.crossing_signal_visibility_distance and the st_sight_distance
        of a travel region s occupies ≥ the same parameter (s9's operationalization), lights dark,
        gate up or none, bell not sounding.
    s1: kin_speed s ≤ 15 mph.
  No narrowing of my own.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_16_030

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCrossingSignalVisibilityDistance : Term := .param "p.crossing_signal_visibility_distance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Literals the text states. -/
def fifteenMph : Term := .lit (Units.mph 15) .metrePerSecond
def hundredFeet : Term := .lit (Units.feet 100) .metre
def fourHundredFeet : Term := .lit (Units.feet 400) .metre

def vX : Arg := .var "x"
def vT : Arg := .var "t"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle (s5). -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s's ground distance to the crossing x (st.region_geometry). -/
def distX : Term := .measure "st_region_geometry_distance" [vS, vX]

/-- s4: s's body within one hundred feet of x. -/
def withinApproach : Formula := .cmp distX .le hundredFeet

/-- s6: the sight distance at s's place (a travel region s occupies) is shorter than s's ground
    distance to x: x lies beyond what can be seen from there. -/
def crossingHidden : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.cmp (.measure "st_sight_distance" [.var "r"]) .lt distX))

/-- s7: the sight along the track t from s's place (the smaller of its two directions) is shorter
    than four hundred feet. -/
def trackHidden : Formula :=
  .cmp (.measure "st_sight_along_way" [vS, vT]) .lt fourHundredFeet

/-- s4 + s6/s7 + s2: since an observation at which s, not yet on x, was within one hundred feet
    of x without a clear view, s has stayed within one hundred feet of x or on it. -/
def obstructedApproach : Formula :=
  .since
    (.or withinApproach (.atom "rel_occupies" [vS, vX] []))
    (.and (.not (.atom "rel_occupies" [vS, vX] []))
      (.and withinApproach (.or crossingHidden trackHidden)))

/-- s8: a railroad flagger directing traffic governs a travel region s occupies. -/
def flagmanOnDuty : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "railroad_flagger"] [])
      (.existsRegion (.lit "travel_region") "rh"
        (.and (.atom "rel_occupies" [vS, .var "rh"] [])
          (.atom "dev_governs" [.var "h", .var "rh"] []))))

/-- s9 (operationalization): the air's visibility and the sight distance at s's place are each at
    least the distance from which the device's indication must be seen. -/
def clearlyVisible : Formula :=
  .and (.cmp (.measure "env_visibility" []) .ge pCrossingSignalVisibilityDistance)
    (.existsRegion (.lit "travel_region") "rv"
      (.and (.atom "rel_occupies" [vS, .var "rv"] [])
        (.cmp (.measure "st_sight_distance" [.var "rv"]) .ge pCrossingSignalVisibilityDistance)))

/-- s11: the device does not indicate a train: lights dark, gate up or none, bell silent. -/
def noTrainIndicated : Formula :=
  .and (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "dark"] [])
    (.and (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "up"] [])
               (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "none"] []))
      (.not (.atom "dev_railway_signal_or_gate_bell" [.var "d"] [])))

/-- s10 + s9 + s11: a railway crossing device governing a travel region s occupies, clearly
    visible, not then indicating a train. -/
def quietSignal : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "d"
    (.and (.existsRegion (.lit "travel_region") "rd"
            (.and (.atom "rel_occupies" [vS, .var "rd"] [])
              (.atom "dev_governs" [.var "d", .var "rd"] [])))
      (.and clearlyVisible noTrainIndicated))

/-- Applicability: s2 (trigger): when traversing a grade crossing; s3 (trigger): of a steam, electric or any other motor railway; s4 (condition): if during the last one hundred feet of the approach to such crossing; s6 (condition): does not have a clear and unobstructed view of such crossing; s7 (condition): and of any traffic on such railway for a distance of four hundred feet in both directions along such railway; s8 (exception, lifts_duty: negated): This Section shall not apply in the case of any railway grade crossing where a human flagman is on duty; s10 (exception, lifts_duty: negated): electrical or mechanical railway crossing signal device is installed; s11 (exception, lifts_duty: negated): but does not then indicate the immediate approach of a railway train or car -/
def applicability : Formula :=
  .and
    (.existsRegion (.lit "railway_crossing") "x"
      (.and (.atom "rel_occupies" [vS, vX] [])
        (.existsRegion (.lit "railway_track") "t"
          (.and (.atom "rel_occupies" [vS, vT] []) obstructedApproach))))
    (.and (.not flagmanOnDuty) (.not quietSignal))

/-- Obligation: s1 (obligation): The prima facie speed limit shall be fifteen miles per hour; s9 (standard): or clearly visible -/
def obligation : Formula :=
  .cmp (.measure "kin_speed" [vS]) .le fifteenMph

def rule : Rule :=
  { id := "LVMC_11_16_030"
    laws := ["LVMC-11-16-030"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "clearly visible"
          concepts := ["env.visibility", "st.sight_distance"]
          params := ["p.crossing_signal_visibility_distance"]
          convention := "visibility convention for active crossing devices: the device is clearly visible where the visibility distance of the air (env.visibility) and the sight distance at s's place (st.sight_distance) are each at least the distance from which the device's indication must be seen"
          surrogate := false } ]
    residues := ["Every kind of railway crossing the atom records (railroad, streetcar) is a steam, electric or other motor railway: the words add no restriction to any crossing."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_16_030
