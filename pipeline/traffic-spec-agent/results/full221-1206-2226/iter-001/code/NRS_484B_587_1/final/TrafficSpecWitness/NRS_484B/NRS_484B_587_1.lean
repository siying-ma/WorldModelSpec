/-
  Witnesses for NRS_484B_587_1.

  Geometry (metres, +x east, +y north), three observations 1 s apart:
  - region 10: the controlled-access region h, x -100..200, y 0..30;
  - region 11: an entrance ramp lane, x 0..20, y -20..2 (overlapping h's south edge by 2 m),
    governed by regulatory sign 1 of code `entrance`;
  - region 13: an exit ramp lane, x 100..120, y -20..2, governed by regulatory sign 2 of code
    `exit` (built in the scenes that leave h);
  - region 12: a frontage road (roadway), x 50..70, y -60..-1, which touches no ramp lane.
  The car (track 1, motor vehicle, half-extent 2 m × 1 m) drives north (entering) or south
  (leaving) at 10 m/s along x = 10 (entrance ramp), x = 60 (frontage road) or x = 110 (exit ramp),
  at y = -10, 0, 10 (or 10, 0, -10): at y = 0 its footprint (y -2..2) overlaps h and the lane it
  comes from or goes to, at y = ±10 only the one or the other.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_587_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_587_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 10 .controlledAccess (m (-100)) (m 0) (m 200) (m 30)
def entranceRamp : Structure := Build.rect 11 .rampLane (m 0) (m (-20)) (m 20) (m 2)
def frontage : Structure := Build.rect 12 .roadway (m 50) (m (-60)) (m 70) (m (-1))
def exitRamp : Structure := Build.rect 13 .rampLane (m 100) (m (-20)) (m 120) (m 2)

def entranceSign : Device := { Build.sign 1 .regulatorySign [11] with code := some .entrance, conditions := some {} }
def exitSign : Device := { Build.sign 2 .regulatorySign [13] with code := some .exit, conditions := some {} }

def car (x y : Int) (heading : Vec) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m y) heading (Units.metresPerSecond 10) (m 2, m 1, m 1)

/-- y of the car at observation k, driving north from -10 to 10. -/
def yNorth (k : Nat) : Int := -10 + 10 * (k : Int)
/-- y of the car at observation k, driving south from 10 to -10. -/
def ySouth (k : Nat) : Int := 10 - 10 * (k : Int)

def sceneAt (t : Timestamp) (u : RoadUser) : Scene :=
  Build.scene t (some 1) [u] [highway, entranceRamp, frontage, exitRamp] [entranceSign, exitSign]

/-- `forbid` (violated): A car on a frontage road crosses directly onto the controlled-access region h through a gap in the fence: at its entry it overlaps no ramp lane; elsewhere an entrance sign governs a ramp lane. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneAt t (car 60 (yNorth k) Build.north)

/-- `permit` (compliant): A car enters h through a ramp lane governed by a regulatory sign of code entrance: at its entry observation it overlaps that ramp lane. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneAt t (car 10 (yNorth k) Build.north)

/-- `idle` (not_applicable): A car travels on a surface street and never enters or leaves a controlled-access region. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneAt t (car 60 (-50 + 10 * (k : Int)) Build.north)

/-- `blind` (unknown): Entrance signs govern a ramp lane; the car's occupancy of h is unobserved, so whether it enters h, and where, is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneAt t (car 60 (yNorth k) Build.north)

/-- `branch_1` (compliant): the car leaves h by the exit ramp lane governed by an exit sign: at
    the observation before it left it overlapped h and that lane. -/
def branch1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneAt t (car 110 (ySouth k) Build.south)

/-- `branch_2` (violated): the car leaves h directly onto the frontage road: at the observation
    before it left it overlapped no exit lane, though an exit sign governs one elsewhere. -/
def branch2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sceneAt t (car 60 (ySouth k) Build.south)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_587_1"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch1Trace .compliant
  , witness "branch_2" branch2Trace .violated ]

end TrafficSpecWitness.NRS_484B_587_1
