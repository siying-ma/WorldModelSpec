/-
  NRS_484B_450_1l — NRS-484B-450-1l

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s0 (boilerplate): 1.
    s1 (subject): A person
    s2 (obligation): shall not stop, stand or park
    s3 (subject): a vehicle
    s4 (exception): except when necessary to avoid conflict with other traffic
    s5 (exception): or in compliance with law
    s6 (exception): or the directions of a police officer
    s7 (exception): or official traffic-control device
    s8 (boilerplate): in any of the following places:
    s9 (condition): (l) On the highway side of any vehicle
    s10 (condition): stopped or parked
    s11 (condition): at the edge of or curb of a highway

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.closest_approach_distance', 'prim.closest_approach_within', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.governs', 'dev.human_direction', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.governs', 'dev.railway_signal_or_gate', 'dev.stop_sign', 'dev.traffic_signal', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.travel_region'], derived []
    s9: atoms ['prim.region_lateral_offset', 'rel.bearing', 'rel.longitudinal_overlap', 'rel.surface_gap', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s10: atoms [], derived ['drv.motion.at_rest']
    s11: atoms ['prim.region_lateral_offset', 'rel.occupies', 'st.highway', 'st.on_way', 'st.region_geometry', 'st.road_edge'], derived []

  How each span is written:
    s1, s3: the class of `s` is `ru_subject s` and `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    s9: some road user `v` other than `s` (`.not (.same v s)`), of the vehicle aggregate; the bodies
        abreast (`rel_longitudinal_overlap s v > 0`); `v` on `s`'s side toward the edge `e` the
        record selects in s11: the lateral component of `rel_bearing s v` and the lateral offset of
        `e` from `s` (`prim_region_lateral_offset s e`) have one sign, written as their product
        above zero (both strictly signed, the same condition as "has the sign of"); the lateral
        component of `rel_surface_gap s v` below p.free_passage_width.
    s10: `drv_motion_at_rest v` with p.halt_speed_tolerance.
    s11: a highway `h` that `v` occupies (`rel_occupies v h`) and a road edge `e` lying on `h`
        (`st_on_way e h`) with |prim_region_lateral_offset v e| ≤ p.pull_over_edge_offset (the
        primitive reads e's boundary, st.region_geometry).
    s2: the duty is `.not (drv_motion_at_rest s)` with p.halt_speed_tolerance, joined by `.or`
        with the meets_duty exceptions s4–s7.
    s4: some road user `u` other than `s`, of the traffic aggregate, with
        `drv_interaction_in_path_ahead s u` and the surface gap (`rel_surface_gap s u`, its
        distance read) ≤ p.queue_standstill_gap, or `prim_closest_approach_within s u` and
        `prim_closest_approach_distance s u` < p.conflict_clearance, both with p.conflict_horizon.
    s5: `.requiredBy .halt "s"`.
    s6: a human_direction device of role police_officer and indication stop that governs a
        travel region `s` occupies.
    s7: a travel region `c` that `s` occupies and that enters (`st_lane_enters`) an intersection `x`;
        a stop sign governing `c`, or a traffic signal governing `c` that shows circular_red, a
        red_arrow of any direction or flashing_red; `s`'s ground distance (st_region_geometry_distance)
        within p.stop_point_tolerance of a stop line or a crosswalk recorded as marking `c`'s
        entrance (`st_entrance_of`), or of `x`; `s` not occupying `x`. Or a railway signal or gate
        with lights flashing or gate lowering or down governing a travel region `s` occupies.
    The carrier is ranged over the travel regions `s` occupies with the lane-first guard that
    st.lane_enters' contract prescribes for that range (`laneFirst`): the carrier is a lane, or no
    lane `s` occupies enters `x`; Core's check requires it.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_450_1l

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pFreePassageWidth : Term := .param "p.free_passage_width"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pPullOverEdgeOffset : Term := .param "p.pull_over_edge_offset"
def pQueueStandstillGap : Term := .param "p.queue_standstill_gap"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

def vehicleAgg : String := "DEF-NRS-484A-320::vehicle"
def trafficAgg : String := "DEF-NRS-484A-285::traffic"

def var (n : String) : Arg := .var n
def atRest (x : Arg) : Formula := .derived "drv_motion_at_rest" [x] [pHaltSpeedTolerance]
def occupies (x r : Arg) : Formula := .atom "rel_occupies" [x, r] []
def governs (d r : Arg) : Formula := .atom "dev_governs" [d, r] []
def groundDistance (x r : Arg) : Term := .measure "st_region_geometry_distance" [x, r]
def lateralOffset (x r : Arg) : Term := .quantity "prim_region_lateral_offset" [x, r] []

/-- Class of `s`: s1 (the ego) and s3, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] []) (.atom "ru_aggregate" [vS, .lit vehicleAgg] [])

/-- s11: `v`'s footprint on a highway `h`, and a road edge `e` lying on `h` within
    p.pull_over_edge_offset of `v` laterally; s9's side condition reads the same `e`. -/
def atEdgeBeside : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (occupies (var "v") (var "h"))
      (.existsRegion (.lit "road_edge") "e"
        (.and (.atom "st_on_way" [var "e", var "h"] [])
          (.and (.cmp (.abs (lateralOffset (var "v") (var "e"))) .le pPullOverEdgeOffset)
            -- s9: v on s's side toward e
            (.cmp (.mul (.measure "rel_bearing" [vS, var "v", .lit "y"]) (lateralOffset vS (var "e")))
              .gt (.mul zeroMetres zeroMetres))))))

/-- Applicability: s9 (condition): (l) On the highway side of any vehicle; s10 (condition): stopped or parked; s11 (condition): at the edge of or curb of a highway -/
def applicability : Formula :=
  .existsUser "v"
    (.and (.not (.same (var "v") vS))
      (.and (.atom "ru_aggregate" [var "v", .lit vehicleAgg] [])
        (.and (atRest (var "v"))
          (.and (.cmp (.measure "rel_longitudinal_overlap" [vS, var "v"]) .gt zeroMetres)
            (.and (.cmp (.measure "rel_surface_gap" [vS, var "v", .lit "lateral"]) .lt pFreePassageWidth)
              atEdgeBeside)))))

/-- s4: necessary to avoid conflict with other traffic. -/
def avoidConflict : Formula :=
  .existsUser "u"
    (.and (.not (.same (var "u") vS))
      (.and (.atom "ru_aggregate" [var "u", .lit trafficAgg] [])
        (.or
          (.and (.derived "drv_interaction_in_path_ahead" [vS, var "u"] [])
            (.cmp (.measure "rel_surface_gap" [vS, var "u"]) .le pQueueStandstillGap))
          (.and (.derived "prim_closest_approach_within" [vS, var "u"] [pConflictHorizon])
            (.cmp (.quantity "prim_closest_approach_distance" [vS, var "u"] [pConflictHorizon])
              .lt pConflictClearance)))))

/-- s6: the directions of a police officer. -/
def officerDirects : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [var "d", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (governs (var "d") (var "r")) (occupies vS (var "r"))))))

/-- s7: a red or flashing red indication of a signal head `g`. -/
def showsRed (g : Arg) : Formula :=
  .or (.atom "dev_traffic_signal_shows" [g, .lit "circular_red"] [])
    (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(left)"] [])
      (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(right)"] [])
        (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(straight)"] [])
          (.or (.atom "dev_traffic_signal_shows" [g, .lit "red_arrow(u_turn)"] [])
            (.atom "dev_traffic_signal_shows" [g, .lit "flashing_red"] [])))))

/-- s7: a stop sign, or a signal head showing red, governs carrier `c`. -/
def haltDeviceGoverns (c : Arg) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "g" (governs (var "g") c))
    (.existsDevice (.lit "traffic_signal") "q" (.and (governs (var "q") c) (showsRed (var "q"))))

/-- s7: `s` at the marked place of carrier `c`'s entrance into intersection `x`. -/
def atMarkedPlace (c x : Arg) : Formula :=
  .or (.existsRegion (.lit "stop_line") "l"
        (.and (.atom "st_entrance_of" [var "l", c] [])
          (.cmp (groundDistance vS (var "l")) .le pStopPointTolerance)))
    (.or (.existsRegion (.lit "crosswalk") "w"
          (.and (.atom "st_entrance_of" [var "w", c] [])
            (.cmp (groundDistance vS (var "w")) .le pStopPointTolerance)))
      (.cmp (groundDistance vS x) .le pStopPointTolerance))

/-- s7, the lane-first reading of the approach carrier (st.lane_enters' contract): the carrier is a
    lane, or no lane `s` occupies enters `x`. -/
def laneFirst (c x : Arg) : Formula :=
  .or (.atom "st_lane" [c] [])
    (.not (.existsRegion (.lit "lane") "ln"
      (.and (occupies vS (var "ln")) (.atom "st_lane_enters" [var "ln", x] []))))

/-- s7: an official traffic-control device. -/
def deviceRequiresHalt : Formula :=
  .or
    (.existsRegion (.lit "travel_region") "c"
      (.and (occupies vS (var "c"))
        (.existsRegion (.lit "intersection") "x"
          (.and (.atom "st_lane_enters" [var "c", var "x"] [])
            (.and (laneFirst (var "c") (var "x"))
            (.and (haltDeviceGoverns (var "c"))
              (.and (atMarkedPlace (var "c") (var "x"))
                (.not (occupies vS (var "x"))))))))))
    (.existsDevice (.lit "railway_signal_or_gate") "k"
      (.and
        (.or (.atom "dev_railway_signal_or_gate_lights" [var "k", .lit "flashing"] [])
          (.or (.atom "dev_railway_signal_or_gate_gate" [var "k", .lit "lowering"] [])
            (.atom "dev_railway_signal_or_gate_gate" [var "k", .lit "down"] [])))
        (.existsRegion (.lit "travel_region") "t"
          (.and (governs (var "k") (var "t")) (occupies vS (var "t"))))))

/-- Obligation: s2 (obligation): shall not stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): or in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or official traffic-control device -/
def obligation : Formula :=
  .or (.not (atRest vS))
    (.or avoidConflict
      (.or (.requiredBy .halt "s")
        (.or officerDirects deviceRequiresHalt)))

def rule : Rule :=
  { id := "NRS_484B_450_1l"
    laws := ["NRS-484B-450-1l"]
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
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_450_1l
