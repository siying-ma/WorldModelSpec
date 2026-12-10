/-
  Witnesses for LVMC_11_52_110.

  Geometry: a highway (region 10) x ∈ [−50, 50], y ∈ [−8, 8] m, running east–west; two road edges
  (curb lines) lying on it: region 11, the south (right-hand) curb, y ∈ [−6, −5.9]; region 12, the
  north (left-hand) curb, y ∈ [5.9, 6]. The car (track 1, motor_vehicle) heads east, at rest
  (speed 0), doors closed, half-extents 2.25 × 0.9 × 0.75 m, its reference point at (0, −4.5)
  beside the south curb (outline 0.5 m from it, lateral offset −1.4 m: right), or at (0, 4.5)
  beside the north curb (offset +1.4 m: left). Three instants one second apart, the city-limits
  assumption declared true. Level road: grade 0; "on a grade": 0.06 (reading 0.01). Wheels turned:
  ±10° (reading 2°), straight 0°.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_110
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_110

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 10 .highway (m (-50)) (m (-8)) (m 50) (m 8)
def southCurb : Structure :=
  { Build.rect 11 .roadEdge (m (-50)) (cm (-600)) (m 50) (cm (-590)) with ways := some [10] }
def northCurb : Structure :=
  { Build.rect 12 .roadEdge (m (-50)) (cm 590) (m 50) (cm 600) with ways := some [10] }

/-- The car standing at the south curb (or the north one, `north := true`). -/
def car (occupants : Nat) (engine : Bool) (brake : Option Bool) (grade : Q) (steer : Q)
    (north : Bool := false) : RoadUser :=
  let y := if north then cm 450 else cm (-450)
  let u := Build.user 1 [.motorVehicle] (m 0, y) Build.east Q.zero (cm 225, cm 90, cm 75)
  { u with
    occupants := some occupants
    roadGrade := some grade
    kin := { u.kin with engineRunning := some engine, parkingBrake := brake,
                        steerAngle := some steer }
    sig := { u.sig with doorsOpen := some [] } }

def sceneTrace (u : RoadUser) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [u] [highway, southCurb, northCurb] []
      (assumptions := [("asm.within_city_limits", true)])

def level : Q := Q.zero
def slope : Q := Units.ratio 6 100

/-- `forbid` (violated): an unoccupied car stands at the curb on a level street in the city with its engine running and parking brake set. -/
def forbidTrace : Trace := sceneTrace (car 0 true (some true) level Q.zero)

/-- `permit` (compliant): as forbid, engine off and parking brake set. -/
def permitTrace : Trace := sceneTrace (car 0 false (some true) level Q.zero)

/-- `idle` (not_applicable): as forbid, the driver sits in the car (occupant count one). -/
def idleTrace : Trace := sceneTrace (car 1 true (some true) level Q.zero)

/-- `blind` (unknown): unoccupied car standing, engine off, parking brake state not observed. -/
def blindTrace : Trace := sceneTrace (car 0 false none level Q.zero)

/-- `branch_1` (violated): unoccupied car standing on a grade of 0.06, engine off, brake set, wheels straight. -/
def branch_1Trace : Trace := sceneTrace (car 0 false (some true) slope Q.zero)

/-- `branch_2` (compliant): as branch_1, wheels turned 10° right, toward the south curb. -/
def branch_2Trace : Trace := sceneTrace (car 0 false (some true) slope (Units.degrees (-10)))

/-- `branch_3` (compliant): at the north curb on a grade of 0.06, wheels turned 10° left, toward it. -/
def branch_3Trace : Trace :=
  sceneTrace (car 0 false (some true) slope (Units.degrees 10) (north := true))

/-- `branch_4` (violated): at the south curb on a grade of 0.06, wheels turned 10° left, away from it. -/
def branch_4Trace : Trace := sceneTrace (car 0 false (some true) slope (Units.degrees 10))

/-- `branch_5` (violated): level street, engine off, parking brake not set. -/
def branch_5Trace : Trace := sceneTrace (car 0 false (some false) level Q.zero)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_110"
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
  , witness "blind" blindTrace (.unknown []) ["kin.parking_brake"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated ]

end TrafficSpecWitness.LVMC_11_52_110
