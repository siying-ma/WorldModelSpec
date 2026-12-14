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
    t07: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    t08: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.lane', 'st.travel_region', 'st.intersection'], derived []
    t09: atoms ['st.highway', 'st.intersection'], derived ['drv.road.priority_way_at']
    t11: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.lane_enters', 'st.intersection'], derived ['drv.motion.at_rest', 'drv.road.yield_controlled_carrier']
    t12: atoms ['rel.occupies', 'st.intersection', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived []
    t13: atoms ['rel.occupies', 'st.lane', 'st.travel_region', 'st.lane_enters', 'st.intersection'], derived []
    t15: atoms ['rel.occupies', 'st.intersection'], derived []

  How each span is written:
    t04  clsS: ru_aggregate(s, DEF-NRS-484A-320::vehicle).
    t05/t08  `subjectApproach`: a travel region c that s occupies, that enters x (st_lane_enters c x),
         taken lanes first (c is a lane, or s occupies no lane entering x), governed (dev_governs) by a
         stop sign or a yield sign (device quantifiers of those kinds).
    t07/t15  `stayFromApproach`: s has overlapped x at every observation since one at which it
         occupied such a carrier (`since`, as the record's applicability states); the entry
         (drv.position.enters_region) is the observation of that kind that rises into x. Since the
         record's applicability counts any observation on the approach (and its halt control has s at
         rest throughout, so no entry can be recorded there), the entry is written as an alternative
         observation of the same kind, which adds nothing to the approach observation itself.
    t09  `noPriorityWay`: no highway h of the scene is the way with priority at x
         (drv.road.priority_way_at x h).
    t02  `noStopGoSignal`: not drv.control.stop_go_signal_operating x (lifts_duty, negated); it
         speaks of x itself, so it is part of the selection of x and is carried again in the
         obligation's re-selection (rule 3c).
    t01  `policeDirection`: s is of DEF-NRS-484A-285::traffic and a human direction with role
         police_officer governs a travel region s occupies (lifts_duty, negated in the
         applicability only: it speaks of the road user, not of x).
    t11  the obligation: for every selected x, s at rest (drv.motion.at_rest, p.halt_speed_tolerance)
         or no vehicle v other than s (ru_aggregate vehicle, `same` excluded) in conflict with it.
         "not so obligated": the approach carrier v occupies, or entered x from (lanes first, never x
         itself), is no drv.road.yield_controlled_carrier.
    t12  (a): v overlaps x and has overlapped x since an observation on such a carrier; the centres
         approach within p.conflict_horizon to below p.conflict_clearance.
    t13/t14  (b): v is on such a carrier and does not overlap x; the centres approach within
         p.yield_critical_gap to below p.conflict_clearance (the operationalization).
         The `since` over v's stay reduces to the carrier observation now when v is not in x, so
         (a) and (b) share one `since` and differ by v's occupancy of x.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"
def vX : Arg := .var "x"
def vV : Arg := .var "v"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-- A road user's footprint overlaps a region. -/
def occ (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []

/-- Carrier `c` is an approach into intersection `i`. -/
def entersInto (c i : String) : Formula := .atom "st_lane_enters" [.var c, .var i] []

/-- Lanes first: `c` is a lane, or `who` occupies no lane that enters `i`. -/
def approachGuard (who c i l l0 : String) : Formula :=
  .or (.existsRegion (.lit "lane") l0 (.same (.var l0) (.var c)))
      (.not (.existsRegion (.lit "lane") l (.and (occ who l) (entersInto l i))))

/-- t05/t08: a stop sign or a yield sign governs carrier `c`. -/
def signGoverned (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "d1" (.atom "dev_governs" [.var "d1", .var c] []))
      (.existsDevice (.lit "yield_sign") "d2" (.atom "dev_governs" [.var "d2", .var c] []))

/-- t05/t08: s occupies an approach carrier into x governed by a stop or a yield sign. -/
def subjectApproach : Formula :=
  .existsRegion (.lit "travel_region") "c"
    (.and (occ "s" "c")
      (.and (entersInto "c" "x")
        (.and (approachGuard "s" "c" "x" "l" "l0") (signGoverned "c"))))

/-- t07: s enters x. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- t07/t15: s has overlapped x at every observation since one at which it occupied such a carrier
    (that observation, or its entry into x from it). -/
def stayFromApproach : Formula :=
  .since (occ "s" "x") (.or subjectApproach (.and entersX subjectApproach))

/-- t09: no highway is the way with priority at x. -/
def noPriorityWay : Formula :=
  .not (.existsRegion (.lit "highway") "h" (.derived "drv_road_priority_way_at" [vX, .var "h"] []))

/-- t02 (lifts_duty, negated): no traffic-control signal in stop-and-go operation at x. -/
def noStopGoSignal : Formula := .not (.derived "drv_control_stop_go_signal_operating" [vX] [])

/-- The selection of x: s within x since its sign-controlled approach, no through highway, no
    stop-and-go signal. -/
def selected : Formula :=
  .and (occ "s" "x") (.and stayFromApproach (.and noPriorityWay noStopGoSignal))

/-- t01: traffic (s) controlled by a police officer's direction governing a region s occupies. -/
def policeDirection : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
    (.existsDevice (.lit "human_direction") "dp"
      (.and (.atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] [])
        (.existsRegion (.lit "travel_region") "rp"
          (.and (occ "s" "rp") (.atom "dev_governs" [.var "dp", .var "rp"] [])))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: t01 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer; t02 (exception, lifts_duty: negated): or a traffic-control signal; t05 (condition): shall stop in obedience to a stop sign or yield in compliance with a yield sign; t07 (condition): prior to entering an intersection; t08 (condition): if a stop sign or a yield sign is erected at one or more entrances thereto; t09 (condition): although not a part of a through highway; t12 (condition): and which are within the intersection; t13 (condition): or approaching so closely; t15 (condition): during the time such driver is moving across or within the intersection -/
def applicability : Formula :=
  .and (.existsRegion (.lit "intersection") "x" selected) (.not policeDirection)

/-- t11: v occupies an approach carrier into x (lanes first, never x itself) that is not
    yield-controlled: "not so obligated to stop or yield". -/
def unobligatedApproach : Formula :=
  .existsRegion (.lit "travel_region") "c2"
    (.and (occ "v" "c2")
      (.and (.not (.same (.var "c2") vX))
        (.and (entersInto "c2" "x")
          (.and (approachGuard "v" "c2" "x" "l2" "l3")
            (.not (.derived "drv_road_yield_controlled_carrier" [.var "c2"] []))))))

/-- The centres of s and v approach within `horizon` to below the conflict clearance. -/
def near (horizon : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, vV] [horizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vS, vV] [horizon]) .lt pConflictClearance)

/-- t11–t14: v, a vehicle other than s not so obligated, is (a) within x and in conflict within the
    conflict horizon, or (b) approaching on its carrier so closely as to be an immediate hazard. -/
def conflict : Formula :=
  .and (.atom "ru_aggregate" [vV, .lit "DEF-NRS-484A-320::vehicle"] [])
    (.and (.not (.same vV vS))
      (.and (.since (occ "v" "x") unobligatedApproach)
        (.or (.and (occ "v" "x") (near pConflictHorizon))
             (.and (.not (occ "v" "x")) (near pYieldCriticalGap)))))

/-- t11: s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Obligation: t11 (obligation): and shall proceed cautiously, yielding to vehicles not so obligated to stop or yield; t14 (standard): as to constitute an immediate hazard -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies selected (.or atRest (.not (.existsUser "v" conflict))))

/-- The case's situation: a selected x and a vehicle not so obligated in conflict with s. -/
def caseWhen : Formula :=
  .existsRegion (.lit "intersection") "x" (.and selected (.existsUser "v" conflict))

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
          when := caseWhen } ]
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
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_2_o2
