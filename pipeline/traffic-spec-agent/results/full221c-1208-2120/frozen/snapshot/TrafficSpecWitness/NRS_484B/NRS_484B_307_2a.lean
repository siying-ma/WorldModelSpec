/-
  Witnesses for NRS_484B_307_2a.

  Geometry (the witness's own figures, +x east, +y north, metres):
  - intersection 1: x ∈ [-10, 10], y ∈ [-10, 10];
  - lane 2: northbound approach, x ∈ [0, 5], y ∈ [-60, -10], enters 1 (car s's lane);
  - lane 3: westbound approach from the east, x ∈ [14, 60], y ∈ [0, 5], enters 1;
  - lane 5: eastbound approach from the west, x ∈ [-60, -10], y ∈ [-5, 0], enters 1;
  - crosswalk 4: x ∈ [10, 14], y ∈ [-10, 10], marking the entrance of lane 3 (adjacent to 1);
  - head 1 governs lane 2; head 2 governs lane 5.
  Instants 1 s apart; the head turns from circular red to circular green alone at t = 1 s.
  Cars: half-extent 2.3 × 0.9 m; pedestrian: 0.3 × 0.3 m, walking north at 1 m/s on crosswalk 4.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_2a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_2a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmLawful : String := "asm.lawful_presence_in_intersection_or_adjacent_crosswalk"

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- A car with a stated longitudinal acceleration. -/
def car (track : TrackId) (pos : Vec) (heading : Vec) (speed : Q) (accel : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] pos heading speed carExtent)
    fun k => { k with accelLongitudinal := some accel }

/-- The pedestrian (track 2) at step k, walking north on crosswalk 4. -/
def ped (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (cm 1200, Q.add (cm (-650)) (m (Int.ofNat k))) Build.north
    (Units.metresPerSecond 1) pedExtent

def intersection : Structure := Build.rect 1 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def laneNorth : Structure :=
  Build.lane 2 [(m 0, m (-60)), (m 5, m (-60)), (m 5, m (-10)), (m 0, m (-10))] Build.north
    (enters := some 1)
def laneWest : Structure :=
  Build.lane 3 [(m 14, m 0), (m 60, m 0), (m 60, m 5), (m 14, m 5)] Build.west (enters := some 1)
def crosswalk : Structure :=
  { Build.rect 4 .crosswalk (m 10) (m (-10)) (m 14) (m 10) with
      entranceOf := [3], entranceObserved := true, marked := some true }
def laneEast : Structure :=
  Build.lane 5 [(m (-60), m (-5)), (m (-10), m (-5)), (m (-10), m 0), (m (-60), m 0)] Build.east
    (enters := some 1)

def structures : List Structure := [intersection, laneNorth, laneWest, crosswalk, laneEast]

/-- Head 1 governing lane 2: circular red at step 0, circular green alone from step 1. -/
def head (k : Nat) : Device :=
  Build.signal 1 [2] (if k == 0 then [.circularRed] else [.circularGreen])

def mkScene (t : Timestamp) (users : List RoadUser) (devices : List Device) : Scene :=
  Build.scene t (some 1) users structures devices (assumptions := [(asmLawful, true)])

def mps (n : Int) : Q := Units.metresPerSecond n
def mps2 (n : Int) : Q := Units.metresPerSecondSq n

/-- Car s in forbid: approaching on lane 2, entering 1, turning right toward crosswalk 4 at 8 m/s. -/
def sForbid (k : Nat) : RoadUser :=
  match k with
  | 0 => car 1 (cm 250, m (-30)) Build.north (mps 10) (mps2 0)
  | 1 => car 1 (cm 250, m (-20)) Build.north (mps 10) (mps2 0)
  | 2 => car 1 (cm 250, m (-10)) Build.north (mps 8) (mps2 0)
  | _ => car 1 (m 6, cm (-250)) Build.east (mps 8) (mps2 0)

/-- `forbid` (violated): When the head governing car s's approach lane turns circular green alone, a pedestrian is on a crosswalk marking the entrance of the cross street's approach lane; s enters the intersection and turns right toward that crosswalk, closing on the pedestrian within the pedestrian conflict horizon to below its clearance without slowing. -/
def forbidTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => mkScene t [sForbid k, ped k] [head k]

/-- Car s in permit: as forbid, but braking at 4 m/s² while closing, then at rest. -/
def sPermit (k : Nat) : RoadUser :=
  match k with
  | 0 => car 1 (cm 250, m (-30)) Build.north (mps 10) (mps2 0)
  | 1 => car 1 (cm 250, m (-20)) Build.north (mps 10) (mps2 0)
  | 2 => car 1 (cm 250, m (-10)) Build.north (mps 8) (mps2 0)
  | 3 => car 1 (m 6, cm (-250)) Build.east (mps 4) (mps2 (-4))
  | _ => car 1 (m 8, cm (-250)) Build.east (mps 0) (mps2 0)

/-- `permit` (compliant): The same scene, but s brakes at more than p.conflict_response_deceleration as it closes on the pedestrian and halts until the pedestrian has cleared. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t => mkScene t [sPermit k, ped k] [head k]

/-- `idle` (not_applicable): The head governing s's approach lane displays circular_red; s waits on its lane and has not entered the intersection on a green. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    mkScene t [car 1 (cm 250, m (-14)) Build.north (mps 0) (mps2 0), ped k]
      [Build.signal 1 [2] [.circularRed]]

/-- `blind` (unknown): As forbid, but the state of the traffic signal head is unobserved. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s waits at rest on lane 2 when its head turns green alone; car 3,
    within the intersection at that onset, closes on s within the conflict horizon to below the
    conflict clearance; s, at rest, yields. -/
def branch1Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    mkScene t
      [ car 1 (cm 250, m (-14)) Build.north (mps 0) (mps2 0)
      , car 3 (m 1, Q.sub (m 3) (m (5 * Int.ofNat k))) Build.south (mps 5) (mps2 0) ]
      [head k]

/-- `branch_2` (violated): s is on lane 2 under red, and enters the intersection at the observation
    its head turns green alone; car 3 stands within the intersection ahead of it at that onset, and s
    closes on it without slowing. -/
def branch2Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    mkScene t
      [ car 1 (cm 250, if k == 0 then m (-14) else m (-10)) Build.north (mps 8) (mps2 0)
      , car 3 (cm 250, m 5) Build.north (mps 0) (mps2 0) ]
      [head k]

/-- `branch_3` (not_applicable): head 1 governs lane 2 and the intersection itself and shows green
    alone, but s enters the intersection from lane 5, whose head 2 shows circular red: s faces no
    head displaying green alone. -/
def branch3Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    mkScene t
      [ car 1 (if k == 0 then m (-14) else m (-10), cm (-250)) Build.east (mps 4) (mps2 0)
      , ped k ]
      [ Build.signal 1 [2, 1] [.circularGreen], Build.signal 2 [5] [.circularRed] ]

def lastT (τ : Trace) : Timestamp := (τ.getLast?.map (·.t)).getD 0

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_2a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastT τ)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch1Trace .compliant
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_2a
