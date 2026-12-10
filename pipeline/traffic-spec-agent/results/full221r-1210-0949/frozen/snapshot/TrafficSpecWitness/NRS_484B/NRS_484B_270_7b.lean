/-
  Witnesses for NRS_484B_270_7b.

  Geometry (world frame, +x east, +y north; observations every 1 s, k = 0 … 6):
  - the car (track 2, motor vehicle) drives east along y = 0 at 2 m/s from x = 0; half-length
    2.5 m, half-width 1 m;
  - the rider (track 1) rides east at 5 m/s from x = −10; half-length 1 m, half-width 0.3 m.
    It lies wholly behind the car at k = 0, 1, 2 (its front 0.5 m or more behind the car's rear at
    k = 2), is abreast at k = 3, 4 and has drawn wholly ahead at k = 5 (its rear 1.5 m ahead of the
    car's front): the event of drawing ahead is at k = 5, the pass read over k = 2 … 5;
  - `forbid`/`permit`/`blind` ride at y = 3: a lateral body gap of 1.7 m to the car while abreast;
  - `forbid` and `blind` add an oncoming car (track 3) driving west at 10 m/s along y = 4.8 from
    x = 45: its centre passes 1.8 m from the rider's, and it reaches that closest approach within
    3 s of k = 1, 2, 3 (body gap 0.5 m, never touching);
  - `branch_1`/`branch_2`/`branch_3` ride at y = 1.8: a lateral body gap of 0.5 m while abreast,
    with a bicycle, an electric scooter and an electric bicycle respectively;
  - `idle` has the bicycle alone.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_7b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_7b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The car being passed, at observation `k`. -/
def car (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (2 * (k : Int)), m 0) Build.east (Units.metresPerSecond 2)
    (cm 250, m 1, cm 75)

/-- The rider, of class `cls`, at lateral position `y`, at observation `k`. -/
def rider (cls : RoadUserClass) (y : Q) (k : Nat) : RoadUser :=
  Build.user 1 [cls] (m (-10 + 5 * (k : Int)), y) Build.east (Units.metresPerSecond 5)
    (m 1, cm 30, cm 90)

/-- The oncoming car, at observation `k`. -/
def oncoming (k : Nat) : RoadUser :=
  Build.user 3 [.motorVehicle] (m (45 - 10 * (k : Int)), cm 480) Build.west (Units.metresPerSecond 10)
    (cm 250, m 1, cm 75)

def passTrace (cls : RoadUserClass) (y : Q) (withOncoming : Bool) : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      ([rider cls y k, car k] ++ (if withOncoming then [oncoming k] else []))
      []
      []

/-- `forbid` (violated): A bicycle rides up from wholly behind a car travelling slowly in the same lane and draws wholly ahead of it; while it is abreast of the car an oncoming car closes on the bicycle and its closest-approach centre distance within p.conflict_horizon is below p.conflict_clearance. -/
def forbidTrace : Trace := passTrace .bicycle (m 3) true

/-- `permit` (compliant): The same pass on a clear road: the bicycle keeps a body gap of more than p.bicycle_passing_clearance from the car while abreast, touches nothing, and no other road user approaches it within the conflict horizon to below the conflict clearance. -/
def permitTrace : Trace := passTrace .bicycle (m 3) false

/-- `idle` (not_applicable): A bicycle rides alone along a lane; no motor vehicle is in the scene, so it overtakes none. -/
def idleTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [rider .bicycle (m 3) k] [] []

/-- `blind` (unknown): As forbid, but the bearing between the bicycle and the car is unobserved, and the heading, contact, longitudinal overlap and body gap are unobserved with it, so whether the bicycle drew ahead from behind the car, and how close it came, cannot be decided. -/
def blindTrace : Trace := passTrace .bicycle (m 3) true

/-- `branch_1` (violated): a bicycle passes the car on a clear road with a body gap of 0.5 m while abreast. -/
def branch1Trace : Trace := passTrace .bicycle (cm 180) false

/-- `branch_2` (violated): as branch_1, ridden on an electric scooter. -/
def branch2Trace : Trace := passTrace .electricScooter (cm 180) false

/-- `branch_3` (violated): as branch_1, ridden on an electric bicycle. -/
def branch3Trace : Trace := passTrace .electricBicycle (cm 180) false

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_270_7b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 6000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.heading", "rel.contact", "rel.longitudinal_overlap", "rel.surface_gap"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .violated ]

end TrafficSpecWitness.NRS_484B_270_7b
