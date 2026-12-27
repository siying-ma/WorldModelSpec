/-
  LVMC_11_20_040 — LVMC-11-20-040

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    w1 (trigger): When stop signs are erected as herein authorized
    w2 (trigger): at or near the entrance to any intersection
    w3 (subject): every driver of a vehicle
    w4 (trigger): approaching such a stop sign
    w5 (obligation): shall stop such vehicle
    w6 (condition): before entering the crosswalk on the near side of the intersection
    w7 (condition): or, in the event there is no crosswalk,
    w8 (condition): shall stop at a clearly marked stop line
    w9 (condition): but if none, then at a point at the entrance to the intersecting street or highway

  Elements (span → atoms, derived):
    w1: atoms ['dev.stop_sign', 'dev.governs'], derived []
    w2: atoms ['st.intersection', 'st.lane_enters', 'st.travel_region', 'st.lane'], derived []
    w3: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    w4: atoms ['rel.occupies'], derived ['drv.position.enters_region']
    w5: atoms [], derived ['drv.motion.at_rest']
    w6: atoms ['st.crosswalk', 'st.entrance_of', 'rel.occupies', 'st.region_geometry', 'prim.region_offset_along'], derived []
    w7: atoms ['st.crosswalk', 'st.entrance_of'], derived []
    w8: atoms ['st.stop_line', 'st.entrance_of', 'st.region_geometry', 'prim.region_offset_along'], derived []
    w9: atoms ['st.stop_line', 'st.entrance_of', 'st.intersection', 'rel.occupies', 'st.region_geometry', 'prim.region_offset_along'], derived []

  How each span is written.
    w3: the class of `s` is `ru_aggregate s "DEF-NRS-484A-320::vehicle"`.
    w4 + w2 + w1 (applicability): some intersection `x` (kind `intersection`) that `s` enters here
      (`drv_position_enters_region s x`), through some carrier `c` ranged over `travel_region`
      (`approachCarrier`): `s` occupies `c` here or at the previous observation
      (`since (enters x) (occ c)`, read at the entry: `occ c` here, or at the observation before, where
      `enters x` is false), `c` enters `x`
      (`st_lane_enters c x`), a device of kind `stop_sign` governs `c` (`dev_governs d c`), and `c` is
      a lane (`∃ lane c1, same c1 c`) or no lane `s` so occupies enters `x` (the lane-first guard of
      the `st.lane_enters` contract).
    w5 (act): `drv_motion_at_rest s p.halt_speed_tolerance` at an observation at which `s` occupies `c`
      and is at the governing place (`atPlace`).
    w6/w7/w8/w9 (the place, in the words' order, `governingMark`):
      (1) a `crosswalk` k with `st_entrance_of k c`: `¬ occ k`, offset of k along c > 0, distance ≤
          p.stop_point_tolerance;
      (2) no crosswalk recorded as marking c, and a `stop_line` l with `st_stop_line_marked_by l
          pavement` and `st_entrance_of l c`: distance ≤ p.stop_point_tolerance, offset ≥ 0;
      (3) neither: `¬ occ x`, offset of x along c > 0, distance ≤ p.stop_point_tolerance.
      An unobserved association leaves the selection unknown through the three-valued connectives.
    History bound: `haltFound` = `since (¬ searchEnd) (halted ∧ ¬ enters x)`, with `searchEnd` the
      approach start (`s` on c, the governing mark ahead along c (offset > 0) and farther than
      p.stop_point_tolerance — farther than the tolerance entails off the mark, since the distance of an
      overlapping body is zero) or an entry of `s` into x. At the judged entry itself `searchEnd`
      holds, so `haltFound` is false there; the duty `owed` = `rises (¬ haltFound)` is therefore
      `haltFound` at the observation before the entry: a halt found between the last approach start
      or previous entry and the entry. `since` reads the recording only, so a search that reaches the
      first observation without the act finds none.
    Several carriers: the obligation quantifies `c` universally over the carriers the applicability
      selects (the same selection, written again), so it is met only where met through every one.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.LVMC_11_20_040

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- Quantifier variables: the intersection entered, the carrier, the crosswalk, the stop line, the
    device, and two lanes read for the lane-first guard. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vK : Arg := .var "k"
def vL : Arg := .var "l"
def vD : Arg := .var "d"
def vC1 : Arg := .var "c1"
def vC2 : Arg := .var "c2"

/-- `s`'s footprint overlaps region `r` (rel.occupies). -/
def occ (r : Arg) : Formula := .atom "rel_occupies" [vS, r] []

/-- w4: `s` enters intersection `x` here. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- At the observation of an entry into `x`: `s` occupies `r` here or at the observation before
    (`since (enters x) (occ r)` is `occ r` here, or `enters x` here and `occ r` at the observation
    before, `enters x` being false there since `s` was then outside `x`). -/
def occHereOrPrev (r : Arg) : Formula := .since entersX (occ r)

/-- w1: a stop sign governs carrier `c`. -/
def governedByStopSign : Formula :=
  .existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [vD, vC] [])

/-- `c` is a lane (or a kind refining a lane). -/
def carrierIsLane : Formula := .existsRegion (.lit "lane") "c1" (.same vC1 vC)

/-- No lane `s` occupies (here or at the previous observation) enters `x`. -/
def noLaneEnteringX : Formula :=
  .not (.existsRegion (.lit "lane") "c2"
    (.and (occHereOrPrev vC2) (.atom "st_lane_enters" [vC2, vX] [])))

/-- w2/w4/w1: `c` is an approach carrier of `s` into `x` that a stop sign governs. -/
def approachCarrier : Formula :=
  .and (.and (occHereOrPrev vC) (.atom "st_lane_enters" [vC, vX] []))
    (.and governedByStopSign (.or carrierIsLane noLaneEnteringX))

/-- Ground distance from `s`'s body to region `r` (st.region_geometry). -/
def dist (r : Arg) : Term := .measure "st_region_geometry_distance" [vS, r]

/-- Signed distance from `s`'s reference point to `r` along `c`'s direction. -/
def offsetAlong (r : Arg) : Term := .quantity "prim_region_offset_along" [vS, r, vC] []

/-- `r` is recorded as marking `c`'s entrance. -/
def marksC (r : Arg) : Formula := .atom "st_entrance_of" [r, vC] []

/-- A stop line marked on the pavement (w8 "clearly marked"). -/
def pavementLine : Formula := .atom "st_stop_line_marked_by" [vL, .lit "pavement"] []

/-- w7: some crosswalk is recorded as marking `c`'s entrance. -/
def crosswalkMarksC : Formula := .existsRegion (.lit "crosswalk") "k" (marksC vK)

/-- w9 "if none": some pavement stop line is recorded as marking `c`'s entrance. -/
def lineMarksC : Formula := .existsRegion (.lit "stop_line") "l" (.and pavementLine (marksC vL))

/-- The governing mark in the words' order, with a condition at each: a crosswalk marking `c`
    (w6); else a pavement stop line marking `c` (w7, w8); else the intersection (w9). -/
def governingMark (atK atL atX : Formula) : Formula :=
  .or (.existsRegion (.lit "crosswalk") "k" (.and (marksC vK) atK))
    (.and (.not crosswalkMarksC)
      (.or (.existsRegion (.lit "stop_line") "l" (.and (.and pavementLine (marksC vL)) atL))
        (.and (.not lineMarksC) atX)))

/-- w6: before entering the crosswalk, within the tolerance of it. -/
def atCrosswalk : Formula :=
  .and (.not (occ vK))
    (.and (.cmp (offsetAlong vK) .gt zeroMetres) (.cmp (dist vK) .le pStopPointTolerance))

/-- w8: at the stop line: within the tolerance and the line not behind `s`. -/
def atStopLine : Formula :=
  .and (.cmp (dist vL) .le pStopPointTolerance) (.cmp (offsetAlong vL) .ge zeroMetres)

/-- w9: at the entrance to the intersection, short of it and within the tolerance. -/
def atIntersectionEntrance : Formula :=
  .and (.not (occ vX))
    (.and (.cmp (offsetAlong vX) .gt zeroMetres) (.cmp (dist vX) .le pStopPointTolerance))

/-- Upstream of a mark's stopping zone: the mark ahead along `c` and farther than the tolerance. -/
def upstreamOf (r : Arg) : Formula :=
  .and (.cmp (offsetAlong r) .gt zeroMetres) (.cmp (dist r) .gt pStopPointTolerance)

/-- `s`, on `c`, at the governing place. -/
def atPlace : Formula := governingMark atCrosswalk atStopLine atIntersectionEntrance

/-- The approach start: `s`, on `c`, outside the governing mark's stopping zone upstream. -/
def approachStart : Formula := .and (occ vC) (governingMark (upstreamOf vK) (upstreamOf vL) (upstreamOf vX))

/-- w5: the act, a halt on `c` at the governing place. -/
def halted : Formula :=
  .and (.derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]) (.and (occ vC) atPlace)

/-- Where the search into the past ends: the approach start or an entry of `s` into `x`. -/
def searchEnd : Formula := .or approachStart entersX

/-- A halt before an entry, with no approach start or entry since. -/
def haltFound : Formula := .since (.not searchEnd) (.and halted (.not entersX))

/-- The duty at the entry: a halt found at the observation before it (at the entry `searchEnd`
    holds, so `haltFound` is false there and its fall is its value at the observation before). -/
def owed : Formula := .rises (.not haltFound)

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula := .atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] []

/-- Applicability: w1, w2, w4 — `s` enters an intersection through an approach carrier a stop sign
    governs. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x"
    (.and entersX (.existsRegion (.lit "travel_region") "c" approachCarrier))

/-- Obligation: w5 at the place w6–w9 select, through every approach carrier so selected. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies entersX
      (.forallRegion (.lit "travel_region") "c" (.implies approachCarrier owed)))

def rule : Rule :=
  { id := "LVMC_11_20_040"
    laws := ["LVMC-11-20-040"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := []
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.LVMC_11_20_040
