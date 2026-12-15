/-
  Witnesses for NRS_484B_557_o2.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
  - highway 20: the rectangle x ∈ [-8, 8], y ∈ [-40, 40].
  - lane 10: x ∈ [-2, 2], y ∈ [-40, 40], direction north, lying on highway 20.
  - railroad crossing 30: x ∈ [-8, 8], y ∈ [0, 4] (the nearest rail at its south edge), kind
    railroad, lying on highway 20; the track runs east–west along y = 2.
  - stop sign 40 governs lane 10 (absent in `idle` and `purpose_device_instruction_off`).
  - s (track 1): a motor vehicle, half-extents 2 m × 1 m × 1 m, heading north on lane 10. At t = 0 s it
    stands with its centre at y = -10, its front 8 m (about 26 ft) from the crossing.
  - Three observations, 1 s apart.

  Moving onto the crossing (`forbid`, `permit`, `blind`, `idle`, the purpose pair): s at y = -10
  (0 m/s), -6 (5 m/s), -1 (5 m/s, its front on the crossing). The train (track 2, a rail vehicle,
  half-extents 10 m × 1.5 m × 2 m) runs west along the track at 20 m/s, its centre at x = 52, 32, 12:
  at t = 1 s and 2 s both centres reach (0, 2) together, 1.6 s and 0.6 s ahead (closest-approach
  distance 0), so the conflict holds; at t = 0 s, with s standing, the train passes 12 m from s's
  centre (no conflict).

  The stop trio (`stop_conflict_after_stop_*`): the primitives read the centres under constant
  velocities, and a train on the crossing track passes at least 8 m plus s's half-length from the
  centre of a body halted 15 ft or more back, so no train on the track is ever in conflict with s
  while s stands. For the conflict to hold alike whether s halts, drives or creeps, the other road
  user here is a rail vehicle (track 3, half-extents 3 m × 1.5 m × 2 m) coming south along x = 0 at
  10 m/s, its centre at y = 28, 18, 8: at t = 1 s and 2 s its closest approach to s is 0 m within
  2.8 s / 1.8 s (halt), 1.7 s / 0.7 s (drive), 2.5 s / 1.5 s (creep); at t = 0 s (s standing in all
  three) it is 3.8 s away, no conflict. s: halt stays at y = -10 at 0 m/s; drive y = -10, -7.5, -2.5
  at 0, 5, 5 m/s; creep y = -10, -9.5, -8.5 at 0, 1, 1 m/s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_557_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_557_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 20 .highway (m (-8)) (m (-40)) (m 8) (m 40)
def lane : Structure :=
  { Build.lane 10 [(m (-2), m (-40)), (m 2, m (-40)), (m 2, m 40), (m (-2), m 40)] Build.north
    with ways := some [20] }
def crossing : Structure :=
  { Build.rect 30 .railwayCrossing (m (-8)) (m 0) (m 8) (m 4)
    with crossingKind := some .railroad, ways := some [20] }
def structures : List Structure := [highway, lane, crossing]

def stopSign : Device := Build.sign 40 .stopSign [10]

/-- s at `y` on the lane centre, heading north at `v`. -/
def subj (y v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (Q.zero, y) Build.north v (m 2, m 1, m 1)

/-- The train on the crossing track, westbound at 20 m/s, centre at `x`. -/
def train (x : Q) : RoadUser :=
  Build.user 2 [.railVehicle] (x, m 2) Build.west (Units.metresPerSecond 20) (m 10, cm 150, m 2)

/-- The rail vehicle of the stop trio, southbound along x = 0 at 10 m/s, centre at `y`. -/
def railCar (y : Q) : RoadUser :=
  Build.user 3 [.railVehicle] (Q.zero, y) Build.south (Units.metresPerSecond 10) (m 3, cm 150, m 2)

def sY (k : Nat) : Q := match k with | 0 => m (-10) | 1 => m (-6) | _ => m (-1)
def sV (k : Nat) : Q := match k with | 0 => Q.zero | _ => Units.metresPerSecond 5
def trainX (k : Nat) : Q := match k with | 0 => m 52 | 1 => m 32 | _ => m 12
def railY (k : Nat) : Q := match k with | 0 => m 28 | 1 => m 18 | _ => m 8

/-- s halts, then moves onto the crossing; `withTrain` adds the westbound train, `withSign` the stop sign. -/
def crossingTrace (withTrain withSign : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      ([subj (sY k) (sV k)] ++ (if withTrain then [train (trainX k)] else []))
      structures
      (if withSign then [stopSign] else [])

/-- `forbid` (violated): s halts 8 m before a railroad crossing on a lane governed by its stop sign, then moves onto the crossing while a train on the track approaches it with a closest approach within the conflict horizon and below the conflict clearance. -/
def forbidTrace : Trace := crossingTrace true true

/-- `permit` (compliant): s halts 8 m before the crossing under the stop sign, then crosses with no other road user approaching it. -/
def permitTrace : Trace := crossingTrace false true

/-- `idle` (not_applicable): No stop sign governs the lane; s halts 8 m before the crossing and then crosses while a train approaches. -/
def idleTrace : Trace := crossingTrace true false

/-- `blind` (unknown): After halting 8 m before the crossing under the stop sign, s's speed is not observed while a train approaches it within the conflict horizon below the clearance. -/
def blindTrace : Trace := crossingTrace true true

/-- The stop trio: s's position and speed at each instant; the southbound rail vehicle alike in all three. -/
def stopTrace (y v : Nat → Q) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subj (y k) (v k), railCar (railY k)] structures [stopSign]

/-- `stop_conflict_after_stop_halt` (compliant): s has halted 8 m before the crossing under the stop sign; a train approaches it within the conflict horizon to below the conflict clearance, and s stays at rest throughout. -/
def stop_conflict_after_stop_haltTrace : Trace :=
  stopTrace (fun _ => m (-10)) (fun _ => Q.zero)

/-- `stop_conflict_after_stop_drive` (violated): s has halted 8 m before the crossing under the stop sign; a train approaches it within the conflict horizon to below the conflict clearance, and s drives off toward the crossing at 5 m/s. -/
def stop_conflict_after_stop_driveTrace : Trace :=
  stopTrace (fun k => match k with | 0 => m (-10) | 1 => cm (-750) | _ => cm (-250))
    (fun k => match k with | 0 => Q.zero | _ => Units.metresPerSecond 5)

/-- `stop_conflict_after_stop_creep` (violated): s has halted 8 m before the crossing under the stop sign; a train approaches it within the conflict horizon to below the conflict clearance, and s creeps forward at a walking pace, above the halt speed tolerance. -/
def stop_conflict_after_stop_creepTrace : Trace :=
  stopTrace (fun k => match k with | 0 => m (-10) | 1 => cm (-950) | _ => cm (-850))
    (fun k => match k with | 0 => Q.zero | _ => Units.metresPerSecond 1)

/-- `purpose_device_instruction_on` (violated): A stop sign governs the lane on which s halts 8 m before a railroad crossing; while a train approaches it within the conflict horizon to below the conflict clearance, s drives onto the crossing. -/
def purpose_device_instruction_onTrace : Trace := crossingTrace true true

/-- `purpose_device_instruction_off` (not_applicable): The same halt 8 m before the crossing and the same drive onto it while a train approaches, but no stop sign governs the lane. -/
def purpose_device_instruction_offTrace : Trace := crossingTrace true false

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_557_o2"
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
  , witness "stop_conflict_after_stop_halt" stop_conflict_after_stop_haltTrace .compliant
  , witness "stop_conflict_after_stop_drive" stop_conflict_after_stop_driveTrace .violated
  , witness "stop_conflict_after_stop_creep" stop_conflict_after_stop_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_557_o2
