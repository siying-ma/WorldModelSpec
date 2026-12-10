/-
  LVMC_11_52_130_A11 — LVMC-11-52-130-A11

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) No person
    s2 (obligation): shall stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): in compliance with law
    s6 (exception): or the directions of a police officer or a traffic control device
    s7 (boilerplate): in any of the following places:
    s8 (condition): (11) Within fifteen feet of an intersection

  How each span is written:
    s1: `ru_subject s` in the applicability (the judged road user; the record's agency reading).
    s3: class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s8: some `intersection` region x with `st_region_geometry_distance s x ≤ 15 ft` (zero when the
        body overlaps the junction, so a body inside it is within it).
    s4 (lifts_duty, negated in the applicability): some road user b, not s, of the traffic
        aggregate, in s's path ahead (`drv_interaction_in_path_ahead s b`), with the body gap
        (`rel_surface_gap s b`, the distance) at most p.queue_standstill_gap.
    s5 (lifts_duty, negated): `requiredBy .halt "s"` (the record's rule_sets entry).
    s6 (lifts_duty, negated): either a `human_direction` device of role police_officer with
        indication stop governing a travel region s occupies; or a travel region c s occupies,
        governed by a stop sign, a traffic signal head showing circular_red, a red_arrow of any
        direction or flashing_red, or a railway signal or gate with lights flashing or gate lowering
        or down, with s's body within p.stop_point_tolerance of a stop line or crosswalk recorded as
        marking c's entrance, or of the intersection c enters; or, for a railway signal or gate, of
        a railway crossing. Written as ((stop ∨ signal ∨ rail) ∧ mark) ∨ (rail ∧ crossing): the
        railway device's test appears twice because the condition is not expressible read-once.
    s2: obligation `¬(drv_motion_at_rest s ∨ drv_motion_standing s)`, both with
        p.halt_speed_tolerance.

  Literals the text states (each written through its Units constructor):
    s8: 15 ft — fifteen feet

  No narrowing of my own: every span is written as the record maps it.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A11

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s8: fifteen feet, the text's figure. -/
def fifteenFeet : Term := .lit (Units.feet 15) .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- The ground distance from s's body outline to region `x` (st.region_geometry). -/
def distTo (x : String) : Term := .measure "st_region_geometry_distance" [vS, .var x]

/-- s8: some intersection region within fifteen feet of s's body. -/
def nearIntersection : Formula :=
  .existsRegion (.lit "intersection") "x" (.cmp (distTo "x") .le fifteenFeet)

/-- s4: a road user of traffic, other than s, in s's path ahead with the body gap at most the
    queue standstill gap. -/
def conflictException : Formula :=
  .existsUser "b"
    (.and (.not (.same vS (.var "b")))
      (.and (.atom "ru_aggregate" [.var "b", .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "b"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "b"]) .le pQueueStandstillGap))))

/-- s5: some rule of the library requires s to halt here. -/
def lawException : Formula := .requiredBy .halt "s"

/-- s6, police officer: an officer directing stop governs a travel region s occupies. -/
def policeException : Formula :=
  .existsDevice (.lit "human_direction") "o"
    (.and (.atom "dev_human_direction_role" [.var "o", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "o", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "o", .var "r"] [])
            (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- s's body within the stop-point tolerance of region `x`. -/
def atMark (x : String) : Formula := .cmp (distTo x) .le pStopPointTolerance

/-- A stop sign governing travel region `c`. -/
def stopSignGoverns : Formula :=
  .existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var "c"] [])

/-- A traffic signal head governing `c` displaying circular red, a red arrow or flashing red. -/
def redSignalGoverns : Formula :=
  .existsDevice (.lit "traffic_signal") "h"
    (.and (.atom "dev_governs" [.var "h", .var "c"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var "h", .lit "circular_red"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "h", .lit "red_arrow(left)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "h", .lit "red_arrow(right)"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "h", .lit "red_arrow(straight)"] [])
              (.or (.atom "dev_traffic_signal_shows" [.var "h", .lit "red_arrow(u_turn)"] [])
                (.atom "dev_traffic_signal_shows" [.var "h", .lit "flashing_red"] [])))))))

/-- A railway signal or gate governing `c` with lights flashing or gate lowering or down. -/
def railDeviceGoverns : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "y"
    (.and (.atom "dev_governs" [.var "y", .var "c"] [])
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "y", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "y", .lit "lowering"] [])
          (.atom "dev_railway_signal_or_gate_gate" [.var "y", .lit "down"] []))))

/-- The place of the directed halt for carrier `c`: a stop line or crosswalk recorded as marking
    c's entrance, or the intersection c enters, within the stop-point tolerance of s's body. -/
def entranceMark : Formula :=
  .or (.existsRegion (.lit "stop_line") "l"
        (.and (.atom "st_entrance_of" [.var "l", .var "c"] []) (atMark "l")))
    (.or (.existsRegion (.lit "crosswalk") "w"
          (.and (.atom "st_entrance_of" [.var "w", .var "c"] []) (atMark "w")))
      (.existsRegion (.lit "intersection") "i"
        (.and (.atom "st_lane_enters" [.var "c", .var "i"] []) (atMark "i"))))

/-- For a railway signal or gate: a railway crossing within the stop-point tolerance. -/
def railCrossingMark : Formula :=
  .existsRegion (.lit "railway_crossing") "k" (atMark "k")

/-- s6, a traffic control device directing a halt at the place s is. -/
def deviceException : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.or (.and (.or stopSignGoverns (.or redSignalGoverns railDeviceGoverns)) entranceMark)
        (.and railDeviceGoverns railCrossingMark)))

/-- Applicability: s4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; s5 (exception, lifts_duty: negated): in compliance with law; s6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; s8 (condition): (11) Within fifteen feet of an intersection -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and nearIntersection
      (.and (.not conflictException)
        (.and (.not lawException)
          (.not (.or policeException deviceException)))))

/-- Obligation: s2 (obligation): shall stop, stand or park -/
def obligation : Formula :=
  .not (.or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
            (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

def rule : Rule :=
  { id := "LVMC_11_52_130_A11"
    laws := ["LVMC-11-52-130-A11"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A11
