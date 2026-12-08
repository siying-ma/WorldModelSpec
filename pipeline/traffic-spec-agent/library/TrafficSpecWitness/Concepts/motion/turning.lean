/-
  Witnesses for drv.motion.turning.

  One road user, track 1 (x), a motor vehicle of half-extent 2.5 m × 1 m × 0.75 m, at 5 m/s, at
  x = 0, 5, 10 m on y = 0, observed at t = 0, 1, 2 s. No structures, no devices.

  The instance gives yaw_tolerance = 1 deg/s.
  - holds: x turns right at -90 deg/s, its heading east, south, west at the three instants (each
    interval's heading change is the yaw rate held over it); magnitude 90 > 1 at every instant.
  - fails: x heads east throughout with yaw rate 0 deg/s (magnitude 0 ≤ 1).
  - blind: the holds scenes (-90 deg/s), with kin.yaw_rate masked by the manifest, so the only
    atom the body reads is unobserved and the verdict is unknown.
-/
import TrafficSpec.Concepts.motion.turning
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.turning

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: x ↦ 1
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: the tolerance 1 deg/s. -/
def inst : Concept.Instance :=
  { name := "drv.motion.turning@w"
    concept := "drv.motion.turning"
    literals := []
    nats := []
    params := [("yaw_tolerance", .lit (Units.degrees 1) .degreePerSecond)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- x at instant `k`, at 5 m/s, with the given heading and yaw rate (deg/s). -/
def xAt (k : Nat) (heading : Vec) (yaw : Q) : RoadUser :=
  Build.withKin
    (Build.user 1 [.motorVehicle] (Q.mul (Units.metresPerSecond 5) (Q.ofInt (Int.ofNat k)), m 0)
      heading (Units.metresPerSecond 5) (cm 250, m 1, cm 75))
    (fun kin => { kin with yawRate := some yaw })

/-- A right turn at 90 deg/s sampled each second: east, south, west. -/
def turningHeading : Nat → Vec
  | 0 => Build.east
  | 1 => Build.south
  | _ => Build.west

/-- `holds` (compliant): x's yaw rate is well above the tolerance (turning right). -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ xAt k (turningHeading k) (Units.degrees (-90)) ]
      [ ]
      [ ]

/-- `fails` (violated): x's yaw rate reads zero. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ xAt k Build.east (Units.degrees 0) ]
      [ ]
      [ ]

/-- `blind` (unknown): x's yaw rate is not observed (masked by the manifest). -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ xAt k (turningHeading k) (Units.degrees (-90)) ]
      [ ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"] ]

end TrafficSpecWitness.Concepts.motion.turning
