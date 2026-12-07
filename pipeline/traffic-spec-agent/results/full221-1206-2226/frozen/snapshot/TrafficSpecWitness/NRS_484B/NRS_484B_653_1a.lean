/-
  Witnesses for NRS_484B_653_1a.

  Geometry (the witness's own figures, none of them in the rule): a highway region 10, the
  rectangle x ∈ [-50, 150], y ∈ [-10, 10] m. The car (track 1, a motor vehicle, half-length 2 m,
  half-width 1 m) drives east along y = 0 at 10 m/s, observed at t = 0 s and t = 1 s (x = 0, 10).
  The pedestrian (track 2) walks north at 2 m/s along x = 20 from y = -4: under constant velocities
  the centres meet 2 s (then 1 s) ahead, at a closest-approach distance of 0 m, well within the
  3 s horizon and below the 2.5 m clearance. The car does not brake (0 m/s²) in `forbid`; in
  `permit` it brakes at -4 m/s² (10 → 6 m/s); in `blind` its acceleration is not observed. In
  `idle` the car stands (0 m/s). `branch_1` has no highway and the premises assumption declared
  false; `branch_2` no highway but the premises declared open to the public. `branch_3`: a second
  car (track 3) drives alongside at the same velocity, its side touching the car's (no approach,
  contact only). `branch_4`: a debris obstruction (region 20, x ∈ [1, 3], y ∈ [-0.5, 0.5]) under the
  car's front at t = 0. `branch_5`: a fire hydrant (region 30, x ∈ [1.5, 2], y ∈ [0.8, 1.3]) touched
  by the car's front corner at t = 0.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_653_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_653_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmId : AsmId := "asm.on_premises_open_to_public"

/-- The car: track 1, heading east along y = 0. -/
def car (x : Q) (speed : Q) (accel : Option Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (x, m 0) Build.east speed (m 2, m 1, cm 75))
    (fun k => { k with accelLongitudinal := accel })

/-- The pedestrian: track 2, walking north along x = 20. -/
def ped (y : Q) : RoadUser :=
  Build.user 2 [.pedestrian] (m 20, y) Build.north (Units.metresPerSecond 2) (cm 30, cm 30, cm 90)

def highway : Structure := Build.rect 10 .highway (m (-50)) (m (-10)) (m 150) (m 10)

/-- The approach of `forbid` at instant k (0 or 1). -/
def carDriving (k : Nat) (accel : Option Q) : RoadUser :=
  car (m (10 * (k : Int))) (Units.metresPerSecond 10) accel

def pedCrossing (k : Nat) : RoadUser := ped (m (-4 + 2 * (k : Int)))

/-- `forbid` (violated): A car drives along a highway toward a pedestrian crossing ahead of it; their closest approach lies within the conflict horizon below the clearance, and the car does not brake. -/
def forbidTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ carDriving k (some (Units.metresPerSecondSq 0)), pedCrossing k ]
      [ highway ]
      [ ]

/-- `permit` (compliant): The same approach, but the car brakes hard as the conflict arises. -/
def permitTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ (if k = 0 then car (m 0) (Units.metresPerSecond 10) (some (Units.metresPerSecondSq (-4)))
         else car (m 8) (Units.metresPerSecond 6) (some (Units.metresPerSecondSq (-4)))),
        pedCrossing k ]
      [ highway ]
      [ ]

/-- `idle` (not_applicable): A car stands at rest on the highway while a pedestrian walks past it. -/
def idleTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 0) (Units.metresPerSecond 0) (some (Units.metresPerSecondSq 0)),
        Build.user 2 [.pedestrian] (m 5, m (-4 + 2 * (k : Int))) Build.north (Units.metresPerSecond 2)
          (cm 30, cm 30, cm 90) ]
      [ highway ]
      [ ]

/-- `blind` (unknown): As in forbid, but the car's longitudinal acceleration is not observed. -/
def blindTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ carDriving k none, pedCrossing k ]
      [ highway ]
      [ ]

/-- `branch_1` (not_applicable): As in forbid, but the car drives in a private yard that is no highway and the trace declares no premises assumption. -/
def branch_1Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ carDriving k (some (Units.metresPerSecondSq 0)), pedCrossing k ]
      [ ]
      [ ]
      (assumptions := [(asmId, false)])

/-- `branch_2` (violated): As in forbid, off any highway, on premises declared open to the public. -/
def branch_2Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ carDriving k (some (Units.metresPerSecondSq 0)), pedCrossing k ]
      [ ]
      [ ]
      (assumptions := [(asmId, true)])

/-- `branch_3` (violated): A second car drives alongside at the same velocity, its side touching the car's; no braking. -/
def branch_3Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ carDriving k (some (Units.metresPerSecondSq 0)),
        Build.user 3 [.motorVehicle] (m (10 * (k : Int)), m 2) Build.east (Units.metresPerSecond 10)
          (m 2, m 1, cm 75) ]
      [ highway ]
      [ ]

def debris : Structure :=
  { Build.rect 20 .obstruction (m 1) (cm (-50)) (m 3) (cm 50) with obstructionKind := some .debris }

/-- `branch_4` (violated): The car drives over debris lying on the highway without braking. -/
def branch_4Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ carDriving k (some (Units.metresPerSecondSq 0)) ]
      [ highway, debris ]
      [ ]

def hydrant : Structure := Build.rect 30 .fireHydrant (cm 150) (cm 80) (m 2) (cm 130)

/-- `branch_5` (violated): The car's front corner strikes a fire hydrant without braking. -/
def branch_5Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ carDriving k (some (Units.metresPerSecondSq 0)) ]
      [ highway, hydrant ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_653_1a"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated ]

end TrafficSpecWitness.NRS_484B_653_1a
