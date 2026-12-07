/-
  Witnesses for NRS_484B_307_9a_o2.

  Geometry (metres, +x east, +y north), one observation per second:
  - intersection 10: the square (0,0)–(20,20);
  - lane 11: the northbound approach from the south, x 10..13, y -30..0, entering 10; the signal
    head 20 governs it;
  - lane 12: the eastbound approach from the west, x -30..0, y 6..10, entering 10;
  - crosswalk 13: x -4..0, y 0..20, on the west side of 10, recorded as marking lane 12's entrance
    (an adjacent crosswalk at the exit of s's left turn).
  - s (track 1), a motor vehicle (half-extents 2.5 × 1 m): k=0 at (11.5,-4) heading north in lane
    11 only; k=1 at (11.5,1) heading north across lane 11 and the intersection; k=2 at (5,12)
    heading west inside the intersection only, having turned left; 5 m/s, longitudinal
    acceleration 0, unless a scene says otherwise.
  - pedestrian (track 2) in crosswalk 13 at x = -2, walking south at 1 m/s: y = 16.5, 15.5, 14.5.
    At k=2 the centres' closest approach under constant velocities is about 1.1 m at about 1.4 s
    (pedestrian clearance 3 m, horizon 3 s); at k=0 and k=1 it is above 13 m.
  - other vehicle (track 3), heading south at 5 m/s inside the intersection (branch_2/branch_3).
  The member rule of `lawful`: every road user complies with it (its verdict is compliant), so the
  pedestrian and the other vehicle are lawful.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_9a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_9a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, m 1, cm 80)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

def intersection : Structure := Build.rect 10 .intersection (m 0) (m 0) (m 20) (m 20)
def laneSouth : Structure :=
  Build.lane 11 [(m 10, m (-30)), (m 13, m (-30)), (m 13, m 0), (m 10, m 0)] Build.north
    (enters := some 10)
def laneWest : Structure :=
  Build.lane 12 [(m (-30), m 6), (m 0, m 6), (m 0, m 10), (m (-30), m 10)] Build.east
    (enters := some 10)
def crosswalkWest : Structure :=
  { Build.rect 13 .crosswalk (m (-4)) (m 0) (m 0) (m 20) with
    marked := some true, entranceOf := [12], entranceObserved := true }

def structures : List Structure := [intersection, laneSouth, laneWest, crosswalkWest]

def arrowHead : Device := Build.signal 20 [11] [.circularRed, .greenArrow .left]
def greenHead : Device := Build.signal 20 [11] [.circularGreen]

/-- The subject with a longitudinal acceleration. -/
def subj (pos : Vec) (h : Vec) (speed accel : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos h speed carExtent)
    (fun k => { k with accelLongitudinal := some accel })

/-- The subject turning left, keeping 5 m/s, at observation `k`. -/
def subjTurning (k : Nat) : RoadUser :=
  match k with
  | 0 => subj (cm 1150, m (-4)) Build.north (Units.metresPerSecond 5) Q.zero
  | 1 => subj (cm 1150, m 1) Build.north (Units.metresPerSecond 5) Q.zero
  | _ => subj (m 5, m 12) Build.west (Units.metresPerSecond 5) Q.zero

/-- The pedestrian in the west crosswalk walking south at 1 m/s. -/
def pedestrian (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (m (-2), Q.sub (cm 1650) (m (Int.ofNat k))) Build.south
    (Units.metresPerSecond 1) pedExtent

/-- The forbid scene at observation `k` with the given devices. -/
def forbidScene (devs : List Device) (k : Nat) (t : Timestamp) : Scene :=
  Build.scene t (some 1) [subjTurning k, pedestrian k] structures devs

/-- `forbid` (violated): s turns left on the green arrow; a pedestrian complying with its walk signal is in a crosswalk at x's exit and their closest approach is 1 m within 2 s; s keeps its speed. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => forbidScene [arrowHead] k t

/-- `permit` (compliant): s turns left on the green arrow with no pedestrian and no other road user in the scene. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjTurning k] structures [arrowHead]

/-- `idle` (not_applicable): c's head shows circular_green alone; s turns left. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => forbidScene [greenHead] k t

/-- `blind` (unknown): As forbid, but the state of c's head is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): As forbid, but s halts before the crosswalk until the pedestrian has
    passed: at k=2, in the conflict, it brakes at 5 m/s²; at k=3 it stands with its front 0.1 m
    short of the crosswalk while the pedestrian passes. -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let s :=
      match k with
      | 0 | 1 => subjTurning k
      | 2 => subj (m 5, m 12) Build.west (Units.metresPerSecond 5) (Units.metresPerSecondSq (-5))
      | _ => subj (cm 260, m 12) Build.west Q.zero Q.zero
    Build.scene t (some 1) [s, pedestrian k] structures [arrowHead]

/-- The other vehicle heading south at 5 m/s, at x = `xc` centimetres; inside the intersection at
    k=1 and k=2. -/
def otherVehicle (xc : Int) (k : Nat) : RoadUser :=
  Build.user 3 [.motorVehicle] (cm xc, Q.sub (m 27) (m (5 * Int.ofNat k))) Build.south
    (Units.metresPerSecond 5) carExtent

/-- `branch_2` (violated): no pedestrian; another vehicle lawfully using the intersection crosses
    s's path (closest approach about 1.1 m within 0.9 s); s keeps its speed. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjTurning k, otherVehicle 150 k] structures [arrowHead]

/-- `branch_3` (compliant): as branch_2, but s stands at rest in the intersection at k=2 while the
    other vehicle heads straight at it. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let s :=
      match k with
      | 0 | 1 => subjTurning k
      | _ => subj (m 5, m 12) Build.west Q.zero Q.zero
    Build.scene t (some 1) [s, otherVehicle 500 k] structures [arrowHead]

/-- `purpose_device_instruction_on` (violated): Scenes of forbid with the traffic signal heads present. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with no traffic signal head in the scene. -/
def purpose_device_instruction_offTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => forbidScene [] k t

/-- The rule `lawful` ranges over in these witnesses: one every road user complies with. -/
def memberRule : Rule :=
  { id := "member_no_duty"
    laws := []
    binders := [ { name := "u", cls := .tt } ]
    applicability := .tt
    obligation := .tt }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (last : Timestamp := 2000) : Scenario :=
  { name := name
    rule := "NRS_484B_307_9a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary
    setMembers := [memberRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch_1Trace .compliant (last := 3000)
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_9a_o2
