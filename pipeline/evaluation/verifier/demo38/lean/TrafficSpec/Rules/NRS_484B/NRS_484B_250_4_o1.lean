/-
  NRS_484B_250_4_o1 — NRS-484B-250-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (trigger): When a vehicle enters an intersection
    s2 (condition): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered, but is inoperative at the time the vehicle enters the intersection,
    s3 (subject): the driver of the vehicle
    s4 (obligation): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway.
    s5 (sibling): After making such a stop, the driver shall proceed cautiously, yielding to vehicles which have previously completed a stop or are within the intersection.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle', 'rel.occupies', 'st.intersection', 'st.lane_enters', 'st.lane', 'st.roadway'], derived ['drv.position.enters_region']
    s2: atoms ['dev.traffic_signal', 'dev.inoperative', 'dev.governs', 'st.lane_enters', 'rel.occupies', 'st.intersection', 'st.lane', 'st.roadway'], derived []
    s3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s4: atoms ['prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.highway', 'st.intersection', 'st.lane_direction', 'st.lane_enters', 'st.on_way', 'st.region_geometry', 'st.sight_along_way', 'st.stop_line', 'st.lane', 'st.roadway'], derived ['drv.motion.at_rest']

  How each span is written.
    s3: the binder `ego`, class `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    s1: an intersection I (quantifier over `intersection`) that ego enters (`drv_position_enters_region
        ego I`), from an approach carrier c — a lane or a roadway segment, two quantifiers with one
        body — that enters I (`st_lane_enters c I`) and that ego occupied at the observation before the
        entry. "At the observation before" is `beforeEntry φ := since (occupies ego I) (φ ∧ ¬occupies
        ego I)`: at an entry observation (ego in I there, not at the observation before) it is φ at
        the observation before, the language having no "previous" operator.
    s2: at least one `traffic_signal` head governs c or I (`dev_governs`), and every `traffic_signal`
        head governing c or I is uncovered (`dev_traffic_signal_uncovered`) and inoperative
        (`dev_inoperative`), read at the entry observation itself.
    s4: the obligation re-selects I and c exactly as the applicability does (rule 3c), then, for every
        approach carrier c of every selected I (the duty owed through each), requires the halt at
        the place the words order:
          one   — some stop line marked on the pavement (`st_stop_line_marked_by L pavement`) that marks
                  c (`st_entrance_of L c`), halt = at rest (`drv_motion_at_rest`, p.speed_resolution),
                  body within p.stop_point_tolerance of L (`st_region_geometry_distance`) and not past it
                  (`prim_region_offset_along ego L c ≥ 0`);
          two   — where every stop line is observed not to be such a line of c, some crosswalk marking
                  c, halt = at rest, within the tolerance of it and not occupying it;
          three — where, besides, every crosswalk is observed not to mark c, halt = at rest, not
                  occupying I, within the tolerance of I, at an observation where some highway W that I
                  lies on and c does not (`st_on_way`) has `st_sight_along_way ego W ≥
                  p.stop_view_sight_distance`.
        History bound: the search is `beforeEntry (since (¬exit ∧ ¬enters ego I) halt)`, run back from
        the observation before the entry; it ends at the approach start (`exit` := ego on c, off the
        mark, the mark ahead along c's direction by `prim_region_offset_along`, and farther than the
        tolerance from it; for place three the mark is I) or at ego's previous entry into I. A halt
        found first: met; an end found first: violated; the recording's start reached first: unknown
        (`since` carries the unobserved past). No bound is taken from the recording's start.
        "proceed as if a stop sign had been erected at each entrance" is the regime whose halt the
        sentence places (record's narrowing); no stop sign is read.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o1

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pStopViewSightDistance : Term := .param "p.stop_view_sight_distance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Ego's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vEgo, .var r] []

/-- Ego enters the intersection `I`. -/
def entersI : Formula := .derived "drv_position_enters_region" [vEgo, .var "I"] []

/-- Ego at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vEgo] [pSpeedResolution]

/-- At an entry observation into `I`: φ at the observation before it. -/
def beforeEntry (φ : Formula) : Formula := .since (occ "I") (.and φ (.not (occ "I")))

/-- `c` is an approach carrier of `I` that ego occupied at the observation before the entry. -/
def approach : Formula :=
  .and (.atom "st_lane_enters" [.var "c", .var "I"] []) (beforeEntry (occ "c"))

/-- Device `d` governs the carrier `c` or the intersection `I`. -/
def governsCI : Formula :=
  .or (.atom "dev_governs" [.var "d", .var "c"] []) (.atom "dev_governs" [.var "d", .var "I"] [])

/-- s2: some signal head governs c or I, and every one that does is uncovered and inoperative. -/
def signalCond : Formula :=
  .and (.existsDevice (.lit "traffic_signal") "d" governsCI)
       (.forallDevice (.lit "traffic_signal") "d"
          (.implies governsCI
             (.and (.atom "dev_traffic_signal_uncovered" [.var "d"] [])
                   (.atom "dev_inoperative" [.var "d"] []))))

/-- Some approach carrier, a lane or a roadway segment. -/
def someCarrier (φ : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") "c" φ) (.existsRegion (.lit "roadway") "c" φ)

/-- Every carrier, lane or roadway segment. -/
def everyCarrier (φ : Formula) : Formula :=
  .and (.forallRegion (.lit "lane") "c" φ) (.forallRegion (.lit "roadway") "c" φ)

/-- The intersection the rule selects: entered by ego, from an approach carrier under the
    inoperative signal. -/
def selected : Formula := .and entersI (someCarrier (.and approach signalCond))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s1 (trigger): When a vehicle enters an intersection; s2 (condition): controlled by a traffic-control signal which is installed and has its vehicular signals uncovered, but is inoperative at the time the vehicle enters the intersection, -/
def applicability : Formula := .existsRegion (.lit "intersection") "I" selected

/-- Signed distance from ego's reference point to region `r` along `c`'s direction. -/
def offsetTo (r : String) : Term := .quantity "prim_region_offset_along" [vEgo, .var r, .var "c"] []

/-- Ground distance from ego's body outline to region `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vEgo, .var r]

/-- The approach start against mark `r`: ego on c, off the mark, short of it along c's direction,
    and farther than the stop-point tolerance from it. -/
def zoneExit (r : String) : Formula :=
  .and (occ "c")
    (.and (.not (occ r))
      (.and (.cmp (offsetTo r) .gt zeroMetres)
            (.cmp (distTo r) .gt pStopPointTolerance)))

/-- The search for `halt` back from the observation before the entry, ended by the approach start
    or by ego's previous entry into I. -/
def search (halt exit : Formula) : Formula :=
  beforeEntry (.since (.and (.not exit) (.not entersI)) halt)

/-- Place one: at rest at the stop line L, within the tolerance and not past it. -/
def haltAtLine : Formula :=
  .and atRest
    (.and (.cmp (distTo "L") .le pStopPointTolerance)
          (.cmp (offsetTo "L") .ge zeroMetres))

/-- A pavement stop line that marks c. -/
def lineOfC : Formula :=
  .and (.atom "st_stop_line_marked_by" [.var "L", .lit "pavement"] [])
       (.atom "st_entrance_of" [.var "L", .var "c"] [])

def placeLine : Formula :=
  .existsRegion (.lit "stop_line") "L" (.and lineOfC (search haltAtLine (zoneExit "L")))

def noLine : Formula := .forallRegion (.lit "stop_line") "L" (.not lineOfC)

/-- Place two: at rest before the crosswalk X, within the tolerance, footprint clear of it. -/
def haltAtCrosswalk : Formula :=
  .and atRest
    (.and (.cmp (distTo "X") .le pStopPointTolerance)
          (.not (occ "X")))

def crosswalkOfC : Formula := .atom "st_entrance_of" [.var "X", .var "c"] []

def placeCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "X" (.and crosswalkOfC (search haltAtCrosswalk (zoneExit "X")))

def noCrosswalk : Formula := .forallRegion (.lit "crosswalk") "X" (.not crosswalkOfC)

/-- Place three: at rest outside I, within the tolerance of it, with the view along a through
    highway (one I lies on and c does not) reaching the sight distance. -/
def haltAtView : Formula :=
  .and atRest
    (.and (.not (occ "I"))
      (.and (.cmp (distTo "I") .le pStopPointTolerance)
            (.existsRegion (.lit "highway") "W"
               (.and (.atom "st_on_way" [.var "I", .var "W"] [])
                 (.and (.not (.atom "st_on_way" [.var "c", .var "W"] []))
                       (.cmp (.measure "st_sight_along_way" [vEgo, .var "W"]) .ge pStopViewSightDistance))))))

def placeView : Formula := search haltAtView (zoneExit "I")

/-- The halt through carrier c, at the place the words order. -/
def place : Formula :=
  .or placeLine (.and noLine (.or placeCrosswalk (.and noCrosswalk placeView)))

/-- Obligation: s4 (obligation): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "I"
    (.implies selected (everyCarrier (.implies approach place)))

def rule : Rule :=
  { id := "NRS_484B_250_4_o1"
    laws := ["NRS-484B-250-4"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_4_o1
