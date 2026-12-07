/-
  Witnesses for LVMC_11_30_020_o2.

  Geometry (the witness's own figures, none of them in the rule):
  - roadway 10: x ∈ [-150, 50] m, y ∈ [0, 10] m; sidewalk 11 north of it, y ∈ [10, 14] m.
  - pedestrian s (track 1): half-extent 0.3 × 0.3 m, heading south at x = 0, 1.5 m/s; centre at
    y = 12, 11.25, 10.5, 9.75 m at t = 0, 0.5, 1, 1.5 s: its footprint first overlaps the roadway
    at t = 1.5 s (the entry, the only observation at which the rule applies).
  - vehicle v (track 2): a car, half-extent 2.3 × 0.9 m, eastbound on the roadway at 15 m/s; at
    t = 1.5 s its centre is at x = -10 m, y = 8 m (forbid): surface gap ≈ 7.4 m against a stopping
    distance of 15·1.5 + 15²/14 ≈ 38.6 m; closest approach of the centres after ≈ 0.67 s at
    ≈ 0.75 m. In `permit` it is at x = -80 m: gap ≈ 77 m, closest approach after ≈ 5.3 s.
  - branch_4: a safety zone 12, x ∈ [-2, 2], y ∈ [3, 6] m, inside the roadway; s walks south out
    of it (centre y = 4.75 … 2.5 m), leaving it at t = 1.5 s; v on y = 1.5 m.
  - branch_3 / branch_5: lane 20 (eastbound, y ∈ [5, 10]) entering intersection 30, governed by a
    traffic signal head 50, uncovered, not inoperative, showing circular_red / circular_green;
    in branch_3 the crosswalk 40 (x ∈ [-2, 2]) marks lane 20's entrance and s steps into it; in
    branch_5 s steps into the intersection itself (x ∈ [-10, 10]).
  - branch_6: a slow motorcycle (6 m/s, half-length 1 m) at x = -15 m on y = 8.5 m, s at 0.5 m/s:
    closest approach after ≈ 2.5 s at ≈ 0.5 m, but stopping distance ≈ 11.6 m < gap ≈ 13.7 m.
  - branch_7: v fast but on y = 2 m: closest approach within the horizon at ≈ 6.7 m.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_020_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_020_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def pedHalf : Q × Q × Q := (cm 30, cm 30, cm 90)
def carHalf : Q × Q × Q := (cm 230, cm 90, cm 75)
def motoHalf : Q × Q × Q := (cm 100, cm 50, cm 70)

def roadway : Structure := Build.rect 10 .roadway (m (-150)) (m 0) (m 50) (m 10)
def sidewalk : Structure := Build.rect 11 .sidewalk (m (-150)) (m 10) (m 50) (m 14)
def safetyZone : Structure := Build.rect 12 .safetyZone (m (-2)) (m 3) (m 2) (m 6)

/-- Pedestrian walking south at x = 0, centre y in cm at each instant, speed in cm/s. -/
def ped (ycm : Int) (vcm : Int) : RoadUser :=
  Build.user 1 [.pedestrian] (Q.zero, cm ycm) Build.south (cm vcm) pedHalf

/-- The forbid path: centre y = 12, 11.25, 10.5, 9.75 m. -/
def pedForbid (k : Nat) : RoadUser := ped (1200 - 75 * (Int.ofNat k)) 150

/-- An eastbound car at `x3cm` (cm) at k = 3, moving `vcm` cm/s, on lateral position `ycm`. -/
def car (x3cm ycm vcm : Int) (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm (x3cm - (vcm / 2) * (3 - Int.ofNat k)), cm ycm) Build.east (cm vcm) carHalf

def carForbid (k : Nat) : RoadUser := car (-1000) 800 1500 k

def plainTrace (users : Nat → List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 4 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) (users k) structures devices

/-- `forbid` (violated): No signal head in the scene. Pedestrian s walks steadily off the sidewalk, never at rest within the departure window, and its footprint enters roadway r. Vehicle v travels on r toward s at a speed whose stopping distance (reaction plus full braking) is well beyond its small surface gap to s; their centres approach within the conflict horizon to below the conflict clearance. -/
def forbidTrace : Trace :=
  plainTrace (fun k => [pedForbid k, carForbid k]) [roadway, sidewalk] []

/-- `permit` (compliant): As forbid, but v is far up the road: its surface gap to s is well beyond its stopping distance and the closest approach of their centres lies beyond the conflict horizon. -/
def permitTrace : Trace :=
  plainTrace (fun k => [pedForbid k, car (-8000) 800 1500 k]) [roadway, sidewalk] []

/-- `idle` (not_applicable): Pedestrian s walks along the sidewalk and never enters a roadway or leaves a safety zone; vehicle v passes on r. -/
def idleTrace : Trace :=
  plainTrace (fun k =>
      [Build.user 1 [.pedestrian] (cm (-75 * Int.ofNat k), m 12) Build.west (cm 150) pedHalf, carForbid k])
    [roadway, sidewalk] []

/-- `blind` (unknown): As forbid, but v's speed is not observed (its velocity is): whether v could stop within its gap cannot be decided. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): As forbid, but no vehicle is in the scene: s enters r and the duty is decided for s alone. -/
def branch_1Trace : Trace :=
  plainTrace (fun k => [pedForbid k]) [roadway, sidewalk] []

/-- `branch_2` (compliant): As forbid, but s stood at rest at the curb at an observation inside the departure window before stepping onto r: the departure is not sudden. -/
def branch_2Trace : Trace :=
  plainTrace (fun k =>
      let p := match k with
        | 0 => ped 1125 150
        | 1 => ped 1050 0
        | 2 => ped 1050 0
        | _ => ped 975 150
      [p, carForbid k])
    [roadway, sidewalk] []

/-- Lane 20 entering intersection 30, governed by signal 50. -/
def laneIn (xEnd : Int) : Structure :=
  Build.lane 20 [(m (-150), m 5), (m xEnd, m 5), (m xEnd, m 10), (m (-150), m 10)] Build.east
    (enters := some 30)

def signalHead (shows : SignalIndication) : Device :=
  { Build.signal 50 [20] [shows] with
      uncovered := some true, inoperative := some false, governsCrossing := some [] }

/-- `branch_3` (not_applicable): As forbid, but s steps into a crosswalk at an intersection whose entering lanes are governed by a traffic signal head, uncovered and not inoperative, displaying circular_red: a signal is in operation at s's place. -/
def branch_3Trace : Trace :=
  plainTrace (fun k => [pedForbid k, carForbid k])
    [ roadway, sidewalk, laneIn (-2)
    , Build.rect 30 .intersection (m 2) (m 0) (m 22) (m 10)
    , { Build.rect 40 .crosswalk (m (-2)) (m 0) (m 2) (m 10) with
          entranceOf := [20], entranceObserved := true, marked := some true } ]
    [signalHead .circularRed]

/-- `branch_4` (violated): s steps off a safety zone inside the roadway (staying on the roadway) into the path of v, which cannot stop: the leaving-a-safety-zone limb. -/
def branch_4Trace : Trace :=
  plainTrace (fun k => [ped (475 - 75 * Int.ofNat k) 150, car (-1000) 150 1500 k])
    [roadway, sidewalk, safetyZone] []

/-- `branch_5` (not_applicable): s steps onto the roadway inside an intersection whose entering lane is governed by a traffic signal head showing circular_green: the intersection limb of u1. -/
def branch_5Trace : Trace :=
  plainTrace (fun k => [pedForbid k, carForbid k])
    [ roadway, sidewalk, laneIn (-10)
    , Build.rect 30 .intersection (m (-10)) (m 0) (m 10) (m 10) ]
    [signalHead .circularGreen]

/-- `branch_6` (compliant): s steps out slowly; a slow motorcycle's centre path conflicts within the horizon, but it can stop within its gap. -/
def branch_6Trace : Trace :=
  plainTrace (fun k =>
      let p := match k with
        | 0 => ped 1075 50
        | 1 => ped 1050 50
        | 2 => ped 1040 50
        | _ => ped 1025 50
      [p, Build.user 2 [.motorcycle] (cm (-1500 - 300 * (3 - Int.ofNat k)), cm 850) Build.east (cm 600) motoHalf])
    [roadway, sidewalk] []

/-- `branch_7` (compliant): as forbid, but v travels in the far lane: the centres approach within the horizon but not below the clearance. -/
def branch_7Trace : Trace :=
  plainTrace (fun k => [pedForbid k, car (-1000) 200 1500 k]) [roadway, sidewalk] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_020_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 1500)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant ]

end TrafficSpecWitness.LVMC_11_30_020_o2
