/-
  NRS_484B_310_1 — NRS-484B-310-1

  THE READING (the blueprint's; the coding session records here, per span, how each element,
  operationalization and composition below is written, and every choice the text did not dictate).

  Spans:
    t1 (trigger): Whenever an illuminated flashing red or yellow signal is used in conjunction with an official traffic-control device
    t2 (subject): it shall require obedience by vehicular traffic as follows:
    t3 (boilerplate): 1.
    t4 (trigger): When a red lens is illuminated with rapid intermittent flashes
    t5 (subject): drivers of vehicles
    t6 (obligation): shall stop
    t7 (condition): before entering the nearest crosswalk in an intersection
    t8 (condition): or at a limit line when marked
    t9 (condition): or, if none, then before entering the intersection
    t10 (reference): and the right to proceed shall be subject to the rules applicable after making a required stop

  Elements (span → atoms, derived):
    t1: atoms ['dev.traffic_signal', 'dev.governs'], derived []
    t2: atoms ['ru.aggregate=DEF-NRS-484A-285::traffic', 'ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t4: atoms ['dev.traffic_signal', 'dev.governs', 'rel.occupies', 'st.lane', 'st.travel_region', 'st.lane_enters'], derived []
    t5: atoms ['ru.aggregate=DEF-NRS-484A-320::vehicle'], derived []
    t6: atoms [], derived ['drv.motion.at_rest']
    t7: atoms ['st.crosswalk', 'st.entrance_of', 'prim.region_offset_along', 'st.region_geometry', 'rel.occupies', 'st.intersection'], derived ['drv.position.enters_region']
    t8: atoms ['st.stop_line', 'st.entrance_of', 'st.region_geometry', 'prim.region_offset_along'], derived []
    t9: atoms ['st.intersection', 'st.lane_enters', 'st.region_geometry', 'rel.occupies'], derived ['drv.position.enters_region']

  How each is written.
    t2/t5: the class of `s` is `ru_aggregate` on both admitted aggregates, conjoined.
    t1/t4: a device quantified over kind `traffic_signal` (dev.traffic_signal) that governs the
      carrier c (dev_governs) and shows `flashing_red` (the yellow lens is subsection 2's).
      The carrier c is taken as the record's applicability says: a region of kind `lane` (st.lane)
      that s occupies (rel_occupies) and that enters x (st_lane_enters); or, only where s occupies
      no lane entering x, a region of kind `travel_region` (st.travel_region) so related.
    Entry: x quantified over kind `intersection` (st.intersection); the judged observation is
      s's entry into x (drv_position_enters_region). "At the observation before it" is written
      `since (enters s x) (¬ occupies s x ∧ ψ)`: at the entry observation i, the operator's step
      `ψ'(i) ∨ (φ(i) ∧ since(i-1))` reads ψ' at i, false there because s occupies x at its entry,
      and ψ' at i-1, where s did not occupy x; any earlier observation would need the entry event
      at i-1 as well, which the non-occupancy at i-1 excludes. So the operator reads ψ exactly at
      the previous observation; the obligation carries the applicability's whole selection of x
      and c again under the same operator (rule 3c).
    t6: drv_motion_at_rest with p.halt_speed_tolerance.
    t7/t8 (the place, where a mark exists): s overlaps c and not x and no crosswalk marking c
      (st_entrance_of, rel_occupies); and for some crosswalk marking c, or some stop line marking c
      with marked_by pavement, s lies short of it along c's direction (prim_region_offset_along
      from s to it along c not negative; zero on it) and its body lies within
      p.stop_point_tolerance of it (st_region_geometry_distance). "Short of the mark" is read of
      the mark the halt is made at, the one within the tolerance ("either mark suffices").
    t9 (the place, where neither mark marks c): s overlaps c and not x, short of x along c
      (offset not negative) and within p.stop_point_tolerance of x.
    The search (record's obligation): run back from the observation before the entry; it ends at
      the approach start (s overlapping c, upstream of every governing mark — short of each along
      c and farther than the tolerance from each, so overlapping none — or, with no mark, short of
      x and farther than the tolerance from it) or at the previous entry of s into x. With
      Halt and End so written, `found := since (¬End) Halt` and `ended := since (¬Halt) End`;
      the duty is `definedWhen (found ∨ ended) found`: compliant where a halt is found before an
      end, violated where an end is reached first, unknown where neither (the recording's start
      ends nothing). Several carriers: a universal over the carriers so taken (met through every,
      violated through any, unknown otherwise).
    t10: the node's residue.

  No magnitude below is this file's own: parameters name the reading, literals are the text's.
-/
import TrafficSpec.Core.Language.Rule

namespace TrafficSpec.Rules.NRS_484B_310_1

/-- The binders, as arguments (order and names are the node's). -/
def vS : Arg := .var "s"

/-- Quantifier variables: the intersection entered, the carrier, a lane, a mark, a signal head. -/
def vX : Arg := .var "x"
def vC : Arg := .var "c"
def vL : Arg := .var "l"
def vM : Arg := .var "m"
def vD : Arg := .var "d"

/-- The reading's parameters; no value of any of them lives in this file. -/
def pHaltSpeedTolerance : Term := .param "p.halt_speed_tolerance"
def pStopPointTolerance : Term := .param "p.stop_point_tolerance"

def zeroMetres : Term := .lit Q.zero .metre

/-- s's footprint overlaps region `r`. -/
def occ (r : Arg) : Formula := .atom "rel_occupies" [vS, r] []

/-- s enters the intersection x here. -/
def entersX : Formula := .derived "drv_position_enters_region" [vS, vX] []

/-- s at rest (t6). -/
def atRest : Formula := .derived "drv_motion_at_rest" [vS] [pHaltSpeedTolerance]

/-- Carrier `c` enters the intersection x. -/
def entersXRel (c : Arg) : Formula := .atom "st_lane_enters" [c, vX] []

/-- Carrier `c` is one s occupies and that enters x. -/
def approach (c : Arg) : Formula := .and (occ c) (entersXRel c)

/-- Some lane s occupies enters x (the guard on the other carrier kinds). -/
def laneApproach : Formula := .existsRegion (.lit "lane") "l" (approach vL)

/-- A traffic signal head governing carrier `c` displays flashing red (t1, t4). -/
def flashingRed (c : Arg) : Formula :=
  .existsDevice (.lit "traffic_signal") "d"
    (.and (.atom "dev_governs" [vD, c] [])
          (.atom "dev_traffic_signal_shows" [vD, .lit "flashing_red"] []))

/-- The carrier `c` is taken, and the head governing it flashes red. -/
def takenRed : Formula := .and (approach vC) (flashingRed vC)

/-- Some carrier so taken. -/
def someCarrier : Formula :=
  .or (.existsRegion (.lit "lane") "c" takenRed)
      (.and (.not laneApproach) (.existsRegion (.lit "travel_region") "c" takenRed))

/-- The duty `S` (over `c`) through every carrier so taken. -/
def everyCarrier (S : Formula) : Formula :=
  .and (.forallRegion (.lit "lane") "c" (.implies takenRed S))
       (.implies (.not laneApproach) (.forallRegion (.lit "travel_region") "c" (.implies takenRed S)))

/-- `ψ` at the observation before s's entry into x, read at the entry. -/
def beforeEntry (ψ : Formula) : Formula :=
  .and entersX (.since entersX (.and (.not (occ vX)) ψ))

-- Marks (t7, t8) of carrier c.

/-- A crosswalk `m` marks c's entrance. -/
def cwMarks : Formula := .atom "st_entrance_of" [vM, vC] []

/-- A stop line `m` marked on the pavement marks c's entrance. -/
def slMarks : Formula :=
  .and (.atom "st_entrance_of" [vM, vC] []) (.atom "st_stop_line_marked_by" [vM, .lit "pavement"] [])

/-- Some crosswalk or pavement stop line marks c. -/
def hasMark : Formula :=
  .or (.existsRegion (.lit "crosswalk") "m" cwMarks) (.existsRegion (.lit "stop_line") "m" slMarks)

/-- Signed distance from s to region `r` along c's designated direction. -/
def offsetAlong (r : Arg) : Term := .quantity "prim_region_offset_along" [vS, r, vC] []

/-- Ground distance from s's body to region `r`. -/
def distTo (r : Arg) : Term := .measure "st_region_geometry_distance" [vS, r]

/-- s short of (or on) region `r` along c, its body within the stop-point tolerance of it. -/
def atMark (r : Arg) : Formula :=
  .and (.cmp (offsetAlong r) .ge zeroMetres) (.cmp (distTo r) .le pStopPointTolerance)

/-- s upstream of region `r` along c, farther than the stop-point tolerance from it. -/
def upstreamOf (r : Arg) : Formula :=
  .and (.cmp (offsetAlong r) .gt zeroMetres) (.cmp (distTo r) .gt pStopPointTolerance)

/-- The place where a mark marks c (t7, t8). -/
def markedPlace : Formula :=
  .and (.forallRegion (.lit "crosswalk") "m" (.implies cwMarks (.not (occ vM))))
       (.or (.existsRegion (.lit "crosswalk") "m" (.and cwMarks (atMark vM)))
            (.existsRegion (.lit "stop_line") "m" (.and slMarks (atMark vM))))

/-- The place where none marks c: c's entrance end into x (t9). -/
def endPlace : Formula := .and (.not hasMark) (atMark vX)

/-- s at rest at the place, overlapping c and not x (t6–t9). -/
def halt : Formula :=
  .and atRest (.and (occ vC) (.and (.not (occ vX)) (.or markedPlace endPlace)))

/-- The approach start: s on c, outside the stopping zone upstream of every governing mark. -/
def approachStart : Formula :=
  .and (occ vC)
    (.or (.and hasMark
            (.and (.forallRegion (.lit "crosswalk") "m" (.implies cwMarks (upstreamOf vM)))
                  (.forallRegion (.lit "stop_line") "m" (.implies slMarks (upstreamOf vM)))))
         (.and (.not hasMark) (upstreamOf vX)))

/-- Where the search into the past ends: the approach start, or the previous entry of s into x. -/
def searchEnd : Formula := .or approachStart entersX

/-- A halt found before the search ends. -/
def found : Formula := .since (.not searchEnd) halt

/-- An end of the search reached with no halt after it. -/
def ended : Formula := .since (.not halt) searchEnd

/-- The duty through carrier c: compliant where found, violated where ended first, unknown else. -/
def stopped : Formula := .definedWhen (.or found ended) found

/-- Class of `s`: ru.aggregate=DEF-NRS-484A-285::traffic, ru.aggregate=DEF-NRS-484A-320::vehicle -/
def clsS : Formula :=
  .and (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-285::traffic"] [])
       (.atom "ru_aggregate" [vS, .lit "DEF-NRS-484A-320::vehicle"] [])

/-- Applicability: s enters an intersection x, and at the observation before it overlapped a
    carrier c entering x governed by a traffic signal head displaying flashing red. -/
def applicability : Formula :=
  .existsRegion (.lit "intersection") "x" (beforeEntry someCarrier)

/-- Obligation: through each carrier so taken, s came to rest at the place within the search. -/
def obligation : Formula :=
  .forallRegion (.lit "intersection") "x"
    (.implies entersX (beforeEntry (everyCarrier stopped)))

def rule : Rule :=
  { id := "NRS_484B_310_1"
    laws := ["NRS-484B-310-1"]
    binders :=
      [ { name := "s", cls := clsS } ]
    applicability := applicability
    obligation := obligation
    purposes := [.deviceInstruction]
    assumptions := []
    intentions := []
    facts := []
    operationalizations := []
    residues := ["the clause names no rule: it says that once the vehicle has made the required stop, the rules that govern a vehicle after a stop decide when it may proceed; each such rule binds through its own node wherever its words reach, and this clause adds no requirement beyond them, so the duty to stop is the same whether or not it is read"]  -- the node's, verbatim; not yours to change
    narrowings := []
    surrogate := false
    abstractions := [] }

end TrafficSpec.Rules.NRS_484B_310_1
