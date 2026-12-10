/-
  Witnesses for NRS_484B_307_3a.

  Geometry (every figure the witness's own; none appears in the rule):
  - intersection 1: the square (0,0)–(20,20);
  - lane 2: the northbound approach x ∈ [10,14], y ∈ [−60,0], entering intersection 1;
  - crosswalk 3: x ∈ [0,20], y ∈ [−4,0], marking the entrance of lane 2;
  - head 1: a traffic signal governing lane 2; circular_red, or circular_green with green_arrow(left).
  Track 1 (s) is a car (half-extent 2 × 1 m) heading north along x = 12; track 2 another road user.
  Instants are 1 s apart from t = 0; the display rises at t = 1 s in every scene that shows it.
  Both lawfulness assumptions are declared true in every scene.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_3a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_3a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
def mps2 (n : Int) : Q := Units.metresPerSecondSq n

-- Binders ↦ tracks: s ↦ 1

def structures : List Structure :=
  [ Build.rect 1 .intersection (m 0) (m 0) (m 20) (m 20)
  , Build.lane 2 [(m 10, m (-60)), (m 14, m (-60)), (m 14, m 0), (m 10, m 0)] Build.north
      (enters := some 1)
  , { Build.rect 3 .crosswalk (m 0) (m (-4)) (m 20) (m 0) with
      entranceOf := [2], entranceObserved := true } ]

def green : List SignalIndication := [.circularGreen, .greenArrow .left]
def red : List SignalIndication := [.circularRed]
def head (shows : List SignalIndication) : Device := Build.signal 1 [2] shows

def asms : List (AsmId × Bool) :=
  [("asm.lawful_presence_in_adjacent_crosswalk", true), ("asm.lawful_use_of_intersection", true)]

/-- A car with its longitudinal acceleration observed. -/
def car (track : TrackId) (pos : Vec) (heading : Vec) (speed accel : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] pos heading speed (m 2, m 1, m 1))
    (fun k => { k with accelLongitudinal := some accel })

def walker (track : TrackId) (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.withKin (Build.user track [.pedestrian] pos heading speed (cm 30, cm 30, cm 90))
    (fun k => { k with accelLongitudinal := some Q.zero })

def scene (t : Timestamp) (users : List RoadUser) (shows : List SignalIndication) : Scene :=
  Build.scene t (some 1) users structures [head shows] (assumptions := asms)

/-- `forbid` (violated): When the head governing car s's approach lane begins to show circular green with a green left arrow, a vehicle is still within the intersection clearing it; s enters and closes on that vehicle within p.conflict_horizon to below p.conflict_clearance without slowing.
    s at 10 m/s from y = −24; vehicle 2 in the intersection at (13,8) at the onset moving west, then
    turning south; the closest approach of the centres is about 1.2 m at t = 1 s, 2.2 m at t = 2 s. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => scene t [car 1 (m 12, m (-24)) Build.north (mps 10) Q.zero,
                    car 2 (m 14, m 8) Build.west (mps 1) Q.zero] red
    | 1 => scene t [car 1 (m 12, m (-14)) Build.north (mps 10) Q.zero,
                    car 2 (m 13, m 8) Build.west (mps 1) Q.zero] green
    | _ => scene t [car 1 (m 12, m (-4)) Build.north (mps 10) Q.zero,
                    car 2 (cm 980, m 1) Build.south (mps 4) Q.zero] green

/-- `permit` (compliant): The same scene, but s brakes at more than p.conflict_response_deceleration and halts until the clearing vehicle has left the intersection.
    s brakes at 5 m/s² at the onset, then stands at y = −9 while vehicle 2 passes 2.2 m beside it. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => scene t [car 1 (m 12, m (-24)) Build.north (mps 10) Q.zero,
                    car 2 (m 14, m 8) Build.west (mps 1) Q.zero] red
    | 1 => scene t [car 1 (m 12, m (-14)) Build.north (mps 10) (mps2 (-5)),
                    car 2 (m 13, m 8) Build.west (mps 1) Q.zero] green
    | 2 => scene t [car 1 (m 12, m (-9)) Build.north Q.zero Q.zero,
                    car 2 (cm 980, m 1) Build.south (mps 4) Q.zero] green
    | _ => scene t [car 1 (m 12, m (-9)) Build.north Q.zero Q.zero,
                    car 2 (cm 980, m (-3)) Build.south (mps 4) Q.zero] green

/-- `idle` (not_applicable): The head governing s's approach displays circular_red alone; s waits on its lane. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => scene t [car 1 (m 12, m (-8)) Build.north Q.zero Q.zero,
                    car 2 (m 14, m 8) Build.west (mps 1) Q.zero] red
    | 1 => scene t [car 1 (m 12, m (-8)) Build.north Q.zero Q.zero,
                    car 2 (m 13, m 8) Build.west (mps 1) Q.zero] red
    | _ => scene t [car 1 (m 12, m (-8)) Build.north Q.zero Q.zero,
                    car 2 (m 12, m 8) Build.west (mps 1) Q.zero] red

/-- `blind` (unknown): As forbid, but the state of the traffic signal head is unobserved. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): a pedestrian is in the crosswalk at the onset and crosses ahead of s,
    whose closest approach (about 2.67 m) is below the pedestrian-crossing clearance only. -/
def branch1Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => scene t [car 1 (m 12, m (-24)) Build.north (mps 10) Q.zero,
                    walker 2 (cm 600, m (-2)) Build.east (cm 150)] red
    | _ => scene t [car 1 (m 12, m (-14)) Build.north (mps 10) Q.zero,
                    walker 2 (cm 750, m (-2)) Build.east (cm 150)] green

/-- `branch_2` (violated): s approaches with no conflict, enters the intersection clear of its lane,
    and only then closes on the vehicle standing in the intersection since the onset. -/
def branch2Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    let other := car 2 (m 12, m 16) Build.west Q.zero Q.zero
    match k with
    | 0 => scene t [car 1 (m 12, m (-21)) Build.north (mps 6) Q.zero, other] red
    | 1 => scene t [car 1 (m 12, m (-15)) Build.north (mps 6) Q.zero, other] green
    | 2 => scene t [car 1 (m 12, m (-9)) Build.north (mps 6) Q.zero, other] green
    | 3 => scene t [car 1 (m 12, m (-3)) Build.north (mps 6) Q.zero, other] green
    | _ => scene t [car 1 (m 12, m 3) Build.north (mps 6) Q.zero, other] green

/-- `branch_3` (violated): the display rises at the observation at which s enters the intersection
    from its lane; s closes on the vehicle standing in the intersection without slowing. -/
def branch3Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    let other := car 2 (m 12, m 14) Build.west Q.zero Q.zero
    match k with
    | 0 => scene t [car 1 (m 12, m (-4)) Build.north (mps 5) Q.zero, other] red
    | _ => scene t [car 1 (m 12, m 1) Build.north (mps 5) Q.zero, other] green

/-- `branch_4` (compliant): a vehicle in the intersection at the onset passes ahead of s with a
    closest approach of about 2.79 m, not below the vehicle conflict clearance. -/
def branch4Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => scene t [car 1 (m 12, m (-24)) Build.north (mps 10) Q.zero,
                    car 2 (m 18, m 8) Build.west (mps 1) Q.zero] red
    | _ => scene t [car 1 (m 12, m (-14)) Build.north (mps 10) Q.zero,
                    car 2 (m 17, m 8) Build.west (mps 1) Q.zero] green

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_3a"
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
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .violated
  , witness "branch_4" branch4Trace .compliant ]

end TrafficSpecWitness.NRS_484B_307_3a
