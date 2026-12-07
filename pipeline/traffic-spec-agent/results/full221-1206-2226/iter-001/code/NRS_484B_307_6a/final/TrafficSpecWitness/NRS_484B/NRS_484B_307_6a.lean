/-
  Witnesses for NRS_484B_307_6a.

  Geometry (the witness's own figures, none of them in the rule): an eastbound approach lane c
  (region 1, x ∈ [-60, 0], y ∈ [0, 4]) and its left neighbour c2 (region 2, y ∈ [4, 8]), both
  entering the intersection x (region 3, x ∈ [0, 20], y ∈ [-12, 20]); an exit lane (region 4,
  x ∈ [20, 80], y ∈ [0, 4]) that enters no intersection. A signal head (device 10) governs c (or,
  in `purpose_device_instruction_off`, c2 only). The subject is a motor vehicle (track 1), half
  length 2 m, half width 1 m, heading east along y = 2 (y = 6 when on c2). Its body is short of x
  while its centre is below -2, straddles c and x for a centre in [-2, 2], and lies inside x alone
  for a centre in (2, 18). Observations are one second apart.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_6a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_6a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneC : Structure :=
  Build.lane 1 [(m (-60), m 0), (m 0, m 0), (m 0, m 4), (m (-60), m 4)] Build.east
    (left := some 2) (enters := some 3)
def laneC2 : Structure :=
  Build.lane 2 [(m (-60), m 4), (m 0, m 4), (m 0, m 8), (m (-60), m 8)] Build.east
    (right := some 1) (enters := some 3)
def junction : Structure := Build.rect 3 .intersection (m 0) (m (-12)) (m 20) (m 20)
def exitLane : Structure :=
  Build.lane 4 [(m 20, m 0), (m 80, m 0), (m 80, m 4), (m 20, m 4)] Build.east (entersNone := true)

def structures : List Structure := [laneC, laneC2, junction, exitLane]

def Y : List SignalIndication := [.circularYellow]
def R : List SignalIndication := [.circularRed]
def G : List SignalIndication := [.circularGreen]

/-- The car with its centre at (px, py), heading east at `v` m/s. -/
def car (px py v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m px, m py) Build.east (Units.metresPerSecond v) (m 2, m 1, m 1)

/-- One observation: the car, the head's display, and what it governs. -/
def obs (t : Timestamp) (px py v : Int) (shows : List SignalIndication)
    (governs : List RegionId := [1]) : Scene :=
  Build.scene t (some 1) [car px py v] structures [Build.signal 10 governs shows]

/-- `forbid` (violated): A car on approach lane c faces the head governing c displaying circular_yellow alone; the head turns to circular_red and the car's footprint then enters x. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => obs t (-20) 2 12 Y
    | 1 => obs t (-8) 2 12 R
    | _ => obs t 10 2 12 R    -- wholly inside x, on c at the observation before

/-- `permit` (compliant): The car faces the steady yellow alone, the head turns to circular_red, and the car halts on c short of x. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => obs t (-20) 2 8 Y
    | 1 => obs t (-8) 2 4 R
    | _ => obs t (-4) 2 0 R

/-- `idle` (not_applicable): The head governing c displays circular_green throughout; the car enters x. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => obs t (-20) 2 10 G
    | 1 => obs t (-3) 2 4 G
    | _ => obs t 1 2 4 G

/-- The scenes of `purpose_device_instruction_on`, with the head governing `governs`. -/
def entryOnRed (governs : List RegionId) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => obs t (-20) 2 10 Y governs
    | 1 => obs t (-3) 2 4 R governs
    | _ => obs t 1 2 4 R governs    -- straddles c and x: the entry

/-- `blind` (unknown): The car faces a head turning from yellow to red and enters x, but which travel regions the head governs is not observed. -/
def blindTrace : Trace := entryOnRed [1]

/-- `purpose_device_instruction_on` (violated): A car on c faces the head governing c, which displays circular_yellow alone and then circular_red; the car's footprint enters x while the red is displayed. -/
def purpose_device_instruction_onTrace : Trace := entryOnRed [1]

/-- `purpose_device_instruction_off` (not_applicable): The same car enters x at the same moment, but the head that turned from yellow to red governs only the neighbouring lane and no head governs c. -/
def purpose_device_instruction_offTrace : Trace := entryOnRed [2]

/-- `branch_1` (compliant): The car enters x while the head displays circular_yellow alone; the head turns red while the car is within x, and it leaves x without a new entry. -/
def branch_1Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => obs t (-12) 2 10 Y
    | 1 => obs t (-1) 2 6 Y      -- enters x on the yellow
    | 2 => obs t 0 2 6 R         -- still straddling c and x
    | 3 => obs t 10 2 10 R       -- inside x
    | _ => obs t 30 2 10 R       -- on the exit lane, out of x

/-- `branch_2` (not_applicable): the last yellow before the red is shown with a green arrow beside
    it, so the red does not follow a steady yellow alone; the car enters x on the red. -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => obs t (-20) 2 8 Y
    | 1 => obs t (-12) 2 8 [.circularYellow, .greenArrow .left]
    | 2 => obs t (-3) 2 4 R
    | _ => obs t 1 2 4 R

/-- `branch_3` (violated): the car faces the steady yellow alone on c, moves to c2 at the yellow's
    last observation, returns to c on the red and enters x: it faced the yellow within its run. -/
def branch_3Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => obs t (-20) 2 8 Y
    | 1 => obs t (-14) 6 8 Y
    | 2 => obs t (-8) 2 8 R
    | _ => obs t 1 2 8 R

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_6a"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_307_6a
