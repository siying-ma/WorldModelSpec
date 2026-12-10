/-
  Witnesses for NRS_484B_560_7a.

  Geometry (the witness's own figures): one eastbound lane 10, x ∈ [-60, 60], y ∈ [-2, 2], direction
  east. A railroad track 21 crosses it, its outermost rails x ∈ [0, 2], y ∈ [-10, 10]; the railroad
  level crossing 20 is x ∈ [-1, 3], y ∈ [-2, 2]. Cars are 4 m long and 2 m wide (half-extents 2, 1,
  1), heading east. Observations at 0, 1, 2 s.
  - forbid: s (track 1) on the track at x = 1 moving at 5 m/s, then at rest at x = 6 (rear at 4 m,
    2 m past the rail, below 15 ft = 4.572 m); car 2 at rest at x = 12, 2 m ahead (≤ 4 m).
  - permit: s at x = 1, 6 moving, then at rest at x = 10 (rear 6 m past the rail).
  - idle: no railway; s drives along the lane.
  - blind: forbid with rel.occupies unobserved.
  - branch_1: s at rest on the track at x = 1, recorded disabled, nothing ahead.
  - branch_2: s at rest at x = -2.5 on the crossing (footprint [-4.5, -0.5], short of the rail),
    not disabled, nothing ahead.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_560_7a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_560_7a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (m 2, m 1, m 1)

def laneR : Structure :=
  Build.lane 10 [(m (-60), m (-2)), (m 60, m (-2)), (m 60, m 2), (m (-60), m 2)] Build.east

def trackR : Structure :=
  { Build.rect 21 .railwayTrack (m 0) (m (-10)) (m 2) (m 10) with railwayKind := some .railroad }

def crossingR : Structure :=
  { Build.rect 20 .railwayCrossing (m (-1)) (m (-2)) (m 3) (m 2) with crossingKind := some .railroad }

def railScene : List Structure := [laneR, crossingR, trackR]

def car (track : TrackId) (x : Q) (speed : Q) (disabled : Bool) : RoadUser :=
  { Build.user track [.motorVehicle] (x, m 0) Build.east speed carExtent with disabled := some disabled }

/-- `forbid` (violated): A car crosses a railroad track behind a queue; the car ahead stops just past the crossing, and the car comes to rest with its rear 2 m past the rail and the car ahead in its path within the queue standstill gap. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ if k == 0 then car 1 (m 1) (Units.metresPerSecond 5) false
        else car 1 (m 6) Q.zero false
      , car 2 (m 12) Q.zero false ]
      railScene
      [ ]

/-- `permit` (compliant): A car crosses the track without halting until its trailing end is more than 15 feet past the rail: decided with s alone. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ if k == 0 then car 1 (m 1) (Units.metresPerSecond 5) false
        else if k == 1 then car 1 (m 6) (Units.metresPerSecond 4) false
        else car 1 (m 10) Q.zero false ]
      railScene
      [ ]

/-- `idle` (not_applicable): A car drives on a road with no railway crossing or track. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-20 + 10 * (k : Int))) (Units.metresPerSecond 10) false ]
      [ laneR ]
      [ ]

/-- `blind` (unknown): As forbid, but whether the car's footprint overlaps the crossing and the track is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): A car halts on the track with nothing ahead of it, and the source records it disabled there. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 1) Q.zero true ]
      railScene
      [ ]

/-- `branch_2` (compliant): A car halts on the crossing with nothing ahead of it and is not recorded disabled: neither cause the words list is shown. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (cm (-250)) Q.zero false ]
      railScene
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_560_7a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 2000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant ]

end TrafficSpecWitness.NRS_484B_560_7a
