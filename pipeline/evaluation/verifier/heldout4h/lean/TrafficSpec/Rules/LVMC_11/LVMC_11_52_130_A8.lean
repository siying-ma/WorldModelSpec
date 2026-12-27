/-
  LVMC_11_52_130_A8 — LVMC-11-52-130-A8

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) No person
    s2 (obligation): shall stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or a traffic control device
    s8 (boilerplate): in any of the following places:
    s9 (condition): (8) Within fifty feet of the nearest rail of a railroad track

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s9: atoms ['st.railway_track', 'st.region_geometry'], derived []

  Literals the text states (each written through its Units constructor):
    s9: 50 ft — fifty feet

  No magnitude below is this file's own: parameters name the reading, literals are the text's.

  How each span is written:
    s1/s3: class `ru_aggregate s DEF-NRS-484A-320::vehicle`; `ru_subject s` joins the applicability
      (s is the road user judged).
    s9: some region of kind railway_track with `st_railway_track_kind = railroad` whose ground
      distance from s's body (`st_region_geometry_distance`) is at most `Units.feet 50`.
    s2: the duty is `¬ drv_motion_at_rest s (p.halt_speed_tolerance)`; each exception, all
      meets_duty, is joined beside it with `.or`.
    s4: some road user t ≠ s of DEF-NRS-484A-285::traffic with `drv_interaction_in_path_ahead s t`
      and (`rel_surface_gap s t ≤ p.queue_standstill_gap`, or `prim_closest_approach_within s t
      (p.conflict_horizon)` and `prim_closest_approach_distance s t (p.conflict_horizon) <
      p.conflict_clearance`).
    s5: `.requiredBy .halt "s"` (the record's rule_sets entry).
    s6: a human_direction device with role police_officer and indication stop governing a
      travel_region s occupies.
    s7: the carrier c is a lane s occupies, or, where s occupies no lane, a travel_region s occupies
      that is no intersection; then (a) a stop sign governing c, or a traffic signal governing c
      showing circular_red, circular_yellow, flashing_red or a red/yellow arrow of any of the four
      directions, with s within p.stop_point_tolerance of a stop line or crosswalk recorded
      (`st_entrance_of`) as marking c, or, where no stop line and no crosswalk of the scene marks
      c, of the intersection c enters (`st_lane_enters`); or (b) a railway signal or gate governing
      c with lights flashing or gate lowering or down, with s within p.crossing_queue_reach of a
      railway crossing it does not occupy.
  No choice beyond the record's obligation text was made: no narrowing is declared.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A8

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The literal of s9: fifty feet, in metres through its Units constructor. -/
def fiftyFeet : Term := .lit (Units.feet 50) .metre

/-- Ground distance from s's body outline to region `r` (st.region_geometry). -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- s's footprint overlaps region `r` (rel.occupies). -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s1 (s the road user judged, ru.subject); s9 (condition): some railway track of
    kind railroad whose outline (its outermost rails) lies within fifty feet of s's body outline. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "railway_track") "k"
      (.and (.atom "st_railway_track_kind" [.var "k", .lit "railroad"] [])
        (.cmp (distTo "k") .le fiftyFeet)))

/-- s2: s is at rest (drv.motion.at_rest): any halt is a stop, standing or parking. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: some road user t of the traffic aggregate other than s lies in s's path ahead, and either
    holds s (surface gap at most the queue standstill gap) or closes on s within the conflict
    horizon to a closest-approach centre distance below the conflict clearance. -/
def excConflict : Formula :=
  .existsUser "t"
    (.and (.not (.same vS (.var "t")))
      (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
          (.or (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap)
            (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
                .lt pConflictClearance))))))

/-- s5: some rule of the library requires s to halt here. -/
def excLaw : Formula := .requiredBy .halt "s"

/-- s6: a police officer's direction to stop governs a travel region s's footprint overlaps. -/
def excPolice : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
        (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
          (.and (.atom "dev_governs" [.var "h", .var "r"] []) (occ "r")))))

/-- A traffic signal head displaying a halting indication. -/
def signalHalts (d : String) : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []
  let arrows (k : String) : Formula :=
    .or (shows s!"{k}(left)") (.or (shows s!"{k}(right)") (.or (shows s!"{k}(straight)") (shows s!"{k}(u_turn)")))
  .or (shows "circular_red") (.or (shows "circular_yellow") (.or (shows "flashing_red")
    (.or (arrows "red_arrow") (arrows "yellow_arrow"))))

/-- s7 (a), the place: s's body within the stop-point tolerance of a stop line or crosswalk recorded
    as marking carrier `c`'s entrance, or, where every stop line and crosswalk is observed not to
    mark it, of the intersection `c` enters. -/
def atMark (c : String) : Formula :=
  let marks (kind v : String) : Formula :=
    .existsRegion (.lit kind) v
      (.and (.atom "st_entrance_of" [.var v, .var c] []) (.cmp (distTo v) .le pStopPointTolerance))
  let noMark (kind v : String) : Formula :=
    .not (.existsRegion (.lit kind) v (.atom "st_entrance_of" [.var v, .var c] []))
  .or (marks "stop_line" "ml")
    (.or (marks "crosswalk" "mc")
      (.and (noMark "stop_line" "nl")
        (.and (noMark "crosswalk" "nc")
          (.existsRegion (.lit "intersection") "i"
            (.and (.atom "st_lane_enters" [.var c, .var "i"] [])
              (.cmp (distTo "i") .le pStopPointTolerance))))))

/-- s7 on carrier `c`: (a) a stop sign or a halting signal head governs `c` and s is at its mark;
    or (b) a railway signal or gate, lights flashing or gate lowering or down, governs `c` and s's
    body lies within the crossing queue reach of a railway crossing its footprint does not overlap. -/
def deviceHalts (c : String) : Formula :=
  .or
    (.and
      (.or (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var c] []))
        (.existsDevice (.lit "traffic_signal") "dt"
          (.and (.atom "dev_governs" [.var "dt", .var c] []) (signalHalts "dt"))))
      (atMark c))
    (.and
      (.existsDevice (.lit "railway_signal_or_gate") "dr"
        (.and (.atom "dev_governs" [.var "dr", .var c] [])
          (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] [])
              (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] [])))))
      (.existsRegion (.lit "railway_crossing") "x"
        (.and (.not (occ "x")) (.cmp (distTo "x") .le pCrossingQueueReach))))

/-- s7: the carrier is a lane s overlaps, or, where s overlaps no lane, another travel region s
    overlaps that is no intersection. -/
def excDevice : Formula :=
  .or
    (.existsRegion (.lit "lane") "c" (.and (occ "c") (deviceHalts "c")))
    (.and (.not (.existsRegion (.lit "lane") "l" (occ "l")))
      (.existsRegion (.lit "travel_region") "c"
        (.and (occ "c")
          (.and (.not (.existsRegion (.lit "intersection") "j" (.same (.var "j") (.var "c"))))
            (deviceHalts "c")))))

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  .or (.not atRest) (.or excConflict (.or excLaw (.or excPolice excDevice)))

def rule : Rule :=
  { id := "LVMC_11_52_130_A8"
    laws := ["LVMC-11-52-130-A8"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    purposes := [.standingOrParking]
    narrowings := []
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_130_A8
