/-
  NRS_484B_503 — NRS-484B-503

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (subject): A person
    d2 (obligation): shall not stop, stand or park
    d3 (subject): a vehicle
    d4 (condition): for any purpose or period of time
    d5 (standard): except for the expeditious
    d6 (exception): loading or unloading of passengers
    d7 (condition): in any place marked as a passenger curb loading zone
    d8 (condition): during hours when the regulations applicable to such passenger curb loading zone are effective.

  Elements (span → atoms, derived):
    d1: atoms ['ru.subject'], derived []
    d2: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.travel_region', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    d3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d6: atoms ['sig.door_open'], derived ['drv.motion.at_rest']
    d7: atoms ['rel.occupies', 'st.curb_zone'], derived []

  How each is written:
    d3  class of s: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    d1  applicability: `ru_subject s` (s is the road user judged).
    d7  applicability: some curb zone z (quantifier kind `curb_zone`) with
        `st_curb_zone_kind z passenger_loading` and `rel_occupies s z`.
    d8  applicability: the declared assumption `asm.passenger_loading_zone_hours_in_effect`.
    d4  residue (the record's): no formula.
    d2  obligation: violated where `drv_motion_at_rest s (p.halt_speed_tolerance)` holds and neither
        the passenger exception nor a halt exception of DEF-NRS-484A-260 holds; so the obligation is
        `¬ at_rest ∨ loading ∨ conflict ∨ police ∨ device`.
        conflict: some other road user o (¬ same s o) with `drv_interaction_in_path_ahead s o` and
          `rel_surface_gap s o ≤ p.queue_standstill_gap`, or with
          `prim_closest_approach_within s o (p.conflict_horizon)` and
          `prim_closest_approach_distance s o (p.conflict_horizon) < p.conflict_clearance`.
        police: some `human_direction` device d, role police_officer, indication stop, governing
          (`dev_governs`) a `travel_region` r s occupies.
        device: some `travel_region` c s occupies, and some `intersection` x c enters
          (`st_lane_enters c x`), s not occupying x, s's body within p.stop_point_tolerance
          (`st_region_geometry_distance`) of x, or of a `stop_line` or `crosswalk` marking c
          (`st_entrance_of`), and a `stop_sign` governing c or a `traffic_signal` governing c showing
          circular_red, red_arrow(any direction) or flashing_red.
    d5/d6 obligation (meets_duty, beside the duty): a door of s open now or within
        p.door_open_passenger_time ahead (`within .time … (sig_door_open s)`), and the time since
        `drv_motion_at_rest` last rose (`sinceRise`) at most p.door_open_passenger_time.

  Choices: the record's `red_arrow` is written as the four directed spellings red_arrow(left|right|
  straight|u_turn), one leaf of one enumeration. The carrier c is ranged over `travel_region` as the
  record names it; no lane/roadway guard (st.lane_enters' approach-carrier rule) is written, since the
  node claims no `st.lane` atom to state it.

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

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- d7: s's footprint overlaps a passenger_loading curb zone. -/
def inPassengerZone : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "st_curb_zone_kind" [.var "z", .lit "passenger_loading"] [])
          (.atom "rel_occupies" [vS, .var "z"] []))

/-- Applicability: d1, d7, d8. -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.and (.asm "asm.passenger_loading_zone_hours_in_effect") inPassengerZone)

/-- d2: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- d5/d6: expeditious loading or unloading of passengers. -/
def loading : Formula :=
  .and (.within .time pDoorOpenPassengerTime "s" (.atom "sig_door_open" [vS] []))
       (.cmp (.sinceRise atRest) .le pDoorOpenPassengerTime)

/-- d2 (DEF-NRS-484A-260): necessary to avoid conflict with other traffic. -/
def conflict : Formula :=
  .existsUser "o"
    (.and (.not (.same vS (.var "o")))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
              (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
                .lt pConflictClearance))))

/-- d2 (DEF-NRS-484A-260): the directions of a police officer. -/
def police : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "rel_occupies" [vS, .var "r"] [])
                (.atom "dev_governs" [.var "d", .var "r"] [])))))

def near (r : String) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, .var r]) .le pStopPointTolerance

def shows (k : String) : Formula := .atom "dev_traffic_signal_shows" [.var "g", .lit k] []

/-- d2 (DEF-NRS-484A-260): an official traffic-control device requiring the halt. -/
def device : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (.atom "rel_occupies" [vS, .var "c"] [])
      (.and
        (.existsRegion (.lit "intersection") "x"
          (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
            (.and (.not (.atom "rel_occupies" [vS, .var "x"] []))
              (.or (near "x")
                (.or
                  (.existsRegion (.lit "stop_line") "l"
                    (.and (.atom "st_entrance_of" [.var "l", .var "c"] []) (near "l")))
                  (.existsRegion (.lit "crosswalk") "w"
                    (.and (.atom "st_entrance_of" [.var "w", .var "c"] []) (near "w"))))))))
        (.or
          (.existsDevice (.lit "stop_sign") "ss" (.atom "dev_governs" [.var "ss", .var "c"] []))
          (.existsDevice (.lit "traffic_signal") "g"
            (.and (.atom "dev_governs" [.var "g", .var "c"] [])
              (.or (shows "circular_red")
                (.or (shows "flashing_red")
                  (.or (shows "red_arrow(left)")
                    (.or (shows "red_arrow(right)")
                      (.or (shows "red_arrow(straight)") (shows "red_arrow(u_turn)")))))))))))

/-- Obligation: d2 (obligation): shall not stop, stand or park; d5 (standard): except for the expeditious; d6 (exception, meets_duty: beside the duty): loading or unloading of passengers -/
def obligation : Formula :=
  .or (.not atRest) (.or loading (.or conflict (.or police device)))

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
    operationalizations :=
      [ { standard := "expeditious"
          concepts := ["drv.motion.at_rest", "sig.door_open"]
          params := ["p.door_open_passenger_time"]
          convention := "passenger boarding and alighting time: a halt longer than the time a passenger needs to board or alight through a door with belongings (the catalogue convention of p.door_open_passenger_time) is no longer expeditious"
          surrogate := false } ]
    residues := ["The words stress that every halt is forbidden whatever its purpose or length; the duty is the same with or without them."]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_503
