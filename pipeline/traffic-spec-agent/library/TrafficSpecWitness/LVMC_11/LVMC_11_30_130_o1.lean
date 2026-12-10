/-
  Witnesses for LVMC_11_30_130_o1.

  Geometry (the witness's own figures, none of them in the rule): one roadway, the rectangle
  x ∈ [−50, 100] m, y ∈ [−6, 6] m (region 10). The vehicle s (track 1, a motor vehicle,
  half-extent 2.25 × 0.9 × 0.75 m) drives east along y = 0. The pedestrian (track 2,
  half-extent 0.3 × 0.3 × 0.9 m) is on the roadway.

  - forbid: three scenes 0.5 s apart; s at x = 0, 5, 10 m at 10 m/s, acceleration 0; the pedestrian
    walks north at 1 m/s at x = 15 m from y = −2 m. Under constant velocities the centres come to
    about 0.5 m of each other about 1.5 s ahead (horizon 3 s, clearance 3 m): a conflict, and s
    neither at rest nor braking. No contact (s's front reaches 12.25 m at most).
  - permit: as forbid, s brakes at 4 m/s²: x = 0, 4.5, 8 m, speed 10, 8, 6 m/s.
  - idle: s alone on the roadway: no pedestrian.
  - blind: the forbid trace with kin.accel_longitudinal masked.
  - branch_1: three scenes 0.1 s apart; s braking at 4 m/s² from 2 m/s (x = 0, 0.18, 0.32 m); a
    pedestrian stands at (−1, 1) m, overlapping s's left side (s reaches y = 0.9, the pedestrian
    from y = 0.7): contact. The pedestrian is behind s's centre, so the centres do not approach:
    the rule applies through the contact alone, and the contact violates it.
  - branch_2: s at rest at the origin (speed 0, acceleration 0); a pedestrian walks north at 1 m/s
    at x = 2.8 m from y = −2.5 m (scenes 0.5 s apart): the centres approach to 2.8 m within 2.5 s,
    a conflict; s being at rest complies. No contact (s's front at 2.25 m, the pedestrian from 2.5 m).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_130_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_130_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

def roadway : Structure := Build.rect 10 .roadway (m (-50)) (m (-6)) (m 100) (m 6)

def withAccel (u : RoadUser) (a : Q) : RoadUser :=
  Build.withKin u fun kn => { kn with accelLongitudinal := some a }

/-- The vehicle at x along y = 0, heading east. -/
def car (x : Q) (v : Q) (a : Q) : RoadUser :=
  withAccel (Build.user 1 [.motorVehicle] (x, Q.zero) Build.east v carExtent) a

/-- The crossing pedestrian of forbid/permit/blind at scene k (0.5 s apart): x = 15 m, walking north at 1 m/s. -/
def crossingPed (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (m 15, cm (-200 + 50 * (k : Int))) Build.north (Units.metresPerSecond 1) pedExtent

/-- `forbid` (violated): a pedestrian walks across the roadway 15 m ahead of s; s approaches at 10 m/s with zero acceleration, closest approach within the horizon below the clearance. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (m (5 * (k : Int))) (Units.metresPerSecond 10) (Units.metresPerSecondSq 0)
      , crossingPed k ]
      [ roadway ]
      [ ]

/-- `permit` (compliant): as forbid, s brakes at 4 m/s^2. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (cm (500 * (k : Int) - 50 * (k : Int) * (k : Int)))
            (Units.metresPerSecond (10 - 2 * (k : Int))) (Units.metresPerSecondSq (-4))
      , crossingPed k ]
      [ roadway ]
      [ ]

/-- `idle` (not_applicable): s drives with no pedestrian in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (m (5 * (k : Int))) (Units.metresPerSecond 10) (Units.metresPerSecondSq 0) ]
      [ roadway ]
      [ ]

/-- `blind` (unknown): as forbid, s's longitudinal acceleration is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): s's body touches a pedestrian standing on the roadway while s is braking. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1)
      [ car (cm (20 * (k : Int) - 2 * (k : Int) * (k : Int)))
            (cm (200 - 40 * (k : Int))) (Units.metresPerSecondSq (-4))
      , Build.user 2 [.pedestrian] (m (-1), m 1) Build.east (Units.metresPerSecond 0) pedExtent ]
      [ roadway ]
      [ ]

/-- `branch_2` (compliant): s at rest; a pedestrian walks across just ahead of it (conflict), and
    being at rest is the care shown. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car Q.zero (Units.metresPerSecond 0) (Units.metresPerSecondSq 0)
      , Build.user 2 [.pedestrian] (cm 280, cm (-250 + 50 * (k : Int))) Build.north
          (Units.metresPerSecond 1) pedExtent ]
      [ roadway ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_130_o1"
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
  , witness "blind" blindTrace (.unknown []) ["kin.accel_longitudinal"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant ]

end TrafficSpecWitness.LVMC_11_30_130_o1
