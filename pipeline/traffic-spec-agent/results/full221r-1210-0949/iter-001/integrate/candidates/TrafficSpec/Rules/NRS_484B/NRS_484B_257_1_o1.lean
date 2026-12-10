/-
  NRS_484B_257_1_o1 — NRS-484B-257-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal:
    e2 (trigger): 1. When proper signs have been erected,
    e3 (subject): the driver of a vehicle
    e4 (obligation): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway.
    e5 (sibling): After having stopped or, in the event of a yield sign, slowed or stopped, the driver shall yield the right-of-way to other vehicles which have entered the intersection from such through highway or which are approaching so closely on such through highway as to constitute an immediate hazard during the time such driver is moving across or within the intersection.

  Elements (span → atoms, derived):
    e1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'st.intersection', 'st.lane_enters'], derived ['drv.control.stop_go_signal_operating']
    e2: atoms ['dev.governs', 'dev.stop_sign', 'dev.yield_sign', 'rel.occupies', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived []
    e3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e4: atoms ['rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'prim.region_offset_along', 'kin.accel_longitudinal', 'st.highway', 'st.on_way'], derived ['drv.motion.at_rest', 'drv.position.enters_region', 'drv.road.priority_way_at']

  How each span is written.

    e3 (subject): `ru_aggregate s DEF-NRS-484A-320::vehicle` as the binder's class.

    The selection (shared by the applicability and, restated whole, the obligation, rule 3c): an
    intersection x (quantifier over `intersection`) that s enters (`drv_position_enters_region s x`),
    and a travel region c (quantifier over `travel_region`) that is an approach carrier of s into x:
    s occupies c (`rel_occupies`), c enters x (`st_lane_enters c x`), and c is a lane (`st_lane c`) or
    s occupies no lane that enters x (lanes first, the record's guard).

    e2 (trigger): a stop sign or a yield sign governs c (`existsDevice stop_sign / yield_sign`,
    `dev_governs d c`); some highway h (quantifier over `highway`) is the priority way at x
    (`drv_road_priority_way_at x h`) and c does not lie on h (`not st_on_way c h`).

    e1 (exception, lifts_duty): it speaks of the selected c and x, so it is part of the selection,
    negated, in the applicability and again for every carrier in the obligation:
    `ru_aggregate s DEF-NRS-484A-285::traffic` (the traffic controlled is s's own movement) and
    either a human direction of role police_officer governs c or x (`dev_human_direction_role`,
    `dev_governs`), or `drv_control_stop_go_signal_operating x`.

    e4 (obligation): for every intersection x and carrier c the selection picks, the act is found
    in the search (the duty is owed through each carrier: the universal quantifier makes it met
    where met through every one and violated where violated through any).
    - The act at an observation: s on c (`rel_occupies s c`); s at rest
      (`drv_motion_at_rest s p.halt_speed_tolerance`), or, where a yield sign and no stop sign
      governs c, decelerating at least p.deceleration_resolution
      (`kin_accel_longitudinal s <= -p.deceleration_resolution`); and at the place.
    - The place, in the words' order: a stop line marked on the pavement
      (`st_stop_line_marked_by l pavement`) recorded as marking c (`st_entrance_of l c`), s's body
      within p.stop_point_tolerance of it (`st_region_geometry_distance`) and not past it along c's
      direction (`prim_region_offset_along s l c >= 0`); where no such line marks c, a crosswalk
      recorded as marking c, the same nearness and side, and s's footprint not overlapping it; where
      neither marks c, the edge of x itself (c's entrance end), the same nearness and side, and s's
      footprint not overlapping x.
    - The approach start: s on c and outside the place's stopping zone upstream (not overlapping the
      mark, the mark ahead along c, `prim_region_offset_along > 0`, and farther than
      p.stop_point_tolerance from it), for every mark of the place's kind that marks c.
    - The search (history bound): `since (not approachStart and not enters x) act` is true at an
      observation where the act was found at or after the last approach start / entry into x up to
      it. The duty is that search taken at the observation before the entry: since the entry
      observation itself is an entry into x, the formula reads it through
      `not (rises (search or enters x))`: at the entry, `search or enters x` holds, so its not rising
      there is exactly `search or enters x` at the previous observation, where `enters x` cannot hold
      (an entry at consecutive observations is impossible). So the search ends at the later of the
      approach start and s's previous entry into x and at nothing else; conduct before the
      recording is not counted (`since` is false before the first observation).

  Choices the record left open (declared in `narrowings`):
    - e4: the act is searched for at the observations before the entry, not at the entry
      observation itself ("an act due at a place before the entry"); the observation of the previous
      entry, or of the approach start, is itself searched.
    - e4: where several pavement stop lines (or crosswalks) mark c, the act at any one of them is
      the act at the place (the approach start is outside each, as the record states).
    - e4: which sign governs c (stop or yield) is read at the observation of the act.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelerationResolution : Term := .param "p.deceleration_resolution"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

-- ---------------------------------------------------------------------------------------------
-- Leaves
-- ---------------------------------------------------------------------------------------------

/-- s's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []
/-- Carrier `c` enters intersection `x`. -/
def entersInto (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
/-- Device `d` governs region `r`. -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
/-- s enters region `x` at the observation. -/
def entersRegion (x : String) : Formula := .derived "drv_position_enters_region" [vS, .var x] []

-- ---------------------------------------------------------------------------------------------
-- The selection: x, c (e2, e1, e4's place of entry)
-- ---------------------------------------------------------------------------------------------

/-- No lane s occupies enters `x`. -/
def noLaneApproach (x : String) : Formula :=
  .not (.existsRegion (.lit "lane") "lg" (.and (occ "lg") (entersInto "lg" x)))

/-- `c` is an approach carrier of s into `x`: s occupies it, it enters x, and it is a lane or s
    occupies no lane entering x. -/
def approach (c x : String) : Formula :=
  .and (occ c) (.and (entersInto c x) (.or (.atom "st_lane" [.var c] []) (noLaneApproach x)))

/-- A stop sign governs `c`. -/
def stopGoverns (c : String) : Formula :=
  .existsDevice (.lit "stop_sign") "ds" (governs "ds" c)
/-- A yield sign governs `c`. -/
def yieldGoverns (c : String) : Formula :=
  .existsDevice (.lit "yield_sign") "dy" (governs "dy" c)

/-- e2: the signs erected for the approach. -/
def signed (c : String) : Formula := .or (stopGoverns c) (yieldGoverns c)

/-- e4: some highway is the through highway at `x`, and `c` does not lie on it. -/
def throughHighway (x c : String) : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.derived "drv_road_priority_way_at" [.var x, .var "h"] [])
      (.not (.atom "st_on_way" [.var c, .var "h"] [])))

/-- e1: a police officer's direction governs `c` or `x`. -/
def officerDirects (c x : String) : Formula :=
  .existsDevice (.lit "human_direction") "dp"
    (.and (.atom "dev_human_direction_role" [.var "dp", .lit "police_officer"] [])
      (.or (governs "dp" c) (governs "dp" x)))

/-- e1: a traffic-control signal in stop-and-go operation for `x`. -/
def signalOperating (x : String) : Formula :=
  .derived "drv_control_stop_go_signal_operating" [.var x] []

/-- e1: s's traffic controlled by a police officer or a traffic-control signal. -/
def controlled (c x : String) : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
    (.or (officerDirects c x) (signalOperating x))

/-- The whole selection of the intersection `x` and the carrier `c`, the exception negated. -/
def selected (x c : String) : Formula :=
  .and (entersRegion x)
    (.and (approach c x)
      (.and (signed c)
        (.and (throughHighway x c) (.not (controlled c x)))))

-- ---------------------------------------------------------------------------------------------
-- e4: the place, the act, the approach start, the search
-- ---------------------------------------------------------------------------------------------

def distTo (p : String) : Term := .measure "st_region_geometry_distance" [vS, .var p]
def alongTo (p c : String) : Term := .quantity "prim_region_offset_along" [vS, .var p, .var c] []

/-- s's body within the stop-point tolerance of mark `p`, and not past it along `c`. -/
def nearShort (p c : String) : Formula :=
  .and (.cmp (distTo p) .le pStopPointTolerance) (.cmp (alongTo p c) .ge zeroMetres)

/-- s outside mark `p`'s stopping zone upstream: off it, short of it along `c`, and farther than
    the tolerance from it. -/
def upstreamOutside (p c : String) : Formula :=
  .and (.not (occ p))
    (.and (.cmp (alongTo p c) .gt zeroMetres) (.cmp (distTo p) .gt pStopPointTolerance))

/-- Stop line `l` is marked on the pavement and recorded as marking `c`. -/
def stopLineMarks (l c : String) : Formula :=
  .and (.atom "st_stop_line_marked_by" [.var l, .lit "pavement"] [])
    (.atom "st_entrance_of" [.var l, .var c] [])
/-- Crosswalk `w` is recorded as marking `c`. -/
def crosswalkMarks (w c : String) : Formula := .atom "st_entrance_of" [.var w, .var c] []

def hasStopLine (c : String) : Formula :=
  .existsRegion (.lit "stop_line") "sl" (stopLineMarks "sl" c)
def hasCrosswalk (c : String) : Formula :=
  .existsRegion (.lit "crosswalk") "cw" (crosswalkMarks "cw" c)

/-- s at the place for `c` into `x`, in the words' order. -/
def atPlace (c x : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "lp" (.and (stopLineMarks "lp" c) (nearShort "lp" c)))
    (.or
      (.and (.not (hasStopLine c))
        (.existsRegion (.lit "crosswalk") "wp"
          (.and (crosswalkMarks "wp" c) (.and (nearShort "wp" c) (.not (occ "wp"))))))
      (.and (.not (hasStopLine c))
        (.and (.not (hasCrosswalk c)) (.and (nearShort x c) (.not (occ x))))))

/-- Stop, or, at a yield sign without a stop sign, slow or stop. -/
def haltedOrSlowed (c : String) : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.and (yieldGoverns c)
      (.and (.not (stopGoverns c))
        (.cmp (.measure "kin_accel_longitudinal" [vS]) .le (.neg pDecelerationResolution))))

/-- The act at one observation. -/
def act (c x : String) : Formula :=
  .and (occ c) (.and (haltedOrSlowed c) (atPlace c x))

/-- The approach start: s on `c`, outside the place's stopping zone upstream (outside each mark of
    the place's kind that marks `c`). -/
def approachStart (c x : String) : Formula :=
  .and (occ c)
    (.or
      (.and (hasStopLine c)
        (.forallRegion (.lit "stop_line") "la" (.implies (stopLineMarks "la" c) (upstreamOutside "la" c))))
      (.or
        (.and (.not (hasStopLine c))
          (.and (hasCrosswalk c)
            (.forallRegion (.lit "crosswalk") "wa" (.implies (crosswalkMarks "wa" c) (upstreamOutside "wa" c)))))
        (.and (.not (hasStopLine c)) (.and (.not (hasCrosswalk c)) (upstreamOutside x c)))))

/-- The act found since the later of the approach start and an entry into `x`. -/
def searchFound (c x : String) : Formula :=
  .since (.and (.not (approachStart c x)) (.not (entersRegion x))) (act c x)

/-- At the entry: the search held at the observation before it (see the header). -/
def duty (c x : String) : Formula :=
  .not (.rises (.or (searchFound c x) (entersRegion x)))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: e1 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal:; e2 (trigger): 1. When proper signs have been erected, -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.existsRegion (.lit "travel_region") "c" (selected "x" "c"))

/-- Obligation: e4 (obligation): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.forallRegion (.lit "travel_region") "c"
      (.implies (selected "x" "c") (duty "c" "x")))

def rule : Rule :=
  { id := "NRS_484B_257_1_o1"
    laws := ["NRS-484B-257-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings :=
      [ { span := "e4"
          why := "The act is searched for at the observations before the entry into the intersection, not at the entry observation itself ('an act due at a place before the entry'); the observation of the approach start or of the previous entry is itself searched."
          kind := "reading" }
      , { span := "e4"
          why := "Where several pavement stop lines (or several crosswalks) are recorded as marking the carrier, the act made at any one of them is made at the place; the approach start is outside each, as the record states."
          kind := "reading" }
      , { span := "e4"
          why := "Whether a stop sign or only a yield sign governs the carrier (stop, or slow or stop) is read at the observation of the act."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_1_o1
