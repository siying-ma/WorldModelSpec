/-
  NRS_484B_503 — NRS-484B-503

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): A person
    s2 (obligation): shall not stop, stand or park
    s3 (subject): a vehicle
    s4 (condition): for any purpose or period of time
    s5 (exception): except for the expeditious loading or unloading of passengers
    s6 (condition): in any place marked as a passenger curb loading zone
    s7 (condition): during hours when the regulations applicable to such passenger curb loading zone are effective

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms ['prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['sig.door_open', 'kin.time'], derived ['drv.motion.at_rest']
    s6: atoms ['rel.occupies', 'st.curb_zone'], derived []

  How each span is written:
    s1: `ru_subject s` in the applicability: the duty judges the vehicle the person halts.
    s3: the class of `s` is `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    s6: some region of kind `curb_zone` whose kind is `passenger_loading` and which s's footprint
        overlaps (`rel_occupies`).
    s7: the declared assumption `asm.passenger_loading_zone_hours_in_effect`.
    s4: the node's residue; nothing written.
    s2: the duty is `not drv_motion_at_rest(s, p.halt_speed_tolerance)`, or one of the definition's
        exceptions to 'stop':
        conflict — some road user o other than s, of any class, either in s's path ahead
        (`drv_interaction_in_path_ahead s o`) with the surface gap (distance, no component) at most
        p.queue_standstill_gap, or approaching s within p.conflict_horizon
        (`prim_closest_approach_within`) to a closest-approach centre distance below
        p.conflict_clearance (`prim_closest_approach_distance`);
        directions — a device of kind human_direction (role police_officer, indication stop),
        stop_sign, or traffic_signal showing circular_red, red_arrow(any direction) or flashing_red,
        that governs (`dev_governs`) a region of kind `travel_region` s's footprint overlaps.
    s5 (meets_duty, beside the duty): s at rest with a door open (`sig_door_open s`, either side)
        and the time since at-rest last rose (`sinceRise`, read on the observation instants,
        kin.time) at most p.door_open_passenger_time.

  Choices: `red_arrow` is written for each of its four directions (the record names the
  indication without a direction); this states the record's words, not a narrower reading.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_503

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vO : Arg := .var "o"
def vZ : Arg := .var "z"
def vD : Arg := .var "d"
def vR : Arg := .var "r"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pDoorOpenPassengerTime : Term := .param "p.door_open_passenger_time"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s6: s's footprint is on a curb zone of kind passenger_loading. -/
def onPassengerZone : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, vZ] [])
      (.atom "st_curb_zone_kind" [vZ, .lit "passenger_loading"] []))

/-- Applicability: s1 (subject); s6 (condition); s7 (condition, the declared assumption). -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and onPassengerZone (.asm "asm.passenger_loading_zone_hours_in_effect"))

/-- s2: s at rest (any halting, even momentarily). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s5: expeditious loading or unloading of passengers. -/
def loadingPassengers : Formula :=
  .and atRest
    (.and (.atom "sig_door_open" [vS] [])
      (.cmp (.sinceRise atRest) .le pDoorOpenPassengerTime))

/-- s2, exception of 'stop': necessary to avoid conflict with other traffic. -/
def avoidingConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
          (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt
            pConflictClearance))))

/-- The device `d` governs a travel region s's footprint overlaps. -/
def governsOccupied : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "dev_governs" [vD, vR] []) (.atom "rel_occupies" [vS, vR] []))

/-- s2, exception of 'stop': in compliance with the directions of a police officer or an official
    traffic-control device. -/
def complyingWithDirections : Formula :=
  .or
    (.existsDevice (.lit "human_direction") "d"
      (.and (.atom "dev_human_direction_role" [vD, .lit "police_officer"] [])
        (.and (.atom "dev_human_direction_indication" [vD, .lit "stop"] []) governsOccupied)))
    (.or
      (.existsDevice (.lit "stop_sign") "d" governsOccupied)
      (.existsDevice (.lit "traffic_signal") "d"
        (.and
          (.or (.atom "dev_traffic_signal_shows" [vD, .lit "circular_red"] [])
            (.or (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] [])
              (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(left)"] [])
                (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(right)"] [])
                  (.or (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(straight)"] [])
                    (.atom "dev_traffic_signal_shows" [vD, .lit "red_arrow(u_turn)"] []))))))
          governsOccupied)))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s5 (exception, meets_duty: beside the duty): except for the expeditious loading or unloading of passengers -/
def obligation : Formula :=
  .or (.not atRest)
    (.or loadingPassengers
      (.or avoidingConflict complyingWithDirections))

def rule : Rule :=
  { id := "NRS_484B_503"
    laws := ["NRS-484B-503"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.passenger_loading_zone_hours_in_effect"]
    intentions := []
    facts := []
    operationalizations := []
    residues := ["the prohibition reaches every halt in the zone whatever its purpose or length; the words admit no purpose or duration exception beyond the one s5 states, so the duty is the same whether or not they are read"]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_503
