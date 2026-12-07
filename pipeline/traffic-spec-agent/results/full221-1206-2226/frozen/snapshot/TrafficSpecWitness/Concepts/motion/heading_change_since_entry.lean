/-
  Witnesses for drv.motion.heading_change_since_entry.

  Geometry: intersection 100 is the rectangle x ∈ [0, 20], y ∈ [-10, 10]. Bicycle 1 (half-length
  1 m, half-width 30 cm, half-height 1 m) rides at 5 m/s; its occupancy is derived from its
  footprint by `Build.scene`. Seven observations at t = 0, 1000, …, 6000 ms (1 s apart).

  The instance: step = 1000 ms (every interval of the traces is exactly 1 s, so none is longer);
  the expected interval is [80, 100] deg, a band around a left quarter turn.

  - holds: east at (-10, 0) (outside), east at (2, 0) (footprint [1, 3]: inside, the entry at
    t = 1000), north-east at (7, 2), north at (10, 5), north at (10, 9) (footprint y ∈ [8, 10],
    still overlapping), then north at (10, 15) and (10, 20), outside. Yaw rate 0 deg/s at k = 0, 1,
    45 deg/s at k = 2, 3 (the rate at a scene turns the heading over the interval before it), 0 at
    k = 4, 5, 6. The change since the entry is 45 · 2 = 90 deg from t = 3000 on; judged over
    [4000, 6000], after the bicycle has left r: 90 ∈ [80, 100].
  - fails: straight east along y = 0 at x = -10, 2, 8, 14, 19, 26, 32 (entry at t = 1000, leaves
    after t = 4000), yaw rate 0 throughout: the change is 0 over [4000, 6000], outside the band.
  - blind: the holds passage with `kin.yaw_rate` masked: the yaw rates of the turn are unreported,
    so the change since the entry is unknown over [4000, 6000].
-/
import TrafficSpec.Concepts.motion.heading_change_since_entry
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.heading_change_since_entry

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: u ↦ 1
-- Formals ↦ regions: r ↦ 100  (the intersection, a structure of every trace)

/-- The instance every scenario speaks about: step = 1000 ms; the value expected in [80, 100] deg. -/
def inst : Concept.Instance :=
  { name := "drv.motion.heading_change_since_entry@w"
    concept := "drv.motion.heading_change_since_entry"
    literals := []
    nats := []
    params := [("step", .lit (Units.milliseconds 1000) .second)]
    bounds := some (.lit (Units.degrees 80) .degree, .lit (Units.degrees 100) .degree)
  }

def instances : List Concept.Instance := [inst]

/-- The intersection the bicycle passes through. -/
def intersection : Structure := Build.rect 100 .intersection (m 0) (m (-10)) (m 20) (m 10)

/-- Bicycle 1 at `(x, y)` with heading `h` and yaw rate `yaw` deg/s. -/
def bike (x y : Int) (h : Vec) (yaw : Int) : RoadUser :=
  Build.withKin
    (Build.user 1 [.bicycle] (m x, m y) h (Units.metresPerSecond 5) (m 1, cm 30, m 1))
    (fun k => { k with yawRate := some (Units.degrees yaw) })

/-- The north-east heading, 45° left of east (equal components, so exactly 45°). -/
def northEast : Vec := (Q.mk' 7071 10000, Q.mk' 7071 10000)

/-- The left quarter turn through the intersection: the yaw rate at a scene turns the heading over
    the interval before it (45° at t = 2000, 45° more at t = 3000). -/
def turning : Nat → RoadUser
  | 0 => bike (-10) 0 Build.east 0
  | 1 => bike 2 0 Build.east 0
  | 2 => bike 7 2 northEast 45
  | 3 => bike 10 5 Build.north 45
  | 4 => bike 10 9 Build.north 0
  | 5 => bike 10 15 Build.north 0
  | _ => bike 10 20 Build.north 0

/-- The straight passage through the intersection. -/
def straight : Nat → RoadUser
  | 0 => bike (-10) 0 Build.east 0
  | 1 => bike 2 0 Build.east 0
  | 2 => bike 8 0 Build.east 0
  | 3 => bike 14 0 Build.east 0
  | 4 => bike 19 0 Build.east 0
  | 5 => bike 26 0 Build.east 0
  | _ => bike 32 0 Build.east 0

/-- `holds` (compliant): Bicycle u enters intersection r and makes a quarter turn to the left before leaving it; the value lies in a band around a left quarter turn. -/
def holdsTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [turning k] [intersection] []

/-- `fails` (violated): Bicycle u passes straight through r; the value lies near zero, outside that band. -/
def failsTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [straight k] [intersection] []

/-- `blind` (unknown): Bicycle u turns through r; its yaw rate is missing for part of the passage. -/
def blindTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [turning k] [intersection] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("u", 1)]
    regions := [("r", 100)]
    expected := expected
    window := window }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant [] (some (4000, 6000))
  , witness "fails" failsTrace .violated [] (some (4000, 6000))
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"] (some (4000, 6000)) ]

end TrafficSpecWitness.Concepts.motion.heading_change_since_entry
