/-
  Witnesses for NRS_484B_310_1.

  Geometry (the witness's own figures, none of them in the rule). Travel is eastward (+x).
  - Intersection 10: the rectangle x ∈ [0, 20], y ∈ [-10, 14].
  - Carrier: lane 11, x ∈ [-80, 0], y ∈ [0, 4], direction east, entering intersection 10; or, in
    branch_5, one-way roadway 15 on the same rectangle, recorded as a directed approach segment
    (direction east, entering 10), with no lane in the scene.
  - Crosswalk 13 (where present): x ∈ [-4, 0], y ∈ [-2, 6], marked, marking the carrier's entrance
    (list observed).
  - Stop line 12 (where present): x ∈ [-10.5, -10], y ∈ [0, 4], marked on the pavement, marking the
    carrier's entrance (list observed).
  - Signal head 20 governs the carrier, displaying flashing_red (circular_green in idle and
    purpose_device_instruction_off).
  - s (track 1): a motor vehicle, half-extents 2 × 1 × 1 m, heading east on y = 2; one observation
    per second; each scene lists the reference point's x (m) and the sampled speed (m/s).
  Against the reading (p.stop_point_tolerance 5 m, p.halt_speed_tolerance 0.1 m/s): halts at the
  place lie 2 m (crosswalk, intersection edge) or 0 m (stop line) from the mark, at speed 0; the
  approach start lies 14 m or more from every mark; moving speeds are 4 m/s or more.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_310_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_310_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def intersection : Structure := Build.rect 10 .intersection (m 0) (m (-10)) (m 20) (m 14)

def laneC : Structure :=
  Build.lane 11 [(m (-80), m 0), (m 0, m 0), (m 0, m 4), (m (-80), m 4)] Build.east (enters := some 10)

def roadwayC : Structure :=
  { Build.rect 15 .oneWayRoadway (m (-80)) (m 0) (m 0) (m 4) with
    lane := some { direction := some Build.east, entersIntersection := some 10 } }

def crosswalk (c : RegionId) : Structure :=
  { Build.rect 13 .crosswalk (m (-4)) (m (-2)) (m 0) (m 6) with
    entranceOf := [c], entranceObserved := true, marked := some true }

def stopLine (c : RegionId) : Structure :=
  { Build.rect 12 .stopLine (cm (-1050)) (m 0) (m (-10)) (m 4) with
    entranceOf := [c], entranceObserved := true, markedBy := some .pavement }

/-- A trace: whether a crosswalk and a pavement stop line mark the carrier, whether the carrier is
    the roadway segment, what the head shows, and s's (x in m, speed in m/s) per second. -/
def build (cw sl road : Bool) (shows : SignalIndication) (steps : List (Int × Int))
    (head : Bool := true) : Trace :=
  let c : RegionId := if road then 15 else 11
  let sts : List Structure :=
    [intersection, if road then roadwayC else laneC]
      ++ (if cw then [crosswalk c] else []) ++ (if sl then [stopLine c] else [])
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    let (px, v) := steps.getD k (0, 0)
    Build.scene t (some 1)
      [Build.user 1 [.motorVehicle] (m px, m 2) Build.east (Units.metresPerSecond v) (m 2, m 1, m 1)]
      sts
      (if head then [Build.signal 20 [c] [shows]] else [])

/-- A trace with lane 11 and, beneath it, one-way roadway 15 recorded as an approach of x: head 20
    governs the lane, head 21 the roadway; the crosswalk marks the lane only. -/
def buildBoth (laneShows roadShows : SignalIndication) (steps : List (Int × Int)) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    let (px, v) := steps.getD k (0, 0)
    Build.scene t (some 1)
      [Build.user 1 [.motorVehicle] (m px, m 2) Build.east (Units.metresPerSecond v) (m 2, m 1, m 1)]
      [intersection, laneC, roadwayC, crosswalk 11]
      [Build.signal 20 [11] [laneShows], Build.signal 21 [15] [roadShows]]

/-- Driving through at 10 m/s: outside the zone until x = -20, in it at -10, in x at 0. -/
def driveThrough : List (Int × Int) := [(-40, 10), (-30, 10), (-20, 10), (-10, 10), (0, 10), (10, 10)]

/-- `forbid` (violated): s, a passenger car, approaches intersection x on lane c governed by a head displaying flashing_red; a crosswalk marks c's entrance (the source's list complete); s drives on without coming to rest and enters x. The approach start is recorded upstream of the crosswalk zone. No other road user is in the scene. -/
def forbidTrace : Trace := build true false false .flashingRed driveThrough

/-- `permit` (compliant): Same scene: s comes to rest short of the crosswalk, its body within p.stop_point_tolerance of it and overlapping neither the crosswalk nor x, then proceeds and enters x. -/
def permitTrace : Trace :=
  build true false false .flashingRed [(-40, 10), (-30, 10), (-20, 8), (-8, 0), (-8, 0), (0, 4), (10, 8)]

/-- `idle` (not_applicable): Same scene, but the head governing c displays circular_green when s enters x without halting. -/
def idleTrace : Trace := build true false false .circularGreen driveThrough

/-- `blind` (unknown): As forbid, but s's speed is unobserved throughout the approach, so whether it came to rest at the place is unknown. -/
def blindTrace : Trace := build true false false .flashingRed driveThrough

/-- `branch_1` (compliant): No crosswalk and no stop line mark c (the source's lists of entrances observed); s comes to rest short of x with its body within p.stop_point_tolerance of x, then enters x. -/
def branch_1Trace : Trace :=
  build false false false .flashingRed [(-40, 10), (-30, 10), (-20, 8), (-4, 0), (-4, 0), (4, 4), (12, 8)]

/-- `branch_2` (violated): A crosswalk marks c's entrance; s first comes to rest with its footprint on that crosswalk, then enters x: the halt is not before entering the crosswalk, and no other halt lies between the approach start and the entry. -/
def branch_2Trace : Trace :=
  build true false false .flashingRed [(-40, 10), (-30, 10), (-20, 8), (-3, 0), (-3, 0), (4, 4), (12, 8)]

/-- `branch_3` (compliant): A stop line marked on the pavement marks c, upstream of the crosswalk; s comes to rest with its footprint on the line, then enters x. -/
def branch_3Trace : Trace :=
  build true true false .flashingRed [(-40, 10), (-30, 10), (-22, 8), (-12, 0), (-12, 0), (0, 6), (10, 8)]

/-- `history_boundary` (violated): The recording begins with s on c, moving, 30 m upstream of the crosswalk marking c's entrance and outside its stopping zone; s drives on and enters x without coming to rest. -/
def history_boundaryTrace : Trace :=
  build true false false .flashingRed [(-36, 14), (-22, 14), (-8, 14), (6, 14)]

/-- `purpose_device_instruction_on` (violated): s approaches x on lane c, the head governing c displaying flashing_red, a crosswalk marking c's entrance; s drives on without coming to rest and enters x. -/
def purpose_device_instruction_onTrace : Trace := build true false false .flashingRed driveThrough

/-- `purpose_device_instruction_off` (not_applicable): The same situation, s driving on into x in the same way, but the head governing c displays circular_green.
    Built, as Core's purpose control requires, as the same scenes without any device: no head
    displays flashing_red for c (the circular_green head of the narrative is `idle`). -/
def purpose_device_instruction_offTrace : Trace :=
  build true false false .flashingRed driveThrough (head := false)

/-- `branch_4` (violated): only a pavement stop line marks c; s comes to rest with its reference
    point 3 m past the line, clear of it, short of x: not at the line. -/
def branch_4Trace : Trace :=
  build false true false .flashingRed [(-40, 10), (-30, 10), (-20, 8), (-7, 0), (-7, 0), (2, 4), (10, 8)]

/-- `branch_5` (violated): the carrier is a one-way roadway recorded as an approach of x, s on no
    lane; a crosswalk marks it; s drives through without coming to rest. -/
def branch_5Trace : Trace := build true false true .flashingRed driveThrough

/-- `branch_6` (violated): the recording starts with s inside the crosswalk's zone; s enters x,
    backs out onto c, and enters again without a halt: the search for the second entry ends at the
    first entry. -/
def branch_6Trace : Trace :=
  build true false false .flashingRed [(-8, 10), (2, 10), (-8, 10), (2, 10)]

/-- `branch_7` (violated): s comes to rest 14 m short of the crosswalk, outside the tolerance, then
    drives on into x without another halt. -/
def branch_7Trace : Trace :=
  build true false false .flashingRed [(-40, 10), (-20, 0), (-8, 10), (2, 10)]

/-- `branch_8` (violated): no crosswalk and no stop line mark c; s drives into x without coming to
    rest; the approach start is its last observation farther than the tolerance from x. -/
def branch_8Trace : Trace := build false false false .flashingRed driveThrough

/-- `branch_9` (not_applicable): s on lane 11, whose head shows circular_green, above roadway 15
    recorded as an approach whose head flashes red; s drives through. The roadway is no approach
    carrier while s occupies a lane entering x. -/
def branch_9Trace : Trace := buildBoth .circularGreen .flashingRed driveThrough

/-- `branch_10` (compliant): as branch_9 with both heads flashing red; s comes to rest 2 m short of
    the crosswalk marking the lane (6 m from x), then enters x: the duty is owed through the lane
    only, the roadway beneath it being no approach carrier. -/
def branch_10Trace : Trace :=
  buildBoth .flashingRed .flashingRed [(-40, 10), (-30, 10), (-20, 8), (-8, 0), (-8, 0), (0, 4), (10, 8)]

def witness (name : String) (τ : Trace) (n : Nat) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_310_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 1000 * (n - 1))
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace 6 .violated
  , witness "permit" permitTrace 7 .compliant
  , witness "idle" idleTrace 6 .notApplicable
  , witness "blind" blindTrace 6 (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace 7 .compliant
  , witness "branch_2" branch_2Trace 7 .violated
  , witness "branch_3" branch_3Trace 7 .compliant
  , witness "history_boundary" history_boundaryTrace 4 .violated (boundary := "the approach start: the last observation at which s, on c, lay outside the crosswalk's stopping zone upstream, the earliest observation the search reads")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace 6 .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace 6 .notApplicable
  , witness "branch_4" branch_4Trace 7 .violated
  , witness "branch_5" branch_5Trace 6 .violated
  , witness "branch_6" branch_6Trace 4 .violated
  , witness "branch_7" branch_7Trace 4 .violated
  , witness "branch_8" branch_8Trace 6 .violated
  , witness "branch_9" branch_9Trace 6 .notApplicable
  , witness "branch_10" branch_10Trace 7 .compliant ]

end TrafficSpecWitness.NRS_484B_310_1
