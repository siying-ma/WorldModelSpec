/-
  Witnesses for NRS_484B_557_o1.

  Geometry (the witnesses' own figures, none in the rule):
  - highway 30: rectangle x ∈ [-300, 300], y ∈ [-10, 14];
  - lane 10: x ∈ [-200, 200], y ∈ [0, 4], direction east, on highway 30;
  - railroad crossing 20: x ∈ [0, 6], y ∈ [-2, 6], kind railroad, on highway 30;
  - stop sign 50 governing lane 10 (in `idle` it governs nothing);
  - car 1 (motor vehicle), centred on y = 2, heading east, half-length 2 m, half-width 1 m. Its
    body's front is at x + 2, so its ground distance to the crossing is -(x + 2) while x < -2.
    15 ft = 4.572 m, 50 ft = 15.24 m.
  Nine observations one second apart (0 … 8000 ms). The car starts 98 m from the crossing (far),
  passes the 50 ft and the 15 ft marks, crosses, and leaves.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_557_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_557_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highwayId : RegionId := 30
def laneId : RegionId := 10
def crossingId : RegionId := 20

def structures : List Structure :=
  [ Build.rect highwayId .highway (m (-300)) (m (-10)) (m 300) (m 14)
  , { Build.lane laneId [(m (-200), m 0), (m 200, m 0), (m 200, m 4), (m (-200), m 4)] Build.east
      with ways := some [highwayId] }
  , { Build.rect crossingId .railwayCrossing (m 0) (m (-2)) (m 6) (m 6)
      with crossingKind := some .railroad, ways := some [highwayId] } ]

def stopSign : Device := Build.sign 50 .stopSign [laneId]
def stopSignNowhere : Device := Build.sign 50 .stopSign []

/-- The car at centre x (centimetres) with speed (m/s). -/
def car (xcm : Int) (v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm xcm, m 2) Build.east (Units.metresPerSecond v) (m 2, m 1, m 1)

/-- A trace of the car at the listed positions and speeds, one per second. -/
def mkTrace (xs : List (Int × Int)) (devices : List Device) : Trace :=
  Build.trace xs.length 0 (Units.seconds 1) fun k t =>
    let (x, v) := xs.getD k (0, 0)
    Build.scene t (some 1) [car x v] structures devices

/-- Distances to the crossing: 98, 58, 28 m (far); 10, 5 m (band, moving); 2 m (inside: the
    event); then across and past. Never at rest. -/
def forbidPath : List (Int × Int) :=
  [(-10000, 10), (-6000, 10), (-3000, 10), (-1200, 8), (-700, 6), (-400, 4), (300, 4), (1200, 4), (2000, 4)]

/-- Distances: 98, 58, 28 m (far); 9 m ≈ 29.5 ft at rest for two observations; 6 m moving; 2 m
    (the event); across and past. -/
def permitPath : List (Int × Int) :=
  [(-10000, 10), (-6000, 10), (-3000, 10), (-1100, 0), (-1100, 0), (-800, 3), (-400, 4), (300, 4), (1200, 4)]

/-- Distances: 98, 58, 28 m (far); 10, 6 m moving (band); 2.4 m ≈ 7.9 ft at rest (the event at
    its first observation); across and past. -/
def branch1Path : List (Int × Int) :=
  [(-10000, 10), (-6000, 10), (-3000, 10), (-1200, 8), (-800, 5), (-440, 0), (-440, 0), (300, 4), (1200, 4)]

/-- `forbid` (violated): A car approaches a railroad crossing on a lane governed by a stop sign from 100 m away and passes within 15 ft of the nearest rail without having been at rest within 15 to 50 ft of it. -/
def forbidTrace : Trace := mkTrace forbidPath [stopSign]

/-- `permit` (compliant): The car approaches from 100 m, comes to rest 30 ft from the nearest rail, then moves on across. -/
def permitTrace : Trace := mkTrace permitPath [stopSign]

/-- `idle` (not_applicable): The car approaches a railroad crossing on a lane no stop sign governs. -/
def idleTrace : Trace := mkTrace forbidPath [stopSignNowhere]

/-- `blind` (unknown): As permit, but the car's speed is not observed during the approach. -/
def blindTrace : Trace := mkTrace permitPath [stopSign]

/-- `branch_1` (violated): The car comes to rest 8 ft from the nearest rail (inside 15 ft) and then crosses; it was never at rest within 15 to 50 ft. -/
def branch_1Trace : Trace := mkTrace branch1Path [stopSign]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_557_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 8000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .violated ]

end TrafficSpecWitness.NRS_484B_557_o1
