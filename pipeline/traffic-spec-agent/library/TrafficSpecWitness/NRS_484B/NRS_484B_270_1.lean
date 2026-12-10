/-
  Witnesses for NRS_484B_270_1.

  Geometry: one straight eastbound way along y = 0 (no region is needed: the rule reads no
  structure). Three observations 1 s apart (t = 0, 1, 2 s).
  - s (track 1): a motor vehicle, half-extent 2.3 m × 0.9 m × 0.75 m, heading east at 10 m/s from
    x = 0 (x = 10k at observation k).
  - r (track 2): a rider (bicycle; electric bicycle in branch_3, electric scooter in branch_4),
    half-extent 0.9 m × 0.3 m × 0.5 m, heading east at 4 m/s from x = 16 (x = 16 + 4k): centre gaps
    16, 10, 4 m closing at 6 m/s, so the centres meet (closest-approach distance 0 m, against a
    2.5 m clearance) after 2.67, 1.67, 0.67 s, within the 3 s horizon at every observation; the
    bodies never overlap (gap 4 m > 2.3 + 0.9 m).
  - branch_2: r stands at x = 26 (speed 0): gaps 26, 16, 6 m closing at 10 m/s, met after 2.6, 1.6,
    0.6 s.
  - s's longitudinal acceleration is 0 m/s² (forbid, blind as unobserved), −3 m/s² in branch_1
    (against a 1.5 m/s² response deceleration).
  - idle: s is a bicycle at 5 m/s behind another bicycle.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)
def bikeExtent : Q × Q × Q := (cm 90, cm 30, cm 50)

def withAccel (u : RoadUser) (a : Option Q) : RoadUser :=
  Build.withKin u (fun k => { k with accelLongitudinal := a })

/-- The motor vehicle s at observation k, with its longitudinal acceleration. -/
def car (k : Nat) (a : Option Q) : RoadUser :=
  withAccel (Build.user 1 [.motorVehicle] (m (10 * (k : Int)), m 0) Build.east
    (Units.metresPerSecond 10) carExtent) a

/-- The moving rider r of the given class at observation k. -/
def rider (cls : RoadUserClass) (k : Nat) : RoadUser :=
  Build.user 2 [cls] (m (16 + 4 * (k : Int)), m 0) Build.east (Units.metresPerSecond 4) bikeExtent

def conflictTrace (cls : RoadUserClass) (a : Option Q) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ car k a, rider cls k ] [ ] [ ]

/-- `forbid` (violated): s, a motor vehicle at 10 m/s with kin.accel_longitudinal 0, closes on bicycle r moving at 4 m/s in the same lane ahead; prim.closest_approach_within over p.conflict_horizon holds and prim.closest_approach_distance is below p.conflict_clearance -/
def forbidTrace : Trace := conflictTrace .bicycle (some (Units.metresPerSecondSq 0))

/-- `permit` (compliant): s, a motor vehicle, drives at 10 m/s with no bicycle, electric bicycle or electric scooter in the scene -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ car k (some (Units.metresPerSecondSq 0)) ] [ ] [ ]

/-- `idle` (not_applicable): s is a bicycle (not of the motor vehicle aggregate) moving near another bicycle -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ withAccel (Build.user 1 [.bicycle] (m (5 * (k : Int)), m 0) Build.east
          (Units.metresPerSecond 5) bikeExtent) (some (Units.metresPerSecondSq 0))
      , rider .bicycle k ]
      [ ] [ ]

/-- `blind` (unknown): as forbid, but s's kin.accel_longitudinal is not observed -/
def blindTrace : Trace := conflictTrace .bicycle (some (Units.metresPerSecondSq 0))

/-- `branch_1` (compliant): as forbid, but s decelerates at more than p.conflict_response_deceleration -/
def branch_1Trace : Trace := conflictTrace .bicycle (some (Units.metresPerSecondSq (-3)))

/-- `branch_2` (compliant): as forbid, but the bicycle r is at rest and s approaches it -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k (some (Units.metresPerSecondSq 0))
      , Build.user 2 [.bicycle] (m 26, m 0) Build.east (Units.metresPerSecond 0) bikeExtent ]
      [ ] [ ]

/-- `branch_3` (violated): as forbid, but r rides an electric bicycle. -/
def branch_3Trace : Trace := conflictTrace .electricBicycle (some (Units.metresPerSecondSq 0))

/-- `branch_4` (violated): as forbid, but r rides an electric scooter. -/
def branch_4Trace : Trace := conflictTrace .electricScooter (some (Units.metresPerSecondSq 0))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_270_1"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated ]

end TrafficSpecWitness.NRS_484B_270_1
