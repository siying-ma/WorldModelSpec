/-
  NRS_484B_503 — NRS-484B-503

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    z1 (subject): A person
    z2 (obligation): shall not stop, stand or park
    z3 (subject): a vehicle
    z4 (condition): for any purpose or period of time
    z5 (standard): except for the expeditious
    z6 (exception): loading or unloading of passengers
    z7 (condition): in any place marked as a passenger curb loading zone
    z8 (condition): during hours when the regulations applicable to such passenger curb loading zone are effective

  Elements (span → atoms, derived):
    z1: atoms ['ru.subject'], derived []
    z2: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    z3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    z6: atoms ['sig.door_open'], derived ['drv.motion.at_rest']
    z7: atoms ['rel.occupies', 'st.curb_zone'], derived []
    z8: atoms ['dev.zone_sign', 'dev.governs', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region'], derived []

  How each is written:
    z1, z3 — class of s: `ru_subject s` and `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    z7 — some curb zone z (quantifier kind `curb_zone`) of kind passenger_loading that s's
      footprint overlaps (`rel_occupies s z`).
    z8 — every zone sign d (kind `zone_sign`) of kind parking_restricted, end not set, governing
      a travel region r (kind `travel_region`) that s overlaps, has its conditions hold for s
      (`prim_conditions_hold d s`); with no such sign the implication holds vacuously (all hours).
    z4 — residue, nothing written.
    z2 — violated where s is at rest (`drv_motion_at_rest`, p.halt_speed_tolerance) and neither
      the expeditious passenger loading (z5/z6) nor an excepted halt of 'stop' holds:
      (a) some other road user o (`not (same o s)`) in s's path ahead (`drv_interaction_in_path_ahead s o`)
          with `rel_surface_gap s o` ≤ p.queue_standstill_gap, or approaching s within
          p.conflict_horizon (`prim_closest_approach_within`) to a closest-approach distance
          (`prim_closest_approach_distance`) below p.conflict_clearance;
      (b) a human_direction device of role police_officer, indication stop, governing a travel
          region s overlaps;
      (c) some travel region c and intersection x with `drv_position_halted_short_of_entrance_mark s c x`
          and c governed by a stop_sign, or by a traffic_signal showing circular_red, red_arrow(any
          direction) or flashing_red; or a railway_signal_or_gate with lights flashing or gate
          lowering/down/raising governing a travel region s overlaps.
    z5/z6 (meets_duty, beside the duty) — a door of s open (`sig_door_open s`, either side) at
      some observation of the current halt: `since atRest (atRest ∧ door)` (now or earlier in the
      halt) or `until atRest (atRest ∧ door)` (now or later in the halt); and the time since s came
      to rest (`sinceRise atRest`) at most p.door_open_passenger_time.

  Choices the text did not dictate: 'red_arrow' is read for every arrow direction (the record
  names the indication without a direction); 'a door ... either side' is the side-free
  `sig_door_open s`. Neither narrows the record, so no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_503

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pDoorOpenPassengerTime : Term := .param "p.door_open_passenger_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vO : Arg := .var "o"
def vZ : Arg := .var "z"
def vR : Arg := .var "r"
def vD : Arg := .var "d"
def vC : Arg := .var "c"
def vX : Arg := .var "x"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- z7: s's footprint overlaps a curb zone of kind passenger_loading. -/
def inLoadingZone : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, vZ] [])
          (.atom "st_curb_zone_kind" [vZ, .lit "passenger_loading"] []))

/-- z8: every parking_restricted zone sign, end not set, governing a travel region s overlaps, has
    its conditions hold for s; none such: effective at all hours. -/
def regulationsEffective : Formula :=
  .forallDevice (.lit "zone_sign") "d"
    (.forallRegion (.lit "travel_region") "r"
      (.implies
        (.and (.atom "rel_occupies" [vS, vR] [])
          (.and (.atom "dev_governs" [vD, vR] [])
            (.and (.atom "dev_zone_sign_kind" [vD, .lit "parking_restricted"] [])
                  (.not (.atom "dev_zone_sign_end" [vD] [])))))
        (.derived "prim_conditions_hold" [vD, vS] [])))

/-- Applicability: z4 (condition): for any purpose or period of time; z7 (condition): in any place marked as a passenger curb loading zone; z8 (condition): during hours when the regulations applicable to such passenger curb loading zone are effective -/
def applicability : Formula := .and inLoadingZone regulationsEffective

/-- s at rest (z2, z6). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- z5/z6: an expeditious loading or unloading of passengers: a door of s open at some observation
    of the current halt, and the halt no longer than p.door_open_passenger_time so far. -/
def doorOpenInHalt : Formula :=
  let w := Formula.and atRest (.atom "sig_door_open" [vS] [])
  .or (.since atRest w) (.until atRest w)

def expeditiousLoading : Formula :=
  .and doorOpenInHalt (.cmp (.sinceRise atRest) .le pDoorOpenPassengerTime)

/-- (a) necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
              (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon])
                    .lt pConflictClearance))))

/-- (b) in compliance with the directions of a police officer. -/
def officerStop : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "rel_occupies" [vS, vR] [])
        (.and (.atom "dev_governs" [vD, vR] [])
          (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
                (.atom "dev_human_direction_indication" [vD, .lit "stop"] [])))))

def redShown : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] [])
               (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])))))

/-- (c) in compliance with an official traffic-control device: at the stopping place of an
    approach governed by a stop sign or a red signal. -/
def haltedForDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, vC, vX]
              [pHaltSpeedTolerance, pStopPointTolerance])
        (.or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vC] []))
             (.existsDevice (.lit "traffic_signal") "d"
               (.and (.atom "dev_governs" [vD, vC] []) redShown)))))

/-- (c) a railway signal or gate active, governing a travel region s overlaps. -/
def railwayActive : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "d"
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "rel_occupies" [vS, vR] [])
        (.and (.atom "dev_governs" [vD, vR] [])
          (.or (.atom "dev_railway_signal_or_gate_lights" [vD, .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "lowering"] [])
              (.or (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "down"] [])
                   (.atom "dev_railway_signal_or_gate_gate" [vD, .lit "raising"] [])))))))

def exceptedHalt : Formula :=
  .or avoidConflict (.or officerStop (.or haltedForDevice railwayActive))

/-- Obligation: z2 (obligation): shall not stop, stand or park; z5 (standard): except for the expeditious; z6 (exception, meets_duty: beside the duty): loading or unloading of passengers -/
def obligation : Formula :=
  .or (.or (.not atRest) exceptedHalt) expeditiousLoading

def rule : Rule :=
  { id := "NRS_484B_503"
    laws := ["NRS-484B-503"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "expeditious (loading or unloading of passengers)"
          concepts := ["drv.motion.at_rest", "sig.door_open"]
          params := ["p.door_open_passenger_time"]
          convention := "A loading or unloading of passengers is expeditious where the halt in which a door is open has lasted no longer than the time a passenger needs to board or alight through a vehicle door with belongings: the time since s came to rest (the latest rise of drv.motion.at_rest) is at most p.door_open_passenger_time. A halt lasting longer, with or without a door open, is no expeditious loading."
          surrogate := false } ]
    residues := ["'for any purpose or period of time' stresses that the prohibition covers every halt whatever its purpose or length; it adds no condition, the expeditious passenger loading being the only purpose excepted."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_503
