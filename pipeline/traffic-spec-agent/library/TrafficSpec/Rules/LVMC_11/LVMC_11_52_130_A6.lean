/-
  LVMC_11_52_130_A6 — LVMC-11-52-130-A6

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): (A) No person
    s2 (obligation): shall stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or a traffic control device
    s8 (boilerplate): in any of the following places:
    s9 (condition): (6) On or blocking a sidewalk

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'rel.surface_gap', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_enters', 'st.intersection', 'st.railway_crossing', 'st.region_geometry'], derived []
    s9: atoms ['rel.occupies', 'st.sidewalk'], derived []

  How each span is written:
    s1, s3 — binder class: `ru_aggregate s DEF-NRS-484A-320::vehicle`; `ru_subject s` opens the
      applicability (the road user judged is the vehicle s).
    s9 — applicability: some sidewalk region (kind `sidewalk`) that s's footprint overlaps
      (`rel_occupies`): "on" and "blocking" are the same overlap, as the record reads them.
    s2 — duty: `¬ drv_motion_at_rest s (p.halt_speed_tolerance)`; every exception is a `meets_duty`
      disjunct beside it.
    s4 — some road user t ≠ s of the traffic aggregate lies in s's path ahead
      (`drv_interaction_in_path_ahead s t`) and either the body gap (`rel_surface_gap s t`, its
      distance) is at most p.queue_standstill_gap, or t approaches s within p.conflict_horizon
      (`prim_closest_approach_within`) to a closest-approach centre distance
      (`prim_closest_approach_distance`) below p.conflict_clearance.
    s5 — `requiredBy .halt "s"`.
    s6 — some travel region r s occupies, governed by a human direction device of role
      police_officer showing the indication stop.
    s7 — the carrier c is a travel region s occupies that is a lane (some region of kind `lane`,
      refinements included, is c), or, where s occupies no lane, that is no intersection (no
      intersection region is c); one quantifier carries both, so each device leaf is written once.
      On c: (a) a stop sign, or a traffic signal showing circular_red,
      circular_yellow, flashing_red, red_arrow(dir) or yellow_arrow(dir) for any dir, governs c and
      s's body lies within p.stop_point_tolerance (`st_region_geometry_distance`) of a stop line or
      crosswalk recorded as marking c's entrance (`st_entrance_of mark c`), or, where every stop line
      and every crosswalk of the scene is observed not to mark c's entrance, of the intersection c
      enters (`st_lane_enters c i`); or (b) a railway signal or gate with lights flashing or gate
      lowering or down governs c, and s's body lies within p.crossing_queue_reach of a railway
      crossing it does not occupy.
    s8 — boilerplate, nothing to write.
  Each quantified variable carries its own name, so no helper's variable shadows another's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A6

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pCrossingQueueReach : Term := .param "p.crossing_queue_reach"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The aggregates the node admits. -/
def vehicleAgg : Arg := .lit "DEF-NRS-484A-320::vehicle"
def trafficAgg : Arg := .lit "DEF-NRS-484A-285::traffic"

/-- Disjunction and conjunction of a list. -/
def anyOf : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (anyOf rest)

def allOf : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: rest => .and φ (allOf rest)

/-- s's footprint overlaps region `r`. -/
def occupies (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- Device `d` governs region `r`. -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []

/-- Ground distance from s's body to region `r` within a bound. -/
def nearWithin (r : String) (bound : Term) : Formula :=
  .cmp (.measure "st_region_geometry_distance" [vS, .var r]) .le bound

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, vehicleAgg] []

/-- Applicability: s9 (condition): (6) On or blocking a sidewalk -/
def applicability : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.existsRegion (.lit "sidewalk") "w" (occupies "w"))

/-- s2: s at rest (a stop, standing or parking). -/
def halted : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- s4: necessary to avoid conflict with other traffic. -/
def conflictAvoided : Formula :=
  .existsUser "t" (allOf
    [ .not (.same vS (.var "t"))
    , .atom "ru_aggregate" [.var "t", trafficAgg] []
    , .derived "drv_interaction_in_path_ahead" [vS, .var "t"] []
    , .or (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap)
          (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon])
                  .lt pConflictClearance)) ])

/-- s5: in compliance with law. -/
def lawRequiresHalt : Formula := .requiredBy .halt "s"

/-- s6: the directions of a police officer. -/
def officerDirects : Formula :=
  .existsRegion (.lit "travel_region") "r6" (.and (occupies "r6")
    (.existsDevice (.lit "human_direction") "o6" (allOf
      [ governs "o6" "r6"
      , .atom "dev_human_direction_role" [.var "o6", .lit "police_officer"] []
      , .atom "dev_human_direction_indication" [.var "o6", .lit "stop"] [] ])))

/-- s7: a traffic signal head `g` displays a halting indication. -/
def signalHalts (g : String) : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var g, .lit i] []
  anyOf
    [ shows "circular_red", shows "circular_yellow", shows "flashing_red"
    , shows "red_arrow(left)", shows "red_arrow(right)", shows "red_arrow(straight)", shows "red_arrow(u_turn)"
    , shows "yellow_arrow(left)", shows "yellow_arrow(right)", shows "yellow_arrow(straight)", shows "yellow_arrow(u_turn)" ]

/-- s7 (a): a stop sign, or a signal head showing a halting indication, governs carrier `c`. -/
def haltDeviceOn (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") ("d_" ++ c) (governs ("d_" ++ c) c))
      (.existsDevice (.lit "traffic_signal") ("g_" ++ c)
        (.and (governs ("g_" ++ c) c) (signalHalts ("g_" ++ c))))

/-- s7 (a): s's body at the mark of carrier `c`'s entrance, or where no stop line and no crosswalk
    marks it, at the intersection `c` enters. -/
def atMarkOf (c : String) : Formula :=
  let l := "l_" ++ c; let k := "k_" ++ c; let i := "i_" ++ c
  let l' := "lx_" ++ c; let k' := "kx_" ++ c
  anyOf
    [ .existsRegion (.lit "stop_line") l
        (.and (.atom "st_entrance_of" [.var l, .var c] []) (nearWithin l pStopPointTolerance))
    , .existsRegion (.lit "crosswalk") k
        (.and (.atom "st_entrance_of" [.var k, .var c] []) (nearWithin k pStopPointTolerance))
    , allOf
        [ .forallRegion (.lit "stop_line") l' (.not (.atom "st_entrance_of" [.var l', .var c] []))
        , .forallRegion (.lit "crosswalk") k' (.not (.atom "st_entrance_of" [.var k', .var c] []))
        , .existsRegion (.lit "intersection") i
            (.and (.atom "st_lane_enters" [.var c, .var i] []) (nearWithin i pStopPointTolerance)) ] ]

/-- s7 (b): a railway signal or gate active and governing `c`, s within reach of a crossing it does
    not occupy. -/
def railwayHaltOn (c : String) : Formula :=
  let y := "y_" ++ c; let x := "x_" ++ c
  .and
    (.existsDevice (.lit "railway_signal_or_gate") y (allOf
      [ governs y c
      , anyOf
          [ .atom "dev_railway_signal_or_gate_lights" [.var y, .lit "flashing"] []
          , .atom "dev_railway_signal_or_gate_gate" [.var y, .lit "lowering"] []
          , .atom "dev_railway_signal_or_gate_gate" [.var y, .lit "down"] [] ] ]))
    (.existsRegion (.lit "railway_crossing") x
      (.and (nearWithin x pCrossingQueueReach) (.not (occupies x))))

/-- s7: a traffic control device directs s to halt through carrier `c`. -/
def deviceHaltsOn (c : String) : Formula :=
  .or (.and (haltDeviceOn c) (atMarkOf c)) (railwayHaltOn c)

/-- s7: the carrier is a lane s occupies, or where s occupies no lane, a travel region s occupies
    that is no intersection. -/
def deviceDirects : Formula :=
  .existsRegion (.lit "travel_region") "c" (allOf
    [ occupies "c"
    , .or (.existsRegion (.lit "lane") "n" (.same (.var "c") (.var "n")))
          (.and (.not (.existsRegion (.lit "lane") "o" (occupies "o")))
                (.not (.existsRegion (.lit "intersection") "j" (.same (.var "c") (.var "j")))))
    , deviceHaltsOn "c" ])

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  anyOf [ .not halted, conflictAvoided, lawRequiresHalt, officerDirects, deviceDirects ]

def rule : Rule :=
  { id := "LVMC_11_52_130_A6"
    laws := ["LVMC-11-52-130-A6"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_52_130_A6
