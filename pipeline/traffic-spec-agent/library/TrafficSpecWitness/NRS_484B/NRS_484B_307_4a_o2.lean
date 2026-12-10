/-
  Witnesses for NRS_484B_307_4a_o2.

  Geometry (metres, +x east, +y north; every figure here is the witness's own):
  - intersection X (10): the square [-10, 10] × [-10, 10];
  - approach lane L1 (11): x ∈ [0, 6], y ∈ [-40, -10], northbound, enters X; head H (20) governs it;
  - east street: westbound lane E_in (12), y ∈ [0, 6], x ∈ [10, 40], enters X; eastbound exit lane
    E_out (13), y ∈ [-6, 0], x ∈ [10, 40], enters no intersection;
  - crosswalk K (14) across the east street: x ∈ [10.5, 14.5], y ∈ [-8, 8], marking E_in's entrance.
  - s (track 1): a car, half-length 2 m, half-width 1 m. At t = 0 s it is on L1 at (3, -16) heading
    north at 8 m/s; at t = 1 s it has entered X and turned right, at (4, -3) heading east at 8 m/s
    (its footprint lies wholly in X: the entry is read through the observation before it).
  - pedestrian P (track 2): walks north in K at x = 10.9 m, 1.5 m/s, from y = -8 m at t = 0 s.
  forbid: s keeps 8 m/s, no deceleration; at t = 1 s and t = 2 s ((8, -3)) it closes on P to a
    centre distance of about 2.2 m and 1.4 m within 1 s (clearance 3 m, horizon 3 s).
  permit: s decelerates at 4 m/s² at t = 1 s and stands at (8.4, -3) at t = 2 s, nose 0.1 m short
    of K, while P walks toward its line (closest approach 2.5 m in 1.3 s): s at rest.
  idle: H shows circular_red; s stands on L1 at (3, -13).
  blind: forbid with dev.traffic_signal unobserved.
  branch_1: s on L1 at (3, -13) at 8 m/s on the arrow, a car V (track 3) crossing X westward at
    (8, -8) at 8 m/s on a collision course (closest approach 0 m in 0.625 s): approach branch, other
    traffic using the intersection, the general conflict figures; s does not slow.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_4a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_4a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def rX : RegionId := 10
def rL1 : RegionId := 11
def rEin : RegionId := 12
def rEout : RegionId := 13
def rK : RegionId := 14
def dH : DeviceId := 20

def structures : List Structure :=
  [ Build.rect rX .intersection (m (-10)) (m (-10)) (m 10) (m 10)
  , Build.lane rL1 (box (m 0) (m (-40)) (m 6) (m (-10))) Build.north (enters := some rX)
  , Build.lane rEin (box (m 10) (m 0) (m 40) (m 6)) Build.west (enters := some rX)
  , Build.lane rEout (box (m 10) (m (-6)) (m 40) (m 0)) Build.east (entersNone := true)
  , { Build.rect rK .crosswalk (cm 1050) (m (-8)) (cm 1450) (m 8) with
      entranceOf := [rEin], entranceObserved := true, marked := some true } ]

def headWith (shows : List SignalIndication) : Device := Build.signal dH [rL1] shows

def arrowHead : Device := headWith [.greenArrow .right]
def redHead : Device := headWith [.circularRed]

def assumed : List (AsmId × Bool) :=
  [("asm.lawful_presence_in_adjacent_crosswalk", true), ("asm.lawful_use_of_intersection", true)]

def car (track : TrackId) (pos heading : Vec) (speed accel : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] pos heading speed (m 2, m 1, cm 75))
    (fun k => { k with accelLongitudinal := some accel })

def pedestrian (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (cm 1090, cm (-800 + 150 * (k : Int))) Build.north (cm 150) (cm 30, cm 30, cm 90)

def sceneOf (t : Timestamp) (users : List RoadUser) (dev : Device) : Scene :=
  Build.scene t (some 1) users structures [dev] (assumptions := assumed)

/-- s in the forbid scene: through the turn at 8 m/s without slowing. -/
def sForbid (k : Nat) : RoadUser :=
  match k with
  | 0 => car 1 (m 3, m (-16)) Build.north (Units.metresPerSecond 8) (Units.metresPerSecondSq 0)
  | 1 => car 1 (m 4, m (-3)) Build.east (Units.metresPerSecond 8) (Units.metresPerSecondSq 0)
  | _ => car 1 (m 8, m (-3)) Build.east (Units.metresPerSecond 8) (Units.metresPerSecondSq 0)

/-- s in the permit scene: brakes at 4 m/s² and stands short of the crosswalk. -/
def sPermit (k : Nat) : RoadUser :=
  match k with
  | 0 => car 1 (m 3, m (-16)) Build.north (Units.metresPerSecond 8) (Units.metresPerSecondSq 0)
  | 1 => car 1 (m 4, m (-3)) Build.east (Units.metresPerSecond 8) (Units.metresPerSecondSq (-4))
  | _ => car 1 (cm 840, m (-3)) Build.east (Units.metresPerSecond 0) (Units.metresPerSecondSq 0)

/-- `forbid` (violated): Car s enters on a green right arrow alone and turns toward a crosswalk on the street it enters, on which a pedestrian walks; s closes on the pedestrian within the pedestrian conflict horizon to below its clearance without slowing. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [sForbid k, pedestrian k] arrowHead

/-- `permit` (compliant): The same scene, but s brakes at more than p.conflict_response_deceleration and halts short of the pedestrian until it has crossed. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [sPermit k, pedestrian k] arrowHead

/-- `idle` (not_applicable): The head governing s's approach displays circular_red alone; s waits on its lane. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [car 1 (m 3, m (-13)) Build.north (Units.metresPerSecond 0) (Units.metresPerSecondSq 0),
               pedestrian k] redHead

/-- `blind` (unknown): As forbid, but the state of the traffic signal head is unobserved. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): s approaches on L1 on the arrow at 8 m/s while car V crosses the
    intersection on a collision course with it; s does not slow (other traffic lawfully using the
    intersection, the general conflict figures, the approach branch). -/
def branch1Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun _k t =>
    sceneOf t
      [ car 1 (m 3, m (-13)) Build.north (Units.metresPerSecond 8) (Units.metresPerSecondSq 0)
      , car 3 (m 8, m (-8)) Build.west (Units.metresPerSecond 8) (Units.metresPerSecondSq 0) ]
      arrowHead

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_307_4a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 2000))
  , witness "permit" permitTrace .compliant (window := some (0, 2000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 2000))
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"] (window := some (0, 2000))
  , witness "branch_1" branch1Trace .violated (window := some (0, 1000)) ]

end TrafficSpecWitness.NRS_484B_307_4a_o2
