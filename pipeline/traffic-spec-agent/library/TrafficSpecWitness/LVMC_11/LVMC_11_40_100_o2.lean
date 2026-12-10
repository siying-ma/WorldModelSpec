/-
  Witnesses for LVMC_11_40_100_o2.

  Geometry (the witness's own figures, none in the rule): a roadway rectangle x ∈ [-50, 50] m,
  y ∈ [0, 10] m, traffic heading east, and a shoulder y ∈ [-3, 0] m to its right. The car (track 2)
  is 4.6 m long and 1.8 m wide, centred on y = 1.0 (body y ∈ [0.1, 1.9]); the rider (track 1) is
  1.8 m long and 0.6 m wide. Three instants 0.1 s apart. A rider centred on y = 2.5 keeps a lateral
  gap of 0.3 m to the car (below the 1.0 m clearance); one centred on y = 4.0 keeps 1.8 m (above).
  The rider rides at 5 or 6 m/s, a proceeding car at 3 m/s, a standing car at 0 m/s, so the rider is
  always faster by far more than the speed tolerance, and stays abreast of the car in every instant
  where it passes it.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_100_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_100_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def riderExtent : Q × Q × Q := (cm 90, cm 30, cm 80)
def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)

def roadway : Structure := Build.rect 100 .roadway (m (-50)) (m 0) (m 50) (m 10)
def shoulder : Structure := Build.rect 101 .shoulder (m (-50)) (m (-3)) (m 50) (m 0)

/-- The rider at instant `k`: start x (cm), speed (cm per 0.1 s step = 10 × m/s), lateral y (cm). -/
def rider (cls : RoadUserClass) (k : Nat) (x0 step y : Int) (speed : Int) : RoadUser :=
  Build.user 1 [cls] (cm (x0 + step * (k : Int)), cm y) Build.east (Units.metresPerSecond speed)
    riderExtent

/-- A car standing at x = 0, y = 1.0, the doors as given. -/
def standingCar (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 2 [.motorVehicle] (m 0, cm 100) Build.east Q.zero carExtent)
    (fun g => { g with doorsOpen := some doors })

/-- A car proceeding east at 3 m/s, y = 1.0. -/
def movingCar (k : Nat) : RoadUser :=
  Build.withSignals
    (Build.user 2 [.motorVehicle] (cm (30 * (k : Int)), cm 100) Build.east (Units.metresPerSecond 3)
      carExtent)
    (fun g => { g with doorsOpen := some [] })

def tr (f : Nat → List RoadUser) : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1) (f k) [roadway, shoulder] []

/-- `forbid` (violated): A bicycle on the roadway passes a standing parked car with no door open, its lateral gap to the car below the passing clearance. -/
def forbidTrace : Trace :=
  tr fun k => [rider .bicycle k (-50) 50 250 5, standingCar []]

/-- `permit` (compliant): A bicycle passes a slower car travelling the same way, keeping a lateral gap above the passing clearance. -/
def permitTrace : Trace :=
  tr fun k => [rider .bicycle k (-60) 60 400 6, movingCar k]

/-- `idle` (not_applicable): A bicycle rides alone on the roadway; it passes no vehicle. -/
def idleTrace : Trace :=
  tr fun k => [rider .bicycle k (-50) 50 250 5]

/-- `blind` (unknown): A bicycle passes a standing car on the roadway, but neither the surface gap between them, nor their extents, nor the overlap of their bodies is observed. -/
def blindTrace : Trace :=
  tr fun k => [rider .bicycle k (-50) 50 250 5, standingCar []]

/-- `branch_1` (not_applicable): A bicycle passes close by a car at rest with its curb-side door open, receiving a passenger: the car is not standing as defined and is not proceeding. -/
def branch_1Trace : Trace :=
  tr fun k => [rider .bicycle k (-50) 50 250 5, standingCar [.curb]]

/-- `branch_2` (violated): an electric scooter passes a slower car proceeding the same way, 0.3 m
    from it. -/
def branch_2Trace : Trace :=
  tr fun k => [rider .electricScooter k (-60) 60 250 6, movingCar k]

/-- `branch_3` (compliant): an electric bicycle passes a standing car with no door open, 1.8 m
    from it. -/
def branch_3Trace : Trace :=
  tr fun k => [rider .electricBicycle k (-50) 50 400 5, standingCar []]

/-- `branch_4` (not_applicable): a bicycle passes a slower bicycle closely: the one passed is no
    vehicle of the admitted aggregate. -/
def branch_4Trace : Trace :=
  tr fun k =>
    [ rider .bicycle k (-60) 60 250 6
    , Build.user 2 [.bicycle] (cm (30 * (k : Int)), cm 100) Build.east (Units.metresPerSecond 3)
        riderExtent ]

/-- `branch_5` (not_applicable): a bicycle riding wholly on the shoulder passes a slower car on the
    roadway, 0.3 m from it: the rider is not upon a roadway. -/
def branch_5Trace : Trace :=
  tr fun k => [rider .bicycle k (-60) 60 (-50) 6, movingCar k]

/-- `branch_6` (not_applicable): a bicycle approaches a standing car from 10 m behind, in line
    with its side, not yet abreast of it: it passes no vehicle. -/
def branch_6Trace : Trace :=
  tr fun k => [rider .bicycle k (-1500) 50 250 5, standingCar []]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_100_o2"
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
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent", "rel.longitudinal_overlap"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_40_100_o2
