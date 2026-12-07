/-
  Witnesses for LVMC_11_20_040.

  Geometry (every figure the witness's own). World frame +x east, +y north.
  - Intersection 10: the rectangle x ∈ [0, 20] m, y ∈ [-10, 14] m.
  - Lane 20 (the approach): x ∈ [-100, 0] m, y ∈ [0, 4] m, direction east, entering 10.
  - Lane 21 (another approach, from the north): x ∈ [12, 16] m, y ∈ [14, 100] m, direction south,
    entering 10.
  - Crosswalk 30 (where built): x ∈ [-4, 0] m, y ∈ [-4, 8] m, marked, its entrance list complete:
    [lane 20].
  - Stop line 31 (where built): a 40 cm band from x0 to x0 + 0.4 m, y ∈ [0, 4] m, marked on the
    pavement, its entrance list complete: [lane 20].
  - Stop sign 40: governs lane 20 (lane 21 in `idle`).
  - The car (track 1, a motor vehicle): reference point at its centre, y = 2 m, heading east,
    half-length 2 m, half-width 1 m. Its front is at px + 2 m. One observation per second;
    speeds are whole metres per second (1 m/s is a crawl, well above the 0.1 m/s standstill
    tolerance; 0 is at rest).
  With the 5 m stop-point tolerance: the crosswalk's stopping zone (front short of -4 m, within 5 m
  of it) is px ∈ [-11, -6) m, and px < -11 m is outside it upstream; the entrance of the
  intersection (x = 0) has its zone at px ∈ [-7, -2) m. The entry is the observation at px = 0
  (footprint [-2, 2] m overlaps 10 and lane 20), the one before it never touches 10.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_20_040
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_20_040

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The map a witness is built on. -/
structure MapSpec where
  crosswalk : Bool := true
  /-- The stop line's upstream edge (cm), where one is built. -/
  stopLine : Option Int := none
  /-- The lane the stop sign governs. -/
  signLane : RegionId := 20

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def structures (mp : MapSpec) : List Structure :=
  [ Build.rect 10 .intersection (m 0) (m (-10)) (m 20) (m 14)
  , Build.lane 20 (box (m (-100)) (m 0) (m 0) (m 4)) Build.east (enters := some 10)
  , Build.lane 21 (box (m 12) (m 14) (m 16) (m 100)) Build.south (enters := some 10) ]
  ++ (if mp.crosswalk then
        [ { Build.rect 30 .crosswalk (m (-4)) (m (-4)) (m 0) (m 8) with
              entranceOf := [20], entranceObserved := true, marked := some true } ]
      else [])
  ++ (match mp.stopLine with
      | some x0 =>
        [ { Build.rect 31 .stopLine (cm x0) (m 0) (cm (x0 + 40)) (m 4) with
              entranceOf := [20], entranceObserved := true, markedBy := some .pavement } ]
      | none => [])

def devices (mp : MapSpec) : List Device := [Build.sign 40 .stopSign [mp.signLane]]

/-- The car at reference x `px` (cm), speed `v` (m/s). -/
def car (px v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm px, m 2) Build.east (Units.metresPerSecond v) (m 2, m 1, cm 75)

/-- One observation per second, the car at each sample (px cm, v m/s). -/
def run (mp : MapSpec) (samples : List (Int × Int)) : Trace :=
  Build.trace samples.length 0 (Units.seconds 1) fun k t =>
    let (px, v) := (samples[k]?).getD (0, 0)
    Build.scene t (some 1) [car px v] (structures mp) (devices mp)

/-- `forbid` (violated): crosswalk; from outside the zone the car slows to a 1 m/s crawl inside it,
    never at rest, and enters. -/
def forbidSamples : List (Int × Int) :=
  [(-3000, 8), (-2000, 6), (-1200, 3), (-800, 1), (-500, 1), (0, 2)]
def forbidTrace : Trace := run {} forbidSamples

/-- `permit` (compliant): same approach; at rest at px = -8 m (front 2 m short of the crosswalk),
    then on. -/
def permitSamples : List (Int × Int) :=
  [(-3000, 8), (-2000, 6), (-1200, 3), (-800, 0), (-500, 1), (0, 2)]
def permitTrace : Trace := run {} permitSamples

/-- `idle` (not_applicable): the stop sign governs lane 21 only; the car enters from lane 20. -/
def idleTrace : Trace := run { signLane := 21 } forbidSamples

/-- `blind` (unknown): the `forbid` approach with the speed unrecorded. -/
def blindTrace : Trace := run {} forbidSamples

/-- `history_boundary` (violated): the recording starts with the car inside the crosswalk's zone
    (px = -9 m), moving; it never rests and enters. -/
def history_boundarySamples : List (Int × Int) := [(-900, 3), (-700, 2), (-400, 2), (0, 2)]
def history_boundaryTrace : Trace := run {} history_boundarySamples

/-- `branch_1` (compliant): no crosswalk; a pavement stop line at [-8, -7.6] m; at rest with its
    front on the line (px = -9.8 m), then enters. -/
def branch_1Samples : List (Int × Int) := [(-3000, 8), (-2000, 6), (-980, 0), (-500, 2), (0, 2)]
def branch_1Trace : Trace := run { crosswalk := false, stopLine := some (-800) } branch_1Samples

/-- `branch_2` (compliant): no marks; at rest 3 m short of the intersection, then enters. -/
def branch_2Samples : List (Int × Int) := [(-3000, 8), (-2000, 6), (-500, 0), (-300, 1), (0, 2)]
def branch_2Trace : Trace := run { crosswalk := false } branch_2Samples

/-- `branch_3` (violated): crosswalk; at rest only with its front on the crosswalk (px = -5 m). -/
def branch_3Samples : List (Int × Int) := [(-3000, 8), (-2000, 6), (-1200, 3), (-500, 0), (0, 2)]
def branch_3Trace : Trace := run {} branch_3Samples

/-- `branch_4` (violated): a crosswalk and a pavement stop line at [-4.8, -4.4] m; the car rests on
    the line with its front on the crosswalk: the crosswalk governs. -/
def branch_4Trace : Trace := run { stopLine := some (-480) } branch_3Samples

/-- `branch_5` (violated): stop line at [-8, -7.6] m; the car rests past the line, 2 m short of the
    intersection. -/
def branch_5Samples : List (Int × Int) := [(-3000, 8), (-2000, 6), (-400, 0), (0, 2)]
def branch_5Trace : Trace := run { crosswalk := false, stopLine := some (-800) } branch_5Samples

/-- `branch_6` (violated): crosswalk; rests in the zone, backs out of the zone upstream (a new
    approach), comes back without resting and enters. -/
def branch_6Samples : List (Int × Int) :=
  [(-3000, 8), (-800, 0), (-2000, 2), (-800, 2), (-500, 2), (0, 2)]
def branch_6Trace : Trace := run {} branch_6Samples

/-- `branch_7` (violated): stop line; rests on it, backs out of its zone upstream, returns without
    resting and enters. -/
def branch_7Samples : List (Int × Int) :=
  [(-3000, 8), (-980, 0), (-2000, 2), (-980, 2), (-500, 2), (0, 2)]
def branch_7Trace : Trace := run { crosswalk := false, stopLine := some (-800) } branch_7Samples

/-- `branch_8` (violated): no marks; rests short of the intersection, backs out of the zone, returns
    without resting and enters. -/
def branch_8Samples : List (Int × Int) := [(-3000, 8), (-500, 0), (-2000, 2), (-500, 2), (0, 2)]
def branch_8Trace : Trace := run { crosswalk := false } branch_8Samples

/-- `branch_9` (violated): crosswalk; rests, enters, backs out of the intersection (staying in the
    zone) and enters again without resting: the earlier entry ends the search. -/
def branch_9Samples : List (Int × Int) := [(-3000, 8), (-800, 0), (0, 2), (-500, 1), (0, 2)]
def branch_9Trace : Trace := run {} branch_9Samples

/-- `branch_10` (violated): the same re-entry at a stop line. -/
def branch_10Samples : List (Int × Int) := [(-3000, 8), (-980, 0), (0, 2), (-500, 1), (0, 2)]
def branch_10Trace : Trace := run { crosswalk := false, stopLine := some (-800) } branch_10Samples

/-- `branch_11` (violated): the same re-entry with no marks. -/
def branch_11Samples : List (Int × Int) := [(-3000, 8), (-500, 0), (0, 2), (-500, 1), (0, 2)]
def branch_11Trace : Trace := run { crosswalk := false } branch_11Samples

def witness (name : String) (τ : Trace) (n : Nat) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_20_040"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 1000 * (n - 1))
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace forbidSamples.length .violated
  , witness "permit" permitTrace permitSamples.length .compliant
  , witness "idle" idleTrace forbidSamples.length .notApplicable
  , witness "blind" blindTrace forbidSamples.length (.unknown []) ["kin.speed"]
  , witness "history_boundary" history_boundaryTrace history_boundarySamples.length .violated
      (boundary := "the approach start: the observation outside the crosswalk's stopping zone upstream lies before the recording")
  , witness "branch_1" branch_1Trace branch_1Samples.length .compliant
  , witness "branch_2" branch_2Trace branch_2Samples.length .compliant
  , witness "branch_3" branch_3Trace branch_3Samples.length .violated
  , witness "branch_4" branch_4Trace branch_3Samples.length .violated
  , witness "branch_5" branch_5Trace branch_5Samples.length .violated
  , witness "branch_6" branch_6Trace branch_6Samples.length .violated
  , witness "branch_7" branch_7Trace branch_7Samples.length .violated
  , witness "branch_8" branch_8Trace branch_8Samples.length .violated
  , witness "branch_9" branch_9Trace branch_9Samples.length .violated
  , witness "branch_10" branch_10Trace branch_10Samples.length .violated
  , witness "branch_11" branch_11Trace branch_11Samples.length .violated ]

end TrafficSpecWitness.LVMC_11_20_040
