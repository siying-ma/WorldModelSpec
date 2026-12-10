/-
  NRS_484B_500 — NRS-484B-500

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (condition): When official traffic-control devices are erected at hazardous or congested places,
    g2 (subject): a person
    g3 (obligation): shall not stop, stand or park
    g4 (subject): a vehicle
    g5 (condition): in any such designated place.

  Elements (span → atoms, derived):
    g1: atoms ['dev.zone_sign', 'dev.governs', 'prim.conditions_hold'], derived []
    g2: atoms ['ru.subject'], derived []
    g3: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    g4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g5: atoms ['rel.occupies', 'st.travel_region'], derived []

  How each span is written:
    g4: the class of `s` is `ru_aggregate s DEF-NRS-484A-320::vehicle`.
    g2: `ru_subject s`, conjoined into the applicability (the person read through the vehicle s).
    g1 + g5: some travel region r that s occupies (`rel_occupies s r`) is governed (`dev_governs z r`)
      by a zone sign z (device quantifier of kind `zone_sign`) of kind `hazardous_place`, not an end
      sign (`not dev_zone_sign_end z`), whose conditions hold for s (`prim_conditions_hold z s`).
    g3: the obligation is `not at_rest(s)` or one of the halt exceptions of DEF-NRS-484A-260:
      - conflict with other traffic: some road user o other than s (`not same o s`), whatever its
        lane, either in s's path ahead (`drv_interaction_in_path_ahead s o`) with body gap
        (`rel_surface_gap s o`, the distance read) at most p.queue_standstill_gap, or approaching s
        (`prim_closest_approach_within s o` over p.conflict_horizon) to a centre distance at closest
        approach (`prim_closest_approach_distance`) below p.conflict_clearance;
      - a police officer's direction: some travel region q s occupies is governed by a
        `human_direction` device of role police_officer and indication stop;
      - an official traffic-control device: some travel region c s occupies enters an intersection x
        (`st_lane_enters c x`), s off x (`not rel_occupies s x`), c governed by a stop sign or by a
        traffic signal head showing circular_red, flashing_red or red_arrow (any direction), and s's
        body within p.stop_point_tolerance (`st_region_geometry_distance`) of a stop line or a
        crosswalk marking c's entrance (`st_entrance_of`) or of x.
    No choice beyond the record's own readings was made: the red_arrow indication is tested in
    every direction the enumeration has, as the record names it without one.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_500

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables. -/
def vR : Arg := .var "r"
def vZ : Arg := .var "z"
def vO : Arg := .var "o"
def vQ : Arg := .var "q"
def vH : Arg := .var "h"
def vC : Arg := .var "c"
def vX : Arg := .var "x"
def vD : Arg := .var "d"
def vG : Arg := .var "g"
def vL : Arg := .var "l"
def vW : Arg := .var "w"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- g1: zone sign z, of kind hazardous_place, a beginning sign whose conditions hold for s,
    governs region r. -/
def hazardSignGoverns : Formula :=
  .and (.atom "dev_governs" [vZ, vR] [])
    (.and (.atom "dev_zone_sign_kind" [vZ, .lit "hazardous_place"] [])
      (.and (.not (.atom "dev_zone_sign_end" [vZ] []))
        (.derived "prim_conditions_hold" [vZ, vS] [])))

/-- Applicability: g2 (subject) and g1 + g5 (condition): s occupies a travel region a hazardous_place
    zone sign governs. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "travel_region") "r"
      (.and (.atom "rel_occupies" [vS, vR] [])
        (.existsDevice (.lit "zone_sign") "z" hazardSignGoverns)))

/-- g3: the halt. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- g3 exception: necessary to avoid conflict with other traffic. -/
def trafficConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same vO vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
          (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon]) .lt
            pConflictClearance))))

/-- g3 exception: in compliance with the directions of a police officer. -/
def policeDirection : Formula :=
  .existsRegion (.lit "travel_region") "q"
    (.and (.atom "rel_occupies" [vS, vQ] [])
      (.existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_governs" [vH, vQ] [])
          (.and (.atom "dev_human_direction_role" [vH, .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [vH, .lit "stop"] [])))))

/-- A traffic signal head g showing a red indication. -/
def signalShowsRed : Formula :=
  .or (.atom "dev_traffic_signal_shows" [vG, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [vG, .lit "flashing_red"] [])
      (.or (.atom "dev_traffic_signal_shows" [vG, .lit "red_arrow(left)"] [])
        (.or (.atom "dev_traffic_signal_shows" [vG, .lit "red_arrow(right)"] [])
          (.or (.atom "dev_traffic_signal_shows" [vG, .lit "red_arrow(straight)"] [])
            (.atom "dev_traffic_signal_shows" [vG, .lit "red_arrow(u_turn)"] [])))))

/-- A stop sign or a red signal head governs carrier c. -/
def deviceDirectsHalt : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vC] []))
    (.existsDevice (.lit "traffic_signal") "g"
      (.and (.atom "dev_governs" [vG, vC] []) signalShowsRed))

/-- s's body within the stop-point tolerance of a stop line or crosswalk marking c's entrance, or of
    the intersection x. -/
def atStopPoint : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "l"
      (.and (.atom "st_entrance_of" [vL, vC] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, vL]) .le pStopPointTolerance)))
    (.or
      (.existsRegion (.lit "crosswalk") "w"
        (.and (.atom "st_entrance_of" [vW, vC] [])
          (.cmp (.measure "st_region_geometry_distance" [vS, vW]) .le pStopPointTolerance)))
      (.cmp (.measure "st_region_geometry_distance" [vS, vX]) .le pStopPointTolerance))

/-- g3 exception: in compliance with an official traffic-control device. -/
def deviceHalt : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, vC] [])
      (.existsRegion (.lit "intersection") "x"
        (.and (.atom "st_lane_enters" [vC, vX] [])
          (.and (.not (.atom "rel_occupies" [vS, vX] []))
            (.and deviceDirectsHalt atStopPoint)))))

/-- Obligation: g3 (obligation): shall not stop, stand or park — except where a halt exception of
    DEF-NRS-484A-260 holds. -/
def obligation : Formula :=
  .or (.not atRest) (.or trafficConflict (.or policeDirection deviceHalt))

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
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_500
