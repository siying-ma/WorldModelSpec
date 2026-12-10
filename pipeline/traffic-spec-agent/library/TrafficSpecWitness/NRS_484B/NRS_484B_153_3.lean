/-
  Witnesses for NRS_484B_153_3.

  Geometry: one car (track 1, motor vehicle) parked at the origin, heading east, at rest, half
  extents 2.25 m × 0.9 m × 0.75 m. No structures are needed: the rule reads only the car's class,
  the subject and its door state. Every trace has 31 scenes, 10 s apart (0 s … 300 s).

  - forbid: the traffic-side door is open at every scene; from 130 s on it has been open longer
    than the reading's loading time (120 s), by up to 180 s.
  - permit: the traffic-side door is open at 10 s, 20 s and 30 s only (at most 20 s open), closed
    otherwise: well within the loading time.
  - idle: all doors closed at every scene.
  - blind: as forbid, but sig.door_open is masked.
  - branch_1: only the curb-side door is open, at every scene.

  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_153_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_153_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The parked car with the given open doors. -/
def car (doors : List DoorSide) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (m 0, m 0) Build.east Q.zero (cm 225, cm 90, cm 75))
    (fun sg => { sg with doorsOpen := some doors })

/-- A 300 s trace of the parked car, its open doors at scene `k` given by `doors k`. -/
def parkedTrace (doors : Nat → List DoorSide) : Trace :=
  Build.trace 31 0 (Units.seconds 10) fun k t =>
    Build.scene t (some 1) [ car (doors k) ] [] []

/-- `forbid` (violated): A car parked at the curb keeps its traffic-side door open continuously for several minutes. -/
def forbidTrace : Trace := parkedTrace fun _ => [.traffic]

/-- `permit` (compliant): A parked car opens its traffic-side door, a passenger steps out, and the door closes well within the loading time. -/
def permitTrace : Trace :=
  parkedTrace fun k => if 1 ≤ k ∧ k ≤ 3 then [.traffic] else []

/-- `idle` (not_applicable): A parked car with all doors closed. -/
def idleTrace : Trace := parkedTrace fun _ => []

/-- `blind` (unknown): A parked car whose door state is not observed. -/
def blindTrace : Trace := parkedTrace fun _ => [.traffic]

/-- `branch_1` (not_applicable): A parked car keeps only its curb-side door open for several minutes. -/
def branch_1Trace : Trace := parkedTrace fun _ => [.curb]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_153_3"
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
  , witness "blind" blindTrace (.unknown []) ["sig.door_open"]
  , witness "branch_1" branch_1Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_153_3
