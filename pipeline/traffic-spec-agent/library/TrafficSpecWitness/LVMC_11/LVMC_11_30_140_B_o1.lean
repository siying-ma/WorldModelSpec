/-
  Witnesses for LVMC_11_30_140_B_o1.

  Open ground, no structures needed. Instants every 1 s, 12 observations (t = 0 … 11 s).
  Subject track 1, the other person track 2.

  Vehicle scenes (forbid, permit, idle, blind): vehicle 1 (half-extent 2.5 × 1 m) eastbound along
  y = 0 at 10 m/s from x = −40 m; person 2 (half-extent 0.3 m) crossing north at 1 m/s along
  x = 10 m from y = −4 m. At k = 2 the closest approach is 2.99 s ahead (inside the 3 s horizon)
  at a centre distance ≈ 1.0 m (below the 3 m clearance): the approach rises there; at k ≤ 1 the
  closest approach lies ≥ 3.99 s ahead. In `forbid` the vehicle keeps 10 m/s to the end (and
  touches person 2 at k = 5); in `permit` it brakes, 6 m/s at k = 3, 3 m/s at k = 4, at rest from
  k = 5 (x = −5 m), 3 s after the rise, inside the 4.5 s window.

  Pedestrian scenes (branch_1, branch_2): subject 1 walks east at 1.5 m/s from x = −6 m along
  y = 0; person 2 walks north at 1 m/s along x = 0 from y = −5 m. The approach rises at k = 2
  (closest approach 2.31 s ahead at ≈ 0.83 m); the subject keeps walking to the end.

  branch_3: vehicle 1 at rest at the origin; blind person 2 walks north along x = 2.6 m from
  y = −4 m and stops at y = −1 m (k = 3), touching the front bumper (x = 2.5 m).

  branch_4: vehicle 1 at rest at the origin until k = 4; blind person 2 walks west at 2 m/s along
  y = 2 m from x = 12 m. At k = 5 the vehicle moves off east at 2 m/s while person 2 is abreast
  (x = 2 m): only then, moving, does it approach (closest approach 0.5 s ahead at 2 m). It keeps
  moving to the end: violated. While it stands, the centres would close within the horizon, but
  a standing subject does not approach.

  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_140_B_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_140_B_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

def carExtent : Q × Q × Q := (cm 250, m 1, m 1)
def walkerExtent : Q × Q × Q := (cm 30, cm 30, m 1)

def vehicleClasses : List RoadUserClass := [.motorVehicle]
def sightedClasses : List RoadUserClass := [.pedestrian]
def blindClasses : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

-- Binders ↦ tracks: s ↦ 1

/-- Person 2 crossing north along x = 10 m at 1 m/s. -/
def crosser (classes : List RoadUserClass) (k : Nat) : RoadUser :=
  Build.user 2 classes (m 10, m (-4 + (k : Int))) Build.north (Units.metresPerSecond 1) walkerExtent

/-- Vehicle 1 eastbound at a steady 10 m/s. -/
def steadyCar (k : Nat) : RoadUser :=
  Build.user 1 vehicleClasses (m (-40 + 10 * (k : Int)), m 0) Build.east (Units.metresPerSecond 10) carExtent

/-- Vehicle 1 braking to rest after the approach rises at k = 2. -/
def brakingCar (k : Nat) : RoadUser :=
  let (x, v) : Int × Int :=
    if k ≤ 2 then (-40 + 10 * (k : Int), 10)
    else if k = 3 then (-12, 6)
    else if k = 4 then (-7, 3)
    else (-5, 0)
  Build.user 1 vehicleClasses (m x, m 0) Build.east (Units.metresPerSecond v) carExtent

/-- `forbid` (violated): Vehicle s moves toward blind pedestrian p (ru.pedestrian_with_white_cane_or_guide_animal) crossing its path; the approach below the clearance within the horizon rises; s keeps moving and is not at rest at any observation of the stopping window. -/
def forbidTrace : Trace :=
  Build.trace 12 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [steadyCar k, crosser blindClasses k] [] []

/-- `permit` (compliant): Same scene; s brakes and is at rest within the stopping window after the approach rises. -/
def permitTrace : Trace :=
  Build.trace 12 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [brakingCar k, crosser blindClasses k] [] []

/-- `idle` (not_applicable): Vehicle s approaches an ordinary pedestrian (not of the blind class) crossing its path; no blind pedestrian is in the scene. -/
def idleTrace : Trace :=
  Build.trace 12 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [steadyCar k, crosser sightedClasses k] [] []

/-- `blind` (unknown): Vehicle s approaches a crossing pedestrian p and does not stop; whether p is of the blind class is unobserved. -/
def blindTrace : Trace :=
  Build.trace 12 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [steadyCar k, crosser blindClasses k] [] []

/-- Subject 1, a pedestrian, walking east at 1.5 m/s. -/
def walkingSubject (classes : List RoadUserClass) (k : Nat) : RoadUser :=
  Build.user 1 classes (Q.add (m (-6)) (Q.mul (Units.ratio 3 2) (Q.ofInt k)), m 0) Build.east
    (Units.ratio 3 2) walkerExtent

/-- Blind person 2 walking north along x = 0 at 1 m/s. -/
def blindWalker (k : Nat) : RoadUser :=
  Build.user 2 blindClasses (m 0, m (-5 + (k : Int))) Build.north (Units.metresPerSecond 1) walkerExtent

/-- `branch_1` (violated): The subject is a sighted pedestrian walking into the path of a blind pedestrian p; the approach rises and the subject keeps walking past the stopping window. -/
def branch_1Trace : Trace :=
  Build.trace 12 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [walkingSubject sightedClasses k, blindWalker k] [] []

/-- `branch_2` (not_applicable): The subject is itself a pedestrian of the blind class approaching another blind pedestrian. -/
def branch_2Trace : Trace :=
  Build.trace 12 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [walkingSubject blindClasses k, blindWalker k] [] []

/-- `branch_3` (compliant): Vehicle s at rest; blind pedestrian p walks into contact with its bumper; s stays at rest. -/
def branch_3Trace : Trace :=
  Build.trace 12 0 (Units.seconds 1) fun k t =>
    let y : Int := if k ≤ 3 then -4 + (k : Int) else -1
    let v : Int := if k < 3 then 1 else 0
    Build.scene t (some 1)
      [ Build.user 1 vehicleClasses (m 0, m 0) Build.east Q.zero carExtent
      , Build.user 2 blindClasses (cm 260, m y) Build.north (Units.metresPerSecond v) walkerExtent ]
      [] []

/-- `branch_4` (violated): Vehicle s stands while blind person p walks past beside it, then moves
    off while p is abreast and does not stop: the approach rises when s moves. -/
def branch_4Trace : Trace :=
  Build.trace 12 0 (Units.seconds 1) fun k t =>
    let car : RoadUser :=
      if k ≤ 4 then Build.user 1 vehicleClasses (m 0, m 0) Build.east Q.zero carExtent
      else Build.user 1 vehicleClasses (m (2 * ((k : Int) - 5)), m 0) Build.east (Units.metresPerSecond 2) carExtent
    Build.scene t (some 1)
      [ car
      , Build.user 2 blindClasses (m (12 - 2 * (k : Int)), m 2) Build.west (Units.metresPerSecond 2) walkerExtent ]
      [] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_140_B_o1"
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
  , witness "blind" blindTrace (.unknown []) ["ru.pedestrian_with_white_cane_or_guide_animal"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated ]

end TrafficSpecWitness.LVMC_11_30_140_B_o1
