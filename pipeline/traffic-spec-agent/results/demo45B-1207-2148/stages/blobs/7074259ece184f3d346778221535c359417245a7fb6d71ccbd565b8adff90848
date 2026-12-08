/-
  Witnesses for drv.motion.yawing_left.

  Geometry: one road user, track 1, a motor vehicle (half-extent 2.5 m × 1 m × 0.75 m), at rest at
  (0, 0) and turning in place, observed at t = 0, 1, 2 s. Its heading turns a quarter turn over
  each 1 s interval, exactly what its ±90 deg/s yaw rate integrates to, so heading and yaw rate
  agree (east → north → west turning left; east → south → west turning right). No structures, no
  devices.

  The instance gives yaw_tolerance = 1 deg/s (the witness's own figure).
  - holds: yaw rate +90 deg/s at every observation (turning left, above the tolerance).
  - fails: yaw rate −90 deg/s at every observation (turning right beyond the tolerance).
  - blind: the holds scenes, but `kin.yaw_rate` masked by the manifest, so the only atom the body
    reads is unobserved.
-/
import TrafficSpec.Concepts.motion.yawing_left
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.yawing_left

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: x ↦ 1
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: yaw_tolerance = 1 deg/s. -/
def inst : Concept.Instance :=
  { name := "drv.motion.yawing_left@w"
    concept := "drv.motion.yawing_left"
    literals := []
    nats := []
    params := [("yaw_tolerance", .lit (Units.degrees 1) .degreePerSecond)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- The heading after `k` quarter turns from east, counter-clockwise (`left`) or clockwise. -/
def quarterTurns (left : Bool) (k : Nat) : Vec :=
  match k % 4 with
  | 0 => Build.east
  | 1 => if left then Build.north else Build.south
  | 2 => Build.west
  | _ => if left then Build.south else Build.north

/-- Track 1 at observation `k`, at rest at the origin and spinning in place at ±90 deg/s, so its
    heading turns exactly a quarter turn over each 1 s interval, as its yaw rate says. -/
def spinner (left : Bool) (k : Nat) : RoadUser :=
  Build.withKin
    (Build.user 1 [.motorVehicle] (m 0, m 0) (quarterTurns left k) (Units.metresPerSecond 0)
      (cm 250, m 1, cm 75) (some (m 0)))
    (fun kin => { kin with yawRate := some (Units.degrees (if left then 90 else -90)) })

/-- `holds` (compliant): x's yaw rate is above yaw_tolerance, positive (heading rotating counter-clockwise): the concept holds. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ spinner true k ]
      [ ]
      [ ]

/-- `fails` (violated): x's yaw rate is negative (turning right) beyond the tolerance: the concept is false. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ spinner false k ]
      [ ]
      [ ]

/-- `blind` (unknown): x's yaw rate is not observed at the observation: the concept is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ spinner true k ]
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

end TrafficSpecWitness.Concepts.motion.yawing_left
