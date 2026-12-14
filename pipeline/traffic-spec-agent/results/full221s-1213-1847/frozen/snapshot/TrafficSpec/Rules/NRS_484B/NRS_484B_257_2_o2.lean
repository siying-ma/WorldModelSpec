/-
  NRS_484B_257_2_o2 — NRS-484B-257-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t01 (exception): Except when traffic is being controlled by a police officer
    t02 (exception): or a traffic-control signal
    t03 (boilerplate): 2.
    t04 (subject): The driver of a vehicle
    t05 (condition): shall stop in obedience to a stop sign or yield in compliance with a yield sign
    t06 (sibling): in compliance with the manner prescribed in subsection 1 [NRS-484B-257-1]
    t07 (condition): prior to entering an intersection
    t08 (condition): if a stop sign or a yield sign is erected at one or more entrances thereto
    t09 (condition): although not a part of a through highway
    t11 (obligation): and shall proceed cautiously, yielding to vehicles not so obligated to stop or yield
    t12 (condition): and which are within the intersection
    t13 (condition): or approaching so closely
    t14 (standard): as to constitute an immediate hazard
    t15 (condition): during the time such driver is moving across or within the intersection

  Elements (span → atoms, derived):
    t01: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    t02: atoms ['st.intersection'], derived ['drv.control.stop_go_signal_operating']
    t04: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t05: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    t07: atoms ['rel.occupies', 'st.intersection'], derived []
    t08: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.lane', 'st.travel_region', 'st.intersection'], derived []
    t09: atoms ['st.highway', 'st.intersection'], derived ['drv.road.priority_way_at']
    t11: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.lane_enters', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.road.yield_controlled_carrier']
    t12: atoms ['rel.occupies', 'st.intersection', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived []
    t13: atoms ['rel.occupies', 'st.lane', 'st.travel_region', 'st.lane_enters', 'st.intersection'], derived []
    t15: atoms ['rel.occupies', 'st.intersection'], derived []

  How each is written:
    t04: the class, ru_aggregate s DEF-NRS-484A-320::vehicle.
    t07/t15: some intersection x (existsRegion intersection) that s occupies now and has occupied
      at every observation since one at which it occupied an approach carrier into x (`since`).
    t05/t08: that carrier is governed (dev_governs) by a stop sign or a yield sign (device
      quantifiers by kind); the carrier is taken lanes first (st.lane_enters contract): a lane s
      occupies entering x, or a travel region of another kind entering x while no lane s occupies
      enters x.
    t09: no highway h with drv_road_priority_way_at x h.
    t02: not drv_control_stop_go_signal_operating x (lifts_duty, negated, part of x's selection).
    t01: not (s a member of DEF-NRS-484A-285::traffic and a human direction device with role
      police_officer governs a travel region s occupies) — lifts_duty, negated, applicability only.
    t11–t14: the obligation repeats x's whole selection (rule 3c): wherever some other vehicle v
      (ru_aggregate v DEF-NRS-484A-320::vehicle) is in conflict with s at x, s is at rest
      (drv_motion_at_rest, p.halt_speed_tolerance). Conflict: (a) v occupies x and has since it
      occupied an approach carrier into x that is not yield-controlled
      (drv_road_yield_controlled_carrier false; lanes first), and the closest approach of s and v
      falls within p.conflict_horizon at a centre distance below p.conflict_clearance; or (b) v does
      not occupy x, occupies such an approach carrier, and the closest approach falls within
      p.yield_critical_gap below p.conflict_clearance (t14's operationalization).
    The case unobligated_vehicle_conflict has `when` = the situation (x selected and some v in
    conflict) and `shown` = s at rest; the obligation is `when → shown`.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

def vX : Arg := .var "x"
def vV : Arg := .var "v"

/-- `u`'s footprint overlaps region `r` (rel.occupies). -/
def occ (u r : String) : Formula := .atom "rel_occupies" [.var u, .var r] []

/-- Carrier `c` is an approach into intersection `x` (st.lane_enters). -/
def enters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []

/-- t05/t08: a stop sign or a yield sign governs carrier `c` (dev.governs). -/
def signGoverned (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d1" (.atom "dev_governs" [.var "d1", .var c] []))
      (.existsDevice (.lit "yield_sign") "d2" (.atom "dev_governs" [.var "d2", .var c] []))

/-- Road user `u` occupies an approach carrier `c` into `x` of which `P` holds, the carriers taken
    lanes first (st.lane_enters): a lane `u` occupies that enters `x`, or a travel region of another
    kind entering `x` while no lane `u` occupies enters `x`. -/
def approachWith (u x c l : String) (P : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") c (.and (occ u c) (.and (enters c x) P)))
      (.and (.existsRegion (.lit "travel_region") c (.and (occ u c) (.and (enters c x) P)))
            (.not (.existsRegion (.lit "lane") l (.and (occ u l) (enters l x)))))

/-- The selection of the intersection `x` (free in this formula): t07/t15 s overlaps x and has
    overlapped it at every observation since one at which it occupied a sign-governed approach
    carrier into x (t05, t08); t09 no highway is the way with priority at x; t02 no stop-and-go
    signal is in operation at x. -/
def selected : Formula :=
  .and (occ "s" "x")
    (.and (.since (occ "s" "x") (approachWith "s" "x" "c" "l" (signGoverned "c")))
      (.and (.not (.existsRegion (.lit "highway") "h"
                (.derived "drv_road_priority_way_at" [vX, .var "h"] [])))
            (.not (.derived "drv_control_stop_go_signal_operating" [vX] []))))

/-- t01: traffic (the subject, a member of DEF-NRS-484A-285::traffic) is being controlled by a
    police officer: a police officer's direction governs a travel region s occupies. -/
def policeControl : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
    (.existsDevice (.lit "human_direction") "dp"
      (.and (.atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (occ "s" "r") (.atom "dev_governs" [.var "dp", .var "r"] [])))))

/-- t11: `v`'s approach carrier into `x` is not yield-controlled ("not so obligated"). -/
def unobligatedApproach : Formula :=
  approachWith "v" "x" "c2" "l2"
    (.not (.derived "drv_road_yield_controlled_carrier" [.var "c2"] []))

/-- t12/t14: the centres of s and v approach within `horizon` to below the conflict clearance. -/
def closeWithin (horizon : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vV] [horizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vV] [horizon]) .lt pConflictClearance)

/-- t11–t14: `v`, a vehicle other than s not so obligated, is in conflict with s at `x`:
    (a) within x since it entered from an approach not yield-controlled, approaching within the
    conflict horizon; (b) on such an approach, not in x, approaching within the critical gap. -/
def conflict : Formula :=
  .and (.not (.same vV vS))
    (.and (.atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-320::vehicle"] [])
      (.or (.and (occ "v" "x")
              (.and (.since (occ "v" "x") unobligatedApproach) (closeWithin pConflictHorizon)))
           (.and (.not (occ "v" "x"))
              (.and unobligatedApproach (closeWithin pYieldCriticalGap)))))

/-- The situation of the case: some selected intersection with a vehicle in conflict with s. -/
def situation : Formula :=
  .existsRegion (.lit "intersection") "x" (.and selected (.existsUser "v" conflict))

/-- t11: s at rest (drv.motion.at_rest). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: t01 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer; t02 (exception, lifts_duty: negated): or a traffic-control signal; t05 (condition): shall stop in obedience to a stop sign or yield in compliance with a yield sign; t07 (condition): prior to entering an intersection; t08 (condition): if a stop sign or a yield sign is erected at one or more entrances thereto; t09 (condition): although not a part of a through highway; t12 (condition): and which are within the intersection; t13 (condition): or approaching so closely; t15 (condition): during the time such driver is moving across or within the intersection -/
def applicability : Formula :=
  .and (.existsRegion (.lit "intersection") "x" selected) (.not policeControl)

/-- Obligation: t11 (obligation): and shall proceed cautiously, yielding to vehicles not so obligated to stop or yield; t14 (standard): as to constitute an immediate hazard -/
def obligation : Formula := .implies situation atRest

def rule : Rule :=
  { id := "NRS_484B_257_2_o2"
    laws := ["NRS-484B-257-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "unobligated_vehicle_conflict"
          kind := .requires .halt
          shown := atRest
          when := situation } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "so closely as to constitute an immediate hazard"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_critical_gap", "p.conflict_clearance"]
          convention := "gap acceptance at a stop-controlled approach: a vehicle not obliged to stop whose centres and the subject's approach within the critical headway to a centre distance below the conflict clearance leaves no acceptable gap, an immediate hazard"
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_2_o2
