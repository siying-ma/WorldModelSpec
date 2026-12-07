/-
  NRS_484B_477_1b — NRS-484B-477-1b

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (exception): 1. Unless otherwise provided by ordinance of the local authority having jurisdiction
    t2 (subject): a person
    t3 (obligation): shall not: (b) Stop, stand or park
    t4 (subject): a vehicle
    t5 (condition): in any other
    t6 (condition): alley
    t7 (condition): in such a manner, or under such conditions as to leave available less than 10 feet of the width of the alley
    t8 (condition): for the free movement of vehicular traffic

  Elements (span → atoms, derived):
    t2: atoms ['ru.subject'], derived []
    t3: atoms ['rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    t4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t6: atoms ['rel.occupies', 'st.alley'], derived []
    t7: atoms ['st.road_edge', 'st.region_geometry', 'prim.region_lateral_offset', 'rel.surface_gap', 'rel.longitudinal_overlap', 'rel.bearing'], derived []
    t8: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.motion.at_rest']

  Literals the text states (each written through its Units constructor):
    t7: 10 ft — 10 feet

  How each span is written:
    t4 — the class of `s`: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    t2 — `ru_subject s` in the applicability (agency reading: the record's own narrowing).
    t1 — lifts_duty: `¬ asm.local_ordinance_on_alley_halting` in the applicability.
    t5 — `¬ asm.in_business_district` in the applicability.
    t6 — some region of kind `alley` that `s`'s footprint overlaps (`rel_occupies`).
    t7/t8 — the width left available is the larger side's room, and the room on a side is the
      least of its bounds, so "the width left is less than 10 feet" is written as: on the left AND
      on the right some bound is below 10 feet. A bound on a side is
        · a road edge (`st.road_edge`) lying on that side (sign of `prim_region_lateral_offset`
          of the edge from `s`: positive left, negative right) whose ground distance from `s`'s
          body (`st_region_geometry_distance`, the accessor of `st.region_geometry`) is below
          10 feet; or
        · a road user other than `s`, a member of traffic (`ru_aggregate … "DEF-NRS-484A-285::traffic"`),
          at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`), abreast of `s`
          (`rel_longitudinal_overlap s o > 0`), on that side (`rel_bearing s o left|right`, the sign
          of the bearing's lateral component), with the lateral component of `rel_surface_gap`
          below 10 feet.
      A side with no such bound is unbounded (≥ 10 feet), so the existential is false there. The
      literal 10 feet is `Units.feet 10`. Being the least bound below 10 feet is equivalent to
      some bound below 10 feet, so the nearest edge need not be singled out.
    t3 — the obligation: `s` is not at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`), or an
      excepted halt holds (DEF-NRS-484A-260 'stop', carried on the whole compound by the record):
        (a) conflict with other traffic: some road user o ≠ s with `drv_interaction_in_path_ahead s o`
            and `rel_surface_gap s o` (the distance, no component) at most `p.queue_standstill_gap`;
            or `prim_closest_approach_within s o p.conflict_horizon` with
            `prim_closest_approach_distance s o p.conflict_horizon` below `p.conflict_clearance`;
        (b) a `human_direction` device of role `police_officer` and indication `stop` that governs
            (`dev_governs`) a `travel_region` `s` overlaps (`rel_occupies`);
        (c) `s` halted at the stopping place of its approach through a `travel_region` c into an
            `intersection` x (`drv_position_halted_short_of_entrance_mark`, `p.halt_speed_tolerance`,
            `p.stop_point_tolerance`) where c is governed by a `stop_sign` or by a `traffic_signal`
            showing circular_red, red_arrow(any direction) or flashing_red; or a
            `railway_signal_or_gate` whose lights are flashing or whose gate is lowering, down or
            raising governs a `travel_region` `s` overlaps.
      `red_arrow` is written for every direction the enumeration has, as the record names it
      without a direction.

  No choice beyond the record's was made; `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_477_1b

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- t7: the literal 10 feet. -/
def tenFeet : Term := .lit (Units.feet 10) .metre

def aggVehicle : String := "DEF-NRS-484A-320::vehicle"
def aggTraffic : String := "DEF-NRS-484A-285::traffic"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit aggVehicle] []

/-- A road user `u` at rest (drv.motion.at_rest). -/
def atRest (u : Arg) : Formula := .derived "drv_motion_at_rest" [u] [pHaltSpeedTolerance]

/-- t7: a road edge on the side `side` ("left" / "right") of `s` within 10 feet of its body. -/
def edgeBound (side : String) (e : String) : Formula :=
  let off : Term := .quantity "prim_region_lateral_offset" [vS, .var e] []
  let onSide : Formula := if side == "left" then .cmp off .gt zeroMetres else .cmp off .lt zeroMetres
  .existsRegion (.lit "road_edge") e
    (.and onSide (.cmp (.measure "st_region_geometry_distance" [vS, .var e]) .lt tenFeet))

/-- t7/t8: a member of traffic other than `s`, at rest, abreast of `s` on the side `side`, with a
    lateral gap between the bodies below 10 feet. -/
def trafficBound (side : String) (o : String) : Formula :=
  .existsUser o
    (.and (.not (.same (.var o) vS))
    (.and (.atom "ru_aggregate" [.var o, .lit aggTraffic] [])
    (.and (atRest (.var o))
    (.and (.cmp (.measure "rel_longitudinal_overlap" [vS, .var o]) .gt zeroMetres)
    (.and (.atom "rel_bearing" [vS, .var o, .lit side] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var o, .lit "lateral"]) .lt tenFeet))))))

/-- t7: the room on a side is below 10 feet. -/
def sideNarrow (side : String) (e o : String) : Formula :=
  .or (edgeBound side e) (trafficBound side o)

/-- Applicability: t1 (exception, lifts_duty: negated): 1. Unless otherwise provided by ordinance of the local authority having jurisdiction; t5 (condition): in any other; t6 (condition): alley; t7 (condition): in such a manner, or under such conditions as to leave available less than 10 feet of the width of the alley; t8 (condition): for the free movement of vehicular traffic -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
  (.and (.not (.asm "asm.local_ordinance_on_alley_halting"))
  (.and (.not (.asm "asm.in_business_district"))
  (.and (.existsRegion (.lit "alley") "a" (.atom "rel_occupies" [vS, .var "a"] []))
  (.and (sideNarrow "left" "eL" "oL")
        (sideNarrow "right" "eR" "oR")))))

/-- t3 exception (a): a halt necessary to avoid conflict with other traffic. -/
def conflictHalt : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
              (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
                .lt pConflictClearance))))

/-- t3 exception (b): in compliance with the directions of a police officer. -/
def officerHalt : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
    (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
          (.existsRegion (.lit "travel_region") "r"
            (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                  (.atom "rel_occupies" [vS, .var "r"] [])))))

/-- A traffic signal `d` displaying a red indication. -/
def showsRed (d : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [d, .lit "circular_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [d, .lit "flashing_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(left)"] [])
  (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(right)"] [])
  (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(straight)"] [])
       (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(u_turn)"] [])))))

/-- t3 exception (c): in compliance with an official traffic-control device. -/
def deviceHalt : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.existsRegion (.lit "intersection") "x"
        (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
                [pHaltSpeedTolerance, pStopPointTolerance])
          (.or (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var "c"] []))
               (.existsDevice (.lit "traffic_signal") "dt"
                 (.and (.atom "dev_governs" [.var "dt", .var "c"] []) (showsRed (.var "dt"))))))))
    (.existsDevice (.lit "railway_signal_or_gate") "dr"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] [])
               (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "raising"] []))))
        (.existsRegion (.lit "travel_region") "rr"
          (.and (.atom "dev_governs" [.var "dr", .var "rr"] [])
                (.atom "rel_occupies" [vS, .var "rr"] [])))))

/-- Obligation: t3 (obligation): shall not: (b) Stop, stand or park -/
def obligation : Formula :=
  .or (.not (atRest vS))
    (.or conflictHalt (.or officerHalt deviceHalt))

def rule : Rule :=
  { id := "NRS_484B_477_1b"
    laws := ["NRS-484B-477-1b"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.local_ordinance_on_alley_halting", "asm.in_business_district"]
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_477_1b
