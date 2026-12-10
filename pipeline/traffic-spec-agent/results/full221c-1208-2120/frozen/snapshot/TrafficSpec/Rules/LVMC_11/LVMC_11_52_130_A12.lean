/-
  LVMC_11_52_130_A12 — LVMC-11-52-130-A12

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
    s8 (condition): (12) Within twenty feet of any marked crosswalk

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s8: atoms ['st.crosswalk', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    s8: 20 ft — twenty feet

  How each span is written:
    s1, s3 — the class of `s`: `ru_subject s` and `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s8 — some region `w` of kind crosswalk with `st_crosswalk_marked w` and the ground distance
         `st_region_geometry_distance s w` at most `Units.feet 20` (zero where the body overlaps it).
    s4 — lifts_duty, negated in the applicability: some road user `b`, not `s`, of the traffic
         aggregate, with `drv_interaction_in_path_ahead s b` and the body gap `rel_surface_gap s b`
         (the distance read, no component) at most `p.queue_standstill_gap`.
    s5 — lifts_duty, negated in the applicability: `requiredBy .halt "s"` (rule_sets).
    s6 — lifts_duty, negated in the applicability, over some travel region `c` the subject occupies:
         (a) a human_direction device of role police_officer, indication stop, governing `c`; or
         (b) a stop sign, or a traffic signal showing circular_red, red_arrow(any direction) or
             flashing_red, governing `c`, with the subject's body within `p.stop_point_tolerance` of
             a stop line or crosswalk recorded as marking `c`'s entrance, or of the intersection `c`
             enters; or
         (c) a railway signal or gate with lights flashing or gate lowering or down, governing `c`,
             with the body within that tolerance of such a mark, of the intersection `c` enters,
             or of a railway crossing.
         Written as (b-device or c-device) and (mark or (c-device and railway crossing)), which is
         the same disjunction with each mark leaf written once.
    s2 — the obligation: neither `drv_motion_at_rest s` nor `drv_motion_standing s`, both with
         `p.halt_speed_tolerance`.

  Choices the record left open: none beyond the record's own text; no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A12

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s8: the text's "twenty feet". -/
def twentyFeet : Term := .lit (Units.feet 20) .metre

/-- Class of `s`: ru.subject and ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- s8: some marked crosswalk lies within twenty feet of s's body outline. -/
def nearMarkedCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "w"
    (.and (.atom "st_crosswalk_marked" [.var "w"] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .le twentyFeet))

/-- s4: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "b"
    (.and (.not (.same vS (.var "b")))
      (.and (.atom "ru_aggregate" [.var "b", .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "b"] [])
              (.cmp (.measure "rel_surface_gap" [vS, .var "b"]) .le pQueueStandstillGap))))

/-- s5: in compliance with law. -/
def requiredHalt : Formula := .requiredBy .halt "s"

/-- The body of `s` within the stop-point tolerance of region `r`. -/
def withinStopPoint (r : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, .var r]) .le pStopPointTolerance

/-- s6: the place of a directed halt for carrier `c`: a stop line or crosswalk recorded as marking
    `c`'s entrance, or the intersection `c` enters, within the stop-point tolerance. -/
def atEntranceMark (c : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "l"
        (.and (.atom "st_entrance_of" [.var "l", .var c] []) (withinStopPoint "l")))
    (.or (.existsRegion (.lit "crosswalk") "k"
           (.and (.atom "st_entrance_of" [.var "k", .var c] []) (withinStopPoint "k")))
         (.existsRegion (.lit "intersection") "i"
           (.and (.atom "st_lane_enters" [.var c, .var "i"] []) (withinStopPoint "i"))))

/-- s6: a police officer directing stop governs `c`. -/
def officerStop (c : String) : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
            (.atom "dev_governs" [.var "d", .var c] [])))

/-- A traffic signal head `d` displaying a halt indication. -/
def signalShowsHalt (d : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var d, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var d, .lit "red_arrow(u_turn)"] [])
               (.atom "dev_traffic_signal_shows" [.var d, .lit "flashing_red"] [])))))

/-- s6: a stop sign or a traffic signal displaying a halt governs `c`. -/
def deviceHalt (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var c] []))
      (.existsDevice (.lit "traffic_signal") "d"
        (.and (.atom "dev_governs" [.var "d", .var c] []) (signalShowsHalt "d")))

/-- s6: a railway signal or gate directing a halt governs `c`. -/
def railwayHalt (c : String) : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "d"
    (.and (.atom "dev_governs" [.var "d", .var c] [])
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "lowering"] [])
             (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "down"] []))))

/-- s6: the directions of a police officer or a traffic control device. -/
def directed : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.or (officerStop "c")
        (.and (.or (deviceHalt "c") (railwayHalt "c"))
              (.or (atEntranceMark "c")
                   (.and (railwayHalt "c")
                         (.existsRegion (.lit "railway_crossing") "x" (withinStopPoint "x")))))))

/-- Applicability: s4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; s5 (exception, lifts_duty: negated): in compliance with law; s6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; s8 (condition): (12) Within twenty feet of any marked crosswalk -/
def applicability : Formula :=
  .and nearMarkedCrosswalk
    (.and (.not avoidConflict)
      (.and (.not requiredHalt) (.not directed)))

/-- Obligation: s2 (obligation): shall stop, stand or park -/
def obligation : Formula :=
  .not (.or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
            (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

def rule : Rule :=
  { id := "LVMC_11_52_130_A12"
    laws := ["LVMC-11-52-130-A12"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A12
