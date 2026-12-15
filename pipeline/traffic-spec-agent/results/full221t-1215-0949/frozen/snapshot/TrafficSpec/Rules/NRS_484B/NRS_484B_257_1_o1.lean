/-
  NRS_484B_257_1_o1 — NRS-484B-257-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s01 (exception): Except when traffic is being controlled by a police officer
    s02 (exception): or a traffic-control signal
    s03 (boilerplate): 1.
    s04 (trigger): When proper signs have been erected
    s05 (subject): the driver of a vehicle
    s06 (obligation): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway
    s07 (definitional): After having stopped or, in the event of a yield sign, slowed or stopped
    s08 (sibling): the driver shall yield the right-of-way
    s09 (sibling): to other vehicles which have entered the intersection from such through highway
    s10 (sibling): or which are approaching so closely on such through highway
    s11 (sibling): as to constitute an immediate hazard
    s12 (sibling): during the time such driver is moving across or within the intersection

  Elements (span → atoms, derived):
    s01: atoms ['dev.human_direction', 'dev.governs', 'rel.occupies', 'st.travel_region', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived []
    s02: atoms ['st.intersection'], derived ['drv.control.stop_go_signal_operating']
    s04: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.lane_enters', 'st.intersection', 'st.highway'], derived ['drv.road.priority_way_at']
    s05: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s06: atoms ['kin.accel_longitudinal', 'st.stop_line', 'st.crosswalk', 'st.entrance_of', 'st.intersection', 'st.lane_enters', 'st.lane_direction', 'prim.region_offset_along', 'st.region_geometry', 'rel.occupies', 'st.lane', 'st.travel_region'], derived ['drv.motion.at_rest', 'drv.position.enters_region']
    s07: atoms ['dev.yield_sign', 'dev.stop_sign', 'kin.accel_longitudinal'], derived ['drv.motion.at_rest']

  How each span is written.
    s05  `ru_aggregate s DEF-NRS-484A-320::vehicle`, the binder's class.
    s04  The event is the entry of s into an intersection x (`drv_position_enters_region s x`). The
         approach carriers are read at the observation before the entry: c is a travel region s
         occupies that enters x (`st_lane_enters c x`), a lane, or a carrier of another kind only
         where s occupies no lane entering x (the lane-first guard of `st.lane_enters`; "c is a
         lane" is written as some lane region being c). c is governed by a stop or a yield sign
         (`dev_governs`), and some highway h is the way with priority at x
         (`drv_road_priority_way_at x h`). "At the observation before the entry" is written as
         `rises (enters s x ∨ ¬φ)`: at an entry observation the disjunction holds, and at the
         observation before it s does not enter x, so the rise holds exactly where φ held at the
         observation before.
    s01  Negated in the applicability, at the entry: s is traffic (`ru_aggregate s
         DEF-NRS-484A-285::traffic`) and a human direction of role police_officer governs a travel
         region s occupies.
    s02  `drv_control_stop_go_signal_operating x`, negated; it speaks of x, so it is part of x's
         selection and is repeated with it in the obligation.
    s06/s07  For every carrier c selected as above (the duty owed through each), at the observation
         before the entry a search into the past (`since`) finds the act before reaching a bound.
         Place: a stop line marked on the pavement recorded as marking c; where c's marks hold no
         such line, a crosswalk recorded as marking c (the body not overlapping it); where they hold
         neither, x itself (the body not overlapping it). The act: s at rest (`drv_motion_at_rest`,
         p.halt_speed_tolerance), or, where a yield sign and no stop sign governs c, a deceleration
         below minus p.deceleration_resolution; in either case with the body within
         p.stop_point_tolerance of the place (`st_region_geometry_distance`) and the reference point
         not past it (`prim_region_offset_along` of the place along c, not below zero). The bound:
         an entry of s into x, or s on c outside the place's stopping zone upstream (offset along c
         above zero and distance above p.stop_point_tolerance). The search starts at the
         observation before the entry, so an act at the entry itself does not count; a search that
         reaches the recording's first observation without the act is violated.

  Choice declared (narrowing, s06): the approach start ("s, on a carrier the place marks, is
  outside the place's stopping zone upstream") is read on c, the carrier the duty is owed through:
  s occupying c upstream outside the zone; s on another carrier the same mark marks does not end
  the search for the duty through c.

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

/-- s's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []
/-- s enters region `r` here. -/
def enters (r : String) : Formula := .derived "drv_position_enters_region" [vS, .var r] []
def laneEnters (c x : String) : Formula := .atom "st_lane_enters" [.var c, .var x] []
def entranceOf (p c : String) : Formula := .atom "st_entrance_of" [.var p, .var c] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
/-- Ground distance from s's body to the place `p`. -/
def dist (p : String) : Term := .measure "st_region_geometry_distance" [vS, .var p]
/-- Signed distance from s's reference point to the place `p` along carrier `c`'s direction. -/
def offset (p c : String) : Term := .quantity "prim_region_offset_along" [vS, .var p, .var c] []

/-- φ held at the observation before s's entry into `x` (read at an entry observation). -/
def beforeEntry (x : String) (φ : Formula) : Formula := .rises (.or (enters x) (.not φ))

def stopGoverns (c : String) : Formula := .existsDevice (.lit "stop_sign") "ds" (governs "ds" c)
def yieldGoverns (c : String) : Formula := .existsDevice (.lit "yield_sign") "dy" (governs "dy" c)
/-- s04: proper signs govern carrier `c`. -/
def signGoverns (c : String) : Formula := .or (stopGoverns c) (yieldGoverns c)

/-- `c` is a lane (or a kind refining it). -/
def isLane (c : String) : Formula := .existsRegion (.lit "lane") "cl" (.same (.var "cl") (.var c))
/-- s occupies no lane entering `x`. -/
def noLaneApproach (x : String) : Formula :=
  .not (.existsRegion (.lit "lane") "ln" (.and (occ "ln") (laneEnters "ln" x)))
/-- `c` is an approach carrier of s into `x`, lanes first. -/
def carrier (c x : String) : Formula :=
  .and (occ c) (.and (laneEnters c x) (.or (isLane c) (noLaneApproach x)))

/-- s04 + s02: the selection of the intersection `x`: s enters it, no stop-and-go signal operates
    for it, and a highway has priority at it. -/
def entrySelection : Formula :=
  .and (enters "x")
    (.and (.not (.derived "drv_control_stop_go_signal_operating" [.var "x"] []))
      (.existsRegion (.lit "highway") "h" (.derived "drv_road_priority_way_at" [.var "x", .var "h"] [])))

/-- s01: a police officer's direction governs a travel region s, traffic, occupies. -/
def officerDirects : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
    (.existsDevice (.lit "human_direction") "dh"
      (.and (.atom "dev_human_direction_role" [.var "dh", .lit "police_officer"] [])
        (.existsRegion (.lit "travel_region") "rt" (.and (governs "dh" "rt") (occ "rt")))))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s01 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer; s02 (exception, lifts_duty: negated): or a traffic-control signal; s04 (trigger): When proper signs have been erected -/
def applicability : Formula :=
  .and
    (.existsRegion (.lit "intersection") "x"
      (.and entrySelection
        (beforeEntry "x"
          (.existsRegion (.lit "travel_region") "c" (.and (carrier "c" "x") (signGoverns "c"))))))
    (.not officerDirects)

/-- s07: the act's motion: at rest, or, where only a yield sign governs `c`, slowing. -/
def motion (c : String) : Formula :=
  .or (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance])
    (.and (.and (yieldGoverns c) (.not (stopGoverns c)))
      (.cmp (.measure "kin_accel_longitudinal" [vS]) .lt (.neg pDecelerationResolution)))

/-- A stop line marked on the pavement recorded as marking `c`. -/
def lineSel (l c : String) : Formula :=
  .and (entranceOf l c) (.atom "st_stop_line_marked_by" [.var l, .lit "pavement"] [])
/-- `c`'s marks hold no pavement stop line. -/
def noLine (c : String) : Formula := .forallRegion (.lit "stop_line") "l0" (.not (lineSel "l0" c))
/-- `c`'s marks hold no crosswalk. -/
def noCrosswalk (c : String) : Formula := .forallRegion (.lit "crosswalk") "w0" (.not (entranceOf "w0" c))

/-- Within the stopping zone of place `p`: body within tolerance, reference point not past it. -/
def near (p c : String) : Formula :=
  .and (.cmp (dist p) .le pStopPointTolerance) (.cmp (offset p c) .ge zeroMetres)
/-- Outside the stopping zone of place `p` upstream. -/
def far (p c : String) : Formula :=
  .and (.cmp (offset p c) .gt zeroMetres) (.cmp (dist p) .gt pStopPointTolerance)

/-- s06: s at the place the words' order selects for carrier `c` into `x`. -/
def atPlace (c x : String) : Formula :=
  .or (.existsRegion (.lit "stop_line") "l" (.and (lineSel "l" c) (near "l" c)))
    (.and (noLine c)
      (.or (.existsRegion (.lit "crosswalk") "w"
              (.and (entranceOf "w" c) (.and (near "w" c) (.not (occ "w")))))
           (.and (noCrosswalk c) (.and (near x c) (.not (occ x))))))

/-- The approach start: s on `c` outside the selected place's stopping zone upstream. -/
def outsideUpstream (c x : String) : Formula :=
  .and (occ c)
    (.or (.existsRegion (.lit "stop_line") "l" (.and (lineSel "l" c) (far "l" c)))
      (.and (noLine c)
        (.or (.existsRegion (.lit "crosswalk") "w" (.and (entranceOf "w" c) (far "w" c)))
             (.and (noCrosswalk c) (far x c)))))

/-- The search into the past: the act found since the last bound (an entry into `x`, or the
    approach start). -/
def search (c x : String) : Formula :=
  .since (.not (.or (enters x) (outsideUpstream c x))) (.and (motion c) (atPlace c x))

/-- Obligation: s06 (obligation): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies entrySelection
      (.forallRegion (.lit "travel_region") "c"
        (beforeEntry "x"
          (.implies (.and (carrier "c" "x") (signGoverns "c")) (search "c" "x")))))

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
      [ { span := "s06"
          why := "The approach start ('s, on a carrier the place marks, is outside the place's stopping zone upstream') is read on c, the approach carrier the duty is owed through: s occupying c upstream of the place and farther from it than p.stop_point_tolerance; s on another carrier the same mark marks does not end the search for the duty through c."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484B_257_1_o1
