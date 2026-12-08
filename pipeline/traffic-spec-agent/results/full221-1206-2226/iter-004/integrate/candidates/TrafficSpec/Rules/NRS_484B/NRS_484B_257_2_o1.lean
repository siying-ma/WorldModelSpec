/-
  NRS_484B_257_2_o1 — NRS-484B-257-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    a (exception): Except when traffic is being controlled by a police officer or a traffic-control signal
    b (subject): 2. The driver of a vehicle
    c (obligation): shall stop in obedience to a stop sign or yield in compliance with a yield sign
    d (reference): in compliance with the manner prescribed in subsection 1 [NRS-484B-257-1]
    e (trigger): prior to entering an intersection
    f (condition): if a stop sign or a yield sign is erected at one or more entrances thereto
    g (condition): although not a part of a through highway
    h (sibling): and shall proceed
    i (sibling): cautiously
    j (sibling): yielding to vehicles not so obligated to stop or yield
    k (sibling): and which are within the intersection
    l (sibling): or approaching
    m (sibling): so closely as to constitute an immediate hazard
    n (sibling): during the time such driver is moving across or within the intersection

  Elements (span → atoms, derived):
    a: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.control.stop_go_signal_operating']
    b: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    c: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.travel_region', 'st.intersection', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.lane_direction', 'prim.region_offset_along', 'st.region_geometry', 'rel.occupies', 'prim.closest_approach_within', 'prim.closest_approach_distance', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived ['drv.motion.at_rest', 'drv.road.yield_controlled_carrier']
    e: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    f: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'st.travel_region', 'rel.occupies', 'st.intersection'], derived []
    g: atoms ['st.highway', 'st.on_way', 'st.intersection'], derived ['drv.road.priority_way_at']

  Compositions (span → node, as, map):
    d: NRS_484B_257_1_o1 as compliance map {'s': 's'}

  No effect (span → node, reason; no formula reads it, its witnesses evaluate it beside this rule):
    d: NRS_484B_257_1_o2 cumulative map {'s': 's'} — witnesses no_effect_1_complied, no_effect_1_broken

  How each span is written:
    b: the class of s, ru_aggregate s "DEF-NRS-484A-320::vehicle".
    e: an intersection x that s enters here (drv.position.enters_region s x); the carrier c is a
       travel region with st_lane_enters c x that s occupied at the observation before the entry,
       written `since (s occupies x) (s occupies c ∧ ¬ s occupies x)`, which at an entry is exactly
       c's occupancy at the observation before (no "previous" operator; the enters/leaves concept
       bodies are not restated).
    f: a stop sign or a yield sign governs c (dev.governs under existsDevice of each kind).
    g: no highway h with st_on_way x h has drv.road.priority_way_at x h (in the obligation's
       re-selection, no highway h has drv.road.priority_way_at x h: the concept requires x on h,
       so the two are the same selection).
    a (lifts_duty, negated in the applicability and, per selected (x, c), in part (ii)): a device of
       kind human_direction with role police_officer governing x or c while some road user of
       DEF-NRS-484A-285::traffic occupies a travel region it governs; or
       drv.control.stop_go_signal_operating x.
    d (compliance): part (i) is `.rule "NRS_484B_257_1_o1" [s ↦ s]`, never inlined.
    c: part (ii), for every selected (x, c) that a yield sign and no stop sign governs, where some
       vehicle v ≠ s within x, or on a carrier entering x that is not
       drv.road.yield_controlled_carrier, has prim.closest_approach_within s v (p.conflict_horizon)
       and prim.closest_approach_distance ≤ p.conflict_clearance: the act is found by the bounded
       search. Act: drv.motion.at_rest, s occupies c, prim.region_offset_along (s, place, c) ≥ 0,
       st_region_geometry_distance ≤ p.stop_point_tolerance, the place being a pavement stop line
       marking c (st_stop_line_marked_by, st_entrance_of), else (lists complete, none) a crosswalk
       marking c with s off it, else c's entrance end at x with s off x.
       Search: `since (¬ entry into x ∧ ¬ approach start) act`, read at the entry and at the
       observation before it (`F ∨ rises ¬F`), so the current entry does not end its own search; the
       approach start is s on a carrier the place marks (for x, a carrier entering x), off the
       place, short of it (offset > 0) and farther than p.stop_point_tolerance from it. With
       neither end in the recording the search decides from what it holds (since is false there).
  No narrowing of this file's own: every choice above is the record's.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_2_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- A conjunction of the listed formulas (`tt` for none). -/
def ands : List Formula → Formula
  | [] => .tt
  | [φ] => φ
  | φ :: ψs => .and φ (ands ψs)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

-- ---------------------------------------------------------------------------------------------
-- Leaves
-- ---------------------------------------------------------------------------------------------
/-- s's footprint overlaps region `r` (rel.occupies). -/
def occS (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []
/-- e: s enters the intersection x here (drv.position.enters_region). -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, .var "x"] []
/-- c: s at rest (drv.motion.at_rest, p.halt_speed_tolerance). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]
def laneEnters (c r : String) : Formula := .atom "st_lane_enters" [.var c, .var r] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def entranceOf (l c : String) : Formula := .atom "st_entrance_of" [.var l, .var c] []
/-- The signed distance from s to place `p` along carrier `l`'s designated direction. -/
def offsetAlong (p l : String) : Term := .quantity "prim_region_offset_along" [vS, .var p, .var l] []
/-- The ground distance from s's body to place `p` (st.region_geometry). -/
def distTo (p : String) : Term := .measure "st_region_geometry_distance" [vS, .var p]

/-- f, c: a stop sign governs carrier `c`. -/
def stopGoverns (c : String) : Formula := .existsDevice (.lit "stop_sign") "dS" (governs "dS" c)
/-- f, c: a yield sign governs carrier `c`. -/
def yieldGoverns (c : String) : Formula := .existsDevice (.lit "yield_sign") "dY" (governs "dY" c)

-- ---------------------------------------------------------------------------------------------
-- The selection of (x, c): spans e, f, g and the exception a
-- ---------------------------------------------------------------------------------------------
/-- g: x is no part of a through highway: no highway h on which x lies is the way with priority. -/
def notThrough : Formula :=
  .not (.existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [.var "x", .var "h"] [])
      (.derived "drv_road_priority_way_at" [.var "x", .var "h"] [])))

/-- a: a person in the role police_officer governs x or c while some road user of the traffic
    aggregate occupies a region the person governs. -/
def officer : Formula :=
  .existsDevice (.lit "human_direction") "dP"
    (ands [ .atom "dev_human_direction_role" [.var "dP", .lit "police_officer"] []
          , .or (governs "dP" "x") (governs "dP" "c")
          , .existsUser "u"
              (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
                (.existsRegion (.lit "travel_region") "g"
                  (.and (governs "dP" "g") (.atom "rel_occupies" [.var "u", .var "g"] [])))) ])

/-- a: traffic is being controlled by a police officer or a traffic-control signal at x / c. -/
def exception : Formula :=
  .or officer (.derived "drv_control_stop_go_signal_operating" [.var "x"] [])

/-- e, f: c enters x and s occupied it at the observation before the entry. Read beside the entry
    into x (s in x here, not at the observation before): s has been in x since an observation at
    which it occupied c outside x, which is then the observation before the entry. -/
def approach : Formula :=
  .and (laneEnters "c" "x") (.since (occS "x") (.and (occS "c") (.not (occS "x"))))

-- ---------------------------------------------------------------------------------------------
-- Part (ii): the yield in compliance with a yield sign
-- ---------------------------------------------------------------------------------------------
/-- c: a vehicle v other than s, within x or on a carrier entering x that is not yield-controlled,
    approaches s within p.conflict_horizon to a closest centre distance at most
    p.conflict_clearance. -/
def conflict : Formula :=
  .existsUser "v"
    (ands [ .atom "ru_aggregate" [.var "v", .lit "DEF-NRS-484A-320::vehicle"] []
          , .not (.same (.var "v") vS)
          , .or (.atom "rel_occupies" [.var "v", .var "x"] [])
              (.existsRegion (.lit "travel_region") "c2"
                (ands [ laneEnters "c2" "x"
                      , .atom "rel_occupies" [.var "v", .var "c2"] []
                      , .not (.derived "drv_road_yield_controlled_carrier" [.var "c2"] []) ]))
          , .derived "prim_closest_approach_within" [vS, .var "v"] [pConflictHorizon]
          , .cmp (.quantity "prim_closest_approach_distance" [vS, .var "v"] [pConflictHorizon])
              .le pConflictClearance ])

/-- A pavement stop line recorded as marking c's entrance. -/
def lineMarks (l : String) : Formula :=
  .and (.atom "st_stop_line_marked_by" [.var l, .lit "pavement"] []) (entranceOf l "c")
/-- The source's lists are complete and no pavement stop line marks c. -/
def noLine : Formula := .not (.existsRegion (.lit "stop_line") "l0" (lineMarks "l0"))
/-- The source's lists are complete and no crosswalk marks c. -/
def noCross : Formula := .not (.existsRegion (.lit "crosswalk") "w0" (entranceOf "w0" "c"))

/-- The act at the place, the place read in the borrowed order (stop line, else crosswalk, else
    c's entrance end at x): s at rest on c, short of the place along c's direction, off the
    crosswalk or x where that is the place, and within p.stop_point_tolerance of it. -/
def act : Formula :=
  ands [ atRest, occS "c"
       , .or (.existsRegion (.lit "stop_line") "l"
               (ands [ lineMarks "l"
                     , .cmp (offsetAlong "l" "c") .ge zeroMetres
                     , .cmp (distTo "l") .le pStopPointTolerance ]))
          (.or (ands [ noLine
                     , .existsRegion (.lit "crosswalk") "w"
                         (ands [ entranceOf "w" "c"
                               , .cmp (offsetAlong "w" "c") .ge zeroMetres
                               , .not (occS "w")
                               , .cmp (distTo "w") .le pStopPointTolerance ]) ])
               (ands [ noLine, noCross
                     , .cmp (offsetAlong "x" "c") .ge zeroMetres
                     , .not (occS "x")
                     , .cmp (distTo "x") .le pStopPointTolerance ])) ]

/-- The approach start: s, on a carrier the place is recorded as marking (for c's entrance end, a
    carrier entering x), is off the place, short of it and farther from it than
    p.stop_point_tolerance. -/
def outsideUpstream : Formula :=
  .or (.existsRegion (.lit "stop_line") "l"
        (.and (lineMarks "l")
          (.existsRegion (.lit "travel_region") "c3"
            (ands [ entranceOf "l" "c3", occS "c3", .not (occS "l")
                  , .cmp (offsetAlong "l" "c3") .gt zeroMetres
                  , .cmp (distTo "l") .gt pStopPointTolerance ]))))
    (.or (ands [ noLine
               , .existsRegion (.lit "crosswalk") "w"
                   (.and (entranceOf "w" "c")
                     (.existsRegion (.lit "travel_region") "c3"
                       (ands [ entranceOf "w" "c3", occS "c3", .not (occS "w")
                             , .cmp (offsetAlong "w" "c3") .gt zeroMetres
                             , .cmp (distTo "w") .gt pStopPointTolerance ]))) ])
         (ands [ noLine, noCross
               , .existsRegion (.lit "travel_region") "c3"
                   (ands [ laneEnters "c3" "x", occS "c3", .not (occS "x")
                         , .cmp (offsetAlong "x" "c3") .gt zeroMetres
                         , .cmp (distTo "x") .gt pStopPointTolerance ]) ]))

/-- The act found since the search began: no approach start and no entry of s into x after it. -/
def actSinceStart : Formula := .since (.and (.not entersX) (.not outsideUpstream)) act

/-- The history-bounded search, run back from the entry: the act at the entry itself, or found at
    the observation before it with neither end of the search reached after it. -/
def halted : Formula := .or actSinceStart (.rises (.not actSinceStart))

/-- Yield sign and no stop sign on c. -/
def yieldOnly : Formula := .and (yieldGoverns "c") (.not (stopGoverns "c"))

/-- g, as the obligation re-selects x: no highway is the way with priority at x
    (drv.road.priority_way_at already requires that x lie on h, so the st_on_way conjunct of the
    applicability adds nothing here and is not repeated). -/
def notThroughAgain : Formula :=
  .not (.existsRegion (.lit "highway") "h" (.derived "drv_road_priority_way_at" [.var "x", .var "h"] []))

/-- Part (ii), owed through every selected carrier c that a yield sign and no stop sign governs. -/
def yieldPart : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (ands [entersX, notThroughAgain, approach, yieldOnly, .not exception, conflict]) halted))

/-- Applicability: a (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal; e (trigger): prior to entering an intersection; f (condition): if a stop sign or a yield sign is erected at one or more entrances thereto; g (condition): although not a part of a through highway -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (ands [ entersX, notThrough
          , .existsRegion (.lit "travel_region") "c"
              (ands [ approach
                    , .or (stopGoverns "c") (yieldGoverns "c")
                    , .not exception ]) ])

/-- Obligation: c (obligation): shall stop in obedience to a stop sign or yield in compliance with a yield sign;
    d (reference, compliance): in the manner of NRS_484B_257_1_o1. -/
def obligation : Formula :=
  .and (.rule "NRS_484B_257_1_o1" [("s", "s")]) yieldPart

def rule : Rule :=
  { id := "NRS_484B_257_2_o1"
    laws := ["NRS-484B-257-2"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_2_o1
