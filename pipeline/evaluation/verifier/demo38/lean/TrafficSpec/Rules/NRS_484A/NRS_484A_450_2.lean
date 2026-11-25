/-
  NRS_484A_450_2 — NRS-484A-450-2

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    s1 (subject): Every driver of a vehicle
    s2 (trigger): approaching a stop intersection indicated by a stop sign
    s3 (obligation): shall stop before entering the crosswalk on the near side of the intersection or, if there is no crosswalk, shall stop at a clearly marked stop line, or if none, then at the point nearest the intersecting highway where the driver has a view of approaching traffic on the intersecting highway before entering the intersection.

  Elements (span → atoms, derived):
    s1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    s2: atoms ['st.intersection', 'st.lane', 'st.roadway', 'st.lane_enters', 'dev.stop_sign', 'dev.governs', 'rel.occupies'], derived []
    s3: atoms ['st.crosswalk', 'st.stop_line', 'st.entrance_of', 'st.lane_enters', 'st.lane_direction', 'st.region_geometry', 'prim.region_offset_along', 'rel.occupies', 'st.intersection', 'st.highway', 'st.on_way', 'st.sight_along_way'], derived ['drv.motion.at_rest']

  How each span is written.
    s1: `ru_aggregate ego "DEF-NRS-484A-320::vehicle"`; "driver" is read through the vehicle's
        motion (the record's agency reading), so no further atom.
    s2: the judged observation E is an entry into an intersection I (`existsRegion intersection`):
        `rises (rel_occupies ego I)`. The approach carrier c is a lane or a roadway (one quantifier
        per kind the record names) that ego occupied at the observation before E: written
        `rises (occupies ego I ∨ ¬ occupies ego c)`, which is exactly "ego in I now, and at the
        previous observation not in I and on c" (no `prev` operator exists; this edge is its exact
        form). c enters I (`st_lane_enters c I`) and some stop sign governs c or, beside that, I
        itself (`existsDevice stop_sign`, `dev_governs`). Where the observation before E shows ego
        on no lane and no roadway, the entry is unknown: `definedWhen (rises (occupies ego I ∨
        ¬∃carrier occupied)) ff` joined by `or`.
    s3: the obligation re-selects I and every carrier c as the applicability does (∀ intersection,
        ∀ lane, ∀ roadway, implication), so the duty is owed through each such carrier. Per c the
        places are read in the words' order: (1) a crosswalk recorded as marking c
        (`st_entrance_of W c`); (2) else (crosswalk entrances observed and excluding c, the negated
        existential) a stop line marked on the pavement (`st_stop_line_marked_by L pavement`)
        marking c; (3) else neither. Each place is a search into the past, `since (¬ end) halt`:
          halt (1): at rest (`drv_motion_at_rest`, p.speed_resolution), some W marking c not
            occupied, `prim_region_offset_along ego W c > 0`, body distance to W
            (`st_region_geometry_distance`) ≤ p.stop_point_tolerance;
          halt (2): at rest, footprint off I, some pavement L marking c with distance ≤ tolerance and
            offset along c ≥ 0 (not past it);
          halt (3): at rest, footprint off I, offset to I along c > 0, and some highway H with
            `st_on_way I H`, ¬`st_on_way c H`, `st_sight_along_way ego H` ≥ p.stop_view_sight_distance.
          approach start (1)/(2): for every mark of the place's kind marking c: ego occupies a
            carrier (lane or roadway) the mark is recorded as marking, footprint off the mark,
            offset along c > 0, distance > tolerance; (3): ego on c, off I, offset to I > 0,
            distance to I > tolerance.
        The search also ends at the previous entry into I (see narrowing below). `since` carries
        the unobserved past as unknown, so a recording that begins inside the approach is unknown.

  Narrowing chosen (declared in `narrowings`):
    s3: the previous entry into I is written as the observation at which ego's footprint last left
        I (`rises (¬ occupies ego I)`), since `since` requires its left operand at the judged
        observation itself, where the current entry rises. Between a previous entry and that exit
        ego overlaps I, where places (2) and (3) admit no halt; place (1) admits none there unless
        the body overlaps I while short of the crosswalk without touching it.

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

/-! Leaves, over the subject `ego`. -/

/-- ego's footprint overlaps region `r` (rel.occupies). -/
def occ (r : String) : Formula := .atom "rel_occupies" [vEgo, .var r] []
/-- mark `l` (a crosswalk or a stop line) is recorded as marking carrier `c`'s entrance. -/
def marks (l c : String) : Formula := .atom "st_entrance_of" [.var l, .var c] []
/-- carrier `c` is an approach to intersection `i`. -/
def entersI (c i : String) : Formula := .atom "st_lane_enters" [.var c, .var i] []
def governs (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def pavement (l : String) : Formula := .atom "st_stop_line_marked_by" [.var l, .lit "pavement"] []
def onWay (r w : String) : Formula := .atom "st_on_way" [.var r, .var w] []
def atRest : Formula := .derived "drv_motion_at_rest" [vEgo] [pSpeedResolution]
/-- signed distance from ego's reference point to `r` along carrier `c`'s designated direction. -/
def offsetAlong (r c : String) : Term := .quantity "prim_region_offset_along" [vEgo, .var r, .var c] []
/-- ground distance from ego's body outline to `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vEgo, .var r]
def sightAlong (w : String) : Term := .measure "st_sight_along_way" [vEgo, .var w]

/-- Some carrier `v` (a lane, or a roadway recorded as a directed segment) satisfying φ. -/
def someCarrier (v : String) (φ : Formula) : Formula :=
  .or (.existsRegion (.lit "lane") v φ) (.existsRegion (.lit "roadway") v φ)
/-- Every carrier `v` (lane, roadway) satisfying φ. -/
def everyCarrier (v : String) (φ : Formula) : Formula :=
  .and (.forallRegion (.lit "lane") v φ) (.forallRegion (.lit "roadway") v φ)

/-! s2: the entry and the approach carrier. -/

/-- ego's footprint comes to overlap `i` at this observation. -/
def entered (i : String) : Formula := .rises (occ i)
/-- ego enters `i` here, and at the previous observation it was off `i` and on `c`. -/
def enteredVia (c i : String) : Formula := .rises (.or (occ i) (.not (occ c)))
/-- a stop sign governs `c`, or beside that `i` itself. -/
def stopGoverned (c i : String) : Formula :=
  .existsDevice (.lit "stop_sign") "d" (.or (governs "d" c) (governs "d" i))
/-- the record's whole selection of the approach carrier `c` into intersection `i`. -/
def approach (c i : String) : Formula :=
  .and (enteredVia c i) (.and (entersI c i) (stopGoverned c i))

/-! s3: the places and their searches. -/

/-- footprint off `r`, short of it along `c`, and farther from it than the tolerance. -/
def outsideZone (r c : String) : Formula :=
  .and (.not (occ r))
    (.and (.cmp (offsetAlong r c) .gt zeroMetres) (.cmp (distTo r) .gt pStopPointTolerance))

/-- ego on a carrier mark `l` is recorded as marking. -/
def onMarkedCarrier (l : String) : Formula := someCarrier "c2" (.and (marks l "c2") (occ "c2"))

/-- The observation at which ego's footprint left `i`: the end of the previous entry. -/
def leftI (i : String) : Formula := .rises (.not (occ i))

/-- Search back from the judged observation for `halt`, ending at `start` or at the previous entry. -/
def search (i : String) (start halt : Formula) : Formula :=
  .since (.not (.or start (leftI i))) halt

/-- Place (1): a crosswalk recorded as marking `c`. -/
def crosswalkMarks (c : String) : Formula := .existsRegion (.lit "crosswalk") "W1" (marks "W1" c)
def startCrosswalk (c : String) : Formula :=
  .forallRegion (.lit "crosswalk") "W2"
    (.implies (marks "W2" c) (.and (onMarkedCarrier "W2") (outsideZone "W2" c)))
def haltCrosswalk (c : String) : Formula :=
  .and atRest
    (.existsRegion (.lit "crosswalk") "W3"
      (.and (marks "W3" c)
        (.and (.not (occ "W3"))
          (.and (.cmp (offsetAlong "W3" c) .gt zeroMetres) (.cmp (distTo "W3") .le pStopPointTolerance)))))

/-- Place (2): a stop line marked on the pavement recorded as marking `c`. -/
def stopLineMarks (c : String) : Formula :=
  .existsRegion (.lit "stop_line") "L1" (.and (pavement "L1") (marks "L1" c))
def startStopLine (c : String) : Formula :=
  .forallRegion (.lit "stop_line") "L2"
    (.implies (.and (pavement "L2") (marks "L2" c)) (.and (onMarkedCarrier "L2") (outsideZone "L2" c)))
def haltStopLine (c i : String) : Formula :=
  .and atRest
    (.and (.not (occ i))
      (.existsRegion (.lit "stop_line") "L3"
        (.and (pavement "L3")
          (.and (marks "L3" c)
            (.and (.cmp (distTo "L3") .le pStopPointTolerance) (.cmp (offsetAlong "L3" c) .ge zeroMetres))))))

/-- Place (3): short of the intersection, with the view along an intersecting highway. -/
def startView (c i : String) : Formula := .and (occ c) (outsideZone i c)
def haltView (c i : String) : Formula :=
  .and atRest
    (.and (.not (occ i))
      (.and (.cmp (offsetAlong i c) .gt zeroMetres)
        (.existsRegion (.lit "highway") "H"
          (.and (onWay i "H")
            (.and (.not (onWay c "H")) (.cmp (sightAlong "H") .ge pStopViewSightDistance))))))

/-- The duty owed through carrier `c` at the entry into `i`, its places in the words' order. -/
def duty (c i : String) : Formula :=
  .and (.implies (crosswalkMarks c) (search i (startCrosswalk c) (haltCrosswalk c)))
    (.implies (.not (crosswalkMarks c))
      (.and (.implies (stopLineMarks c) (search i (startStopLine c) (haltStopLine c i)))
        (.implies (.not (stopLineMarks c)) (search i (startView c i) (haltView c i)))))

/-- Class of `ego`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsEgo : Formula := .atom "ru_aggregate" [vEgo, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: s2 (trigger): approaching a stop intersection indicated by a stop sign -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "I"
    (.and (entered "I")
      (.or (someCarrier "c" (approach "c" "I"))
        (.definedWhen (.rises (.or (occ "I") (.not (someCarrier "c0" (occ "c0"))))) .ff)))

/-- Obligation: s3 (obligation): shall stop before entering the crosswalk on the near side of the intersection or, if there is no crosswalk, shall stop at a clearly marked stop line, or if none, then at the point nearest the intersecting highway where the driver has a view of approaching traffic on the intersecting highway before entering the intersection. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "I"
    (everyCarrier "c" (.implies (approach "c" "I") (duty "c" "I")))

def rule : Rule :=
  { id := "NRS_484A_450_2"
    laws := ["NRS-484A-450-2"]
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
    narrowings :=
      [ { span := "s3"
          why := "The search's end at the previous entry into the intersection is written as the observation at which the subject's footprint last left the intersection (rises of not occupying it): `since` needs its left operand at the judged entry itself, where the current entry rises. Between a previous entry and that exit the footprint overlaps the intersection, where the stop-line and view places admit no halt; the crosswalk place admits none there unless the body overlaps the intersection while short of the crosswalk without touching it."
          kind := "reading" } ]
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484A_450_2
