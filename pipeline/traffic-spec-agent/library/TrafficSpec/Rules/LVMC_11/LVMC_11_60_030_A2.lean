/-
  LVMC_11_60_030_A2 — LVMC-11-60-030-A2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    b1 (subject): (A) The operator of a bus
    b2 (subject): other than a tour bus
    b3 (obligation): shall: (2) Not stop
    b4 (subject): such vehicle
    b5 (condition): upon any
    b6 (condition): street
    b7 (condition): at any place for the purpose of loading or unloading passengers or their baggage
    b8 (exception): other than at a bus stop, bus stand, passenger loading zone
    b9 (exception): or the origin or destination point for the route to which such vehicle is assigned
    b10 (condition): which has been designated in accordance with
    b11 (reference): Section 11.60.010 [DEF-LVMC-11-60-010]
    b12 (exception): except in case of an emergency

  Elements (span → atoms, derived):
    b1: atoms ['ru.aggregate=DEF-NRS-484A-030::bus'], derived []
    b2: atoms ['ru.aggregate=DEF-LVMC-11-02-150::tour_bus'], derived []
    b3: atoms ['rel.surface_gap', 'rel.occupies', 'st.highway', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.travel_region', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead', 'drv.position.halted_short_of_entrance_mark']
    b4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b5: atoms ['rel.occupies', 'st.highway', 'st.travel_region'], derived []
    b7: atoms ['sig.door_open'], derived []
    b8: atoms ['rel.occupies', 'st.curb_zone'], derived []
    b10: atoms ['st.curb_zone'], derived [], borrowing ['b11']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    b11: DEF-LVMC-11-60-010: every such bus stop, bus stand, taxicab stand, other stand or origin or destination point shall be designated by appropriate signs

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_60_030_A2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How each span is written:
    b1: `ru_aggregate s DEF-NRS-484A-030::bus` is the binder's class.
    b2: `not (ru_aggregate s DEF-LVMC-11-02-150::tour_bus)` in the applicability.
    b4: `ru_aggregate s DEF-NRS-484A-320::vehicle` in the applicability.
    b5/b6: some highway region s's footprint overlaps (rel_occupies), and the declared assumption
        asm.within_city_limits.
    b7: `sig_door_open s` (any door, either side).
    b12 (lifts_duty): `not (fact.emergency_at_hand s)` in the applicability.
    b3: `not (drv_motion_at_rest s)`, or the stop definition's exceptions beside it:
        conflict with other traffic — some other road user o (not s) overlapping a highway, either
        in s's path ahead (drv_interaction_in_path_ahead s o) with rel_surface_gap s o ≤
        p.queue_standstill_gap, or approaching s within p.conflict_horizon
        (prim_closest_approach_within) to a closest-approach centre distance below
        p.conflict_clearance (prim_closest_approach_distance);
        police officer — a human_direction device with role police_officer and indication stop
        governing a travel region s occupies;
        stop sign / traffic signal — s halted short of the entrance mark of a travel region c into an
        intersection x (drv_position_halted_short_of_entrance_mark s c x) where a stop sign, or a
        signal head showing circular_red, red_arrow (any direction) or flashing_red, governs c;
        railway — a railway_signal_or_gate with lights flashing or gate lowering or down governing a
        travel region s occupies.
    b8/b10 (meets_duty): some curb zone s occupies of kind bus_stop, bus_stand or passenger_loading.
    b9 (meets_duty): some travel region s occupies at which fact.route_terminus_at_region is declared
        true for s.
  No choice beyond the record's: `red_arrow` is written for each arrow direction the enumeration
  has, since the record names the indication without a direction.
-/

def vO : Arg := .var "o"

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-030::bus -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-030::bus"] []

/-- s's footprint overlaps a highway region. -/
def onHighway : Formula :=
  .existsRegion (.lit "highway") "h" (.atom "rel_occupies" [vS, .var "h"] [])

/-- Applicability: b5 (condition): upon any; b6 (condition): street; b7 (condition): at any place for the purpose of loading or unloading passengers or their baggage; b10 (condition): which has been designated in accordance with; b12 (exception, lifts_duty: negated): except in case of an emergency -/
def applicability : Formula :=
  .and (.not (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-150::tour_bus"] []))
  (.and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])
  (.and onHighway
  (.and (.asm "asm.within_city_limits")
  (.and (.atom "sig_door_open" [vS] [])
        (.not (.fact "fact.emergency_at_hand" [vS]))))))

/-- s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- b8/b10: s's footprint on a bus stop, bus stand or passenger loading zone. -/
def atDesignatedZone : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (.atom "rel_occupies" [vS, .var "z"] [])
      (.or (.atom "st_curb_zone_kind" [.var "z", .lit "bus_stop"] [])
        (.or (.atom "st_curb_zone_kind" [.var "z", .lit "bus_stand"] [])
             (.atom "st_curb_zone_kind" [.var "z", .lit "passenger_loading"] []))))

/-- b9: s on a travel region declared an origin or destination point of its route. -/
def atRouteTerminus : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (.atom "rel_occupies" [vS, .var "r"] [])
          (.fact "fact.route_terminus_at_region" [vS, .var "r"]))

/-- b3: the halt avoids conflict with other traffic. -/
def avoidsConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same vS vO))
    (.and (.existsRegion (.lit "highway") "ho" (.atom "rel_occupies" [vO, .var "ho"] []))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, vO] [])
              (.cmp (.measure "rel_surface_gap" [vS, vO]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, vO] [pConflictHorizon])
              (.cmp (.quantity "prim_closest_approach_distance" [vS, vO] [pConflictHorizon])
                    .lt pConflictClearance)))))

/-- b3: a police officer's stop direction governs a travel region s occupies. -/
def policeDirection : Formula :=
  .existsDevice (.lit "human_direction") "dp"
    (.and (.atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] [])
    (.and (.atom "dev_human_direction_indication" [.var "dp", .lit "stop"] [])
      (.existsRegion (.lit "travel_region") "rp"
        (.and (.atom "dev_governs" [.var "dp", .var "rp"] [])
              (.atom "rel_occupies" [vS, .var "rp"] [])))))

/-- A signal head showing a red indication requiring a halt. -/
def showsRed (d : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [d, .lit "circular_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [d, .lit "flashing_red"] [])
  (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(left)"] [])
  (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(right)"] [])
  (.or (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(straight)"] [])
       (.atom "dev_traffic_signal_shows" [d, .lit "red_arrow(u_turn)"] [])))))

/-- b3: s halted at the stopping place of its approach where a stop sign or a red signal governs it. -/
def stopDeviceHalt : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.existsRegion (.lit "intersection") "x"
      (.and (.derived "drv_position_halted_short_of_entrance_mark" [vS, .var "c", .var "x"]
               [pHaltSpeedTolerance, pStopPointTolerance])
        (.or (.existsDevice (.lit "stop_sign") "ds" (.atom "dev_governs" [.var "ds", .var "c"] []))
             (.existsDevice (.lit "traffic_signal") "dt"
               (.and (.atom "dev_governs" [.var "dt", .var "c"] []) (showsRed (.var "dt")))))))

/-- b3: a railway signal or gate active, governing a travel region s occupies. -/
def railwayHalt : Formula :=
  .existsDevice (.lit "railway_signal_or_gate") "dr"
    (.and
      (.or (.atom "dev_railway_signal_or_gate_lights" [.var "dr", .lit "flashing"] [])
        (.or (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "lowering"] [])
             (.atom "dev_railway_signal_or_gate_gate" [.var "dr", .lit "down"] [])))
      (.existsRegion (.lit "travel_region") "rr"
        (.and (.atom "dev_governs" [.var "dr", .var "rr"] [])
              (.atom "rel_occupies" [vS, .var "rr"] []))))

/-- Obligation: b3 (obligation): shall: (2) Not stop; b8 (exception, meets_duty: beside the duty): other than at a bus stop, bus stand, passenger loading zone; b9 (exception, meets_duty: beside the duty): or the origin or destination point for the route to which such vehicle is assigned -/
def obligation : Formula :=
  .or (.not atRest)
  (.or atDesignatedZone
  (.or atRouteTerminus
  (.or avoidsConflict
  (.or policeDirection
  (.or stopDeviceHalt railwayHalt)))))

def rule : Rule :=
  { id := "LVMC_11_60_030_A2"
    laws := ["LVMC-11-60-030-A2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := ["fact.route_terminus_at_region", "fact.emergency_at_hand"]
    operationalizations := []
    purposes := [.standingOrParking]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_60_030_A2
