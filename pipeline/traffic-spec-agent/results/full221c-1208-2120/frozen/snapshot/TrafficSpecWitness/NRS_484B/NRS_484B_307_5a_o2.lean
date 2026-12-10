/-
  Witnesses for NRS_484B_307_5a_o2.

  Geometry (the witness's own figures, none of them in the rule): intersection 10 is the square
  x, y ∈ [-10, 10]. Lane 20 is the northbound approach x ∈ [0, 4], y ∈ [-60, -10], entering 10;
  lane 21 the eastbound approach x ∈ [-60, -10], y ∈ [-4, 0], entering 10. Crosswalk 30 lies
  across the south approach, x ∈ [-10, 10], y ∈ [-14, -10], marking lane 20's entrance. Head 1
  governs lane 20 (and, in branch_7 only, the intersection itself). Car s (track 1) has
  half-extents 2 × 1 m and drives north on lane 20; car 2 is cross traffic still within the
  intersection, moving slowly; track 3 is a pedestrian. Observations are 1 s apart; the head turns
  from circular red to the green straight-through arrow alone at t = 1 s, so the onset is a
  recorded rise. Against the reading (horizon 3 s, clearance 2.5 m, pedestrian 3 s / 3 m,
  response deceleration 1.5 m/s², halt tolerance 0.1 m/s) the conflicts below close the centres to
  0 m within 1–2.5 s, and the braking scenes decelerate at 4 m/s².
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_5a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_5a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
def cmps (n : Int) : Q := Units.micrometresPerSecond (n * 10000)
def acc (n : Int) : Q := Units.metresPerSecondSq n

-- Binders ↦ tracks: s ↦ 1

def asmId : String := "asm.lawful_presence_in_intersection_or_adjacent_crosswalk"

def intersection : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def laneNorth : Structure :=
  Build.lane 20 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m (-10)), (m 0, m (-10))] Build.north
    (enters := some 10)
def laneEast : Structure :=
  Build.lane 21 [(m (-60), m (-4)), (m (-10), m (-4)), (m (-10), m 0), (m (-60), m 0)] Build.east
    (enters := some 10)
def crosswalk : Structure :=
  { Build.rect 30 .crosswalk (m (-10)) (m (-14)) (m 10) (m (-10)) with
    entranceOf := [20], entranceObserved := true }
def structures : List Structure := [intersection, laneNorth, laneEast, crosswalk]

def red : List SignalIndication := [.circularRed]
def arrow : List SignalIndication := [.greenArrow .straight]
/-- Red for the first observation, the arrow alone from the second on. -/
def phase (k : Nat) : List SignalIndication := if k == 0 then red else arrow
def head (shows : List SignalIndication) : Device := Build.signal 1 [20] shows

/-- A car at a position (cm), heading, speed (cm/s) and longitudinal acceleration (m/s²). -/
def car (track : TrackId) (x y : Int) (h : Vec) (v : Int) (a : Int) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] (cm x, cm y) h (cmps v) (m 2, m 1, cm 75))
    fun k => { k with accelLongitudinal := some (acc a) }
def walker (track : TrackId) (x y : Int) (h : Vec) (v : Int) : RoadUser :=
  Build.user track [.pedestrian] (cm x, cm y) h (cmps v) (cm 30, cm 30, cm 90)

def sceneAt (t : Timestamp) (users : List RoadUser) (devices : List Device)
    (lawful : Bool := true) : Scene :=
  Build.scene t (some 1) users structures devices (assumptions := [(asmId, lawful)])

/-- Car 2 crossing eastward within the intersection, 1 m/s, from x = -1.5 m at t = 0. -/
def crossCar (k : Nat) : RoadUser := car 2 (-150 + 100 * (k : Int)) 0 Build.east 100 0

/-- `forbid` (violated): When the head governing car s's lane begins to show a green straight-through arrow alone, a car of the cross street is still within the intersection; s drives in and closes on it within p.conflict_horizon to below p.conflict_clearance without slowing. -/
def forbidWith (shows : Nat → List SignalIndication) (lawful : Bool := true) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t [car 1 200 (-3500 + 1000 * (k : Int)) Build.north 1000 0, crossCar k]
      [head (shows k)] lawful

def forbidTrace : Trace := forbidWith phase

/-- `permit` (compliant): The same scene, but s brakes at more than p.conflict_response_deceleration and halts until the clearing car has left. -/
def permitS : Nat → RoadUser
  | 0 => car 1 200 (-3500) Build.north 1000 0
  | 1 => car 1 200 (-2500) Build.north 1000 (-4)
  | 2 => car 1 200 (-1700) Build.north 600 (-4)
  | _ => car 1 200 (-1400) Build.north 0 0
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sceneAt t [permitS k, crossCar k] [head (phase k)]

/-- `idle` (not_applicable): The head governing s's lane displays circular_red alone; s waits on its lane. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t [car 1 200 (-1400) Build.north 0 0, crossCar k] [head red]

/-- `blind` (unknown): As forbid, but the state of the traffic signal head is unobserved. -/
def blindTrace : Trace := forbidTrace

/-- branch_1 (violated): s crosses into the intersection at the very observation the arrow comes
    on, its body across the lane's end and the intersection; the cross car is in its path. -/
def branch1Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    sceneAt t
      [ car 1 200 (if k == 0 then -1400 else -1000) Build.north 800 0
      , car 2 (-25 + 100 * (k : Int)) 0 Build.east 100 0 ]
      [head (phase k)]

/-- branch_2 (violated): s brakes on the approach when the arrow comes on, then, wholly inside the
    intersection one observation later, drives at the car that was in the intersection at the onset. -/
def branch2S : Nat → RoadUser
  | 0 => car 1 200 (-2200) Build.north 800 0
  | 1 => car 1 200 (-1400) Build.north 700 (-4)
  | _ => car 1 200 (-700) Build.north 700 0
def branch2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t [branch2S k, car 2 (-100 + 100 * (k : Int)) 0 Build.east 100 0] [head (phase k)]

/-- branch_3 (violated): a pedestrian is on the crosswalk marking s's lane entrance at the onset;
    s drives at it without slowing. -/
def branch3Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    sceneAt t
      [ car 1 200 (-3700 + 1000 * (k : Int)) Build.north 1000 0
      , walker 3 (-175 + 150 * (k : Int)) (-1200) Build.east 150 ]
      [head (phase k)]

/-- branch_4 (compliant): s stands at rest on its lane while a car that was in the intersection at
    the onset heads toward it. -/
def branch4Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    sceneAt t
      [ car 1 200 (-1300) Build.north 0 0
      , car 2 200 (if k == 0 then 400 else -100) Build.south 500 0 ]
      [head (phase k)]

/-- branch_5 (not_applicable): s had already crossed into the intersection on red before the
    recording; when the arrow comes on it still straddles the lane's end and is not facing it. -/
def branch5Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    sceneAt t
      [ car 1 200 (if k == 0 then -1000 else -950) Build.north 50 0
      , car 2 200 (if k == 0 then 100 else -200) Build.south 300 0 ]
      [head (phase k)]

/-- branch_6 (not_applicable): as forbid, but the head shows the green straight-through arrow
    together with a circular red: not the arrow alone. -/
def branch6Trace : Trace :=
  forbidWith fun k => if k == 0 then red else [.circularRed, .greenArrow .straight]

/-- branch_7 (not_applicable): the arrow head governs lane 20 and the intersection itself; s
    enters the intersection from lane 21, whose own head shows red. -/
def branch7Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    sceneAt t
      [ car 1 (if k == 0 then -1400 else -1000) (-200) Build.east 800 0, crossCar k ]
      [ Build.signal 1 [20, 10] (phase k), Build.signal 2 [21] red ]

/-- branch_8 (compliant): as forbid, but the scene declares the cross car's presence not lawful. -/
def branch8Trace : Trace := forbidWith phase false

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Timestamp)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_5a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 2000
  , witness "permit" permitTrace .compliant 3000
  , witness "idle" idleTrace .notApplicable 2000
  , witness "blind" blindTrace (.unknown []) 2000 ["dev.traffic_signal"]
  , witness "branch_1" branch1Trace .violated 1000
  , witness "branch_2" branch2Trace .violated 2000
  , witness "branch_3" branch3Trace .violated 1000
  , witness "branch_4" branch4Trace .compliant 1000
  , witness "branch_5" branch5Trace .notApplicable 1000
  , witness "branch_6" branch6Trace .notApplicable 2000
  , witness "branch_7" branch7Trace .notApplicable 1000
  , witness "branch_8" branch8Trace .compliant 2000 ]

end TrafficSpecWitness.NRS_484B_307_5a_o2
