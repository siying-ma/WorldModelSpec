/-
  LVMC_11_52_130_A10 — LVMC-11-52-130-A10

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
    s8 (boilerplate): in any of the following places
    s9 (condition): (10) On the street side of any vehicle
    s10 (condition): which is stopped, standing or parked
    s11 (condition): at the edge or curb of a highway
    s12 (condition): (i.e., to "double park")

  Elements (span → atoms, derived):
    s1: atoms ['ru.subject'], derived []
    s2: atoms [], derived ['drv.motion.at_rest']
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'rel.surface_gap'], derived ['drv.interaction.in_path_ahead']
    s6: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region'], derived []
    s7: atoms ['dev.stop_sign', 'dev.traffic_signal', 'dev.railway_signal_or_gate', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry'], derived []
    s9: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.longitudinal_overlap', 'rel.bearing', 'rel.surface_gap', 'prim.region_lateral_offset'], derived []
    s10: atoms [], derived ['drv.motion.at_rest']
    s11: atoms ['st.road_edge', 'st.highway', 'st.on_way', 'st.region_geometry', 'prim.region_lateral_offset', 'rel.occupies'], derived []

  How each span is written:
    s1/s3: the binder s, class ru_subject(s) and ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    s2: the duty is `not (at_rest s)` (drv.motion.at_rest, p.halt_speed_tolerance); every
        exception is a meets_duty disjunct beside it.
    s9/s10/s11 (applicability): some road user v of the vehicle aggregate, at rest, occupying a
        highway h, with a road edge e lying on h (st.on_way) whose lateral offset from v
        (prim.region_lateral_offset) is at most p.pull_over_edge_offset in magnitude; v and s
        abreast (rel.longitudinal_overlap v s > 0); the lateral component of rel.bearing of s from
        v (the "y" component in v's frame) and that offset of opposite signs, written as the two
        sign pairs; rel.surface_gap of v and s (the distance, no component) at most
        p.free_passage_width. "Other than s" needs no `same` leaf: s's bearing from itself has a
        zero lateral component, so the opposite-sign test is false for v = s.
    s4: some t of the traffic aggregate with prim.closest_approach_within (s, t, p.conflict_horizon)
        and prim.closest_approach_distance below p.conflict_clearance, or
        drv.interaction.in_path_ahead (s, t) with rel.surface_gap (s, t) at most
        p.queue_standstill_gap. "Other than s" again needs no leaf: s never approaches itself
        (zero relative velocity) nor lies ahead of itself (zero longitudinal bearing).
    s5: `requiredBy .halt "s"`.
    s6: a human_direction device with role police_officer and indication stop governing a
        travel region s occupies.
    s7: a stop sign, or a traffic signal showing circular_red, flashing_red or red_arrow(any
        direction), governing a travel region c s occupies, with s within p.stop_point_tolerance
        (st_region_geometry_distance) of a stop line or crosswalk recorded as c's entrance; or a
        railway signal or gate with lights flashing or gate lowering/down governing a travel
        region s occupies.
    s12: residue (the node's).
  No reading choice beyond the record was needed: `narrowings` is empty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_52_130_A10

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

/-- s2, s10: the road user is at rest (drv.motion.at_rest, p.halt_speed_tolerance). -/
def atRest (x : String) : Formula :=
  .derived "drv_motion_at_rest" [.var x] [pHaltSpeedTolerance]

/-- Class of `s`: the road user judged (s1, ru.subject), a vehicle (s3,
    ru.aggregate=DEF-NRS-484A-320::vehicle). -/
def clsS : Formula :=
  .and (.atom "ru_subject" [vS] [])
    (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- s9: s lies on the side of `v` away from edge `e`: the lateral component of the bearing of s
    from v (rel.bearing, "y" in v's frame, left positive) and the lateral offset of e from v
    (prim.region_lateral_offset, left positive) have opposite signs. -/
def streetSide (v e : String) : Formula :=
  let lat : Term := .measure "rel_bearing" [.var v, vS, .lit "y"]
  let off : Term := .quantity "prim_region_lateral_offset" [.var v, .var e] []
  .or (.and (.cmp lat .gt zeroMetres) (.cmp off .lt zeroMetres))
      (.and (.cmp lat .lt zeroMetres) (.cmp off .gt zeroMetres))

/-- s11 with s9: some road edge `e` lying on highway `h` (st.road_edge, st.on_way) whose lateral
    offset from `v` is at most p.pull_over_edge_offset in magnitude; s abreast of v
    (rel.longitudinal_overlap above zero), on its street side, within p.free_passage_width of it
    (rel.surface_gap). -/
def besideAtEdge (v h : String) : Formula :=
  .existsRegion (.lit "road_edge") "e"
    (.and (.atom "st_on_way" [.var "e", .var h] [])
      (.and (.cmp (.abs (.quantity "prim_region_lateral_offset" [.var v, .var "e"] [])) .le pPullOverEdgeOffset)
        (.and (.cmp (.measure "rel_longitudinal_overlap" [.var v, vS]) .gt zeroMetres)
          (.and (streetSide v "e")
            (.cmp (.measure "rel_surface_gap" [.var v, vS]) .le pFreePassageWidth)))))

/-- Applicability: s9 (condition): (10) On the street side of any vehicle; s10 (condition): which is stopped, standing or parked; s11 (condition): at the edge or curb of a highway; s12 (condition): (i.e., to "double park") -/
def applicability : Formula :=
  .existsUser "v"
    (.and (.atom "ru_aggregate" [.var "v", .lit "DEF-NRS-484A-320::vehicle"] [])
      (.and (atRest "v")
        (.existsRegion (.lit "highway") "h"
          (.and (.atom "rel_occupies" [.var "v", .var "h"] [])
            (besideAtEdge "v" "h")))))

/-- s4: some road user t of the traffic aggregate approaches s within p.conflict_horizon to a
    closest-approach centre distance below p.conflict_clearance, or lies in s's path ahead within
    p.queue_standstill_gap of it. -/
def conflictException : Formula :=
  .existsUser "t"
    (.and (.atom "ru_aggregate" [.var "t", .lit "DEF-NRS-484A-285::traffic"] [])
      (.or
        (.and (.derived "prim_closest_approach_within" [vS, .var "t"] [pConflictHorizon])
          (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "t"] [pConflictHorizon]) .lt pConflictClearance))
        (.and (.derived "drv_interaction_in_path_ahead" [vS, .var "t"] [])
          (.cmp (.measure "rel_surface_gap" [vS, .var "t"]) .le pQueueStandstillGap))))

/-- s5: some rule of the library requires s to halt here. -/
def lawException : Formula := .requiredBy .halt "s"

/-- s6: a police officer's direction `stop` governs a travel region s's footprint overlaps. -/
def officerException : Formula :=
  .existsDevice (.lit "human_direction") "d1"
    (.and (.atom "dev_human_direction_role" [.var "d1", .lit "police_officer"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d1", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "c1"
          (.and (.atom "dev_governs" [.var "d1", .var "c1"] [])
            (.atom "rel_occupies" [vS, .var "c1"] [])))))

/-- s7: s's body within p.stop_point_tolerance of a stop line or a crosswalk the source records as
    marking carrier `c`'s entrance (st.entrance_of, st.region_geometry). -/
def atMarkOf (c : String) : Formula :=
  .or
    (.existsRegion (.lit "stop_line") ("l_" ++ c)
      (.and (.atom "st_entrance_of" [.var ("l_" ++ c), .var c] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var ("l_" ++ c)]) .le pStopPointTolerance)))
    (.existsRegion (.lit "crosswalk") ("w_" ++ c)
      (.and (.atom "st_entrance_of" [.var ("w_" ++ c), .var c] [])
        (.cmp (.measure "st_region_geometry_distance" [vS, .var ("w_" ++ c)]) .le pStopPointTolerance)))

/-- s7: device `d` governs a travel region `c` s's footprint overlaps, and s is at c's mark. -/
def governsAtMark (d c : String) : Formula :=
  .existsRegion (.lit "travel_region") c
    (.and (.atom "dev_governs" [.var d, .var c] [])
      (.and (.atom "rel_occupies" [vS, .var c] []) (atMarkOf c)))

/-- s7: the traffic signal head displays circular_red, a red_arrow (any direction) or flashing_red. -/
def redShown (d : String) : Formula :=
  let shows (i : String) : Formula := .atom "dev_traffic_signal_shows" [.var d, .lit i] []
  .or (shows "circular_red")
    (.or (shows "flashing_red")
      (.or (shows "red_arrow(left)")
        (.or (shows "red_arrow(right)")
          (.or (shows "red_arrow(straight)") (shows "red_arrow(u_turn)")))))

/-- s7: a halt in compliance with a stop sign, a red or flashing red signal (at the mark), or a
    warning railway signal or gate (on the carrier it governs). -/
def deviceException : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d2" (governsAtMark "d2" "c2"))
    (.or (.existsDevice (.lit "traffic_signal") "d3" (.and (redShown "d3") (governsAtMark "d3" "c3")))
      (.existsDevice (.lit "railway_signal_or_gate") "d4"
        (.and
          (.or (.atom "dev_railway_signal_or_gate_lights" [.var "d4", .lit "flashing"] [])
            (.or (.atom "dev_railway_signal_or_gate_gate" [.var "d4", .lit "lowering"] [])
              (.atom "dev_railway_signal_or_gate_gate" [.var "d4", .lit "down"] [])))
          (.existsRegion (.lit "travel_region") "c4"
            (.and (.atom "dev_governs" [.var "d4", .var "c4"] [])
              (.atom "rel_occupies" [vS, .var "c4"] []))))))

/-- Obligation: s2 (obligation): shall stop, stand or park; s4 (exception, meets_duty: beside the duty): except when necessary to avoid conflict with other traffic; s5 (exception, meets_duty: beside the duty): in compliance with law; s6 (exception, meets_duty: beside the duty): or the directions of a police officer; s7 (exception, meets_duty: beside the duty): or a traffic control device -/
def obligation : Formula :=
  .or (.not (atRest "s"))
    (.or conflictException
      (.or lawException
        (.or officerException deviceException)))

def rule : Rule :=
  { id := "LVMC_11_52_130_A10"
    laws := ["LVMC-11-52-130-A10"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.standingOrParking]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["The parenthesis names the conduct the paragraph describes ('to double park') and adds no condition: the duty is the same with or without it."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.LVMC_11_52_130_A10
