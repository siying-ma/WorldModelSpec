/-
  Witnesses for NRS_484B_557_o2.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - An eastbound lane 10 (y from -2 m to 2 m, direction east). In most witnesses it ends at x = 0,
    where the railroad crossing 20 begins (x from 0 to 10 m, y from -3 to 3 m); it is recorded as
    entering no intersection. An intersection 30 lies further on (x from 40 to 60 m), entered by no
    carrier except in `branch_3`.
  - A stop sign 40 governs lane 10 (none in `idle`).
  - The car (track 1, motor vehicle, half-extents 2 × 1 × 1 m) drives east on y = 0. Six
    observations 1 s apart: centre x = -30, -20 (body 28 m, 18 m from the crossing: approach start),
    -10, -10 (at rest, body 8 m from the crossing), -4 (moving, body 2 m away), 4 (inside the
    crossing: the entry).
  - The train (track 2, rail vehicle, half-extents 8 × 1.5 × 2 m) runs south on x = 5 at 20 m/s,
    its centre at y = 15 m at the entry: with the car at (4, 0) moving east at 2 m/s, the centres
    reach their closest approach (about 0.5 m) after about 0.75 s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_557_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_557_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- The car's centre x (m) and speed (m/s) at each observation. -/
def stopXs : List Int := [-30, -20, -10, -10, -4, 4]
def stopVs : List Int := [8, 6, 0, 0, 4, 2]

def car (xs vs : List Int) (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (xs.getD k 0), Q.zero) Build.east (mps (vs.getD k 0)) (m 2, m 1, m 1)

def train (k : Nat) : RoadUser :=
  Build.user 2 [.railVehicle] (m 5, m (15 + 20 * (5 - (k : Int)))) Build.south (mps 20) (m 8, cm 150, m 2)

def crossing : Structure :=
  { Build.rect 20 .railwayCrossing (m 0) (m (-3)) (m 10) (m 3) with crossingKind := some .railroad }

def junction : Structure := Build.rect 30 .intersection (m 40) (m (-10)) (m 60) (m 10)

/-- Lane ending at the crossing, entering no intersection. -/
def endingLane : Structure :=
  Build.lane 10 [(m (-80), m (-2)), (m 0, m (-2)), (m 0, m 2), (m (-80), m 2)] Build.east (entersNone := true)

/-- Lane running through the crossing, entering no intersection. -/
def throughLane : Structure :=
  Build.lane 10 [(m (-80), m (-2)), (m 30, m (-2)), (m 30, m 2), (m (-80), m 2)] Build.east (entersNone := true)

/-- Lane running through the crossing up to the intersection it enters. -/
def approachLane : Structure :=
  Build.lane 10 [(m (-80), m (-2)), (m 40, m (-2)), (m 40, m 2), (m (-80), m 2)] Build.east (enters := some 30)

def stopSign : Device := Build.sign 40 .stopSign [10]

def mkTrace (xs vs : List Int) (withTrain : Bool) (lane : Structure) (devices : List Device) : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (if withTrain then [car xs vs k, train k] else [car xs vs k])
      [lane, crossing, junction]
      devices

/-- `forbid` (violated): A car halts 8 m from a stop-sign railroad crossing, then enters it while a train approaches the crossing within the conflict horizon to below the clearance. -/
def forbidTrace : Trace := mkTrace stopXs stopVs true endingLane [stopSign]

/-- `permit` (compliant): The car halts 8 m from the crossing and enters it with no rail vehicle in the scene: decided with s alone. -/
def permitTrace : Trace := mkTrace stopXs stopVs false endingLane [stopSign]

/-- `idle` (not_applicable): A car enters a railroad crossing from a lane no stop sign governs. -/
def idleTrace : Trace := mkTrace stopXs stopVs true endingLane []

/-- `blind` (unknown): As forbid, but the class of the approaching road user is not observed, so whether it is a rail vehicle is unknown. -/
def blindTrace : Trace := mkTrace stopXs stopVs true endingLane [stopSign]

/-- `branch_1` (violated): as forbid, but the lane runs on through the crossing, so the car still
    overlaps it at the entry (overlap without a new entry). -/
def branch1Trace : Trace := mkTrace stopXs stopVs true throughLane [stopSign]

/-- `branch_2` (not_applicable): the car halts 8 m from the crossing, rolls back to 20 m from it (a
    new approach start), then enters it without halting again, a train approaching. -/
def branch2Trace : Trace := mkTrace [-30, -10, -10, -22, -4, 4] [8, 0, 0, 3, 6, 2] true endingLane [stopSign]

/-- `branch_3` (not_applicable): the stop sign governs a lane recorded as entering the intersection
    beyond the crossing: it is the intersection's sign, not the crossing's. -/
def branch3Trace : Trace := mkTrace stopXs stopVs true approachLane [stopSign]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_557_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 5000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["ru.rail_vehicle"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_557_o2
