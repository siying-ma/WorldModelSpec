/-
  NRS_484B_257_1_o2 — NRS-484B-257-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s01 (exception): Except when traffic is being controlled by a police officer
    s02 (exception): or a traffic-control signal
    s03 (boilerplate): 1.
    s04 (trigger): When proper signs have been erected
    s05 (subject): the driver of a vehicle
    s06 (sibling): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway
    s07 (condition): After having stopped or, in the event of a yield sign, slowed or stopped
    s08 (obligation): the driver shall yield the right-of-way
    s09 (condition): to other vehicles which have entered the intersection from such through highway
    s10 (condition): or which are approaching so closely on such through highway
    s11 (standard): as to constitute an immediate hazard
    s12 (condition): during the time such driver is moving across or within the intersection

  Elements (span → atoms, derived):
    s01: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    s02: atoms ['st.intersection'], derived ['drv.control.stop_go_signal_operating']
    s04: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.lane_enters', 'st.intersection', 'st.highway'], derived ['drv.road.priority_way_at']
    s05: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s08: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection'], derived ['drv.motion.at_rest']
    s09: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane', 'st.travel_region', 'st.lane_enters', 'st.on_way', 'st.highway', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.road.priority_way_at']
    s10: atoms ['rel.occupies', 'st.lane', 'st.travel_region', 'st.lane_enters', 'st.on_way', 'st.highway', 'st.intersection'], derived []
    s12: atoms ['rel.occupies', 'st.intersection'], derived []

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_1_o2

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pYieldCriticalGap : Term := .param "p.yield_critical_gap"

def zeroMetres : Term := .lit Q.zero .metre

/-! ## How each span is written

  s05 / s08 (subject): `s` is a member of the admitted aggregate DEF-NRS-484A-320::vehicle
    (`ru_aggregate`); "the driver" is read through the vehicle's motion (the plan's narrowing).
  s12 (condition): the duty is judged at every observation at which `s`'s footprint overlaps an
    intersection `x` (`rel_occupies s x`).
  s04 (trigger): `s` has overlapped `x` at every observation since one at which it occupied an
    approach carrier `c` into `x` (`st_lane_enters c x`) governed (`dev_governs`) by a stop sign or a
    yield sign (`.since`). The carrier is taken as the `st.lane_enters` contract and the record's
    applicability say: a lane (`existsRegion lane`) first; a travel region of another kind (not an
    intersection, `st_intersection`) only where `s` occupies no lane entering `x`. Some highway `h`
    is the way with priority at `x` (`drv_road_priority_way_at x h`).
  s01 (exception, lifts_duty): negated in the applicability alone: `s` is traffic
    (DEF-NRS-484A-285::traffic) and a police officer's direction (`human_direction` device, role
    `police_officer`) governs a travel region `s` occupies. It speaks of a region `s` occupies, not
    of `x`, so it is no part of `x`'s selection.
  s02 (exception, lifts_duty): `drv_control_stop_go_signal_operating x`, negated. It speaks of the
    selected intersection itself, so it is part of `x`'s selection and is carried again in the
    obligation and in the case.
  s09 (condition, limb a): some vehicle `v` other than `s` (`.same` negated; `ru_aggregate`
    vehicle) overlaps `x` and has overlapped it at every observation since one at which it occupied
    an approach carrier into `x` lying on `h` (`st_on_way c h`), the carrier taken lanes first as
    for `s` (the `st.lane_enters` contract); and `s` and `v` approach within `p.conflict_horizon` to
    a closest-approach centre distance below `p.conflict_clearance`.
  s10 / s11 (condition and standard, limb b): `v` overlaps an approach carrier into `x` lying on
    `h` and does not overlap `x`, and `s` and `v` approach within `p.yield_critical_gap` to a centre
    distance below `p.conflict_clearance` (the node's operationalization).
  s08 (obligation): where such a `v` exists for the selected `x` and `h` (the whole selection of
    `x` written again: occupancy, entry since a governed approach, no stop-and-go signal, the
    priority way), `s` is at rest (`drv_motion_at_rest`, `p.halt_speed_tolerance`).
  s07: the node's residue.
  The closest-approach primitives are read with `s` first and `v` second; they are symmetric.
  The case `through_vehicle_conflict` holds where the obligation's antecedent holds; it requires
  the halt the obligation requires. The purpose is `deviceInstruction`.
-/

def occ (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []
def enters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def onWay (c h : String) : Formula := .atom "st_on_way" [.var c, .var h] []
def isIntersection (r : String) : Formula := .atom "st_intersection" [.var r] []
def vehicle (who : String) : Formula := .atom "ru_aggregate" [.var who, .lit "DEF-NRS-484A-320::vehicle"] []
def traffic (who : String) : Formula := .atom "ru_aggregate" [.var who, .lit "DEF-NRS-484A-285::traffic"] []

/-- A stop sign or a yield sign governs carrier `c` (s04). -/
def governedBySign (c : String) : Formula :=
  .or (.existsDevice (.lit "stop_sign") "dStop" (.atom "dev_governs" [.var "dStop", .var c] []))
      (.existsDevice (.lit "yield_sign") "dYield" (.atom "dev_governs" [.var "dYield", .var c] []))

/-- `who` occupies an approach carrier `c` into `x` satisfying `cond c`: a lane first; a carrier of
    another kind (no intersection) only where `who` occupies no lane entering `x`. -/
def approachCarrier (who x c l : String) (cond : String → Formula) : Formula :=
  .or
    (.existsRegion (.lit "lane") c (.and (occ who c) (.and (enters c x) (cond c))))
    (.existsRegion (.lit "travel_region") c
      (.and (.not (isIntersection c))
        (.and (occ who c)
          (.and (enters c x)
            (.and (cond c)
              (.not (.existsRegion (.lit "lane") l (.and (occ who l) (enters l x)))))))))

/-- s12, s04, s02: the selection of the intersection `x` the subject is in. -/
def selX (x : String) : Formula :=
  .and (occ "s" x)
    (.and (.since (occ "s" x) (approachCarrier "s" x "c" "l" governedBySign))
      (.not (.derived "drv_control_stop_go_signal_operating" [.var x] [])))

def priorityWay (x h : String) : Formula := .derived "drv_road_priority_way_at" [.var x, .var h] []

/-- s01: traffic controlled by a police officer: a police officer's direction governs a travel
    region `s` occupies. -/
def policeDirecting : Formula :=
  .and (traffic "s")
    (.existsRegion (.lit "travel_region") "rPol"
      (.and (occ "s" "rPol")
        (.existsDevice (.lit "human_direction") "dPol"
          (.and (.atom "dev_human_direction_role" [.var "dPol", .lit "police_officer"] [])
            (.atom "dev_governs" [.var "dPol", .var "rPol"] [])))))

/-- s09 / s11: `s` and `v` approach within horizon `hz` to a centre distance below the clearance. -/
def closeWithin (hz : Term) : Formula :=
  .and (.derived "prim_closest_approach_within" [vS, .var "v"] [hz])
    (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "v"] [hz]) .lt pConflictClearance)

/-- s09 / s10 / s11: vehicle `v` other than `s` in conflict with it at `x`, through highway `h`. -/
def conflict (x h : String) : Formula :=
  .and (.not (.same (.var "v") vS))
    (.and (vehicle "v")
      (.or
        -- (a) entered x from a carrier of h, and within x
        (.and (occ "v" x)
          (.and (.since (occ "v" x) (approachCarrier "v" x "cv" "lv" (fun c => onWay c h)))
            (closeWithin pConflictHorizon)))
        -- (b) approaching on a carrier of h into x, not yet in x: immediate hazard
        (.and (approachCarrier "v" x "cw" "lw" (fun c => onWay c h))
          (.and (.not (occ "v" x))
            (closeWithin pYieldCriticalGap)))))

/-- The situation of the duty: the node applies at `x` with priority way `h`, and some vehicle `v`
    is in conflict with `s`. -/
def conflictSituation : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and (selX "x")
      (.existsRegion (.lit "highway") "h"
        (.and (priorityWay "x" "h")
          (.existsUser "v" (conflict "x" "h")))))

def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := vehicle "s"

/-- Applicability: s01 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer; s02 (exception, lifts_duty: negated): or a traffic-control signal; s04 (trigger): When proper signs have been erected; s07 (condition): After having stopped or, in the event of a yield sign, slowed or stopped; s09 (condition): to other vehicles which have entered the intersection from such through highway; s10 (condition): or which are approaching so closely on such through highway; s12 (condition): during the time such driver is moving across or within the intersection -/
def applicability : Formula :=
  .and (.not policeDirecting)
    (.existsRegion (.lit "intersection") "x"
      (.and (selX "x")
        (.existsRegion (.lit "highway") "h" (priorityWay "x" "h"))))

/-- Obligation: s08 (obligation): the driver shall yield the right-of-way; s11 (standard): as to constitute an immediate hazard -/
def obligation : Formula := .implies conflictSituation atRest

def rule : Rule :=
  { id := "NRS_484B_257_1_o2"
    laws := ["NRS-484B-257-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    cases :=
      [ { name := "through_vehicle_conflict"
          kind := .requires .halt
          shown := atRest
          when := conflictSituation } ]
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "so closely ... as to constitute an immediate hazard"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.yield_critical_gap", "p.conflict_clearance"]
          convention := "gap acceptance at a two-way stop-controlled intersection: a through-highway vehicle whose centres and the subject's approach within the critical headway to a centre distance below the conflict clearance (about a half-length plus a half-width) leaves the subject no acceptable gap, an immediate hazard"
          surrogate := false } ]
    residues := ["Words of order: they place the yield after the stop or slowing that NRS_484B_257_1_o1 judges. A driver who did not stop owes the same yield in the intersection, and the stop itself is judged by o1, so the duty to yield is the same whether or not these words hold."]  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_1_o2
