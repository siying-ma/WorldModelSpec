/-
  NRS_484B_477_1a — NRS-484B-477-1a

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    c1 (exception): 1. Unless otherwise provided by ordinance of the local authority having jurisdiction,
    c2 (subject): a person
    c3 (obligation): shall not: (a) Stop, stand or park
    c4 (subject): a vehicle
    c5 (condition): within an alley
    c6 (condition): in a business district
    c7 (standard): except for the expeditious
    c8 (exception): loading or unloading of goods.

  Elements (span → atoms, derived):
    c2: atoms ['ru.subject'], derived []
    c3: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    c4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c5: atoms ['rel.occupies', 'st.alley'], derived []
    c8: atoms ['sig.door_open'], derived ['drv.motion.at_rest']

  How each span is written:
    c4: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    c2: `ru_subject s` in the applicability.
    c5: some region of kind `alley` that `s` occupies (`rel_occupies`), in the applicability.
    c6: `asm.in_business_district`, in the applicability.
    c1 (lifts_duty): `not asm.local_alley_ordinance`, in the applicability.
    c3: the prohibited halt is `drv.motion.at_rest s` (p.halt_speed_tolerance); the obligation is
        "not at rest, or loading expeditiously, or one of the halt exceptions of DEF-NRS-484A-260".
        The exceptions, as the record states them:
        - conflict with other traffic: some other road user `o` (not `s`) either in `s`'s path ahead
          (`drv.interaction.in_path_ahead s o`) with `rel_surface_gap s o` at most
          p.queue_standstill_gap, or whose centre approaches `s`'s within p.conflict_horizon
          (`prim_closest_approach_within`) to a closest-approach distance below
          p.conflict_clearance (`prim_closest_approach_distance`);
        - a police officer's stop direction: a `human_direction` device with role police_officer and
          indication stop that governs (`dev_governs`) a `travel_region` `s` occupies;
        - an official traffic-control device: a `stop_sign`, or a `traffic_signal` showing
          circular_red, a red_arrow (any of its four directions, one leaf) or flashing_red, that
          governs a `travel_region` carrier `c` `s` occupies which enters (`st_lane_enters`) an
          `intersection` `x` that `s` does not occupy, with `s`'s body within
          p.stop_point_tolerance (`st_region_geometry_distance`) of a `stop_line` or a `crosswalk`
          marking `c` (`st_entrance_of`), or of `x` itself.
    c7/c8 (meets_duty, beside the duty): a door of `s` open (`sig_door_open`) now or within
        p.commercial_loading_dwell_time ahead (`within .time`, which includes the judged
        observation), and the time since `drv.motion.at_rest` last rose (`sinceRise`) at most
        p.commercial_loading_dwell_time.

  Choices the record did not dictate: none beyond the form. The carrier of the device exception
  ranges over `travel_region` as the record names it; no lane-first guard is written (the record
  claims no `st.lane`), so every occupied carrier that enters the intersection may carry the
  exception.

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

/-- Applicability: c1 (exception, lifts_duty: negated): 1. Unless otherwise provided by ordinance of the local authority having jurisdiction,; c5 (condition): within an alley; c6 (condition): in a business district -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.existsRegion (.lit "alley") "a" (.atom "rel_occupies" [vS, .var "a"] []))
      (.and (.asm "asm.in_business_district")
        (.not (.asm "asm.local_alley_ordinance"))))

/-- `s` at rest (DEF-NRS-484A-255 / -260 halt). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- c7/c8: expeditious loading or unloading — a door open now or within the dwell ahead, the halt
    no longer than the dwell. -/
def loading : Formula :=
  .and (.within .time pCommercialLoadingDwellTime "s" (.atom "sig_door_open" [vS] []))
    (.cmp (.sinceRise atRest) .le pCommercialLoadingDwellTime)

/-- c3, DEF-NRS-484A-260 "except when necessary to avoid conflict with other traffic". -/
def conflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
            .lt pConflictClearance))))

/-- c3, DEF-NRS-484A-260 "in compliance with the directions of a police officer". -/
def policeStop : Formula :=
  .existsDevice (.lit "human_direction") "h"
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "rel_occupies" [vS, .var "r"] [])
        (.and (.atom "dev_governs" [.var "h", .var "r"] [])
          (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])))))

/-- `s` within the stop-point tolerance of a mark of carrier `c`'s entrance, or of intersection `x`. -/
def nearMark : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [.var "l", .var "c"] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "l"]) .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "w"
        (.and (.atom "st_entrance_of" [.var "w", .var "c"] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, .var "w"]) .le pStopPointTolerance)))
      (.cmp (.measure "st_region_geometry_distance" [vS, .var "x"]) .le pStopPointTolerance))

/-- A signal head showing a red indication. -/
def redShown (e : String) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [.var e, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [.var e, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [.var e, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [.var e, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var e, .lit "red_arrow(u_turn)"] [])
            (.atom "dev_traffic_signal_shows" [.var e, .lit "flashing_red"] [])))))

/-- c3, DEF-NRS-484A-260 "or official traffic-control device": a carrier `c` that `s` occupies,
    governed by a stop sign or by a signal head showing red, entering an intersection `x` that `s`
    does not occupy, `s` at the mark of that entrance. (The device is quantified inside the carrier:
    the same condition as a device governing a carrier, the carrier's condition written once.) -/
def deviceStop : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and
        (.or
          (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var "c"] []))
          (.existsDevice (.lit "traffic_signal") "e"
            (.and (redShown "e") (.atom "dev_governs" [.var "e", .var "c"] []))))
        (.existsRegion (.lit "intersection") "x"
          (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
            (.and (.not (.atom "rel_occupies" [vS, .var "x"] []))
              nearMark)))))

/-- Obligation: c3 (obligation): shall not: (a) Stop, stand or park; c7 (standard): except for the expeditious; c8 (exception, meets_duty: beside the duty): loading or unloading of goods. -/
def obligation : Formula :=
  .or (.not atRest)
    (.or loading
      (.or conflict
        (.or policeStop deviceStop)))

def rule : Rule :=
  { id := "NRS_484B_477_1a"
    laws := ["NRS-484B-477-1a"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.local_alley_ordinance", "asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "expeditious"
          concepts := ["drv.motion.at_rest", "sig.door_open"]
          params := ["p.commercial_loading_dwell_time"]
          convention := "urban curbside delivery dwell: a halt with a door open lasting longer than the upper end of observed delivery dwell times is no longer expeditious loading or unloading (the catalogue convention of p.commercial_loading_dwell_time)"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_477_1a
