/-
  Witnesses for NRS_484B_307_8a_o2.

  Geometry (the witness's own figures, none of them in the rule):
  - lane 10: x ∈ [-100, 0], y ∈ [0, 4], direction east, the second of three lanes of its direction
    (so neither the rightmost nor the leftmost: the turn-on-red case of NRS_484B_307_8c cannot hold),
    entering intersection 20;
  - intersection 20: x ∈ [0, 20], y ∈ [-10, 14];
  - signal head 30 governing lane 10, showing circular_red only (or circular_green);
  - s (track 1): of class truck (a vehicle; under the run's reading a plain motor_vehicle class
    leaves the motorcycle aggregate of NRS_484B_307_8d unresolved, a truck decides it false, so the
    two-cycle case of that rule cannot hold), half-length 2.5 m, half-width 1 m, heading east along y = 2.
  Samples 1 s apart. The halt tolerance is 0.1 m/s: at rest is speed 0, moving is 1 m/s or more.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneId : RegionId := 10
def xingId : RegionId := 20
def headId : DeviceId := 30

def structures : List Structure :=
  [ Build.lane laneId [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east
      (ordinal := some 2) (count := some 3) (enters := some xingId)
  , Build.rect xingId .intersection (m 0) (m (-10)) (m 20) (m 14) ]

def head (shows : List SignalIndication) : Device := Build.signal headId [laneId] shows

def car (x : Q) (v : Q) : RoadUser :=
  Build.user 1 [.trailer] (x, m 2) Build.east v (cm 250, cm 100, cm 75)

def sceneAt (t : Timestamp) (x v : Q) (devices : List Device) : Scene :=
  Build.scene t (some 1) [car x v] structures devices

/-- Halts with its front 1.5 m short of the intersection, stays at rest one sample, then drives
    in: at k = 2 its body straddles lane and intersection while moving at 4 m/s, then it is wholly
    in the intersection. -/
def forbidPos : Nat → Q × Q
  | 0 => (m (-4), m 0)
  | 1 => (m (-4), m 0)
  | 2 => (m (-2), m 4)
  | 3 => (m 6, m 8)
  | _ => (m 14, m 8)

def forbidScenes (devices : List Device) : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    let (x, v) := forbidPos k
    sceneAt t x v devices

/-- `forbid` (violated): s, a car, halts at the stop line of a lane whose head displays circular_red only, then drives straight on into the intersection while the head still displays circular_red only. -/
def forbidTrace : Trace := forbidScenes [head [.circularRed]]

/-- `permit` (compliant): s halts at the stop line under circular_red only and stays at rest until the head displays circular_green. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    if k < 3 then sceneAt t (m (-4)) (m 0) [head [.circularRed]]
    else if k == 3 then sceneAt t (m (-4)) (m 0) [head [.circularGreen]]
    else sceneAt t (m 2) (m 6) [head [.circularGreen]]

/-- `idle` (not_applicable): The head governing the lane displays circular_green; s drives through without halting. -/
def idleTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    sceneAt t (m (-30 + 10 * (k : Int))) (m 10) [head [.circularGreen]]

/-- `blind` (unknown): As in forbid, but the state of the head governing the lane is not observed after s halts. -/
def blindTrace : Trace := forbidScenes [head [.circularRed]]

/-- The paired stop controls: one external situation (red only throughout), s at rest at x = -40
    at k = 0 in all three; then at rest (`halt`), driving off at up to 10 m/s until its front
    reaches into the intersection (`drive`), or creeping at 1 m/s (`creep`). In all three s still
    overlaps the lane at every sample. -/
def drivePos : Nat → Q × Q
  | 0 => (m (-40), m 0)
  | 1 => (m (-36), m 6)
  | 2 => (m (-27), m 10)
  | 3 => (m (-17), m 10)
  | 4 => (m (-7), m 10)
  | _ => (m (-1), m 6)

def stopTrace (pos : Nat → Q × Q) : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    let (x, v) := pos k
    sceneAt t x v [head [.circularRed]]

/-- `stop_remain_stopped_on_red_halt` (compliant): s halts at the stop line of a lane under circular_red only, declares no turn, and stays at rest while the head keeps displaying circular_red only. -/
def stop_remain_stopped_on_red_haltTrace : Trace := stopTrace fun _ => (m (-40), m 0)

/-- `stop_remain_stopped_on_red_drive` (violated): The same situation; after halting, s drives off straight into the intersection at ordinary speed while the head still displays circular_red only. -/
def stop_remain_stopped_on_red_driveTrace : Trace := stopTrace drivePos

/-- `stop_remain_stopped_on_red_creep` (violated): The same situation; after halting, s creeps forward along the lane at a walking pace, above the halt tolerance, while the head still displays circular_red only. -/
def stop_remain_stopped_on_red_creepTrace : Trace :=
  stopTrace fun k => if k == 0 then (m (-40), m 0) else (m (-40 + (k : Int)), m 1)

/-- `purpose_device_instruction_on` (violated): A head displaying circular_red only governs s's lane; s halts at the stop line, then drives on straight while the red is still shown. -/
def purpose_device_instruction_onTrace : Trace := forbidScenes [head [.circularRed]]

/-- `purpose_device_instruction_off` (not_applicable): The same conduct, but no signal head governs s's lane: s halts and drives on with no device instruction to remain stopped. -/
def purpose_device_instruction_offTrace : Trace := forbidScenes []

/-- Lane 15: the opposite approach, x ∈ [20, 120], y ∈ [-4, 0], westbound, entering 20; s never
    touches it. -/
def oppositeLane : Structure :=
  Build.lane 15 [(m 20, m (-4)), (m 120, m (-4)), (m 120, m 0), (m 20, m 0)] Build.west
    (ordinal := some 2) (count := some 3) (enters := some xingId)

def forbidWith (structs : List Structure) (devices : List Device) : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    let (x, v) := forbidPos k
    Build.scene t (some 1) [car x v] structs devices

/-- `branch_1` (violated): as forbid, with a second head, governing the opposite approach only,
    showing circular_green: it does not govern s's lane, so red alone still governs it. -/
def branch_1Trace : Trace :=
  forbidWith (structures ++ [oppositeLane])
    [head [.circularRed], Build.signal 31 [15] [.circularGreen]]

/-- `branch_2` (not_applicable): as forbid, but the head governing s's lane shows a green right
    arrow beside circular_red: the red is not alone. -/
def branch_2Trace : Trace :=
  forbidScenes [head [.circularRed, .greenArrow .right]]

/-- `branch_3` (violated): no lane of s's enters the intersection: the carrier is roadway 12, a
    recorded eastbound approach segment entering 20 under a head showing circular_red only; s also
    overlaps lane 14, which the source records as entering no intersection, and lane 15 (the
    opposite approach, entering 20) is one s does not occupy. s halts then drives on. -/
def approachRoadway : Structure :=
  { Build.rect 12 .roadway (m (-100)) (m (-4)) (m 0) (m 4) with
    lane := some { direction := some Build.east, ordinalFromLeft := some 2,
                   countInDirection := some 3, entersIntersection := some xingId } }

def noEntryLane : Structure :=
  Build.lane 14 [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east
    (ordinal := some 2) (count := some 3) (entersNone := true)

def branch_3Trace : Trace :=
  forbidWith [approachRoadway, noEntryLane, oppositeLane,
              Build.rect xingId .intersection (m 0) (m (-10)) (m 20) (m 14)]
    [Build.signal headId [12] [.circularRed]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (last : Timestamp := 4000) : Scenario :=
  { name := name
    rule := "NRS_484B_307_8a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "stop_remain_stopped_on_red_halt" stop_remain_stopped_on_red_haltTrace .compliant (last := 5000)
  , witness "stop_remain_stopped_on_red_drive" stop_remain_stopped_on_red_driveTrace .violated (last := 5000)
  , witness "stop_remain_stopped_on_red_creep" stop_remain_stopped_on_red_creepTrace .violated (last := 5000)
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_307_8a_o2
