/-
  NRS_484A_450_3 — NRS-484A-450-3

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    e1 (subject): 3. The driver of a vehicle
    e2 (trigger): approaching a yield sign
    e3 (standard): if required for safety to stop
    e4 (obligation): shall stop before entering the crosswalk on the nearest side of the intersection or, if there is no crosswalk, at a clearly marked stop line, or if none, then at the point nearest the intersecting highway where the driver has a view of approaching traffic on the intersecting highway.

  Elements (span → atoms, derived):
    e1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    e2: atoms ['dev.yield_sign', 'dev.governs', 'rel.occupies', 'st.intersection', 'st.lane', 'st.lane_enters', 'st.travel_region'], derived ['drv.position.enters_region']
    e4: atoms ['prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.stop_line', 'st.intersection', 'ru.aggregate=DEF-NRS-484A-285::traffic'], derived ['drv.motion.at_rest']

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484A_450_3

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pConflictClearance : Term := .param "p.conflict_clearance"
def pConflictHorizon : Term := .param "p.conflict_horizon"
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-
  How the spans are written.

  e1: `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.

  e2: the intersection `x` (quantifier over `intersection`) is the one s enters
    (`drv_position_enters_region s x`). The approach carrier `c` ranges over `travel_region`: s
    occupies it and it enters x (`st_lane_enters c x`), and it is a lane (some `lane` region is c),
    or no lane s occupies enters x (the guard of `st.lane_enters`). A yield sign governs c
    (`existsDevice yield_sign d, dev_governs d c`). All of this is read at the observation before
    the entry: at an entry observation (s in x here, not at the observation before) the formula
    `rises (¬φ ∨ rel_occupies s x)` is exactly φ at the observation before (`atPrevious`), since
    the disjunct `rel_occupies s x` is true here and false there.

  e3 (operationalization): at some observation of the searched approach, s's footprint off x
    (`¬ rel_occupies s x`), some road user u of `DEF-NRS-484A-285::traffic`, not s, approaches s
    within `p.conflict_horizon` (`prim_closest_approach_within`) to a closest-approach centre
    distance below `p.conflict_clearance` (`prim_closest_approach_distance`).

  e4: the places, in order (`byPlace`): (1) a crosswalk recorded as marking c
    (`st_entrance_of w c`); (2) where no crosswalk marks c, a stop line marked by pavement
    (`st_stop_line_marked_by l pavement`) marking c; (3) where neither, the entrance end of c into
    x. The halt (`drv_motion_at_rest s p.halt_speed_tolerance`) is: (1) off the crosswalk, short of
    it along c (`prim_region_offset_along s w c > 0`) and within `p.stop_point_tolerance` of it
    (`st_region_geometry_distance`); (2) not past the stop line (offset ≥ 0) and within the
    tolerance; (3) off x, short of it along c and within the tolerance.

  The search (`searchBack`): `since` from the observation before the entry back to the approach
  start — s on c, upstream of the governing mark (offset > 0) and farther from it than the
  tolerance (`approachStart`, written over the same place order) — or to s's previous entry into
  x (`drv_position_enters_region s x`), whichever is later, both included; nothing else ends it.
  The recording's start ends it as false (conduct before the recording is not counted). The same
  search bounds the conflict of e3 in the applicability, and the obligation repeats the whole
  selection of x and c (rule 3c), owing the halt through every approach carrier so selected.
-/

def vX : Arg := .var "x"
def vC : Arg := .var "c"

/-- s's footprint overlaps the region. -/
def occ (r : Arg) : Formula := .atom "rel_occupies" [vS, r] []

/-- s enters the intersection x here. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- s at rest here. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- The mark (crosswalk or stop line) is recorded as marking c's entrance. -/
def marksC (mk : String) : Formula := .atom "st_entrance_of" [.var mk, vC] []

/-- The stop line is marked on the pavement. -/
def pavement (l : String) : Formula := .atom "st_stop_line_marked_by" [.var l, .lit "pavement"] []

/-- Signed distance from s's reference point to the region along c's designated direction. -/
def offsetAlong (r : String) : Term := .quantity "prim_region_offset_along" [vS, .var r, vC] []

/-- Ground distance from s's body to the region. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

def shortOf (r : String) : Formula := .cmp (offsetAlong r) .gt zeroMetres
def notPast (r : String) : Formula := .cmp (offsetAlong r) .ge zeroMetres
def withinTol (r : String) : Formula := .cmp (distTo r) .le pStopPointTolerance
def beyondTol (r : String) : Formula := .cmp (distTo r) .gt pStopPointTolerance

/-- Some crosswalk is recorded as marking c. -/
def crosswalkMarksC : Formula := .existsRegion (.lit "crosswalk") "wn" (marksC "wn")

/-- Some stop line marked on the pavement is recorded as marking c. -/
def stopLineMarksC : Formula := .existsRegion (.lit "stop_line") "ln" (.and (pavement "ln") (marksC "ln"))

/-- The place order of e4: the crosswalk marking c; where none, the pavement stop line marking c;
    where neither, the entrance end of c into x. -/
def byPlace (atCrosswalk atStopLine : String → Formula) (atEntrance : Formula) : Formula :=
  .or (.existsRegion (.lit "crosswalk") "w" (.and (marksC "w") (atCrosswalk "w")))
    (.or (.and (.not crosswalkMarksC)
              (.existsRegion (.lit "stop_line") "l" (.and (.and (pavement "l") (marksC "l")) (atStopLine "l"))))
         (.and (.not crosswalkMarksC) (.and (.not stopLineMarksC) atEntrance)))

/-- e4: s at rest at the place. -/
def haltAtPlace : Formula :=
  .and atRest
    (byPlace (fun w => .and (.not (occ (.var w))) (.and (shortOf w) (withinTol w)))
             (fun l => .and (notPast l) (withinTol l))
             (.and (.not (occ vX)) (.and (shortOf "x") (withinTol "x"))))

/-- The approach start: s on c, upstream of the governing mark and outside its stopping zone. -/
def approachStart : Formula :=
  .and (occ vC)
    (byPlace (fun w => .and (shortOf w) (beyondTol w))
             (fun l => .and (shortOf l) (beyondTol l))
             (.and (shortOf "x") (beyondTol "x")))

/-- ψ at some observation back to the approach start or s's previous entry into x, both included. -/
def searchBack (ψ : Formula) : Formula := .since (.not (.or approachStart entersX)) ψ

/-- e3: with s off x, another road user of the traffic aggregate closes on s. -/
def conflict : Formula :=
  .and (.not (occ vX))
    (.existsUser "u"
      (.and (.atom "ru_aggregate" [.var "u", .lit "DEF-NRS-484A-285::traffic"] [])
        (.and (.not (.same (.var "u") vS))
          (.and (.derived "prim_closest_approach_within" [vS, .var "u"] [pConflictHorizon])
                (.cmp (.quantity "prim_closest_approach_distance" [vS, .var "u"] [pConflictHorizon])
                  .lt pConflictClearance)))))

/-- e2: c is an approach carrier of s into x: occupied, entering x, and a lane or, where no lane s
    occupies enters x, a carrier of another kind. -/
def approachCarrier : Formula :=
  .and (occ vC)
    (.and (.atom "st_lane_enters" [vC, vX] [])
      (.or (.existsRegion (.lit "lane") "cl" (.same (.var "cl") vC))
           (.not (.existsRegion (.lit "lane") "ol"
              (.and (occ (.var "ol")) (.atom "st_lane_enters" [.var "ol", vX] []))))))

/-- e2: a yield sign governs c. -/
def yieldGoverned : Formula :=
  .existsDevice (.lit "yield_sign") "d" (.atom "dev_governs" [.var "d", vC] [])

/-- The selection of the approach carrier c, with the stop required for safety (e3). -/
def engaged : Formula := .and approachCarrier (.and yieldGoverned (searchBack conflict))

/-- φ at the observation before, read at an observation where s enters x. -/
def atPrevious (φ : Formula) : Formula := .rises (.or (.not φ) (occ vX))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: e2 (trigger): approaching a yield sign; e3 (standard): if required for safety to stop. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and entersX (atPrevious (.existsRegion (.lit "travel_region") "c" engaged)))

/-- Obligation: e4 (obligation): shall stop before entering the crosswalk on the nearest side of the intersection or, if there is no crosswalk, at a clearly marked stop line, or if none, then at the point nearest the intersecting highway where the driver has a view of approaching traffic on the intersecting highway. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies entersX
      (atPrevious (.forallRegion (.lit "travel_region") "c" (.implies engaged (searchBack haltAtPlace)))))

def rule : Rule :=
  { id := "NRS_484A_450_3"
    laws := ["NRS-484A-450-3"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations :=
      [ { standard := "required for safety to stop"
          concepts := ["prim.closest_approach_distance", "prim.closest_approach_within"]
          params := ["p.conflict_clearance", "p.conflict_horizon"]
          convention := "Traffic-conflict technique: a stop is required for safety where, at some observation of the approach while s is outside the intersection, some road user of the traffic aggregate other than s approaches s within the time-to-collision threshold p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance."
          surrogate := false } ]
    residues := []  -- the node's, verbatim; not yours to change
    narrowings := []  -- one { span := "<span id>", why := "<why>", kind := "reading" } per reading you chose on a carried span (kind no_atom / no_operator where the words cannot be stated), explained in the header; the record's own narrowings are not restated
    surrogate := false
    abstractions := [] }  -- the record's approved abstractions: the rule is partial coverage where any is listed

end TrafficSpec.Rules.NRS_484A_450_3
