/-
  Witnesses for LVMC_11_16_090_A_o1.

  Geometry (the witnesses' own figures, none in the rule): a highway region `10`, the rectangle
  x ∈ [-50, 200] m, y ∈ [-10, 10] m. The subject car (track 1) drives east along y = -2 m, a
  second car (track 2) beside it along y = +2 m; both are 4.5 m × 1.8 m (half-extents 2.25, 0.9,
  0.75 m). Three instants one second apart; each car starts from rest at x = 0 and, accelerating
  at a constant `a`, stands at x = a·k²/2 with speed a·k at instant k, so equal accelerations keep
  the two bodies side by side (full longitudinal overlap) throughout.

  Accelerations against the reading (hard 3.0, exhibition 4.5 m/s²):
    forbid   both 4 m/s²: at or above the hard threshold, below the exhibition one, so only the
             speed-contest limb decides;
    permit   both 1 m/s²;
    idle     subject alone at 6 m/s² off the highway (the highway region lies at y ∈ [50, 70]);
    blind    the forbid scene with kin.accel_longitudinal masked;
    branch_1 subject alone at 6 m/s² (exhibition limb);
    branch_2 subject alone at 1 m/s².
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_16_090_A_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_16_090_A_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A passenger car on lateral line `y`, eastbound, at instant `k` of a launch from rest at x = 0
    with constant longitudinal acceleration `a`. -/
def car (track : TrackId) (y : Q) (a : Q) (k : Nat) : RoadUser :=
  let kk : Q := Q.ofInt (Int.ofNat (k * k))
  let x : Q := Q.mul (Q.half a) kk
  let v : Q := Q.mul a (Q.ofInt (Int.ofNat k))
  Build.withKin
    (Build.user track [.motorVehicle] (x, y) Build.east v (cm 225, cm 90, cm 75))
    (fun kin => { kin with accelLongitudinal := some a })

/-- The highway the scenes drive on. -/
def highway : Structure := Build.rect 10 .highway (m (-50)) (m (-10)) (m 200) (m 10)

/-- `forbid` (violated): On a highway the subject car and another car stand side by side at a light, headings aligned, and when the light changes both accelerate at or above the hard-acceleration threshold while still overlapping longitudinally. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-2)) (Units.metresPerSecondSq 4) k
      , car 2 (m 2) (Units.metresPerSecondSq 4) k ]
      [ highway ]
      [ ]

/-- `permit` (compliant): On a highway the subject car pulls away from a light beside another car, both accelerating gently, below the hard-acceleration threshold. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-2)) (Units.metresPerSecondSq 1) k
      , car 2 (m 2) (Units.metresPerSecondSq 1) k ]
      [ highway ]
      [ ]

/-- `idle` (not_applicable): The subject car launches hard in a private parking lot whose region is no highway; its footprint overlaps no highway region. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-2)) (Units.metresPerSecondSq 6) k ]
      [ Build.rect 11 .highway (m (-50)) (m 50) (m 200) (m 70) ]
      [ ]

/-- `blind` (unknown): On a highway the subject car travels side by side with another car, but the source reports no longitudinal acceleration for either. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-2)) (Units.metresPerSecondSq 4) k
      , car 2 (m 2) (Units.metresPerSecondSq 4) k ]
      [ highway ]
      [ ]

/-- `branch_1` (violated): Alone on a highway, the subject car launches from rest with a longitudinal acceleration at or above the exhibition threshold. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-2)) (Units.metresPerSecondSq 6) k ]
      [ highway ]
      [ ]

/-- `branch_2` (compliant): Alone on a highway, with no other road user in the scene, the subject car accelerates gently: the duty is decided for the subject alone. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-2)) (Units.metresPerSecondSq 1) k ]
      [ highway ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_16_090_A_o1"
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

end TrafficSpecWitness.LVMC_11_16_090_A_o1
