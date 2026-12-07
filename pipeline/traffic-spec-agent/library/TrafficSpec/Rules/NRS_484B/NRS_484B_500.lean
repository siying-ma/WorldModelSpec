/-
  NRS_484B_500 — NRS-484B-500

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    y1 (trigger): When official traffic-control devices are erected at hazardous or congested places
    y2 (subject): a person
    y3 (obligation): shall not stop, stand or park
    y4 (subject): a vehicle
    y5 (condition): in any such designated place

  Elements (span → atoms, derived):
    y1: atoms ['dev.zone_sign', 'dev.governs', 'st.travel_region'], derived []
    y2: atoms ['ru.subject'], derived []
    y3: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    y4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    y5: atoms ['rel.occupies', 'st.travel_region', 'dev.governs', 'dev.zone_sign'], derived []

  How each span is written:
    y4: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    y2: `ru_subject s` in the applicability (agency reading, the plan's).
    y1 + y5: one selection, bound once in the applicability: some travel region `r` the footprint
        of `s` overlaps (`rel_occupies`), governed (`dev_governs`) by some zone sign `z` of kind
        `hazardous_place` whose end attribute is not set.
    y3: `s` not at rest (`drv_motion_at_rest`, p.halt_speed_tolerance), or one of the excepted
        halts the definition of "stop" carries:
        (a) some road user `o` other than `s` in `s`'s path ahead (`drv_interaction_in_path_ahead`)
            with body gap (`rel_surface_gap`, the distance read) at most p.queue_standstill_gap, or
            approaching `s` within p.conflict_horizon (`prim_closest_approach_within`) to a
            closest-approach centre distance below p.conflict_clearance
            (`prim_closest_approach_distance`);
        (b) a human direction of role `police_officer`, indication `stop`, governing a travel
            region `s` overlaps;
        (c) `s` halted at the stopping place of its approach through a travel region `c` into an
            intersection `x` (`drv_position_halted_short_of_entrance_mark`, p.halt_speed_tolerance,
            p.stop_point_tolerance), `c` governed by a stop sign or by a traffic signal showing
            circular_red, red_arrow (each of its four directions, so any red arrow) or
            flashing_red; or a railway signal or gate with lights flashing or gate lowering, down
            or raising governing a travel region `s` overlaps.
    Choices: the carrier `c` is quantified over the record's `st.travel_region` kind (the concept
    itself fixes that it is a carrier entering `x`); "red_arrow" is written as the disjunction of
    its four direction spellings, which is the whole of what the record names.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_500

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- y1 + y5: `s` overlaps a travel region governed by a hazardous_place zone sign, end not set. -/
def inDesignatedPlace : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "zone_sign") "z"
        (.and (.atom "dev_governs" [.var "z", .var "r"] [])
          (.and (.atom "dev_zone_sign_kind" [.var "z", .lit "hazardous_place"] [])
                (.not (.atom "dev_zone_sign_end" [.var "z"] []))))))

/-- Applicability: y1 (trigger); y2 (subject); y5 (condition). -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] []) inDesignatedPlace

/-- y3: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Exception (a): a halt necessary to avoid conflict with other traffic. -/
def avoidsConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
              (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
                .lt pConflictClearance))))

/-- Exception (b): in compliance with the directions of a police officer. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "q"
          (.and (.atom "rel_occupies" [vS, .var "q"] [])
                (.atom "dev_governs" [.var "h", .var "q"] [])))))

/-- A traffic signal head `g` displaying a red indication that requires a halt. -/
def showsRed (g : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [g, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [g, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(straight)"] [])
               (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(u_turn)"] [])))))

/-- Exception (c), intersection devices: halted at the stopping place of the approach through a
    carrier governed by a stop sign or a red signal. -/
def haltedForIntersectionDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
              [pHaltSpeedTolerance, pStopPointTolerance])
        (.or (.existsDevice (.lit "stop_sign") "k" (.atom "dev_governs" [.var "k", .var "c"] []))
             (.existsDevice (.lit "traffic_signal") "g"
               (.and (.atom "dev_governs" [.var "g", .var "c"] []) (showsRed (.var "g")))))))

/-- Exception (c), level crossing: an active railway signal or gate governs a region s overlaps. -/
def railwayActive : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "w"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "w", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "w", .lit "lowering"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "w", .lit "down"] [])
               (.atom "dev_railway_signal_or_gate_gate" [.var "w", .lit "raising"] []))))
      (.existsRegion (.lit "travel_region") "v"
        (.and (.atom "rel_occupies" [vS, .var "v"] [])
              (.atom "dev_governs" [.var "w", .var "v"] []))))

/-- Obligation: y3 (obligation): shall not stop, stand or park — save an excepted halt. -/
def obligation : Formula :=
  .or (.not atRest)
    (.or avoidsConflict
      (.or officerDirects
        (.or haltedForIntersectionDevice railwayActive)))

def rule : Rule :=
  { id := "NRS_484B_500"
    laws := ["NRS-484B-500"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking, .deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_500
