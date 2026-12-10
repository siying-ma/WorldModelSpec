/-
  Witnesses for LVMC_11_20_040.

  Geometry (the witness's own figures; none appears in the rule). +x east, +y north, one observation
  per second from t = 0.
  - Lane c (region 1): x ∈ [-100, 0], y ∈ [-2, 2], direction east, entering intersection x.
  - Lane c2 (region 2): x ∈ [-100, 0], y ∈ [2, 6], direction west, recorded entering no intersection.
  - Intersection x (region 10): x ∈ [0, 20], y ∈ [-10, 10].
  - Crosswalk k (region 20): x ∈ [-4, 0], y ∈ [-2, 6] (branch_7: set back, x ∈ [-12, -8]).
  - Stop line l (region 30): x ∈ [-6, -5.5], y ∈ [-2, 2], marking lane c.
  - Roadway 5: x ∈ [-100, 0], y ∈ [-2, 2], recorded as an eastbound approach segment entering x;
    roadway 6: x ∈ [-100, 0], y ∈ [-2, 6], no approach record; lane 4: a southbound lane entering x
    from the north (x ∈ [2, 6], y ∈ [10, 40]).
  - Stop sign 100, governing lane c unless stated.
  - Vehicle s (track 1, a motor vehicle): reference point on y = 0, heading east, half-length 2 m,
    half-width 1 m; its footprint spans [px - 2, px + 2]. Each trace is a list of (px, speed).
  Against the reading (stop-point tolerance 5 m, halt speed tolerance 0.1 m/s): a halt counts at
  speed 0; a "near" halt is 1–2 m from the mark, a "far" one 8–10 m; a moving body never goes below
  1 m/s.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_20_040
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_20_040

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- An axis-aligned rectangle as a polygon. -/
def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def laneC : Structure := Build.lane 1 (box (m (-100)) (m (-2)) (m 0) (m 2)) Build.east (enters := some 10)
def laneC2 : Structure := Build.lane 2 (box (m (-100)) (m 2) (m 0) (m 6)) Build.west (entersNone := true)
def interX : Structure := Build.rect 10 .intersection (m 0) (m (-10)) (m 20) (m 10)

/-- Crosswalk k at the near side of x, its entrances observed: it marks `marks`. -/
def crosswalkK (marks : List RegionId) : Structure :=
  { Build.rect 20 .crosswalk (m (-4)) (m (-2)) (m 0) (m 6) with
      entranceOf := marks, entranceObserved := true, marked := some true }

/-- A crosswalk set back from the intersection, marking lane c. -/
def crosswalkSetBack : Structure :=
  { Build.rect 20 .crosswalk (m (-12)) (m (-2)) (m (-8)) (m 6) with
      entranceOf := [1], entranceObserved := true, marked := some true }

/-- Stop line l marking lane c, marked by `how`. -/
def stopLineL (how : StopLineMarking) : Structure :=
  { Build.rect 30 .stopLine (cm (-600)) (m (-2)) (cm (-550)) (m 2) with
      markedBy := some how, entranceOf := [1], entranceObserved := true }

def stopSign (gov : List RegionId) : Device := Build.sign 100 .stopSign gov

def veh (px v : Q) : RoadUser := Build.user 1 [.motorVehicle] (px, Q.zero) Build.east v (m 2, m 1, m 1)

/-- A trace of s at the listed (position, speed) pairs, one per second, in a fixed scene. -/
def run (pts : List (Q × Q)) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace pts.length 0 (Units.seconds 1) fun k t =>
    let p := pts.getD k (Q.zero, Q.zero)
    Build.scene t (some 1) [veh p.1 p.2] structs devs

def baseCw : List Structure := [laneC, laneC2, interX, crosswalkK [1]]

/-- Approach from upstream, slowing to 2 m/s, never at rest, entering x at the sixth observation. -/
def forbidPts : List (Q × Q) :=
  [(m (-30), mps 8), (m (-20), mps 6), (m (-12), mps 4), (m (-7), mps 2), (m (-3), mps 3),
   (m 1, mps 4), (m 6, mps 5)]

/-- Approach from upstream, at rest 2 m short of k (px = -8), then on into x. -/
def permitPts : List (Q × Q) :=
  [(m (-30), mps 8), (m (-20), mps 6), (m (-12), mps 3), (m (-8), mps 0), (m (-8), mps 0),
   (m (-7), mps 1), (m (-3), mps 3), (m 1, mps 4), (m 6, mps 5)]

/-- `forbid` (violated): A stop sign governs lane c entering x; crosswalk k is recorded as marking c's entrance. s approaches on c from well upstream of k, slows but never comes to rest, and enters x. -/
def forbidTrace : Trace := run forbidPts baseCw [stopSign [1]]

/-- `permit` (compliant): Same; s comes to rest short of k within p.stop_point_tolerance of it, then enters x. -/
def permitTrace : Trace := run permitPts baseCw [stopSign [1]]

/-- `idle` (not_applicable): No stop sign governs c (the sign governs lane c2 only); s enters x without halting. -/
def idleTrace : Trace := run forbidPts baseCw [stopSign [2]]

/-- `blind` (unknown): Same sign; which carriers the crosswalk k marks is not observed; s halts only at the edge of x overlapping k (px = -2.5: footprint [-4.5, -0.5]) and enters x, so which place governs, and whether the halt was at it, is unknown. -/
def blindTrace : Trace :=
  run [(m (-30), mps 8), (m (-20), mps 6), (m (-12), mps 4), (m (-6), mps 2), (cm (-250), mps 0),
       (cm (-250), mps 0), (m 1, mps 3), (m 6, mps 4)]
    baseCw [stopSign [1]]

/-- `branch_1` (compliant): The crosswalk associations for c are observed and none marks c; a pavement stop line marks c; s halts at the line (front 1 m short of it) and enters x. -/
def branch_1Trace : Trace :=
  run [(m (-30), mps 8), (m (-20), mps 6), (m (-14), mps 3), (m (-9), mps 0), (m (-9), mps 0),
       (m (-7), mps 2), (m (-3), mps 3), (m 1, mps 4), (m 6, mps 5)]
    [laneC, laneC2, interX, crosswalkK [], stopLineL .pavement] [stopSign [1]]

/-- `branch_2` (violated): Crosswalk k marks c; s's only halt is with its footprint inside k (px = -5, reference point still short of k); it then enters x. -/
def branch_2Trace : Trace :=
  run [(m (-30), mps 8), (m (-20), mps 6), (m (-12), mps 4), (m (-7), mps 2), (m (-5), mps 0),
       (m (-5), mps 0), (m (-2), mps 3), (m 3, mps 4)]
    baseCw [stopSign [1]]

/-- `history_boundary` (violated): The recording begins with s already within the stopping zone of k on c, moving; s never comes to rest in the recording and enters x. -/
def history_boundaryTrace : Trace :=
  run [(m (-9), mps 4), (m (-7), mps 3), (m (-3), mps 3), (m 1, mps 4), (m 6, mps 5)]
    baseCw [stopSign [1]]

/-- `purpose_device_instruction_on` (violated): A stop sign governs lane c entering x and crosswalk k marks c; s approaches from upstream of k, never comes to rest and enters x. -/
def purpose_device_instruction_onTrace : Trace := run forbidPts baseCw [stopSign [1]]

/-- `purpose_device_instruction_off` (not_applicable): The same scene and the same motion of s, with no stop sign in the scene. -/
def purpose_device_instruction_offTrace : Trace := run forbidPts baseCw []

/-- `branch_3` (compliant): no crosswalk marks c (associations observed) and the only stop line marking c is sign-indicated, not pavement-marked; s halts 2 m short of x and then jumps fully into x (off c at the entry). -/
def branch_3Trace : Trace :=
  run [(m (-30), mps 8), (m (-20), mps 6), (m (-12), mps 3), (m (-4), mps 0), (m (-4), mps 0),
       (m 3, mps 4), (m 8, mps 5)]
    [laneC, laneC2, interX, crosswalkK [], stopLineL .sign] [stopSign [1]]

/-- `branch_4` (violated): no crosswalk, no stop line; s halts 2 m short of x, backs up beyond the
    stopping zone (an approach start), rests 10 m short of x, and drives in without halting again. -/
def branch_4Trace : Trace :=
  run [(m (-30), mps 8), (m (-20), mps 6), (m (-12), mps 3), (m (-4), mps 0), (m (-8), mps 3),
       (m (-12), mps 0), (m (-6), mps 4), (m 1, mps 4), (m 6, mps 5)]
    [laneC, laneC2, interX] [stopSign [1]]

/-- `branch_5` (violated): crosswalk k marks c; s halts 2 m short of k, backs up and rests 9 m short
    of k (an approach start, too far), then drives in without halting. -/
def branch_5Trace : Trace :=
  run [(m (-30), mps 8), (m (-20), mps 6), (m (-12), mps 3), (m (-8), mps 0), (m (-11), mps 3),
       (m (-15), mps 0), (m (-8), mps 4), (m (-3), mps 4), (m 1, mps 4), (m 6, mps 5)]
    baseCw [stopSign [1]]

/-- `branch_6` (violated): a pavement stop line marks c, no crosswalk does; s halts 1 m short of
    the line, backs up and rests 8 m short of it, then rests again with the line behind its
    reference point (px = -3), and enters x. -/
def branch_6Trace : Trace :=
  run [(m (-30), mps 8), (m (-20), mps 6), (m (-14), mps 3), (m (-9), mps 0), (m (-12), mps 3),
       (m (-16), mps 0), (m (-10), mps 4), (m (-3), mps 0), (m (-3), mps 0), (m 1, mps 3),
       (m 6, mps 4)]
    [laneC, laneC2, interX, crosswalkK [], stopLineL .pavement] [stopSign [1]]

/-- `branch_7` (violated): the crosswalk marking c is set back (x ∈ [-12, -8]); s halts 1 m past it
    (px = -5, off it, within the tolerance, but the crosswalk behind), then enters x. -/
def branch_7Trace : Trace :=
  run [(m (-30), mps 8), (m (-20), mps 6), (m (-12), mps 4), (m (-5), mps 0), (m (-5), mps 0),
       (m (-1), mps 3), (m 4, mps 4)]
    [laneC, laneC2, interX, crosswalkSetBack] [stopSign [1]]

/-- A roadway recorded as a directed approach segment entering x (no lanes written on it). -/
def roadwaySegment : Structure :=
  { Build.rect 5 .roadway (m (-100)) (m (-2)) (m 0) (m 2) with
      lane := some { direction := some Build.east, entersIntersection := some 10 } }

/-- A lane approaching x from the north. -/
def laneNorth : Structure := Build.lane 4 (box (m 2) (m 10) (m 6) (m 40)) Build.south (enters := some 10)

/-- `branch_8` (compliant): the carrier is a roadway approach segment (s occupies no lane entering
    x); crosswalk k marks it; a stop sign governs it and the northern approach lane; s halts 2 m short
    of k and enters x. -/
def branch_8Trace : Trace :=
  run permitPts
    [roadwaySegment, laneNorth, interX, crosswalkK [5]] [stopSign [5, 4]]

/-- A roadway beneath lanes c and c2, with no approach record. -/
def roadwayBeneath : Structure := Build.rect 6 .roadway (m (-100)) (m (-2)) (m 0) (m 6)

/-- `branch_9` (compliant): lane c with a roadway beneath it that the sign also governs but that
    records no entrance; s halts 2 m short of k and jumps fully into x (off c at the entry). The lane
    first decides; the roadway is no approach carrier. -/
def branch_9Trace : Trace :=
  run [(m (-30), mps 8), (m (-20), mps 6), (m (-12), mps 3), (m (-8), mps 0), (m (-8), mps 0),
       (m (-4), mps 4), (m 3, mps 5), (m 8, mps 5)]
    [laneC, laneC2, roadwayBeneath, interX, crosswalkK [1]] [stopSign [1, 6]]

/-- `branch_10` (violated): crosswalk k marks c; s halts 2 m short of k and enters x (complying),
    backs out of x without leaving the stopping zone, and enters x again without halting: the previous
    entry ends the search. -/
def branch_10Trace : Trace :=
  run [(m (-30), mps 8), (m (-20), mps 6), (m (-12), mps 3), (m (-8), mps 0), (m (-8), mps 0),
       (m (-3), mps 3), (m 1, mps 2), (m (-3), mps 2), (m 1, mps 2), (m 6, mps 4)]
    baseCw [stopSign [1]]

/-- `branch_11` (not_applicable): s drives in lane c, which enters x and which no sign governs; the
    stop sign governs only a roadway approach segment beneath the lane. The lane is s's approach
    carrier, so the roadway is none and no stop sign governs the approach; s enters x without
    halting. -/
def branch_11Trace : Trace :=
  run forbidPts [laneC, laneC2, roadwaySegment, interX, crosswalkK [1, 5]] [stopSign [5]]

def witness (name : String) (τ : Trace) (n : Nat) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_20_040"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, ((n - 1) * 1000 : Nat))
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace 7 .violated
  , witness "permit" permitTrace 9 .compliant
  , witness "idle" idleTrace 7 .notApplicable
  , witness "blind" blindTrace 8 (.unknown []) ["st.entrance_of"]
  , witness "branch_1" branch_1Trace 9 .compliant
  , witness "branch_2" branch_2Trace 8 .violated
  , witness "history_boundary" history_boundaryTrace 5 .violated (boundary := "the observations of s on c upstream of k's stopping zone, before the recording begins")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace 7 .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace 7 .notApplicable
  , witness "branch_3" branch_3Trace 7 .compliant
  , witness "branch_4" branch_4Trace 9 .violated
  , witness "branch_5" branch_5Trace 10 .violated
  , witness "branch_6" branch_6Trace 11 .violated
  , witness "branch_7" branch_7Trace 7 .violated
  , witness "branch_8" branch_8Trace 9 .compliant
  , witness "branch_9" branch_9Trace 8 .compliant
  , witness "branch_10" branch_10Trace 10 .violated
  , witness "branch_11" branch_11Trace 7 .notApplicable ]

end TrafficSpecWitness.LVMC_11_20_040
