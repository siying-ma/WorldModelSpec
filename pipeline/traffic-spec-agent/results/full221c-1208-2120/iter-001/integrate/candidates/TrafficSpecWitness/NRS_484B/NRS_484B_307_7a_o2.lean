/-
  Witnesses for NRS_484B_307_7a_o2.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - intersection 10: the square x, y ∈ [-10, 10] m;
  - lane 11: northbound approach x ∈ [0, 4], y ∈ [-60, -10], entering 10 (s's lane);
  - lane 12: southbound approach x ∈ [-4, 0], y ∈ [10, 60], entering 10 (the oncoming car's);
  - lane 14: eastbound approach x ∈ [-60, -10], y ∈ [-4, 0], entering 10;
  - crosswalk 13: x ∈ [-14, -10], y ∈ [-10, 10] on the west leg, recorded as marking lane 14's
    entrance (the adjacent crosswalk s crosses after its left turn);
  - head 20 governs lane 11.
  Cars are 5 m × 2 m (half-extents 2.5 m, 1 m), pedestrians 0.6 m × 0.6 m. Observations 1 s apart.
  s (track 1) approaches on lane 11 at 8 m/s (scene 0, footprint y ≤ -10.5, outside 10) and turns
  left into 10 (scene 1, heading west). The oncoming car (track 2) runs south at x = -2 at 8 m/s.
  At scene 1 in `forbid` the centres close within 0.5 s to 0 m (horizon 3 s, clearance 2.5 m);
  at scene 0 they would pass at 4 m (no conflict). Both assumptions are declared true in every scene.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_7a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_7a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asms : List (AsmId × Bool) :=
  [ ("asm.lawful_presence_in_intersection_or_adjacent_crosswalk", true)
  , ("asm.lawful_use_of_intersection", true) ]

def structures : List Structure :=
  [ Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
  , Build.lane 11 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m (-10)), (m 0, m (-10))] Build.north
      (enters := some 10)
  , Build.lane 12 [(m (-4), m 10), (m 0, m 10), (m 0, m 60), (m (-4), m 60)] Build.south
      (enters := some 10)
  , Build.lane 14 [(m (-60), m (-4)), (m (-10), m (-4)), (m (-10), m 0), (m (-60), m 0)] Build.east
      (enters := some 10)
  , { Build.rect 13 .crosswalk (m (-14)) (m (-10)) (m (-10)) (m 10) with
        entranceOf := [14], entranceObserved := true } ]

/-- A car with its longitudinal acceleration observed. -/
def carA (track : TrackId) (p : Vec) (h : Vec) (v : Q) (a : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] p h v (cm 250, cm 100, cm 75))
    fun k => { k with accelLongitudinal := some a }

def car (track : TrackId) (p : Vec) (h : Vec) (v : Q) : RoadUser :=
  carA track p h v Q.zero

def ped (track : TrackId) (p : Vec) : RoadUser :=
  Build.user track [.pedestrian] p Build.north Q.zero (cm 30, cm 30, cm 90)

def fyaLeft : List Device := [Build.signal 20 [11] [.flashingYellowArrow .left]]

def sc (t : Timestamp) (users : List RoadUser) (devices : List Device) : Scene :=
  Build.scene t (some 1) users structures devices (assumptions := asms)

/-- s on its approach lane at 8 m/s, outside the intersection. -/
def sApproach : RoadUser := car 1 (m 2, m (-13)) Build.north (Units.metresPerSecond 8)

/-- The oncoming car at scene `k`: southbound at x = -2, 8 m/s, within the intersection. -/
def oncoming (k : Nat) : RoadUser :=
  car 2 (m (-2), m (8 - 8 * (Int.ofNat k))) Build.south (Units.metresPerSecond 8)

/-- `forbid` (violated): Car s turns left on a flashing yellow left arrow while an oncoming car is within the intersection; s closes on it within p.conflict_horizon to below p.conflict_clearance and neither halts nor decelerates. -/
def forbidTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sc t [sApproach, oncoming 0] fyaLeft
    | _ => sc t [car 1 (m 1, m (-4)) Build.west (Units.metresPerSecond 6), oncoming 1] fyaLeft

/-- `permit` (compliant): The same scene, but s halts within the intersection until the oncoming car has passed, then completes the turn. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sc t [sApproach, oncoming 0] fyaLeft
    | 1 => sc t [car 1 (m 0, m (-4)) Build.west Q.zero, oncoming 1] fyaLeft
    | 2 => sc t [car 1 (m (-1), m (-4)) Build.west (Units.metresPerSecond 3), oncoming 2] fyaLeft
    | _ => sc t [car 1 (m (-7), m (-4)) Build.west (Units.metresPerSecond 6), oncoming 3] fyaLeft

/-- `idle` (not_applicable): The head governing s's lane displays a steady red arrow alone; s waits on its lane. -/
def idleTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun _k t =>
    sc t [car 1 (m 2, m (-13)) Build.north Q.zero]
      [Build.signal 20 [11] [.redArrow .left]]

/-- `blind` (unknown): As forbid, but the state of the traffic signal head is unobserved. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): as forbid, but s brakes at 3 m/s² inside the intersection. -/
def branch1Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sc t [sApproach, oncoming 0] fyaLeft
    | _ => sc t [carA 1 (m 1, m (-4)) Build.west (Units.metresPerSecond 6) (Units.metresPerSecondSq (-3)),
                 oncoming 1] fyaLeft

/-- `branch_2` (violated): s turns left towards a pedestrian standing on the adjacent crosswalk 13
    in its path and neither halts nor decelerates. -/
def branch2Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sc t [sApproach, ped 3 (m (-12), m 2)] fyaLeft
    | _ => sc t [car 1 (m (-4), m 2) Build.west (Units.metresPerSecond 6), ped 3 (m (-12), m 2)] fyaLeft

/-- `branch_3` (violated): s turns left towards a pedestrian within the intersection in its path. -/
def branch3Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sc t [sApproach, ped 3 (m (-8), m 2)] fyaLeft
    | _ => sc t [car 1 (m (-1), m 2) Build.west (Units.metresPerSecond 6), ped 3 (m (-8), m 2)] fyaLeft

/-- `branch_4` (violated): s, still on its approach lane facing the arrow, drives on at 8 m/s
    while a car crossing westbound within the intersection closes on it to about 1.4 m. -/
def branch4Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    sc t [sApproach, car 2 (m 8, m (-5)) Build.west (Units.metresPerSecond 8)] fyaLeft

/-- `branch_5` (not_applicable): s enters on a circular green; the arrow is shown only by a head
    governing the intersection itself, which s does not face through a carrier. -/
def branch5Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    let devs := [Build.signal 20 [11] [.circularGreen], Build.signal 21 [10] [.flashingYellowArrow .left]]
    match k with
    | 0 => sc t [sApproach, oncoming 0] devs
    | _ => sc t [car 1 (m 2, m (-5)) Build.north (Units.metresPerSecond 8), oncoming 1] devs

/-- `branch_6` (compliant): s turns left past a pedestrian on the adjacent crosswalk well clear of
    its path (closest approach 6 m). -/
def branch6Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sc t [sApproach, ped 3 (m (-12), m 8)] fyaLeft
    | _ => sc t [car 1 (m (-4), m 2) Build.west (Units.metresPerSecond 6), ped 3 (m (-12), m 8)] fyaLeft

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_7a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch1Trace .compliant
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .violated
  , witness "branch_4" branch4Trace .violated
  , witness "branch_5" branch5Trace .notApplicable
  , witness "branch_6" branch6Trace .compliant ]

end TrafficSpecWitness.NRS_484B_307_7a_o2
