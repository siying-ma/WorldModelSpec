/-
  Witnesses for LVMC_11_16_030.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - lane 10: x ∈ [0, 4] m, y ∈ [-100, 100] m, northbound; its sight distance is the scene's
    `laneSight` (200 m: clear, and at least the reading's 150 m; 10 m: the crossing hidden);
  - railway track 20 (railroad): x ∈ [-200, 200] m, y ∈ [0, 3] m, crossing the lane;
  - railway crossing 30 (railroad): x ∈ [0, 4] m, y ∈ [0, 3] m, where track and lane overlap;
  - s (track 1), a motor vehicle, half-extents 2 × 1 × 1 m, at x = 2 m heading north, at
    y = -44, -29, -14, 1 m over four observations (15 m apart): front 42 m from the crossing (outside
    the 30.48 m of one hundred feet), then 27 m and 12 m (inside it), then on the crossing (body
    y ∈ [-1, 3], over the track and the crossing). Fast: 15 m/s (≈ 33.6 mph) at 1 s spacing; slow:
    5 m/s (≈ 11.2 mph) at 3 s spacing, the same positions.
  - s's sight along track 20 is the scene's `along`: 40 m (obstructed, well below 121.92 m) or
    300 m (clear).
  - devices governing lane 10: a railroad flagger (50), or a railway signal with gate (40).
  - air visibility 1000 m throughout.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_16_030
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_16_030

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneR : Structure :=
  Build.lane 10 [(m 0, m (-100)), (m 4, m (-100)), (m 4, m 100), (m 0, m 100)] Build.north

def trackR : Structure :=
  { Build.rect 20 .railwayTrack (m (-200)) (m 0) (m 200) (m 3) with railwayKind := some .railroad }

def crossingR : Structure :=
  { Build.rect 30 .railwayCrossing (m 0) (m 0) (m 4) (m 3) with crossingKind := some .railroad }

def flagger : Device :=
  { Build.device 50 .humanDirection [10] (some (m 6, m (-2))) with
      humanRole := some .railroadFlagger, humanIndication := some .proceed }

def quietSignalDev : Device :=
  { Build.device 40 .railwaySignalOrGate [10] (some (m 6, m (-3))) with
      railLights := some .dark, gate := some .up, bell := some false }

def activeSignalDev : Device :=
  { Build.device 40 .railwaySignalOrGate [10] (some (m 6, m (-3))) with
      railLights := some .flashing, gate := some .down, bell := some true }

/-- The approach: four observations, s 15 m further north at each. `fast` is 15 m/s at 1 s
    spacing, otherwise 5 m/s at 3 s spacing. -/
def approach (fast : Bool) (along laneSight : Q) (devices : List Device) : Trace :=
  let v : Q := if fast then Units.metresPerSecond 15 else Units.metresPerSecond 5
  let dt : Q := if fast then Units.seconds 1 else Units.seconds 3
  Build.trace 4 0 dt fun k t =>
    let u := Build.user 1 [.motorVehicle] (m 2, m (-44 + 15 * (k : Int))) Build.north v
      (m 2, m 1, m 1)
    Build.scene t (some 1)
      [ { u with sightAlongWay := some [(20, along)] } ]
      [ { laneR with sightDistance := some laneSight }, trackR, crossingR ]
      devices
      (env := { visibility := some (m 1000) })

/-- `forbid` (violated): Within the last hundred feet before an unprotected crossing, buildings limit the sight along the track well below four hundred feet; s crosses well above the literal limit. -/
def forbidTrace : Trace := approach true (m 40) (m 200) []

/-- `permit` (compliant): The same approach, s crossing below the limit. -/
def permitTrace : Trace := approach false (m 40) (m 200) []

/-- `idle` (not_applicable): The sight along the track and the sight to the crossing are clear throughout the approach. -/
def idleTrace : Trace := approach true (m 300) (m 200) []

/-- `blind` (unknown): The forbid scene, the source not reporting the sight along the track, the sight to the crossing clear, s above the limit. -/
def blindTrace : Trace := approach true (m 40) (m 200) []

/-- `branch_1` (not_applicable): The obstructed approach, but a railroad flagger directs traffic in s's lane at the crossing. -/
def branch_1Trace : Trace := approach true (m 40) (m 200) [flagger]

/-- `branch_2` (not_applicable): The obstructed approach, a crossing signal with gates governs s's lane in clear air and good sight distance, lights dark, gate up, bell silent. -/
def branch_2Trace : Trace := approach true (m 40) (m 200) [quietSignalDev]

/-- `branch_3` (violated): The obstructed approach, the crossing signal flashing and ringing, s crossing above the limit. -/
def branch_3Trace : Trace := approach true (m 40) (m 200) [activeSignalDev]

/-- `branch_4` (violated): The sight along the track clear, but the sight distance at s's place
    (10 m) shorter than its distance to the crossing in the last hundred feet; s crosses fast. -/
def branch_4Trace : Trace := approach true (m 300) (m 10) []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (lastMs : Nat := 3000) : Scenario :=
  { name := name
    rule := "LVMC_11_16_030"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastMs)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant (lastMs := 9000)
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.sight_along_way"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated ]

end TrafficSpecWitness.LVMC_11_16_030
