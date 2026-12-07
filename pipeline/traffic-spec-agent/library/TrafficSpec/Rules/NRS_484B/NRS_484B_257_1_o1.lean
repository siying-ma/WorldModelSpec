/-
  NRS_484B_257_1_o1 — NRS-484B-257-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    ex (exception): Except when traffic is being controlled by a police officer or a traffic-control signal
    b1 (boilerplate): 1. When
    t (trigger): proper signs have been erected
    subj (subject): the driver of a vehicle
    ob1 (obligation): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway
    ca (sibling): After having stopped or, in the event of a yield sign, slowed or stopped,
    ob2 (sibling): the driver shall yield
    std (sibling): the right-of-way
    c1 (sibling): to other vehicles which have entered the intersection from such through highway
    c2 (sibling): or which are approaching
    std2 (sibling): so closely on such through highway as to constitute an immediate hazard
    c3 (sibling): during the time such driver is moving across or within the intersection

  Elements (span → atoms, derived):
    ex: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.control.stop_go_signal_operating']
    t: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'rel.occupies', 'st.lane_enters', 'st.travel_region', 'st.intersection'], derived []
    subj: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    ob1: atoms ['rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.region_geometry', 'st.stop_line', 'st.on_way', 'st.highway', 'prim.region_offset_along', 'prim.closest_approach_within', 'prim.closest_approach_distance'], derived ['drv.motion.at_rest', 'drv.position.enters_region', 'drv.road.priority_way_at']

  How each span is written.
    subj: the binder class `ru_aggregate s "DEF-NRS-484A-320::vehicle"`; the driver is read through the
      vehicle's motion (the record's observable reading).
    t (the selection): an intersection x (`existsRegion intersection`) that s enters at the observation
      (`drv_position_enters_region s x`), and a carrier c (`existsRegion travel_region`) that enters x
      (`st_lane_enters c x`), that s occupied at the observation before the entry
      (`since (occupies s x) (occupies s c ∧ ¬occupies s x)`: at an entry, this is exactly "s on c and not
      in x at the previous observation"), and that a stop sign or a yield sign governs
      (`existsDevice stop_sign/yield_sign d. dev_governs d c`).
    ex (lifts_duty): s, a member of the traffic (`ru_aggregate s "DEF-NRS-484A-285::traffic"`), is
      controlled where a human direction device in the role police_officer governs x or c, or where
      `drv_control_stop_go_signal_operating x` holds. It speaks of the selected x and c, so (rule 3c) it is
      part of the selection: negated in the applicability for the pair, and again for each pair the
      obligation quantifies over.
    ob1: owed through every selected pair (∀x ∀c, the whole selection and the exception repeated).
      The halt is due where a stop sign governs c, or where some vehicle v other than s (`ru_aggregate v
      vehicle`, `¬same v s`) on the through highway h is in conflict at the entry: `priority_way_at x h`,
      c not on h (`¬st_on_way c h`), v either within x having come from a carrier a on h (v occupies x
      and, since its stay in x began, the observation before it found v on a and not in x) or outside x
      on a carrier a on h that enters x; and `prim_closest_approach_within s v horizon` with
      `prim_closest_approach_distance s v horizon < clearance`. Otherwise the yield approach complies.
      Place: a stop line marked on the pavement recorded as marking c (`st_stop_line_marked_by L
      pavement`, `st_entrance_of L c`); where none is (decided only where the lists are complete), a
      crosswalk recorded as marking c; where none is, x itself (its entrance end on c).
      Act at place P: s occupies c, is at rest (`drv_motion_at_rest`, p.halt_speed_tolerance), its
      reference point lies short of P along c's direction (`prim_region_offset_along s P c ≥ 0`), its
      body is within p.stop_point_tolerance of P (`st_region_geometry_distance s P`), and, for a
      crosswalk or x, its footprint does not overlap P.
      Search, judged at the entry: `act P ∨ rises ¬(since (¬enters s x ∧ ¬upstream P) (act P))`.
      The `since` is false at the entry unless the act is there (the entry itself bounds it), so its
      falling at the entry reads it at the observation before: the act at some observation after the
      approach start and after the previous entry of s into x (each ending the search, nothing else
      doing so). `upstream P` is the approach start: s on a carrier a that P is recorded as marking (for
      x: a carrier entering x) with P ahead along a (offset > 0) and its body farther from P than the
      tolerance (being off P follows from a positive distance, so it is not written apart).
      The recording's start ends nothing of its own: `since` is false where neither the act nor a
      bound is recorded, so the recording alone decides (the history_boundary witness). Where the act
      at the entry observation itself is unknown, Kleene's `or` leaves the search unknown even where an
      earlier act is found.

  Choice the record left open (declared as a narrowing on ob1):
    - Where several pavement stop lines (or crosswalks) are recorded as marking c, the act at any one
      of them meets the duty.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- A conjunction of a list (`tt` for none). -/
def ands : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: φs => .and φ (ands φs)

def occ (who r : String) : Formula := .atom "rel_occupies" [.var who, .var r] []

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

-- ------------------------------------------------------------------------------------------
-- The selection (t, with ex negated): the intersection entered and the approach carrier.
-- ------------------------------------------------------------------------------------------

/-- s enters x at the observation. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, .var "x"] []

/-- c enters x. -/
def carrierEntersX : Formula := .atom "st_lane_enters" [.var "c", .var "x"] []

/-- At the entry: s occupied c, and not x, at the observation before. -/
def approachedThroughC : Formula :=
  .since (occ "s" "x") (.and (occ "s" "c") (.not (occ "s" "x")))

/-- A device of the kind governs c. -/
def governedBy (kind : String) : Formula :=
  .existsDevice (.lit kind) "d" (.atom "dev_governs" [.var "d", .var "c"] [])

def stopSignOnC : Formula := governedBy "stop_sign"
def yieldSignOnC : Formula := governedBy "yield_sign"

/-- ex: the traffic s belongs to is controlled at x or on c by a police officer, or by a
    traffic-control signal in stop-and-go operation for x. -/
def controlled : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
    (.or
      (.existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "police_officer"] [])
          (.or (.atom "dev_governs" [.var "d", .var "x"] [])
               (.atom "dev_governs" [.var "d", .var "c"] []))))
      (.derived "drv_control_stop_go_signal_operating" [.var "x"] []))

/-- The pair (x, c) the duty is owed through, the exception excluded. -/
def selectedPair : Formula :=
  ands [entersX, carrierEntersX, approachedThroughC, .or stopSignOnC yieldSignOnC, .not controlled]

/-- Applicability: ex (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal; t (trigger): proper signs have been erected -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (.existsRegion (.lit "travel_region") "c" selectedPair)

-- ------------------------------------------------------------------------------------------
-- ob1: when the halt is due on a yield-sign approach.
-- ------------------------------------------------------------------------------------------

/-- At the entry, a vehicle v other than s on the through highway h of x (c not on h) has a closest
    approach with s within the conflict horizon below the conflict clearance. -/
def throughConflict : Formula :=
  .existsUser "v" (ands
    [ .not (.same (.var "v") vS)
    , .atom "ru_aggregate" [.var "v", .lit "DEF-NRS-484A-320::vehicle"] []
    , .derived "prim_closest_approach_within" [vS, .var "v"] [pConflictHorizon]
    , .cmp (.quantity "prim_closest_approach_distance" [vS, .var "v"] [pConflictHorizon]) .lt pConflictClearance
    , .existsRegion (.lit "highway") "h" (ands
        [ .derived "drv_road_priority_way_at" [.var "x", .var "h"] []
        , .not (.atom "st_on_way" [.var "c", .var "h"] [])
        , .existsRegion (.lit "travel_region") "a" (.and
            (.atom "st_on_way" [.var "a", .var "h"] [])
            (.or
              -- within x, having entered it from a
              (.and (occ "v" "x") (.since (occ "v" "x") (.and (occ "v" "a") (.not (occ "v" "x")))))
              -- outside x, on a, which enters x
              (ands [.not (occ "v" "x"), occ "v" "a", .atom "st_lane_enters" [.var "a", .var "x"] []]))) ]) ])

-- ------------------------------------------------------------------------------------------
-- ob1: the place and the act, searched back from the entry.
-- ------------------------------------------------------------------------------------------

def offsetAlong (p carrier : String) : Term :=
  .quantity "prim_region_offset_along" [vS, .var p, .var carrier] []

def gapTo (p : String) : Term := .measure "st_region_geometry_distance" [vS, .var p]

def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- The act at place `p`: s on c, at rest, short of `p` along c, within the stop-point tolerance
    of it, and, where `clear`, not overlapping it. -/
def act (p : String) (clear : Bool) : Formula :=
  ands ([ occ "s" "c", atRest
        , .cmp (offsetAlong p "c") .ge zeroMetres
        , .cmp (gapTo p) .le pStopPointTolerance ]
        ++ (if clear then [.not (occ "s" p)] else []))

/-- The approach start: s on a carrier `a` the place is recorded as marking (`marks`, over `a`),
    upstream of the place and outside the stopping zone. -/
def upstream (p : String) (marks : Formula) : Formula :=
  .existsRegion (.lit "travel_region") "a" (ands
    [ marks, occ "s" "a"
    , .cmp (offsetAlong p "a") .gt zeroMetres
    , .cmp (gapTo p) .gt pStopPointTolerance ])

/-- The act back from an observation, bounded by the approach start and by an entry of s into x:
    at an entry this is the act at the entry itself (the entry bounds the search there). -/
def actSince (p : String) (marks : Formula) (clear : Bool) : Formula :=
  .since (.and (.not entersX) (.not (upstream p marks))) (act p clear)

/-- The act found back from the entry: at the entry itself, or, at the observation before it (where
    `actSince` held and no longer holds at the entry), back to the approach start or the previous
    entry. -/
def search (p : String) (marks : Formula) (clear : Bool) : Formula :=
  .or (act p clear) (.rises (.not (actSince p marks clear)))

def lineMarksC : Formula :=
  .and (.atom "st_stop_line_marked_by" [.var "L", .lit "pavement"] [])
       (.atom "st_entrance_of" [.var "L", .var "c"] [])

def crosswalkMarksC : Formula := .atom "st_entrance_of" [.var "K", .var "c"] []

/-- The halt at the place the marks of c fix. -/
def haltAtPlace : Formula :=
  .or
    (.existsRegion (.lit "stop_line") "L"
      (.and lineMarksC (search "L" (.atom "st_entrance_of" [.var "L", .var "a"] []) false)))
    (.and (.not (.existsRegion (.lit "stop_line") "L" lineMarksC))
      (.or
        (.existsRegion (.lit "crosswalk") "K"
          (.and crosswalkMarksC (search "K" (.atom "st_entrance_of" [.var "K", .var "a"] []) true)))
        (.and (.not (.existsRegion (.lit "crosswalk") "K" crosswalkMarksC))
          (search "x" (.atom "st_lane_enters" [.var "a", .var "x"] []) true))))

/-- Obligation: ob1 (obligation): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x" (.forallRegion (.lit "travel_region") "c"
    (.implies selectedPair
      (.implies (.or stopSignOnC throughConflict) haltAtPlace)))

def rule : Rule :=
  { id := "NRS_484B_257_1_o1"
    laws := ["NRS-484B-257-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "ob1"
          why := "Where several pavement stop lines, or several crosswalks, are recorded as marking the approach carrier, a halt at any one of them meets the duty."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_1_o1
