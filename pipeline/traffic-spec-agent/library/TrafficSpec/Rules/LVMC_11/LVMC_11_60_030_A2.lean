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
    b7 (boilerplate): at any place
    b8 (condition): for the purpose of loading or unloading passengers or their baggage
    b9 (exception): other than at
    b10 (exception): a bus stop, bus stand, passenger loading zone
    b11 (exception): or the origin or destination point for the route to which such vehicle is assigned
    b12 (reference): which has been designated in accordance with Section 11.60.010 [DEF-LVMC-11-60-010]
    b13 (exception): except in case of an emergency;

  Elements (span → atoms, derived):
    b1: atoms ['ru.aggregate=DEF-NRS-484A-030::bus'], derived []
    b2: atoms ['ru.aggregate=DEF-LVMC-11-02-150::tour_bus'], derived []
    b3: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'dev.governs', 'dev.human_direction', 'dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'rel.occupies', 'st.travel_region'], derived ['drv.motion.at_rest', 'drv.interaction.in_path_ahead']
    b4: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    b5: atoms ['rel.occupies', 'st.highway'], derived []
    b8: atoms ['sig.door_open'], derived []
    b9: atoms ['rel.occupies', 'st.travel_region'], derived []
    b10: atoms ['st.curb_zone'], derived [], borrowing ['b12']

  Borrowed words (span → source: the words; no rule is composed, the elements naming the span carry them):
    b12: DEF-LVMC-11-60-010: every such bus stop, bus stand, taxicab stand, other stand or origin or destination point shall be designated by appropriate signs

  How each span is written:
    b1  class of s: `ru_aggregate s DEF-NRS-484A-030::bus`.
    b2  applicability: `not (ru_aggregate s DEF-LVMC-11-02-150::tour_bus)`.
    b4  applicability: `ru_aggregate s DEF-NRS-484A-320::vehicle` ("such vehicle" is s).
    b5  applicability: s occupies some region of kind highway.
    b6  applicability: the declared assumption asm.within_city_limits.
    b13 lifts_duty: applicability, `not (fact.emergency_at_hand [s])`.
    b3+b8 the duty: `not (at_rest s (p.halt_speed_tolerance) ∧ sig_door_open s)` (a door on
        either side), beside the exceptions; the halt that DEF-NRS-484A-260 excludes from "stop"
        is written beside the duty as its own disjuncts:
        - conflict: some road user o other than s (`not (same o s)`) with
          in_path_ahead(s, o) ∧ rel_surface_gap(s, o) ≤ p.queue_standstill_gap, or
          closest_approach_within(s, o; p.conflict_horizon) ∧
          closest_approach_distance(s, o; p.conflict_horizon) < p.conflict_clearance;
        - police officer: a travel region r s occupies, governed by a human_direction device of
          role police_officer showing indication stop;
        - device: a travel region c s occupies, governed by a stop sign, by a traffic signal
          showing circular_red or flashing_red, or by a railway signal or gate whose lights are
          flashing or whose gate is lowering or down ("active"), with a stop line or a crosswalk m
          recorded as marking c's entrance (st_entrance_of m c) and the ground distance from s to
          m (st_region_geometry_distance) ≤ p.stop_point_tolerance.
    b9+b10 meets_duty: s occupies a curb zone of kind bus_stop, bus_stand or passenger_loading
        (one atom, three spellings); b12's designation is the curb zone's recorded kind.
    b9+b11 meets_duty: s occupies a travel region or a curb zone (b9's justification: "a travel
        region or curb zone s overlaps") of which fact.route_terminus_at_region [s, region] holds.

  Choices the record left open (declared as a narrowing on b3): "active" railway signal or gate is
  read as lights flashing, or the gate lowering or down (the states in which the device directs
  traffic to halt).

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

def occ (v : String) : Formula := .atom "rel_occupies" [vS, .var v] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-030::bus -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-030::bus"] []

/-- b5: s's footprint overlaps a highway. -/
def onHighway : Formula := .existsRegion (.lit "highway") "h" (occ "h")

/-- Applicability: b4 vehicle, b2 not a tour bus, b5 upon a highway, b6 street (assumption),
    b13 (lifts_duty) no emergency at hand. -/
def applicability : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])
    (.and (.not (.atom "ru_aggregate" [vS, .lit "DEF-LVMC-11-02-150::tour_bus"] []))
      (.and onHighway
        (.and (.asm "asm.within_city_limits")
          (.not (.fact "fact.emergency_at_hand" [vS])))))

/-- b3 + b8: at rest with a door open. -/
def haltLoading : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.atom "sig_door_open" [vS] [])

/-- b10: s on a designated bus stop, bus stand or passenger loading zone. -/
def atDesignatedCurb : Formula :=
  .existsRegion (.lit "curb_zone") "z"
    (.and (occ "z")
      (.or (.atom "st_curb_zone_kind" [.var "z", .lit "bus_stop"] [])
        (.or (.atom "st_curb_zone_kind" [.var "z", .lit "bus_stand"] [])
          (.atom "st_curb_zone_kind" [.var "z", .lit "passenger_loading"] []))))

/-- b9 + b11: s on a travel region or curb zone that is its route's origin or destination point. -/
def atRouteTerminus : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "r"
      (.and (occ "r") (.fact "fact.route_terminus_at_region" [vS, .var "r"])))
    (.existsRegion (.lit "curb_zone") "z"
      (.and (occ "z") (.fact "fact.route_terminus_at_region" [vS, .var "z"])))

/-- DEF-NRS-484A-260: a halt necessary to avoid conflict with other traffic. -/
def avoidingConflict : Formula :=
  .existsUser "o"
    (.and (.not (.same (.var "o") vS))
      (.or
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "o"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "o"]) .le pQueueStandstillGap))
        (.and (.derived "prim_closest_approach_within" [vS, .var "o"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "o"] [pConflictHorizon])
            .lt pConflictClearance))))

/-- DEF-NRS-484A-260: in compliance with a police officer's stop direction. -/
def officerStop : Formula :=
  .existsRegion (.lit "travel_region") "r"
    (.and (occ "r")
      (.existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_governs" [.var "d", .var "r"] [])
          (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
            (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])))))

/-- A device directing a halt governs carrier `c`. -/
def haltDeviceGoverns : Formula :=
  .or
    (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var "c"] []))
    (.or
      (.existsDevice (.lit "traffic_signal") "d"
        (.and (.atom "dev_governs" [.var "d", .var "c"] [])
          (.or (.atom "dev_traffic_signal_shows" [.var "d", .lit "circular_red"] [])
            (.atom "dev_traffic_signal_shows" [.var "d", .lit "flashing_red"] []))))
      (.existsDevice (.lit "railway_signal_or_gate") "d"
        (.and (.atom "dev_governs" [.var "d", .var "c"] [])
          (.or (.atom "dev_railway_signal_or_gate_lights" [.var "d", .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "lowering"] [])
              (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "down"] []))))))

/-- s lies within the stop-point tolerance of the stop line or crosswalk marking `c`'s entrance. -/
def atEntranceMark : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "m"
      (.and (.atom "st_entrance_of" [.var "m", .var "c"] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "m"]) .le pStopPointTolerance)))
    (.existsRegion (.lit "crosswalk") "m"
      (.and (.atom "st_entrance_of" [.var "m", .var "c"] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var "m"]) .le pStopPointTolerance)))

/-- DEF-NRS-484A-260: in compliance with an official traffic-control device. -/
def deviceStop : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ "c") (.and haltDeviceGoverns atEntranceMark))

/-- Obligation: b3 (obligation): shall: (2) Not stop; b9 (exception, meets_duty: beside the duty): other than at; b10 (exception, meets_duty: beside the duty): a bus stop, bus stand, passenger loading zone; b11 (exception, meets_duty: beside the duty): or the origin or destination point for the route to which such vehicle is assigned -/
def obligation : Formula :=
  .or (.not haltLoading)
    (.or atDesignatedCurb
      (.or atRouteTerminus
        (.or avoidingConflict
          (.or officerStop deviceStop))))

def rule : Rule :=
  { id := "LVMC_11_60_030_A2"
    laws := ["LVMC-11-60-030-A2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := ["asm.within_city_limits"]
    intentions := []
    facts := ["fact.route_terminus_at_region", "fact.emergency_at_hand"]
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "b3"
          why := "The record's 'active railway signal or gate' is written as its lights flashing, or its gate lowering or down: the states in which the device directs approaching traffic to halt; a dark device with the gate up or raising, or no gate, is not active."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_60_030_A2
