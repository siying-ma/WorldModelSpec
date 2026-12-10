/-
  NRS_484B_250_4_o1 — NRS-484B-250-4

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    g1 (subject): 4. When a vehicle
    g2 (trigger): enters an intersection
    g3 (trigger): controlled by a traffic-control signal
    g4 (trigger): which is installed and has its vehicular signals uncovered,
    g5 (trigger): but is inoperative at the time the vehicle enters the intersection,
    g6 (subject): the driver of the vehicle
    g7 (obligation): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway.
    g10 (sibling): After making such a stop,
    g11 (sibling): the driver shall proceed cautiously,
    g12 (sibling): yielding to vehicles which have previously completed a stop or are within the intersection.

  Elements (span → atoms, derived):
    g1: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g2: atoms ['rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    g3: atoms ['dev.traffic_signal', 'dev.governs', 'st.lane_enters', 'st.lane', 'st.travel_region'], derived []
    g4: atoms ['dev.traffic_signal'], derived []
    g5: atoms ['dev.inoperative'], derived ['drv.position.enters_region']
    g6: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    g7: atoms ['prim.region_offset_along', 'rel.occupies', 'st.crosswalk', 'st.entrance_of', 'st.region_geometry', 'st.stop_line', 'st.intersection'], derived ['drv.motion.at_rest']

  How each span is written:
    g1/g6  `ru_aggregate s "DEF-NRS-484A-320::vehicle"` (the binder class).
    g2     an intersection x (quantifier kind `intersection`) with `drv_position_enters_region s x`.
           The approach carrier c (quantifier kind `travel_region`) is one s occupied at the
           observation before the entry: "φ at the observation before the entry" is written
           `since (rel_occupies s x) (φ ∧ ¬ rel_occupies s x)`, which at an entry observation (s in
           x now, not at the one before) is exactly φ at the observation before.
    g3     c enters x (`st_lane_enters c x`) and is a lane (`∃ lane l, same l c`) or no lane s
           occupied at the observation before enters x. The governing head is a `traffic_signal`
           device d with `dev_governs d c ∨ dev_governs d x`.
    g4     `dev_traffic_signal_uncovered d`; installed/official is read from presence (record).
    g5     some uncovered head governs c or x, and every uncovered head governing c or x is
           `dev_inoperative`, read at the entry observation (the applicability is judged there).
    g7     for every approach carrier c selected as in the applicability (the whole selection
           repeated in the obligation), the duty through c, by place:
             (1) some stop line m marked_by pavement with `st_entrance_of m c`: halt
                 (`drv_motion_at_rest`, p.halt_speed_tolerance) with offset along c to m ≥ 0 and
                 body distance to m ≤ p.stop_point_tolerance;
             (2) no such line, and some crosswalk w with `st_entrance_of w c`: halt off w
                 (¬ rel_occupies s w), offset along c to w > 0, distance ≤ tolerance;
             (3) neither: halt off x, offset along c to x > 0, distance to x ≤ tolerance.
           The search: at the observation before the entry, `since (¬B) H`, B the approach start
           (s on c, offset to the mark > 0 and distance > tolerance) or an entry of s into x (the
           previous entry); `since` reads only the recording, so a search that reaches the
           recording's start without a halt is false (violated), as the record's history bound
           states. "Off it" in the approach start is implied by a distance above the tolerance
           (the distance is zero where the body overlaps the mark) and is not written again.
           Several pavement lines (or crosswalks) marking c: a halt at any one of them is a halt at
           the place.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_250_4_o1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantified variables: the intersection entered, the approach carrier, a device, a mark. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vD : Arg := .var "d"

/-- s's footprint overlaps region `r`. -/
def occ (r : String) : Formula := .atom "rel_occupies" [vS, .var r] []

/-- s enters the intersection x at this observation. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- s at rest. -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Signed distance along c's direction from s's reference point to mark `r`. -/
def offsetTo (r : String) : Term := .quantity "prim_region_offset_along" [vS, .var r, vC] []

/-- Ground distance from s's body to mark `r`. -/
def distTo (r : String) : Term := .measure "st_region_geometry_distance" [vS, .var r]

/-- φ at the observation before s's entry into x (read at the entry observation). -/
def beforeEntry (φ : Formula) : Formula := .since (occ "x") (.and φ (.not (occ "x")))

/-- c is an approach carrier of s into x: occupied at the observation before the entry, entering
    x, and a lane, or of another kind while no lane s occupied then enters x. -/
def approachVia : Formula :=
  .and (beforeEntry (occ "c"))
    (.and (.atom "st_lane_enters" [vC, vX] [])
      (.or (.existsRegion (.lit "lane") "l" (.same (.var "l") vC))
           (.not (.existsRegion (.lit "lane") "l"
              (.and (beforeEntry (occ "l")) (.atom "st_lane_enters" [.var "l", vX] []))))))

/-- Device d is an uncovered traffic signal head governing c or x. -/
def uncoveredGoverning : Formula :=
  .and (.atom "dev_traffic_signal_uncovered" [vD] [])
    (.or (.atom "dev_governs" [vD, vC] []) (.atom "dev_governs" [vD, vX] []))

/-- Some uncovered head governs c or x, and every one that does is inoperative. -/
def signalInoperative : Formula :=
  .and (.existsDevice (.lit "traffic_signal") "d" uncoveredGoverning)
    (.forallDevice (.lit "traffic_signal") "d"
      (.implies uncoveredGoverning (.atom "dev_inoperative" [vD] [])))

/-- Stop line m is marked on the pavement and recorded as marking c's entrance. -/
def pavementLine (m : String) : Formula :=
  .and (.atom "st_stop_line_marked_by" [.var m, .lit "pavement"] [])
    (.atom "st_entrance_of" [.var m, vC] [])

/-- Some clearly marked stop line marks c. -/
def lineMarks : Formula := .existsRegion (.lit "stop_line") "m" (pavementLine "m")

/-- Some crosswalk is recorded as marking c. -/
def crosswalkMarks : Formula :=
  .existsRegion (.lit "crosswalk") "w" (.atom "st_entrance_of" [.var "w", vC] [])

/-- The search at the observation before the entry: a halt `h` found back to the approach start or
    the previous entry `b`. -/
def search (h b : Formula) : Formula := beforeEntry (.since (.not (.or b entersX)) h)

/-- Place (1): halt not past a pavement stop line marking c, within the tolerance of it. -/
def haltLine : Formula :=
  .existsRegion (.lit "stop_line") "m"
    (.and (pavementLine "m")
      (.and atRest
        (.and (.cmp (offsetTo "m") .ge zeroMetres) (.cmp (distTo "m") .le pStopPointTolerance))))

def startLine : Formula :=
  .existsRegion (.lit "stop_line") "m"
    (.and (pavementLine "m")
      (.and (occ "c")
        (.and (.cmp (offsetTo "m") .gt zeroMetres) (.cmp (distTo "m") .gt pStopPointTolerance))))

/-- Place (2): halt off and short of a crosswalk marking c, within the tolerance of it. -/
def haltCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "w"
    (.and (.atom "st_entrance_of" [.var "w", vC] [])
      (.and atRest
        (.and (.not (occ "w"))
          (.and (.cmp (offsetTo "w") .gt zeroMetres) (.cmp (distTo "w") .le pStopPointTolerance)))))

def startCrosswalk : Formula :=
  .existsRegion (.lit "crosswalk") "w"
    (.and (.atom "st_entrance_of" [.var "w", vC] [])
      (.and (occ "c")
        (.and (.cmp (offsetTo "w") .gt zeroMetres) (.cmp (distTo "w") .gt pStopPointTolerance))))

/-- Place (3): halt off and short of x, within the tolerance of it. -/
def haltJunction : Formula :=
  .and atRest
    (.and (.not (occ "x"))
      (.and (.cmp (offsetTo "x") .gt zeroMetres) (.cmp (distTo "x") .le pStopPointTolerance)))

def startJunction : Formula :=
  .and (occ "c")
    (.and (.cmp (offsetTo "x") .gt zeroMetres) (.cmp (distTo "x") .gt pStopPointTolerance))

/-- The duty through carrier c, by place in the order the words give. -/
def dutyVia : Formula :=
  .and (.implies lineMarks (search haltLine startLine))
    (.and (.implies (.and (.not lineMarks) crosswalkMarks) (search haltCrosswalk startCrosswalk))
      (.implies (.and (.not lineMarks) (.not crosswalkMarks)) (search haltJunction startJunction)))

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: g2 (trigger): enters an intersection; g3 (trigger): controlled by a traffic-control signal; g4 (trigger): which is installed and has its vehicular signals uncovered,; g5 (trigger): but is inoperative at the time the vehicle enters the intersection, -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and entersX
      (.existsRegion (.lit "travel_region") "c" (.and approachVia signalInoperative)))

/-- Obligation: g7 (obligation): shall proceed as if a stop sign had been erected at each entrance to the intersection and shall stop at a clearly marked stop line or, if there is none, before entering the crosswalk on the near side of the intersection or, if there is none, at the point nearest the intersection where the driver has a view of approaching traffic on the through highway. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies entersX
      (.forallRegion (.lit "travel_region") "c"
        (.implies (.and approachVia signalInoperative) dutyVia)))

def rule : Rule :=
  { id := "NRS_484B_250_4_o1"
    laws := ["NRS-484B-250-4"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_250_4_o1
