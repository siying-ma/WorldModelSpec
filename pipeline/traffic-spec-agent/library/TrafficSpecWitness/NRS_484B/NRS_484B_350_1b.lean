/-
  Witnesses for NRS_484B_350_1b.

  Geometry (every figure the witness's own): highway 1 spans x ∈ [-100, 300], y ∈ [-15, 15]
  (sidewalks included); roadway 2, a travel region lying on it (`ways = [1]`), spans
  y ∈ [-8, 8]. The vehicle (track 1, motor vehicle, half-extent 2.5 × 1 m) runs east along
  y = -4, on the roadway and the highway. A school crossing guard's direction (device 1, role
  school_crossing_guard) governs roadway 2; its indication is set per instant. Pedestrians
  (tracks 2 and 3, half-extent 0.3 m) walk north across the highway at x = 30 and x = 22.
  Instants are 1 s apart from t = 0; each witness names its whole trace as its window, since the
  rule looks back to the halt made for the guard. Speeds: at rest 0 (≤ the 0.1 m/s tolerance by a
  clear margin), creeping 1.2 m/s, driving 10–12 m/s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_350_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_350_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The value at instant `k` of a per-instant list (zero past its end). -/
def pick (xs : List Q) (k : Nat) : Q := xs.getD k Q.zero

def highway : Structure := Build.rect 1 .highway (m (-100)) (m (-15)) (m 300) (m 15)
def roadway : Structure := { Build.rect 2 .roadway (m (-100)) (m (-8)) (m 300) (m 8) with ways := some [1] }
def structures : List Structure := [highway, roadway]

/-- The school crossing guard's direction, governing the roadway. -/
def guard (ind : HumanIndication) : Device :=
  { Build.device 1 .humanDirection [2] (some (m 22, m 0)) with
    humanRole := some .schoolCrossingGuard
    humanIndication := some ind }

def vehicle (x v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m (-4)) Build.east v (cm 250, cm 100, cm 75)

def walker (track : TrackId) (x y v : Q) : RoadUser :=
  Build.user track [.pedestrian] (x, y) Build.north v (cm 30, cm 30, cm 90)

/-- A child walking north on the roadway of the highway, y = -3 + k. -/
def child (k : Nat) : RoadUser := walker 2 (m 30) (m (-3 + (k : Int))) (Units.metresPerSecond 1)

/-- Three instants: the guard shows `stop` at the first, then `proceed`; the child stays on the
    highway; the vehicle at `xs`/`vs`. -/
def guardScene (xs vs : List Q) (withChild : Bool := true) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (vehicle (pick xs k) (pick vs k) :: (if withChild then [child k] else []))
      structures
      [guard (if k = 0 then .stop else .proceed)]

/-- `forbid` (violated): A vehicle halted for a school crossing guard's stop sign; the guard turns to proceed while children are still walking on the roadway of the highway, and the vehicle moves on. -/
def forbidTrace : Trace :=
  guardScene [m 0, m 0, m 5] [m 0, m 0, Units.metresPerSecond 10]

/-- `permit` (compliant): The vehicle stays at rest until no pedestrian, the guard included, overlaps the highway, and then moves on. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let y : Q := m (12 + 2 * (k : Int))   -- 12, 14 on the highway; 16, 18 clear of its edge at 15
    Build.scene t (some 1)
      [ vehicle (pick [m 0, m 0, m 0, m 5] k) (pick [m 0, m 0, m 0, Units.metresPerSecond 10] k)
      , walker 2 (m 30) y (Units.metresPerSecond 2)
      , walker 3 (m 22) y (Units.metresPerSecond 2) ]   -- the guard, tracked as a pedestrian
      structures
      [guard (if k = 0 then .stop else .proceed)]

/-- `idle` (not_applicable): A vehicle drives along a highway where no school crossing guard directs traffic. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle (m (-20 + 10 * (k : Int))) (Units.metresPerSecond 10), child k ]
      structures
      [ ]

/-- `blind` (unknown): As in forbid, but the class of the road users walking on the highway is not observed, so whether persons remain on it is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): After halting for the guard, the vehicle moves on with no pedestrian in the scene at all. -/
def branch_1Trace : Trace :=
  guardScene [m 0, m 5, m 15] [m 0, Units.metresPerSecond 10, Units.metresPerSecond 10] (withChild := false)

/-- `branch_2` (not_applicable): A vehicle passes a school crossing guard who directs proceed throughout, without having halted for a stop direction: no stop was made, so the vehicle does not proceed after one. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle (m (-20 + 10 * (k : Int))) (Units.metresPerSecond 10), child k ]
      structures
      [guard .proceed]

/-- `branch_3` (not_applicable): the vehicle waits at rest while the guard directs proceed
    throughout, then moves on with a child on the highway: it halted for no stop direction. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle (pick [m 0, m 0, m 5] k) (pick [m 0, m 0, Units.metresPerSecond 10] k), child k ]
      structures
      [guard .proceed]

/-- `branch_4` (not_applicable): the guard directs stop throughout but the vehicle never halts;
    it drives through with a child on the highway: no halt was made, so it does not proceed after one. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ vehicle (m (-20 + 10 * (k : Int))) (Units.metresPerSecond 10), child k ]
      structures
      [guard .stop]

/-- `stop_persons_on_highway_after_guard_stop_halt` (compliant): A vehicle halted for a school crossing guard's stop direction; the guard now shows proceed while a child still walks on the roadway of the highway; the vehicle stays at rest. -/
def stop_persons_on_highway_after_guard_stop_haltTrace : Trace :=
  guardScene [m 0, m 0, m 0] [m 0, m 0, m 0]

/-- `stop_persons_on_highway_after_guard_stop_drive` (violated): The same situation, the vehicle driving on at an urban speed. -/
def stop_persons_on_highway_after_guard_stop_driveTrace : Trace :=
  guardScene [m 0, m 6, m 18] [m 0, Units.metresPerSecond 12, Units.metresPerSecond 12]

/-- `stop_persons_on_highway_after_guard_stop_creep` (violated): The same situation, the vehicle creeping forward at a walking pace. -/
def stop_persons_on_highway_after_guard_stop_creepTrace : Trace :=
  guardScene [m 0, cm 60, cm 180] [m 0, cm 120, cm 120]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (last : Timestamp := 2000) : Scenario :=
  { name := name
    rule := "NRS_484B_350_1b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant (last := 3000)
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["ru.pedestrian"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "stop_persons_on_highway_after_guard_stop_halt" stop_persons_on_highway_after_guard_stop_haltTrace .compliant
  , witness "stop_persons_on_highway_after_guard_stop_drive" stop_persons_on_highway_after_guard_stop_driveTrace .violated
  , witness "stop_persons_on_highway_after_guard_stop_creep" stop_persons_on_highway_after_guard_stop_creepTrace .violated ]

end TrafficSpecWitness.NRS_484B_350_1b
