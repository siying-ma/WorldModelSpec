/-
  Witnesses for LVMC_11_22_020.

  Geometry: one highway region (id 0), the rectangle x ∈ [-100, 200], y ∈ [-60, 60]. Cars have
  half-extents 2.5 m × 1 m × 0.75 m. Three instants at 0, 1, 2 s; positions advance with the
  stated velocities. The subject (track 1) drives east along y = 0 at 10 m/s from x = 0 unless
  stated. Every scene declares asm.within_city_limits true.
    forbid:   car 2 drives north at 10 m/s from (25, -25): the centres meet 2.5 s, 1.5 s, 0.5 s
              ahead (closest distance 0, well below the clearance, inside the horizon); no contact
              at any instant (centres ≥ 7 m apart).
    permit:   car 2 drives east at 12 m/s, 30 m ahead in the same line: the gap grows, the centres
              never approach.
    idle:     the subject stands (speed 0) at x = 0; car 2 passes on a crossing course: at rest,
              so not driven.
    blind:    forbid's geometry with kin.speed masked: at_rest undecided.
    branch_1: the subject alone.
    branch_2: car 2 drives beside the subject at the same velocity, centre 1.8 m to the left:
              the bodies overlap (contact) while the centres do not approach.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_22_020
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_22_020

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)

def highway : Structure := Build.rect 0 .highway (m (-100)) (m (-60)) (m 200) (m 60)

def city : List (AsmId × Bool) := [("asm.within_city_limits", true)]

def sceneOf (t : Timestamp) (users : List RoadUser) : Scene :=
  Build.scene t (some 1) users [highway] [] (assumptions := city)

/-- The subject driving east at 10 m/s along y = 0. -/
def subjectAt (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (10 * k), m 0) Build.east (Units.metresPerSecond 10) carExtent

-- Binders ↦ tracks: s ↦ 1

/-- A car crossing northwards on a course meeting the subject's within the horizon. -/
def crosserAt (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (m 25, m (-25 + 10 * k)) Build.north (Units.metresPerSecond 10)
    carExtent

/-- `forbid` (violated): In the city, the subject car on a highway drives on a course that brings it within the conflict clearance of a crossing car inside the horizon. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [subjectAt k, crosserAt k]

/-- `permit` (compliant): In the city, the subject car on a highway follows traffic with every other road user's closest approach above the clearance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ subjectAt k
      , Build.user 2 [.motorVehicle] (m (30 + 12 * k), m 0) Build.east (Units.metresPerSecond 12)
          carExtent ]

/-- `idle` (not_applicable): The subject car is at rest at a light on the highway. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ Build.user 1 [.motorVehicle] (m 0, m 0) Build.east Q.zero carExtent
      , Build.user 2 [.motorVehicle] (m 25, m (-25 + 10 * k)) Build.north
          (Units.metresPerSecond 10) carExtent ]

/-- `blind` (unknown): The subject car's speed is unrecorded, so whether it is being driven is undecided, while another car closes on it. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [subjectAt k, crosserAt k]

/-- `branch_1` (compliant): The subject car drives on a highway in the city with no other road user in the scene: decided for the subject alone. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [subjectAt k]

/-- `branch_2` (violated): the subject's body overlaps a car driving beside it at the same
    velocity: a collision, with no approach of the centres. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ subjectAt k
      , Build.user 2 [.motorVehicle] (m (10 * k), cm 180) Build.east (Units.metresPerSecond 10)
          carExtent ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_22_020"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.LVMC_11_22_020
