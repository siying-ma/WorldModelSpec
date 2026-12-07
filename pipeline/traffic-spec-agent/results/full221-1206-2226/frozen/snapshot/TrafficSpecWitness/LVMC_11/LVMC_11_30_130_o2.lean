/-
  Witnesses for LVMC_11_30_130_o2.

  Geometry (the witness's own figures; none appears in the rule): a roadway (region 10) from x = -50 m to
  x = 200 m, y = -5 m to y = 5 m. Four observations, 1 s apart (t = 0, 1, 2, 3 s).
  The subject (track 1) drives east along y = 0 at 10 m/s, at x = 10·k m at observation k; half
  extents 2.4 × 0.9 × 0.75 m. Pedestrian (track 2) crosses north at 1 m/s at x = 22 m, at
  y = -2 + k m (on the roadway throughout); half extents 0.3 × 0.3 × 0.9 m.
  Relative motion: the centres' closest approach lies ≈ 2.2 s, 1.2 s and 0.2 s ahead at k = 0, 1, 2
  (inside a 3 s horizon) with a closest centre distance of 2/√101 ≈ 0.2 m (well below a 3 m
  clearance); at k = 3 the pedestrian is behind the subject's centre and they no longer approach.
  So the conflict holds at k = 0, 1, 2 and not at k = 3; the subject moves at 10 m/s, far above a
  0.1 m/s standstill tolerance.
  - forbid: horn silent throughout.
  - permit: horn sounds at k = 0 only (as the conflict begins); at k = 1, 2 it sounded 1 s, 2 s
    before, inside the 3 s window.
  - idle: the subject is a bicycle.
  - blind: forbid's scene with sig.horn masked.
  - branch_1: the subject alone, horn silent.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_130_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_130_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def roadway : Structure := Build.rect 10 .roadway (m (-50)) (m (-5)) (m 200) (m 5)

def subjectAt (classes : List RoadUserClass) (k : Nat) (horn : Bool) : RoadUser :=
  Build.withSignals
    (Build.user 1 classes (m (10 * (k : Int)), m 0) Build.east (Units.metresPerSecond 10)
      (cm 240, cm 90, cm 75))
    (fun g => { g with horn := some horn })

def pedestrianAt (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (m 22, m (-2 + (k : Int))) Build.north (Units.metresPerSecond 1)
    (cm 30, cm 30, cm 90)

/-- `forbid` (violated): Vehicle s moves along a roadway toward pedestrian p crossing it; prim.closest_approach_within holds with the distance below the clearance; sig.horn is silent at every observation of the conflict and of the horizon before it. -/
def forbidTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt [.motorVehicle] k false, pedestrianAt k ]
      [ roadway ]
      [ ]

/-- `permit` (compliant): Same scene; sig.horn sounds as the conflict begins. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt [.motorVehicle] k (k == 0), pedestrianAt k ]
      [ roadway ]
      [ ]

/-- `idle` (not_applicable): The subject is a bicycle (ru.bicycle, outside DEF-NRS-484A-320::vehicle) in the same conflict with a pedestrian. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt [.bicycle] k false, pedestrianAt k ]
      [ roadway ]
      [ ]

/-- `blind` (unknown): Vehicle s is in conflict with pedestrian p on the roadway; the horn state is unobserved. -/
def blindTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt [.motorVehicle] k false, pedestrianAt k ]
      [ roadway ]
      [ ]

/-- `branch_1` (compliant): No pedestrian is in the scene; vehicle s drives along the roadway without sounding its horn: the duty binds s alone and is met. -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt [.motorVehicle] k false ]
      [ roadway ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_130_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 3000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["sig.horn"]
  , witness "branch_1" branch_1Trace .compliant ]

end TrafficSpecWitness.LVMC_11_30_130_o2
