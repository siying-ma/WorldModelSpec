/-
  NRS_484B_477_1a — NRS-484B-477-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (exception): 1. Unless otherwise provided by ordinance of the local authority having jurisdiction,
    s2 (subject): a person
    s3 (obligation): shall not: (a) Stop, stand or park
    s4 (subject): a vehicle
    s5 (condition): within an alley
    s6 (condition): in a business district
    s7 (standard): except for the expeditious
    s8 (exception): loading or unloading of goods.

  Elements (span → atoms, derived):
    s2: atoms ['ru.subject'], derived []
    s3: atoms ['dev.governs', 'dev.human_direction', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.occupies', 'rel.surface_gap', 'st.intersection', 'st.travel_region'], derived ['drv.interaction.in_path_ahead', 'drv.motion.at_rest', 'drv.motion.standing', 'drv.position.halted_short_of_entrance_mark']
    s4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s5: atoms ['rel.occupies', 'st.alley'], derived []
    s8: atoms ['sig.door_open'], derived []

  How each span is written:
    s4 — class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s2 — `ru_subject s` in the applicability (the vehicle's halting is what is judged).
    s5 — some alley whose region s's footprint overlaps (`existsRegion alley a (rel_occupies s a)`).
    s6 — `asm.in_business_district` holds.
    s1 — lifts_duty: `asm.local_ordinance_on_alley_halting` negated in the applicability.
    s3 — the prohibited halt is "stop, stand or park": s at rest (drv.motion.at_rest) or standing
         (drv.motion.standing), both with p.halt_speed_tolerance; the duty is met where s does
         neither, or where one of the definition's exceptions of "stop" holds:
         · conflict: some other road user o whose centre approaches s's within p.conflict_horizon
           to a closest-approach centre distance below p.conflict_clearance, or which lies in s's
           path ahead (drv.interaction.in_path_ahead) with a surface gap of at most
           p.queue_standstill_gap;
         · a human_direction device of role police_officer, indication stop, governing a
           travel region s's footprint overlaps;
         · s halted at the stopping place of a carrier c it overlaps into an intersection x
           (drv.position.halted_short_of_entrance_mark, p.halt_speed_tolerance,
           p.stop_point_tolerance), c governed by a stop sign or by a traffic signal head showing
           circular_red, a red arrow (every direction), flashing_red or circular_yellow;
         · a railway signal or gate governing a travel region s overlaps, its lights flashing or
           its gate lowering or down.
    s7/s8 — meets_duty, beside the duty: s at rest with a door open (sig_door_open, either side)
         and not at rest at every observation of the window p.commercial_loading_dwell_time
         behind (the operationalization of "expeditious").
  No choice beyond the record's own was needed: no narrowing is declared.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_477_1a

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pCommercialLoadingDwellTime : Term := .param "p.commercial_loading_dwell_time"
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- s5: s's footprint overlaps an alley. -/
def inAlley : Formula :=
  .existsRegion (.lit "alley") "a" (.atom "rel_occupies" [vS, .var "a"] [])

/-- Applicability: s1 (exception, lifts_duty: negated): 1. Unless otherwise provided by ordinance of the local authority having jurisdiction,; s5 (condition): within an alley; s6 (condition): in a business district -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and inAlley
      (.and (.asm "asm.in_business_district")
        (.not (.asm "asm.local_ordinance_on_alley_halting"))))

/-- s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s3: stop, stand or park — s at rest, or standing. -/
def halted : Formula :=
  .or atRest (.derived "drv_motion_standing" [vS] [pHaltSpeedTolerance])

/-- s7/s8: expeditious loading or unloading of goods — at rest with a door open, not yet at rest
    throughout the dwell window behind. -/
def expeditiousLoading : Formula :=
  .and atRest
    (.and (.atom "sig_door_open" [vS] [])
      (.not (.holdsFor .time pCommercialLoadingDwellTime "s" atRest)))

/-- Stop exception: to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.or
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
            .lt pConflictClearance))
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))))

/-- Stop exception: a police officer's stop direction governing a travel region s overlaps. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "rel_occupies" [vS, .var "r"] [])
        (.and (.atom "dev_governs" [.var "d", .var "r"] [])
          (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])))))

/-- A signal head showing an indication that directs a halt. -/
def signalShowsHalt (d : Arg) : Formula :=
  let shows := fun (i : String) => Formula.atom "dev_traffic_signal_shows" [d, .lit i] []
  .or (shows "circular_red")
    (.or (shows "red_arrow(left)")
      (.or (shows "red_arrow(right)")
        (.or (shows "red_arrow(straight)")
          (.or (shows "red_arrow(u_turn)")
            (.or (shows "flashing_red") (shows "circular_yellow"))))))

/-- Stop exception: halted at the stopping place of a carrier governed by a stop sign or a
    signal head directing a halt. -/
def deviceHalt : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (.atom "rel_occupies" [vS, .var "c"] [])
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                [pHaltSpeedTolerance, pStopPointTolerance])
          (.or
            (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var "c"] []))
            (.existsDevice (.lit "traffic_signal") "e"
              (.and (.atom "dev_governs" [.var "e", .var "c"] []) (signalShowsHalt (.var "e"))))))))

/-- Stop exception: a railway signal or gate directing a halt, governing a travel region s overlaps. -/
def railwayHalt : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "g"
    (.existsRegion (.lit "travel_region") "q"
      (.and (.atom "rel_occupies" [vS, .var "q"] [])
        (.and (.atom "dev_governs" [.var "g", .var "q"] [])
          (.or (.atom "dev_railway_signal_or_gate_lights" [.var "g", .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "lowering"] [])
              (.atom "dev_railway_signal_or_gate_gate" [.var "g", .lit "down"] []))))))

/-- Obligation: s3 (obligation): shall not: (a) Stop, stand or park; s7 (standard): except for the expeditious; s8 (exception, meets_duty: beside the duty): loading or unloading of goods. -/
def obligation : Formula :=
  .or (.not halted)
    (.or expeditiousLoading
      (.or avoidConflict
        (.or policeDirection
          (.or deviceHalt railwayHalt))))

def rule : Rule :=
  { id := "NRS_484B_477_1a"
    laws := ["NRS-484B-477-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.local_ordinance_on_alley_halting", "asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "expeditious (loading or unloading)"
          concepts := ["drv.motion.at_rest", "sig.door_open"]
          params := ["p.commercial_loading_dwell_time"]
          convention := "Urban freight curbside dwell-time convention: a halt for loading or unloading goods is expeditious while s, at rest with a door open, has not been at rest at every observation of the window of length p.commercial_loading_dwell_time behind; a longer halt is no longer expeditious."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_477_1a
