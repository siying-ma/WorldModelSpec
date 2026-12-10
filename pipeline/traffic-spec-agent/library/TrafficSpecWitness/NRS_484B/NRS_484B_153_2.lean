/-
  Witnesses for NRS_484B_153_2.

  Geometry (the witness's own figures): a highway region 10, x ∈ [-100, 100], y ∈ [-5, 10].
  The parked car (track 1) stands at (0, 0) heading east at speed 0, half extents 2.5 × 1 × 0.8 m.
  The passing car (track 2) drives east at 10 m/s, from x = -20 at t = 0 s, 10 m per second, three
  observations one second apart. In the near lane its centre line is y = 2: under constant
  velocities its closest approach to the parked car is 2 m (clearance 3 m) at 2 s, 1 s and 0 s
  ahead (horizon 3 s). In the far lane (branch_2) its centre line is y = 6: closest approach 6 m.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_153_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_153_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, cm 100, cm 80)

def highway : Structure := Build.rect 10 .highway (m (-100)) (m (-5)) (m 100) (m 10)

/-- The parked car with the given doors open. -/
def parked (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (m 0, m 0) Build.east Q.zero carExtent)
    fun g => { g with doorsOpen := some doors }

/-- The passing car on the lateral line `y`, at observation `k`. -/
def passing (y : Int) (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (-20 + 10 * (k : Int)), m y) Build.east (Units.metresPerSecond 10)
    carExtent

def sceneTrace (users : Nat → List RoadUser) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (users k) [highway] []

/-- `forbid` (violated): A car parked at the curb opens its traffic-side door while a car travels along the adjacent lane toward it; under constant velocities the moving car's centre comes within the door-opening clearance of the parked car inside the horizon. -/
def forbidTrace : Trace := sceneTrace fun k => [parked [.traffic], passing 2 k]

/-- `permit` (compliant): A parked car opens its traffic-side door with no other road user in the scene. -/
def permitTrace : Trace := sceneTrace fun _ => [parked [.traffic]]

/-- `idle` (not_applicable): A parked car with all doors closed while a car passes close by. -/
def idleTrace : Trace := sceneTrace fun k => [parked [], passing 2 k]

/-- `blind` (unknown): A car passes close by a parked car, but the parked car's door state is not observed. -/
def blindTrace : Trace := sceneTrace fun k => [parked [.traffic], passing 2 k]

/-- `branch_1` (not_applicable): A parked car opens only its curb-side door while a car passes close by on the traffic side. -/
def branch_1Trace : Trace := sceneTrace fun k => [parked [.curb], passing 2 k]

/-- `branch_2` (compliant): A parked car's traffic-side door is open while a car passes in the far lane, its closest approach staying above the door-opening clearance. -/
def branch_2Trace : Trace := sceneTrace fun k => [parked [.traffic], passing 6 k]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_153_2"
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
  , witness "blind" blindTrace (.unknown []) ["sig.door_open"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant ]

end TrafficSpecWitness.NRS_484B_153_2
