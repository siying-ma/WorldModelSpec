/-
  NRS_484A_450_2 — NRS-484A-450-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s0 (boilerplate): 2.
    s1 (subject): Every driver of a vehicle
    s2 (trigger): approaching a stop intersection indicated by a stop sign
    s3 (obligation): shall stop before entering the crosswalk on the near side of the intersection or, if there is no crosswalk, shall stop at a clearly marked stop line, or if none, then at the point nearest the intersecting highway
    s4 (standard): where the driver has a view of approaching traffic on the intersecting highway
    s5 (trigger): before entering the intersection

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['st.intersection', 'st.lane', 'st.travel_region', 'st.lane_enters', 'rel.occupies', 'dev.stop_sign', 'dev.governs'], derived []
    s3: atoms ['st.crosswalk', 'st.stop_line', 'st.entrance_of', 'st.region_geometry', 'st.lane_direction', 'prim.region_offset_along', 'rel.occupies', 'st.intersection'], derived ['drv.motion.halted']
    s5: atoms ['rel.occupies', 'st.intersection', 'st.lane_enters'], derived []

  How each span is written:
    s1: the class of `ego`, `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`.
    s5 + s2 (applicability): some intersection I that ego enters here (`rises (rel_occupies ego I)`),
      and some carrier C — quantified over `lane` and over `travel_region`, the kinds the record
      names — that ego occupied at the observation before the entry (`cameFrom`: at the last
      observation before ego's current run in I, ego on C and not in I), whose entrance end is I
      (`st_lane_enters`), governed by a stop sign (`dev_governs` of C, or of I beside it).
    s3 (obligation): for every such I and every such C (the whole selection restated), the duty
      through C, at the governing place in the record's order:
      (1) every crosswalk marking C (`st_entrance_of`): a halt off the crosswalk, ahead along C's
          direction (`prim_region_offset_along` > 0), within `p.stop_point_tolerance`
          (`st_region_geometry_distance`);
      (2) only where no crosswalk marks C (every list observed and excluding C): every pavement stop
          line marking C: a halt within the tolerance, the line not behind the reference point;
      (3) only where neither marks C: a halt outside I, I ahead, within the tolerance of I, with the
          view of s4.
      Each halt is searched for back from the entry with `since`: the search ends at the approach
      start (on a carrier the mark marks, off the mark, short of it, farther than the tolerance)
      or at the previous entry into I through C; at the start of the recording it is unknown.
      The search is read at the last observation before the current run in I, so the present
      entry never ends its own search.
    s4 (operationalization): every highway H with `st_on_way I H` and not `st_on_way C H`:
      `st_sight_along_way ego H` ≥ `p.stop_view_sight_distance`, at the halt of place (3).
  Choices the record left open (declared as narrowings on s3): the previous entry that ends a
  search is an entry from the same carrier; "the line not behind ego" is read at the reference
  point; several crosswalks marking C are each searched for separately.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484A_450_2

/-- The binders, as arguments (order and names are the node's). -/
def vEgo : Arg := .var "ego"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pSpeedResolution : Term := .param "p.speed_resolution"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"
def pStopViewSightDistance : Term := .param "p.stop_view_sight_distance"

def zeroMetres : Term := .lit Q.zero .metre

/-! ### Leaves -/

/-- rel.occupies: road user `x`'s footprint overlaps region `r`. -/
def occ (x r : String) : Formula := .atom "rel_occupies" [.var x, .var r] []
/-- st.lane_enters: carrier `c`'s entrance end is intersection `i`. -/
def laneEnters (c i : String) : Formula := .atom "st_lane_enters" [.var c, .var i] []
/-- st.entrance_of: mark `m` (a stop line or a crosswalk) marks carrier `c`'s entrance. -/
def entranceOf (m c : String) : Formula := .atom "st_entrance_of" [.var m, .var c] []
/-- st.stop_line marked_by pavement. -/
def pavementLine (l : String) : Formula := .atom "st_stop_line_marked_by" [.var l, .lit "pavement"] []
/-- st.on_way: region `r` lies on highway `h`. -/
def onWay (r h : String) : Formula := .atom "st_on_way" [.var r, .var h] []
/-- drv.motion.halted of ego, with the speed resolution. -/
def halted : Formula := .derived "drv_motion_halted" [vEgo] [pSpeedResolution]
/-- prim.region_offset_along: signed distance from ego's reference point to `r` along carrier `c`'s
    designated direction (st.lane_direction). -/
def offsetAlong (r c : String) : Term := .quantity "prim_region_offset_along" [vEgo, .var r, .var c] []
/-- st.region_geometry: ground distance from ego's body outline to `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vEgo, .var r]
/-- st.sight_along_way of ego along highway `h`. -/
def sightAlong (h : String) : Term := .measure "st_sight_along_way" [vEgo, .var h]

/-! ### s5 and s2: the entry and the approach carrier -/

/-- s5: ego enters intersection `i` here (its footprint overlaps `i` here and not at the
    observation before). -/
def entry (i : String) : Formula := .rises (occ "ego" i)

/-- At the last observation before ego's current run in `i`, ego occupied carrier `c` and not `i`.
    Read at an entry, this is the observation just before the entry. -/
def cameFrom (c i : String) : Formula :=
  .since (occ "ego" i) (.and (occ "ego" c) (.not (occ "ego" i)))

/-- s2: a stop sign governs carrier `c`, or governs intersection `i` itself (beside that reading). -/
def stopGoverned (c i : String) : Formula :=
  .existsDevice (.lit "stop_sign") "D"
    (.or (.atom "dev_governs" [.var "D", .var c] []) (.atom "dev_governs" [.var "D", .var i] []))

/-- s2: the whole selection of the approach carrier `c` of the entry into `i`: occupied by ego at the
    observation before the entry, its entrance end `i`, governed by a stop sign. -/
def selection (c i : String) : Formula :=
  .and (cameFrom c i) (.and (laneEnters c i) (stopGoverned c i))

/-! ### s3: the search for the halt, back from the entry -/

/-- The previous entry of ego into `i` through carrier `c`: it ends a search. -/
def previousEntry (c i : String) : Formula := .and (entry i) (cameFrom c i)

/-- The act is found in the past: at the last observation before the current run of ego in `i`,
    a halt `found` held at some observation since which neither the approach start `start` nor a
    previous entry through `c` occurred. Unknown where the search reaches the start of the
    recording without either end (the unobserved past). -/
def searched (c i : String) (start found : Formula) : Formula :=
  .since (occ "ego" i)
    (.and (.not (occ "ego" i)) (.since (.not (.or start (previousEntry c i))) found))

/-- Ego on a carrier the mark `m` marks. -/
def onMarkedCarrier (m : String) : Formula :=
  .existsRegion (.lit "travel_region") "C2" (.and (occ "ego" "C2") (entranceOf m "C2"))

/-- Ego on a carrier whose entrance end is intersection `i`. -/
def onApproachTo (i : String) : Formula :=
  .existsRegion (.lit "travel_region") "C2" (.and (occ "ego" "C2") (laneEnters "C2" i))

/-- Place (1), crosswalk `x` marking `c`: halted, footprint off the crosswalk, the crosswalk ahead
    along `c`'s direction, the body within the stop-point tolerance of it. -/
def atCrosswalk (x c : String) : Formula :=
  .and halted (.and (.not (occ "ego" x))
    (.and (.cmp (offsetAlong x c) .gt zeroMetres) (.cmp (distTo x) .le pStopPointTolerance)))

/-- Approach start for crosswalk `x`: on a carrier it marks, off it, short of it, farther than the
    tolerance. -/
def startCrosswalk (x c : String) : Formula :=
  .and (onMarkedCarrier x) (.and (.not (occ "ego" x))
    (.and (.cmp (offsetAlong x c) .gt zeroMetres) (.cmp (distTo x) .gt pStopPointTolerance)))

/-- Place (2), pavement stop line `l` marking `c`: halted, the body within the tolerance of the line,
    the line not behind ego's reference point along `c`'s direction. -/
def atStopLine (l c : String) : Formula :=
  .and halted (.and (.cmp (distTo l) .le pStopPointTolerance) (.cmp (offsetAlong l c) .ge zeroMetres))

/-- Approach start for stop line `l`. -/
def startStopLine (l c : String) : Formula :=
  .and (onMarkedCarrier l) (.and (.not (occ "ego" l))
    (.and (.cmp (offsetAlong l c) .gt zeroMetres) (.cmp (distTo l) .gt pStopPointTolerance)))

/-- s4: along every intersecting highway (one `i` lies on and `c` does not), the sight distance is
    at least the view bound. -/
def viewOfTraffic (c i : String) : Formula :=
  .forallRegion (.lit "highway") "H"
    (.implies (.and (onWay i "H") (.not (onWay c "H"))) (.cmp (sightAlong "H") .ge pStopViewSightDistance))

/-- Place (3), the point nearest the intersecting highway: halted, footprint outside `i`, `i` ahead
    along `c`'s direction, the body within the tolerance of `i`, with the view of s4. -/
def atIntersectionEdge (c i : String) : Formula :=
  .and halted (.and (.not (occ "ego" i))
    (.and (.cmp (offsetAlong i c) .gt zeroMetres)
      (.and (.cmp (distTo i) .le pStopPointTolerance) (viewOfTraffic c i))))

/-- Approach start for place (3): on a carrier entering `i`, outside it, short of it, farther than
    the tolerance from it. -/
def startIntersectionEdge (c i : String) : Formula :=
  .and (onApproachTo i) (.and (.not (occ "ego" i))
    (.and (.cmp (offsetAlong i c) .gt zeroMetres) (.cmp (distTo i) .gt pStopPointTolerance)))

/-- No crosswalk marks `c` (every crosswalk's list observed and excluding it). -/
def noCrosswalk (c : String) : Formula :=
  .forallRegion (.lit "crosswalk") "X" (.not (entranceOf "X" c))

/-- No pavement stop line marks `c` (every list observed and excluding it). -/
def noPavementLine (c : String) : Formula :=
  .forallRegion (.lit "stop_line") "L" (.not (.and (entranceOf "L" c) (pavementLine "L")))

/-- s3: the duty owed through carrier `c` at the entry into `i`, at the governing place in order. -/
def stopThrough (c i : String) : Formula :=
  .and
    (.forallRegion (.lit "crosswalk") "X"
      (.implies (entranceOf "X" c) (searched c i (startCrosswalk "X" c) (atCrosswalk "X" c))))
    (.and
      (.implies (noCrosswalk c)
        (.forallRegion (.lit "stop_line") "L"
          (.implies (.and (entranceOf "L" c) (pavementLine "L"))
            (searched c i (startStopLine "L" c) (atStopLine "L" c)))))
      (.implies (.and (noCrosswalk c) (noPavementLine c))
        (searched c i (startIntersectionEdge c i) (atIntersectionEdge c i))))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (trigger): approaching a stop intersection indicated by a stop sign; s5 (trigger): before entering the intersection -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "I"
    (.and (entry "I")
      (.or (.existsRegion (.lit "lane") "C" (selection "C" "I"))
           (.existsRegion (.lit "travel_region") "C" (selection "C" "I"))))

/-- Obligation: s3 (obligation): shall stop before entering the crosswalk on the near side of the intersection or, if there is no crosswalk, shall stop at a clearly marked stop line, or if none, then at the point nearest the intersecting highway; s4 (standard): where the driver has a view of approaching traffic on the intersecting highway -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "I"
    (.implies (entry "I")
      (.forallRegion (.lit "travel_region") "C"
        (.implies (selection "C" "I") (stopThrough "C" "I"))))

def rule : Rule :=
  { id := "NRS_484A_450_2"
    laws := ["NRS-484A-450-2"]
    binders :=
      [ { name := "ego", cls := clsEgo } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "where the driver has a view of approaching traffic on the intersecting highway"
          concepts := ["st.highway", "st.on_way", "st.sight_along_way"]
          params := ["p.stop_view_sight_distance"]
          convention := "Intersection sight distance for a stop-controlled approach: the distance along the intersecting highway, in each direction, within which an approaching vehicle must be visible from the eye of a driver halted at the approach; st.sight_along_way along the intersecting highway (a st.highway region the intersection lies on, st.on_way, other than the way of the approach carrier) at the halt is at least the bound."
          surrogate := false } ]
    purposes := [.deviceInstruction]
    residues := []
    narrowings :=
      [ { span := "s3"
          why := "The previous entry of ego into the intersection that ends the search (\"the previous entry of ego into I through the same place\") is read as an entry from the same approach carrier: ego entered the intersection and, at the observation before, occupied that carrier and not the intersection."
          kind := "reading" }
      , { span := "s3"
          why := "\"the line not behind ego along C's direction\" is read at ego's reference point: the signed offset of the stop line from the reference point along the carrier's designated direction is at least zero (prim.region_offset_along)."
          kind := "reading" }
      , { span := "s3"
          why := "Where several crosswalks mark the carrier, the halt before each is searched for separately, each search ending at its own crosswalk's approach start or at the previous entry."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484A_450_2
