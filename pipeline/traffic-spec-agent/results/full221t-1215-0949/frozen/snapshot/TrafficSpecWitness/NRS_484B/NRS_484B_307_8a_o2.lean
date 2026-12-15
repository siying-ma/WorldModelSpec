/-
  Witnesses for NRS_484B_307_8a_o2.

  Geometry (metres, +x east, +y north), the witness's own figures:
  - lane 10: x 0..4, y -60..0, northbound, enters intersection 30 (x -12..16, y 0..20);
  - stop line 20: x 0..4, y -6.5..-6, pavement, recorded as marking lane 10;
  - crosswalk 21: x -12..16, y -4..0, marked, recorded as marking lane 10;
  - roadway 15 (some branches): x 0..8, y -60..0, a northbound approach segment entering 30;
  - head 50 governs the approach; its state per witness.
  - s (track 1): a passenger car, half-extents 2.5 × 1 × 1, centred on x = 2, heading north.
    At rest with its centre at y -9.2 its front is 0.2 short of the stop line; at y -7.5 its front
    (y -5) is past the line and its body overlaps it.
  Instants 1 s apart from t = 0. Unless a witness says otherwise, the trace declares for s at 30
  that it intends neither a right nor a left turn.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def turns (right left : Bool) : List DeclaredIntent :=
  [{ vehicle := 1, target := 30, values := [("int.right_turn", right), ("int.left_turn", left)] }]

def noTurn : List DeclaredIntent := turns false false

def car (yCm : Int) (v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 2, cm yCm) Build.north (mps v) (cm 250, m 1, m 1)

def moto (yCm : Int) (v : Int) : RoadUser :=
  Build.user 1 [.motorcycle] (m 2, cm yCm) Build.north (mps v) (m 1, cm 40, m 1)

/-- The car along lane 10: centre y (cm) and speed (m/s) per instant. -/
def path (l : List (Int × Int)) (k : Nat) : RoadUser :=
  let (y, v) := l.getD k (0, 0)
  car y v

def laneBoundary : List Vec := [(m 0, m (-60)), (m 4, m (-60)), (m 4, m 0), (m 0, m 0)]
def laneC : Structure := Build.lane 10 laneBoundary Build.north (enters := some 30)

def lineAt (y0 y1 x1 : Int) (marks : List RegionId) : Structure :=
  { Build.rect 20 .stopLine (m 0) (cm y0) (m x1) (cm y1) with
      markedBy := some .pavement, entranceOf := marks, entranceObserved := true }

def stopLine (marks : List RegionId) : Structure := lineAt (-650) (-600) 4 marks

def crosswalk (marks : List RegionId) : Structure :=
  { Build.rect 21 .crosswalk (m (-12)) (m (-4)) (m 16) (m 0) with
      marked := some true, entranceOf := marks, entranceObserved := true }

def xing : Structure := Build.rect 30 .intersection (m (-12)) (m 0) (m 16) (m 20)

def roadway15 : Structure :=
  { Build.rect 15 .roadway (m 0) (m (-60)) (m 8) (m 0) with
      lane := some { direction := some Build.north, entersIntersection := some 30 } }

def head (id : DeviceId) (gov : List RegionId) (i : SignalIndication) : Device :=
  Build.signal id gov [i]

def mkTrace (n : Nat) (u : Nat → RoadUser) (structs : List Structure) (devs : Nat → List Device)
    (intents : List DeclaredIntent := noTurn) (dt : Q := Units.seconds 1)
    (assumptions : List (AsmId × Bool) := []) : Trace :=
  Build.trace n 0 dt fun k t =>
    Build.scene t (some 1) [u k] structs (devs k) (intents := intents) (assumptions := assumptions)

/-- At rest 0.2 short of the line, then past it. -/
def passLine : List (Int × Int) := [(-920, 0), (-920, 0), (-750, 2)]

def fullMarks : List Structure := [laneC, stopLine [10], crosswalk [10], xing]

/-- `forbid` (violated): s, a passenger car, halts at the pavement stop line of lane c under a head displaying circular_red alone, then moves on and passes the line straight ahead while the head still displays the red alone; no turn is declared and no other road user is in the scene. -/
def forbidTrace : Trace :=
  mkTrace 3 (path passLine) fullMarks fun _ => [head 50 [10] .circularRed]

/-- `permit` (compliant): s halts at the stop line under the red alone and stays at rest short of the line while the head displays the red alone. -/
def permitTrace : Trace :=
  mkTrace 3 (path [(-920, 0), (-920, 0), (-920, 0)]) fullMarks fun _ => [head 50 [10] .circularRed]

/-- `idle` (not_applicable): s passes the stop line while the head governing c displays circular_green. -/
def idleTrace : Trace :=
  mkTrace 3 (path passLine) fullMarks fun _ => [head 50 [10] .circularGreen]

/-- `blind` (unknown): s passes the stop line while the state of the head governing c is not observed. -/
def blindTrace : Trace :=
  mkTrace 3 (path passLine) fullMarks fun _ => [head 50 [10] .circularRed]

/-- Lane 10 as the rightmost (and only) lane of its direction, on highway 40. -/
def laneRight : Structure :=
  { Build.lane 10 laneBoundary Build.north (ordinal := some 1) (count := some 1) (enters := some 30) with
      ways := some [40] }

/-- `branch_1` (not_applicable): s halted at the stop line in the rightmost lane, a right turn is declared for it at x, the intersecting highway is undivided and two-way, no other road user is present; s passes the line and turns right under the red alone (NRS_484B_307_8c case turn_on_red holds). -/
def branch_1Trace : Trace :=
  let u : Nat → RoadUser := fun k =>
    if k < 3 then path passLine k
    else Build.user 1 [.motorVehicle] (m 4, m 3) Build.east (mps 3) (cm 250, m 1, m 1)
  mkTrace 4 u
    [ laneRight, stopLine [10]
    , { xing with ways := some [40, 41] }
    , Build.rect 40 .highway (m (-4)) (m (-60)) (m 8) (m 60)
    , Build.rect 41 .highway (m (-60)) (m 0) (m 60) (m 20) ]
    (fun _ => [head 50 [10] .circularRed]) (turns true false)

/-- `branch_2` (not_applicable): s, a motorcycle, has waited at rest at the stop line while the other approaches' heads rose to green more times than the stated cycles, its head staying red alone; it proceeds straight (NRS_484B_307_8d case proceed_after_two_cycles holds). -/
def branch_2Trace : Trace :=
  let west := Build.lane 11 [(m (-60), m 4), (m (-12), m 4), (m (-12), m 8), (m (-60), m 8)] Build.east
    (enters := some 30)
  let east := Build.lane 12 [(m 16, m 12), (m 60, m 12), (m 60, m 16), (m 16, m 16)] Build.west
    (enters := some 30)
  -- Observations 50 ms apart, the motorcycle's yaw rate observed (zero: it goes straight); the
  -- trace declares that no device prohibits its manoeuvre.
  -- k 0: s arriving, its head yellow; k 1: s at rest 0.2 short of the line as its head turns red;
  -- k 2 … 12: the cross approaches' head alternates green (even) and red (odd): six rises;
  -- k 13: s proceeds, entering the line and x together.
  let u : Nat → RoadUser := fun k =>
    Build.withKin (if k == 0 then moto (-370) 2 else if k < 13 then moto (-170) 0 else moto 0 3)
      fun kin => { kin with yawRate := some (Units.degrees 0) }
  mkTrace 14 u [laneC, lineAt (-50) 0 4 [10], xing, west, east]
    (fun k => [ head 50 [10] (if k == 0 then .circularYellow else .circularRed)
              , head 51 [11, 12] (if decide (2 ≤ k) && k % 2 == 0 then .circularGreen else .circularRed) ])
    (dt := Units.milliseconds 50) (assumptions := [("asm.no_turn_prohibiting_device", true)])

/-- `branch_3` (violated): no lane; s approaches on roadway segment 15 recorded as entering x, under
    a red head governing it, and passes the stop line marking the segment. -/
def branch_3Trace : Trace :=
  mkTrace 3 (path passLine) [roadway15, lineAt (-650) (-600) 8 [15], xing]
    fun _ => [head 50 [15] .circularRed]

/-- `branch_4` (not_applicable): s occupies lane 10 (head green) inside roadway segment 15 (head
    red), both entering x; the lane is the carrier, so the roadway's red does not engage the rule. -/
def branch_4Trace : Trace :=
  mkTrace 3 (path passLine) [laneC, roadway15, lineAt (-650) (-600) 8 [10, 15], xing]
    fun _ => [head 50 [10] .circularGreen, head 51 [15] .circularRed]

/-- `branch_5` (violated): no stop line; s halts short of the crosswalk marking lane 10 and enters
    it under the red alone. -/
def branch_5Trace : Trace :=
  mkTrace 3 (path [(-670, 0), (-670, 0), (-550, 2)]) [laneC, crosswalk [10], xing]
    fun _ => [head 50 [10] .circularRed]

/-- `branch_6` (violated): neither stop line nor crosswalk; s halts at the edge of x and enters x
    from lane 10 under the red alone. -/
def branch_6Trace : Trace :=
  mkTrace 3 (path [(-270, 0), (-270, 0), (-150, 2)]) [laneC, xing]
    fun _ => [head 50 [10] .circularRed]

/-- `branch_7` (compliant): s passes the stop line under green; the head turns red as it enters the
    crosswalk beyond the line: the stop line is the mark, already passed. -/
def branch_7Trace : Trace :=
  mkTrace 3 (path [(-920, 2), (-750, 2), (-550, 2)]) fullMarks
    fun k => [head 50 [10] (if k < 2 then .circularGreen else .circularRed)]

/-- `branch_8` (compliant): no stop line; s passes the crosswalk under green; the head turns red as
    it enters x: the crosswalk is the mark, already passed. -/
def branch_8Trace : Trace :=
  mkTrace 3 (path [(-670, 2), (-550, 2), (-180, 2)]) [laneC, crosswalk [10], xing]
    fun k => [head 50 [10] (if k < 2 then .circularGreen else .circularRed)]

/-- `branch_9` (compliant): s occupies lane 10 inside roadway segment 15, both under the red; the
    stop line marks only the roadway and the crosswalk marks the lane; s crosses the roadway's line
    and stays short of the crosswalk: through its lane, its carrier, it has not passed its mark. -/
def branch_9Trace : Trace :=
  mkTrace 3 (path passLine) [laneC, roadway15, lineAt (-650) (-600) 8 [15], crosswalk [10], xing]
    fun _ => [head 50 [10, 15] .circularRed]

/-- `branch_10` (compliant): s straddles lane 10 (head red alone) and lane 13 beside it (x 4..8,
    head green), both entering x; the stop line marks only lane 13 and the crosswalk lane 10; s
    crosses lane 13's line and stays short of the crosswalk: lane 13, under green, is no carrier of
    the duty, and through lane 10 its mark is not passed. -/
def branch_10Trace : Trace :=
  let lane13 := Build.lane 13 [(m 4, m (-60)), (m 8, m (-60)), (m 8, m 0), (m 4, m 0)] Build.north
    (enters := some 30)
  let u : Nat → RoadUser := fun k =>
    let (y, v) := passLine.getD k (0, 0)
    Build.user 1 [.motorVehicle] (m 4, cm y) Build.north (mps v) (cm 250, m 1, m 1)
  mkTrace 3 u [laneC, lane13, lineAt (-650) (-600) 8 [13], crosswalk [10], xing]
    fun _ => [head 50 [10] .circularRed, head 52 [13] .circularGreen]

/-- `purpose_device_instruction_on` (violated): The forbid scene: s halts at the stop line and then passes it straight ahead while the head governing c displays circular_red alone. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with no traffic signal head in the scene: s halts at the stop line and then passes it. -/
def purpose_device_instruction_offTrace : Trace :=
  mkTrace 3 (path passLine) fullMarks fun _ => []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_307_8a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch_1Trace .notApplicable (window := some (2000, 3000))
  , witness "branch_2" branch_2Trace .notApplicable (window := some (650, 650))
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_307_8a_o2
