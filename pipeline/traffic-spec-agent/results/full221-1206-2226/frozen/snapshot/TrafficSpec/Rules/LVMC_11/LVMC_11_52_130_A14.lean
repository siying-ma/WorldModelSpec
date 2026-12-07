/-
  LVMC_11_52_130_A14 — LVMC-11-52-130-A14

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
    s8 (condition): (14) On any traffic lane designated and posted as a bike lane

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest', 'drv.motion.standing']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s8: atoms ['st.bicycle_lane_or_path', 'st.roadway', 'rel.occupies'], derived []

  How each span is written:
    s1: `ru_subject s` in the applicability: s is the road user the rule judges.
    s3: the class of s is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s8: some bicycle lane or path k that s occupies, and some roadway r that s occupies
        (a bicycle lane of the roadway, not a separate path).
    s4 (lifts_duty, negated): some road user b, not s, of the traffic aggregate, in s's path ahead
        (drv.interaction.in_path_ahead s b) with the body gap (rel.surface_gap s b) at most
        p.queue_standstill_gap.
    s5 (lifts_duty, negated): `requiredBy halt s`.
    s6 (lifts_duty, negated): (i) a human direction of role police_officer with indication stop that
        governs a travel region s occupies; or (ii) a travel region c s occupies with
          (A ∨ R) ∧ (M ∨ (R ∧ X)),
        A: a stop sign governing c, or a traffic signal governing c that shows circular_red, a
           red_arrow of any direction or flashing_red;
        R: a railway signal or gate governing c with lights flashing or gate lowering or down;
        M: s's body within p.stop_point_tolerance of a stop line or a crosswalk recorded as marking c's
           entrance, or of the intersection c enters;
        X: s's body within p.stop_point_tolerance of a railway crossing.
        By absorption (A ∨ R) ∧ (M ∨ (R ∧ X)) = (A ∧ M) ∨ (R ∧ M) ∨ (R ∧ X): the record's reading
        (the stop-sign / signal / railway device at its mark, or the railway device at the crossing).
    s2: obligation `¬ (at_rest s ∨ standing s)` with p.halt_speed_tolerance.
  No choice beyond the record's reading was made: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A14

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s1: s is the road user judged. -/
def isSubject : Formula := .atom "ru_subject" [vS] []

/-- s8: s on a bicycle lane of the roadway: its footprint overlaps a bicycle lane or path and a roadway. -/
def onBikeLane : Formula :=
  .and
    (.existsRegion (.lit "bicycle_lane_or_path") "k" (.atom "rel_occupies" [vS, .var "k"] []))
    (.existsRegion (.lit "roadway") "r" (.atom "rel_occupies" [vS, .var "r"] []))

/-- s4: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "b"
    (.and (.not (.same vS (.var "b")))
      (.and (.atom "ru_aggregate" [.var "b", .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "b"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "b"]) .le pQueueStandstillGap))))

/-- s5: in compliance with law: some rule of the library requires s to halt here. -/
def requiredHalt : Formula := .requiredBy .halt "s"

/-- s6 (i): a police officer directing stop governs a travel region s occupies. -/
def policeStop : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "c"
          (.and (.atom "dev_governs" [.var "h", .var "c"] [])
            (.atom "rel_occupies" [vS, .var "c"] [])))))

/-- s's body within the stop-point tolerance of region `x`. -/
def nearRegion (x : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, .var x]) .le pStopPointTolerance

/-- A stop sign governing `c`, or a traffic signal governing `c` showing a red indication. -/
def stopOrRed (c : String) : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var c] []))
    (.existsDevice (.lit "traffic_signal") "g"
      (.and (.atom "dev_governs" [.var "g", .var c] [])
        (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "circular_red"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(left)"] [])
            (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(right)"] [])
              (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(straight)"] [])
                (.or (.atom "dev_traffic_signal_shows" [.var "g", .lit "red_arrow(u_turn)"] [])
                  (.atom "dev_traffic_signal_shows" [.var "g", .lit "flashing_red"] []))))))))

/-- A railway signal or gate governing `c`, its lights flashing or its gate lowering or down. -/
def railActive (c : String) (d : String) : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") d
    (.and (.atom "dev_governs" [.var d, .var c] [])
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var d, .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var d, .lit "lowering"] [])
          (.atom "dev_railway_signal_or_gate_gate" [.var d, .lit "down"] []))))

/-- s's body at the mark of `c`'s entrance: a stop line or crosswalk recorded as marking it, or the
    intersection `c` enters. -/
def atMark (c : String) : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [.var "l", .var c] []) (nearRegion "l")))
    (.or
      (.existsRegion (.lit "crosswalk") "w"
        (.and (.atom "st_entrance_of" [.var "w", .var c] []) (nearRegion "w")))
      (.existsRegion (.lit "intersection") "i"
        (.and (.atom "st_lane_enters" [.var c, .var "i"] []) (nearRegion "i"))))

/-- s's body at a railway crossing. -/
def atRailwayCrossing : Formula :=
  .existsRegion (.lit "railway_crossing") "x" (nearRegion "x")

/-- s6 (ii): a device directing a halt governs a travel region c s occupies, s halted at its place. -/
def deviceStop : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and (.or (stopOrRed "c") (railActive "c" "e"))
        (.or (atMark "c") (.and (railActive "c" "f") atRailwayCrossing))))

/-- Applicability: s4 (exception, lifts_duty: negated): except when necessary to avoid conflict with other traffic; s5 (exception, lifts_duty: negated): in compliance with law; s6 (exception, lifts_duty: negated): or the directions of a police officer or a traffic control device; s8 (condition): (14) On any traffic lane designated and posted as a bike lane -/
def applicability : Formula :=
  .and isSubject
    (.and onBikeLane
      (.and (.not avoidConflict)
        (.and (.not requiredHalt)
          (.not (.or policeStop deviceStop)))))

/-- Obligation: s2 (obligation): shall stop, stand or park -/
def obligation : Formula :=
  .not (.or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
            (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]))

def rule : Rule :=
  { id := "LVMC_11_52_130_A14"
    laws := ["LVMC-11-52-130-A14"]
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
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_130_A14
