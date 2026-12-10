/-
  NRS_484B_450_1o — NRS-484B-450-1o

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    o1 (subject): 1. A person
    o2 (obligation): shall not stop, stand or park
    o3 (subject): a vehicle
    o4 (exception): except when necessary to avoid conflict with other traffic
    o5 (exception): or in compliance with law
    o6 (exception): or the directions of a police officer
    o7 (exception): or official traffic-control device
    o8 (boilerplate): in any of the following places: (o)
    o9 (condition): At any place where official traffic-control devices prohibit stopping, standing or parking.

  Elements (span → atoms, derived):
    o1: atoms ['ru.subject'], derived []
    o2: atoms ['sig.door_open'], derived ['drv.motion.at_rest', 'drv.motion.standing']
    o3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    o4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    o6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    o7: atoms ['dev.governs', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    o9: atoms ['dev.governs', 'dev.regulatory_sign', 'prim.conditions_hold', 'rel.occupies', 'st.travel_region', 'st.curb_zone'], derived []

  How each span is written:
    o1, o3: the class of `s` — `ru_subject s` and `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    o9: the applicability. `signPlace codes`: some travel region `s` occupies is governed by a
        regulatory sign whose code is one of `codes` and whose conditions hold for `s`
        (`prim_conditions_hold`); `curbPlace kinds`: `s` occupies a curb zone of one of `kinds`.
        The applicability is a no_stopping / no_standing / no_parking sign or a no_stopping /
        no_parking curb zone so applying.
    o2: the duty, read distributively against the device prohibiting each act (the record's
        narrowing). The obligation repeats the record's whole selection of the place for each act
        (rule 3c): stopping = (no_stopping sign or curb zone) and `drv_motion_at_rest`; standing =
        no_standing sign and `drv_motion_standing`; parking = (no_parking sign or curb zone) and at
        rest and not loading, loading being a door of `s` open (`sig_door_open`, any side) at some
        observation within p.commercial_loading_dwell_time ahead (`within`, now included) while the
        time since at rest last rose (`sinceRise`) is at most p.commercial_loading_dwell_time.
    o4 (meets_duty, beside the duty): some road user `o`, not `s`, of the traffic aggregate, either
        in `s`'s path ahead (`drv_interaction_in_path_ahead`) with a body gap (`rel_surface_gap`,
        the distance) at most p.queue_standstill_gap, or approaching `s` within p.conflict_horizon
        (`prim_closest_approach_within`) to a closest-approach centre distance below
        p.conflict_clearance.
    o5 (meets_duty): `requiredBy .halt "s"`.
    o6 (meets_duty): a human direction, role police_officer, indication stop, governing a travel
        region `s` occupies.
    o7 (meets_duty): a stop sign, or a traffic signal showing circular_red, flashing_red or a red
        arrow of any direction, governs a travel region `c` `s` occupies; `c` enters an
        intersection `x` (`st_lane_enters`); `s` does not occupy `x`; and `s`'s body lies within
        p.stop_point_tolerance (`st_region_geometry_distance`) of a stop line or crosswalk recorded
        as marking `c`'s entrance (`st_entrance_of`), or of `x`.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1o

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

/-- Any of the listed formulas. -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

/-- Class of `s`: o1 the subject, o3 ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- o9: a regulatory sign of one of `codes` governs a travel region `s` occupies, its conditions
    holding for `s`. -/
def signPlace (codes : List String) : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "regulatory_sign") "d"
        (.and (.atom "dev_governs" [.var "d", .var "r"] [])
          (.and (anyOf (codes.map fun c => .atom "dev_regulatory_sign_code" [.var "d", .lit c] []))
            (.derived "prim_conditions_hold" [.var "d", vS] [])))))

/-- o9: `s` occupies a curb zone of one of `kinds`. -/
def curbPlace (kinds : List String) : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, .var "z"] [])
      (anyOf (kinds.map fun k => .atom "st_curb_zone_kind" [.var "z", .lit k] [])))

/-- Applicability: o9 (condition): At any place where official traffic-control devices prohibit stopping, standing or parking. -/
def applicability : Formula :=
  .or (signPlace ["no_stopping", "no_standing", "no_parking"])
    (curbPlace ["no_stopping", "no_parking"])

/-- o2: `s` at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- o2: `s` standing (at rest, no door open). -/
def standing : Formula := .derived "drv_motion_standing" [vS] [pHaltSpeedTolerance]

/-- o2: engaged in loading — a door open now or within the dwell ahead, the halt no longer than
    the dwell. -/
def loading : Formula :=
  .and (.within .time pCommercialLoadingDwellTime "s" (.atom "sig_door_open" [vS] []))
    (.cmp (.sinceRise atRest) .le pCommercialLoadingDwellTime)

/-- o2: parking — at rest and not engaged in loading. -/
def parking : Formula := .and atRest (.not loading)

/-- o2 read against the device prohibiting each act. -/
def stopsThere : Formula :=
  .and (.or (signPlace ["no_stopping"]) (curbPlace ["no_stopping"])) atRest
def standsThere : Formula := .and (signPlace ["no_standing"]) standing
def parksThere : Formula :=
  .and (.or (signPlace ["no_parking"]) (curbPlace ["no_parking"])) parking

/-- o2: the duty. -/
def duty : Formula := .not (.or stopsThere (.or standsThere parksThere))

/-- o4: a halt to avoid conflict with other traffic. -/
def excConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.and (.atom "ru_aggregate" [.var "o", .lit "DEF-NRS-484A-285::traffic"] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
            (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- o5: a halt some rule of the library requires of `s`. -/
def excLaw : Formula := .requiredBy .halt "s"

/-- o6: a police officer's direction to stop governing a travel region `s` occupies. -/
def excPolice : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
      (.existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_governs" [.var "h", .var "r"] [])
          (.and (.atom "dev_human_direction_role" [.var "h", .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])))))

/-- o7: a device directing a halt governs carrier `c`. -/
def haltDevice : Formula :=
  .or (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var "c"] []))
    (.existsDevice (.lit "traffic_signal") "g"
      (.and (.atom "dev_governs" [.var "g", .var "c"] [])
        (anyOf (["circular_red", "flashing_red", "red_arrow(left)", "red_arrow(right)",
                 "red_arrow(straight)", "red_arrow(u_turn)"].map fun i =>
          .atom "dev_traffic_signal_shows" [.var "g", .lit i] []))))

/-- o7: a mark of kind `k` recorded as marking `c`'s entrance, within the stop-point tolerance of `s`. -/
def nearMark (k : String) : Formula :=
  .existsRegion (.lit k) "l"
    (.and (.atom "st_entrance_of" [.var "l", .var "c"] [])
      (.cmp (.measure "st_region_geometry_distance" [vS, .var "l"]) .le pStopPointTolerance))

/-- o7: a halt at the place a stop sign or a red signal directs. -/
def excDevice : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and haltDevice
        (.existsRegion (.lit "intersection") "x"
          (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
            (.and (.not (.atom "rel_occupies" [vS, .var "x"] []))
              (.or (nearMark "stop_line")
                (.or (nearMark "crosswalk")
                  (.cmp (.measure "st_region_geometry_distance" [vS, .var "x"]) .le pStopPointTolerance))))))))

/-- Obligation: o2 (obligation): shall not stop, stand or park; o4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; o5 (exception, meets_duty: beside the duty): or in compliance with law; o6 (exception, meets_duty: beside the duty): or the directions of a police officer; o7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or duty (.or excConflict (.or excLaw (.or excPolice excDevice)))

def rule : Rule :=
  { id := "NRS_484B_450_1o"
    laws := ["NRS-484B-450-1o"]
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

end TrafficSpec.Rules.NRS_484B_450_1o
