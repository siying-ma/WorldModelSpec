/-
  Witnesses for drv.motion.turned_left_since_entering.

  Geometry (every figure the witness's own): one intersection, region 100, the rectangle
  x ∈ [0, 40], y ∈ [-30, 30] m. Road user 1, a motor vehicle of half-length 2 m, half-width 1 m,
  is observed at 1 s spacing for 11 observations (t = 0 … 10 s). It approaches heading east at
  (-10, 0) and (-5, 0), outside r (its footprint ends at x = -8 and -3), and its footprint first
  overlaps r at t = 2 s, at (0, 0): the entry. From t = 3 s to t = 8 s its yaw rate is 15 deg/s
  (left, `holds` and `blind`) or -15 deg/s (right, `fails`), its heading stepping by 15° per
  observation (rational approximations of the unit vectors at 15°, 30°, …) from east to north
  (or south); before and after, its yaw rate is 0 and its heading unchanged. Whether the rate at
  an observation is held over the interval before or after it, the change integrated by t = 9 s
  is the six samples of t = 3 … 8 s: ±90°. Its positions stay within r after the entry.

  The instance: min_turn_angle 45°, max_step 2 s (every interval is 1 s).
  Window: t = 9 … 10 s, after the turn, where the change since the entry is +90° (`holds`: true),
  -90° (`fails`: false), or unknown for the masked yaw rate (`blind`).
-/
import TrafficSpec.Concepts.motion.turned_left_since_entering
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.turned_left_since_entering

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: x ↦ 1
-- Formals ↦ regions: r ↦ 100 (the intersection, in every scene)

/-- The instance every scenario speaks about. -/
def inst : Concept.Instance :=
  { name := "drv.motion.turned_left_since_entering@w"
    concept := "drv.motion.turned_left_since_entering"
    literals := []
    nats := []
    params := [("min_turn_angle", .lit (Units.degrees 45) .degree), ("max_step", .lit (Units.seconds 2) .second)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- The intersection r. -/
def intersection : Structure := Build.rect 100 .intersection (m 0) (m (-30)) (m 40) (m 30)

/-- Heading at observation k for a left turn (y ↦ -y for a right turn): east until t = 2 s,
    15° more per observation from t = 3 s to t = 8 s, north from t = 8 s on. -/
def headingL (k : Nat) : Vec :=
  match k with
  | 0 | 1 | 2 => Build.east
  | 3 => (cm 97, cm 26)
  | 4 => (cm 87, cm 50)
  | 5 => (cm 71, cm 71)
  | 6 => (cm 50, cm 87)
  | 7 => (cm 26, cm 97)
  | _ => Build.north

/-- Position at observation k for a left turn (y ↦ -y for a right turn). -/
def positionL (k : Nat) : Vec :=
  match k with
  | 0 => (m (-10), m 0)
  | 1 => (m (-5), m 0)
  | 2 => (m 0, m 0)
  | 3 => (m 5, m 1)
  | 4 => (m 9, m 3)
  | 5 => (m 12, m 6)
  | 6 => (m 14, m 10)
  | 7 => (m 15, m 14)
  | 8 => (m 15, m 18)
  | 9 => (m 15, m 22)
  | _ => (m 15, m 26)

/-- Yaw rate magnitude at observation k: 15 deg/s from t = 3 s to t = 8 s, else 0. -/
def yawMag (k : Nat) : Q := if 3 ≤ k && k ≤ 8 then Units.degrees 15 else Units.degrees 0

def mirror (v : Vec) : Vec := (v.1, Q.neg v.2)

/-- Road user 1 at observation k, turning left (`left = true`) or right. -/
def x1 (left : Bool) (k : Nat) : RoadUser :=
  let pos := if left then positionL k else mirror (positionL k)
  let hdg := if left then headingL k else mirror (headingL k)
  let ω := if left then yawMag k else Q.neg (yawMag k)
  Build.withKin (Build.user 1 [.motorVehicle] pos hdg (Units.metresPerSecond 5) (m 2, m 1, m 1))
    fun kin => { kin with yawRate := some ω }

def turnTrace (left : Bool) : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [x1 left k] [intersection] []

/-- `holds` (compliant): x enters intersection r and yaws left at 15 deg/s for 6 s: heading change 90 deg exceeds min_turn_angle 45 deg. -/
def holdsTrace : Trace := turnTrace true

/-- `fails` (violated): x enters r and yaws right at 15 deg/s for 6 s: heading change -90 deg. -/
def failsTrace : Trace := turnTrace false

/-- `blind` (unknown): x enters r but its yaw rate is not observed after the entry (the left turn,
    kin.yaw_rate masked by the manifest). -/
def blindTrace : Trace := turnTrace true

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    regions := [("r", 100)]
    expected := expected
    window := some (9000, 10000) }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"] ]

end TrafficSpecWitness.Concepts.motion.turned_left_since_entering
