/-
  LVMC_11_52_130_A5 — LVMC-11-52-130-A5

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
    s9 (condition): (5) In front of any sidewalk elevator or chute or within a space of five feet on each side of such sidewalk elevator or chute

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s9: atoms ['st.obstruction', 'st.region_geometry', 'prim.region_gap_along', 'rel.occupies', 'st.lane', 'st.travel_region'], derived []

  Literals the text states (each written through its Units constructor):
    s9: 5 ft — five feet

  How each span is written:
    s1, s3: the class of `s` is `ru_aggregate s DEF-NRS-484A-320::vehicle`; `ru_subject s` is
      conjoined into the applicability (s is the road user judged).
    s9: some region `e` of kind obstruction with `st_obstruction_kind e sidewalk_elevator_or_chute`,
      whose ground distance from s's body (`st_region_geometry_distance s e`) is at most
      p.curbside_feature_reach, and whose gap along a carrier `c` s occupies
      (`prim_region_gap_along s e c`) is at most five feet. The carrier is a lane s occupies; where
      s occupies no lane, a travel region s occupies that is no intersection (the record's
      "roadway, one-way roadway or shoulder"; an intersection carries no direction). Existential
      over carriers, as the record states.
    s2: the duty is `not (drv_motion_at_rest s p.halt_speed_tolerance)`; every exception below is
      `meets_duty`, joined to it by `or`.
    s4: some road user t other than s (`not (same t s)`) of the traffic aggregate, in s's path ahead
      (`drv_interaction_in_path_ahead s t`), and either the body gap (`rel_surface_gap s t`, the
      distance) at most p.queue_standstill_gap, or `prim_closest_approach_within s t
      p.conflict_horizon` and the closest-approach distance below p.conflict_clearance.
    s5: `requiredBy .halt "s"`.
    s6: some device of kind human_direction with role police_officer and indication stop governing
      a travel region s occupies.
    s7: a carrier c s occupies (a lane; where s occupies no lane, a travel region that is no
      intersection: "is no intersection" is written as no region of kind intersection being the same
      region as c), and (a) a stop sign, or a traffic signal showing circular_red, circular_yellow,
      flashing_red, red_arrow(dir) or yellow_arrow(dir) for any dir, governing c, with s's body within
      p.stop_point_tolerance of a stop line or crosswalk marking c's entrance, or, where every stop
      line and every crosswalk of the scene is observed not to mark it, of the intersection c enters;
      or (b) a railway signal or gate with lights flashing or gate lowering or down governing c, with
      s's body within p.crossing_queue_reach of a railway crossing whose region s does not occupy.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A5

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pCurbsideFeatureReach : Term := .param "p.curbside_feature_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s9: the text's five feet. -/
def fiveFeet : Term := .lit (Units.feet 5) .metre

/-- s's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- Ground distance from s's body outline to region `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- s occupies no lane. -/
def noLane : Formula := .not (.existsRegion (.lit "lane") "l" (occ "l"))

/-- Region `c` is an intersection. -/
def isIntersection (c : String) : Formula :=
  .existsRegion (.lit "intersection") "ix" (.same (.var "ix") (.var c))

/-- The carriers s occupies: a lane, or where s occupies no lane, a travel region that is no
    intersection; `body c` is stated of the carrier. -/
def someCarrier (body : String → Formula) : Formula :=
  .or (.existsRegion (.lit "lane") "c" (.and (occ "c") (body "c")))
      (.and noLane
        (.existsRegion (.lit "travel_region") "c"
          (.and (occ "c") (.and (.not (isIntersection "c")) (body "c")))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s9: the gap along carrier `c` between s's body and the elevator `e` is at most five feet. -/
def withinFiveFeetAlong (c : String) : Formula :=
  .cmp (.quantity "prim_region_gap_along" [vS, .var "e", .var c] []) .le fiveFeet

/-- Applicability: s9 (condition): (5) In front of any sidewalk elevator or chute or within a space of five feet on each side of such sidewalk elevator or chute -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "obstruction") "e"
      (.and (.atom "st_obstruction_kind" [.var "e", .lit "sidewalk_elevator_or_chute"] [])
        (.and (.cmp (distTo "e") .le pCurbsideFeatureReach)
          (someCarrier withinFiveFeetAlong))))

/-- s2: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "t"
    (.and (.not (.same (.var "t") vS))
      (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
          (.or (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap)
            (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
                .lt pConflictClearance))))))

/-- s5: in compliance with law. -/
def requiredByLaw : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "h", .var "r"] []) (occ "r")))))

/-- s7: the stop indications of a traffic signal head. -/
def stopIndications : List String :=
  [ "circular_red", "circular_yellow", "flashing_red"
  , "red_arrow(left)", "red_arrow(right)", "red_arrow(straight)", "red_arrow(u_turn)"
  , "yellow_arrow(left)", "yellow_arrow(right)", "yellow_arrow(straight)", "yellow_arrow(u_turn)" ]

def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- s7 (a): a stop sign, or a signal head showing a stop indication, governs carrier `c`. -/
def stopDeviceGoverns (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var c] []))
      (.existsDevice (.lit "traffic_signal") "g"
        (.and (.atom "dev_governs" [.var "g", .var c] [])
          (anyOf (stopIndications.map fun i => .atom "dev_traffic_signal_shows" [.var "g", .lit i] []))))

/-- s7 (a): s's body is at the place of the halt for carrier `c`. -/
def atStopPlace (c : String) : Formula :=
  anyOf
    [ .existsRegion (.lit "stop_line") "m"
        (.and (.atom "st_entrance_of" [.var "m", .var c] [])
          (.cmp (distTo "m") .le pStopPointTolerance))
    , .existsRegion (.lit "crosswalk") "w"
        (.and (.atom "st_entrance_of" [.var "w", .var c] [])
          (.cmp (distTo "w") .le pStopPointTolerance))
    , .and (.forallRegion (.lit "stop_line") "m2" (.not (.atom "st_entrance_of" [.var "m2", .var c] [])))
        (.and (.forallRegion (.lit "crosswalk") "w2" (.not (.atom "st_entrance_of" [.var "w2", .var c] [])))
          (.existsRegion (.lit "intersection") "i"
            (.and (.atom "st_lane_enters" [.var c, .var "i"] [])
              (.cmp (distTo "i") .le pStopPointTolerance)))) ]

/-- s7 (b): a railway signal or gate active, governing carrier `c`, with s at the crossing. -/
def railwayHalt (c : String) : Formula :=
  .and
    (.existsDevice (.lit "railway_signal_or_gate") "x"
      (.and (.atom "dev_governs" [.var "x", .var c] [])
        (.or (.atom "dev_railway_signal_or_gate_lights" [.var "x", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "x", .lit "lowering"] [])
               (.atom "dev_railway_signal_or_gate_gate" [.var "x", .lit "down"] [])))))
    (.existsRegion (.lit "railway_crossing") "k"
      (.and (.cmp (distTo "k") .le pCrossingQueueReach) (.not (occ "k"))))

/-- s7: a traffic control device directs s to halt here. -/
def deviceDirection : Formula :=
  someCarrier fun c => .or (.and (stopDeviceGoverns c) (atStopPlace c)) (railwayHalt c)

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidConflict (.or requiredByLaw (.or policeDirection deviceDirection)))

def rule : Rule :=
  { id := "LVMC_11_52_130_A5"
    laws := ["LVMC-11-52-130-A5"]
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

end TrafficSpec.Rules.LVMC_11_52_130_A5
