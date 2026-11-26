/-
  NRS_484B_257_1_o1 — NRS-484B-257-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    d1 (exception): Except when traffic is being controlled by a police officer or a traffic-control signal:
    d2 (trigger): When proper signs have been erected,
    d3 (subject): the driver of a vehicle
    d4 (obligation): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway.
    e1 (sibling): After having stopped or, in the event of a yield sign, slowed or stopped,
    e2 (sibling): the driver shall yield
    e3 (sibling): the right-of-way
    e4 (sibling): to other vehicles which have entered the intersection from such through highway
    e5 (sibling): or which are approaching so closely on such through highway
    e6 (sibling): as to constitute an immediate hazard
    e7 (sibling): during the time such driver is moving across or within the intersection.

  Elements (span → atoms, derived):
    d1: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'dev.human_direction', 'dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'rel.occupies', 'st.intersection', 'st.lane', 'st.roadway'], derived []
    d2: atoms ['dev.stop_sign', 'dev.yield_sign', 'dev.governs', 'st.lane_enters', 'rel.occupies', 'st.intersection', 'st.lane', 'st.roadway'], derived []
    d3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    d4: atoms ['prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.highway', 'st.intersection', 'st.lane_direction', 'st.lane_enters', 'st.on_way', 'st.region_geometry', 'st.sight_along_way', 'st.stop_line', 'st.lane', 'st.roadway', 'kin.accel_longitudinal', 'dev.stop_sign', 'dev.yield_sign', 'dev.governs'], derived ['drv.motion.at_rest', 'drv.position.enters_region']

  How each span is written.

  The selection (applicability, and again whole in the obligation, rule 3c). An intersection `i`
  (st.intersection) and a carrier `c` — a lane (st.lane, kinds refining it included) or a roadway
  recorded as an approach segment (st.roadway); one quantifier per kind, the same body — such that:
    * the entry: ego enters `i` here (drv.position.enters_region), and at the observation before it
      occupied `c` (rel.occupies). "Occupied `c` at the observation before" is written
      `rises (occupies ego i ∨ ¬ occupies ego c)`: at an observation where ego enters `i`, the
      disjunction is true here (ego is in `i`) and its value at the observation before is
      `¬ occupies ego c` (ego was not in `i` there), so the rise holds exactly where ego occupied
      `c` at the observation before. The language has no "previous observation" operator; this is
      the one-occurrence form that states it at the entry.
    * `c` is an approach to `i` (st.lane_enters c i);
    * d2: a stop sign or a yield sign governs `c` (dev.stop_sign / dev.yield_sign quantifiers,
      dev.governs);
    * d1 (lifts_duty, negated; it speaks of the selected `c` and `i`, so it is part of the
      selection, rule 3c): not [ego is traffic (ru.aggregate DEF-NRS-484A-285::traffic) and either
      a person directing traffic in the role police_officer (dev.human_direction, its role)
      governs `c` or `i`, or a traffic signal head (dev.traffic_signal) governing `c` or `i` is
      operating: not inoperative (dev.inoperative) and not showing dark].
  The subject class (d3): ru.aggregate DEF-NRS-484A-320::vehicle.

  The obligation (d4), for every selected (i, c): the act was done at the place, the places in the
  words' order:
    one   a stop line marked on the pavement (st.stop_line, marked_by pavement) recorded as marking
          `c` (st.entrance_of); halt: drv.motion.at_rest (p.speed_resolution), the body within
          p.stop_point_tolerance of the line (st.region_geometry distance) and the reference point
          not past it (prim.region_offset_along along `c`'s direction ≥ 0);
    two   where every pavement stop line is observed not to mark `c`, a crosswalk recorded as marking
          `c`; halt: at rest, within the tolerance of it, its footprint not on it (rel.occupies);
    three where, moreover, every crosswalk is observed not to mark `c`: halt at rest, outside `i`,
          within the tolerance of `i`, at an observation at which ego's sight along a highway
          (st.highway) that `i` lies on and `c` does not (st.on_way) is at least
          p.stop_view_sight_distance (st.sight_along_way).
    At each place, where no stop sign governs `c` (so a yield sign does), a slowing also does:
    kin.accel_longitudinal below −p.decel_resolution at an observation at which ego is short of
    the place (prim.region_offset_along > 0) or within the tolerance of it.
  The history bound: `since` (non-strict: the act at some observation from the entry back, and at
  every later one up to the entry the search not yet ended). The search ends at the approach start
  for the governing mark (ego on `c`, off the mark, short of it, farther than the tolerance from
  it; for place three the mark is `i`), or at the observation at which ego last left `i`
  (`rises (¬ occupies ego i)`), which follows its previous entry into `i`. Neither end in the
  recording: `since` reads the unobserved past as unknown (windowTruncated), never a verdict.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_257_1_o1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pDecelResolution : Term := .param "p.decel_resolution"
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pStopViewSightDistance : Term := .param "p.stop_view_sight_distance"

def zeroMetres : Term := .lit Q.zero .metre

/-- The selected intersection and carrier. -/
def vI : Arg := .var "i"
def vC : Arg := .var "c"

/-- `x`'s footprint overlaps region `r` (rel.occupies). -/
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
/-- Device `d` governs region `r` (dev.governs). -/
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
/-- Signed distance from ego's reference point to mark `m` along `c`'s direction. -/
def offsetAlong (m : String) : Term := .quantity "prim_region_offset_along" [vEgo, .var m, vC] []
/-- Ground distance from ego's body to mark `m` (st.region_geometry). -/
def distTo (m : String) : Term := .measure "st_region_geometry_distance" [vEgo, .var m]

def atRest : Formula := .derived "drv_motion_at_rest" [vEgo] [pSpeedResolution]
def entersI : Formula := .derived "drv_position_enters_region" [vEgo, vI] []

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- d2: a stop sign governs `c`. -/
def stopGoverns : Formula := .existsDevice (.lit "stop_sign") "ds" (governs "ds" "c")
/-- d2: a yield sign governs `c`. -/
def yieldGoverns : Formula := .existsDevice (.lit "yield_sign") "dy" (governs "dy" "c")

/-- d1: traffic (ego on its approach) is being controlled by a police officer or an operating
    traffic-control signal governing `c` or `i`. -/
def controlled : Formula :=
  .and (.atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-285::traffic"] [])
    (.or
      (.existsDevice (.lit "human_direction") "dh"
        (.and (.atom "dev_human_direction_role" [.var "dh", .lit "police_officer"] [])
          (.or (governs "dh" "c") (governs "dh" "i"))))
      (.existsDevice (.lit "traffic_signal") "dt"
        (.and (.or (governs "dt" "c") (governs "dt" "i"))
          (.and (.not (.atom "dev_inoperative" [.var "dt"] []))
            (.not (.atom "dev_traffic_signal_shows" [.var "dt", .lit "dark"] []))))))

/-- The selection: ego enters `i` here from `c`, an approach to `i` it occupied at the observation
    before, a stop or yield sign governs `c`, and traffic there is not controlled (d1). -/
def selected : Formula :=
  .and entersI
    (.and (.rises (.or (occ "ego" "i") (.not (occ "ego" "c"))))
      (.and (.atom "st_lane_enters" [vC, vI] [])
        (.and (.or stopGoverns yieldGoverns)
          (.not controlled))))

/-- Over the carriers of `i`: lanes and roadway approach segments, the same body. -/
def someCarrier (φ : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") "c" φ) (.existsRegion (.lit "roadway") "c" φ)
def everyCarrier (φ : Formula) : Formula :=
  .and (.forallRegion (.lit "lane") "c" φ) (.forallRegion (.lit "roadway") "c" φ)

/-- The approach start for mark `m`: ego on `c`, off `m`, short of it and outside its stopping zone. -/
def upstreamOf (m : String) : Formula :=
  .and (occ "ego" "c")
    (.and (.not (occ "ego" m))
      (.and (.cmp (offsetAlong m) .gt zeroMetres)
        (.cmp (distTo m) .gt pStopPointTolerance)))

/-- The search back from the entry for `act`, ending at the approach start `start` or where ego
    last left `i` (after its previous entry). -/
def search (start act : Formula) : Formula :=
  .since (.and (.not start) (.not (.rises (.not (occ "ego" "i"))))) act

/-- "in the event of a yield sign, slowed": where no stop sign governs `c`, a deceleration beyond
    the resolution, short of mark `m` or within the tolerance of it. -/
def slowingAt (m : String) : Formula :=
  .and (.not stopGoverns)
    (.and (.cmp (.measure "kin_accel_longitudinal" [vEgo]) .lt (.neg pDecelResolution))
      (.or (.cmp (offsetAlong m) .gt zeroMetres) (.cmp (distTo m) .le pStopPointTolerance)))

/-- Place one: a clearly marked stop line marking `c`. -/
def haltAtLine : Formula :=
  .and atRest
    (.and (.cmp (distTo "l") .le pStopPointTolerance)
      (.cmp (offsetAlong "l") .ge zeroMetres))
def lineDuty : Formula :=
  .existsRegion (.lit "stop_line") "l"
    (.and (.atom "st_stop_line_marked_by" [.var "l", .lit "pavement"] [])
      (.and (.atom "st_entrance_of" [.var "l", vC] [])
        (search (upstreamOf "l") (.or haltAtLine (slowingAt "l")))))
/-- "if there is none": every pavement stop line is observed not to mark `c`. -/
def noLine : Formula :=
  .forallRegion (.lit "stop_line") "l"
    (.implies (.atom "st_stop_line_marked_by" [.var "l", .lit "pavement"] [])
      (.not (.atom "st_entrance_of" [.var "l", vC] [])))

/-- Place two: before entering the crosswalk marking `c`. -/
def haltAtCrosswalk : Formula :=
  .and atRest
    (.and (.cmp (distTo "w") .le pStopPointTolerance)
      (.not (occ "ego" "w")))
def crosswalkDuty : Formula :=
  .and noLine
    (.existsRegion (.lit "crosswalk") "w"
      (.and (.atom "st_entrance_of" [.var "w", vC] [])
        (search (upstreamOf "w") (.or haltAtCrosswalk (slowingAt "w")))))
/-- "if there is none": every crosswalk is observed not to mark `c`. -/
def noCrosswalk : Formula :=
  .forallRegion (.lit "crosswalk") "w" (.not (.atom "st_entrance_of" [.var "w", vC] []))

/-- A view of approaching traffic on the through highway: a highway `i` lies on and `c` does not,
    ego's sight along it at least the reading's distance. -/
def viewAlongThroughHighway : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [vI, .var "h"] [])
      (.and (.not (.atom "st_on_way" [vC, .var "h"] []))
        (.cmp (.measure "st_sight_along_way" [vEgo, .var "h"]) .ge pStopViewSightDistance)))
/-- Place three: outside `i`, nearest it, with that view. -/
def haltAtViewPoint : Formula :=
  .and atRest
    (.and (.not (occ "ego" "i"))
      (.and (.cmp (distTo "i") .le pStopPointTolerance)
        viewAlongThroughHighway))
def viewPointDuty : Formula :=
  .and noLine
    (.and noCrosswalk
      (search (upstreamOf "i") (.or haltAtViewPoint (slowingAt "i"))))

/-- d4 at the selected (i, c). -/
def duty : Formula := .or lineDuty (.or crosswalkDuty viewPointDuty)

/-- Applicability: d1 (exception, lifts_duty: negated): Except when traffic is being controlled by a police officer or a traffic-control signal:; d2 (trigger): When proper signs have been erected, -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "i" (someCarrier selected)

/-- Obligation: d4 (obligation): shall stop or yield at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, then at the point nearest the intersection where the driver has a view of approaching traffic on the through highway. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "i" (everyCarrier (.implies selected duty))

def rule : Rule :=
  { id := "NRS_484B_257_1_o1"
    laws := ["NRS-484B-257-1"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_257_1_o1
