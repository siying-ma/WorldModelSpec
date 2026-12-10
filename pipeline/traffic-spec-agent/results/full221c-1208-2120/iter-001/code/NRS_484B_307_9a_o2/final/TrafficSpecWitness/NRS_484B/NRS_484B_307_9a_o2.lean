/-
  Witnesses for NRS_484B_307_9a_o2.

  Geometry (metres, +x east, +y north), the same map in every witness:
    intersection 100: the square (0,0)–(20,20);
    lane 10: northbound approach x 10–14, y −60–0, enters 100; crosswalk 300 across it,
      x 0–20, y −4–0, marking the entrance of lane 10;
    lane 20: eastbound approach x −60–0, y 4–8, enters 100; crosswalk 301, x −4–0, y 0–20,
      marking the entrance of lane 20;
    lane 30: westbound approach x 20–60, y 12–16, enters 100; crosswalk 302, x 20–24, y 0–20,
      marking the entrance of lane 30;
    signal head 500 governs lane 10 only; what it shows is the witness's.
  Road users: s (track 1) a car (half extents 2.4 × 0.9 m) or a motorcycle (1.1 × 0.4 m);
  pedestrian 2 (half extents 0.25 × 0.25 m) walking at 1 m/s; car 3 in branch_2.
  Instants one second apart. Both assumptions are declared true in every scene.
  Against the reading: pedestrian horizon 3 s / clearance 3 m, conflict horizon 3 s / clearance
  2.5 m, response deceleration 1.5 m/s², halt tolerance 0.1 m/s.
    forbid: s at 8 m/s from y −14.5, pedestrian on crosswalk 300 from x 14 westward on y −3.6:
      closest approach in 1.37 s at 0.63 m (k 0) and in 0.37 s at 0.63 m (k 1); s does not slow.
    permit: s brakes at 4 m/s² (k 0, 1) and stands at y −6.5 (k 2, 3): at k 2 the pedestrian
      passes 2.9 m from its centre (below 3 m) while s is at rest.
    idle: head 500 shows circular_red alone; s stands at y −6.5.
    blind: forbid with the head's state masked.
    no_effect_1_complied: motorcycle s turns left on a green left arrow (enters 100 at k 1 from
      lane 10 under the arrow), heading west at 6 m/s at y 8 in k 2, 3; pedestrian on crosswalk 301
      walking north: closest approach 2.63 m within 1.6 s; s does not slow.
    no_effect_1_broken: motorcycle s goes straight north through 100 at 6 m/s on the left arrow,
      without stopping; the pedestrian on crosswalk 301 stays 14 m to the side.
    branch_1 (violated): within limb from an entry observation — head 500 shows circular_red alone
      at k 0, the right arrow joins at k 1, when s straddles lane 10 and the intersection (its
      entry); at k 2 s is wholly in 100 heading east and closes on a pedestrian on crosswalk 302 to
      0.24 m within 1.76 s without slowing.
    branch_2 (violated): other traffic within the intersection — car 3 crosses 100 westward at
      6 m/s on y 2 while s approaches on lane 10 at 8 m/s under the right arrow: closest approach
      1.2 m (below 2.5 m) within 1.16 s; s does not slow.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_9a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_9a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asms : List (AsmId × Bool) :=
  [("asm.lawful_presence_in_adjacent_crosswalk", true), ("asm.lawful_use_of_intersection", true)]

def carExtent : Q × Q × Q := (cm 240, cm 90, cm 75)
def motoExtent : Q × Q × Q := (cm 110, cm 40, cm 70)
def pedExtent : Q × Q × Q := (cm 25, cm 25, cm 90)

/-- A road user with its kinematics fully observed. -/
def mover (track : TrackId) (classes : List RoadUserClass) (x y : Q) (heading : Vec) (speed : Q)
    (ext : Q × Q × Q) (accel yaw path : Q) : RoadUser :=
  Build.withKin (Build.user track classes (x, y) heading speed ext (some path)) fun k =>
    { k with accelLongitudinal := some accel, yawRate := some yaw }

def structures : List Structure :=
  [ Build.rect 100 .intersection (m 0) (m 0) (m 20) (m 20)
  , Build.lane 10 [(m 10, m (-60)), (m 14, m (-60)), (m 14, m 0), (m 10, m 0)] Build.north (enters := some 100)
  , { Build.rect 300 .crosswalk (m 0) (m (-4)) (m 20) (m 0) with entranceOf := [10], entranceObserved := true }
  , Build.lane 20 [(m (-60), m 4), (m 0, m 4), (m 0, m 8), (m (-60), m 8)] Build.east (enters := some 100)
  , { Build.rect 301 .crosswalk (m (-4)) (m 0) (m 0) (m 20) with entranceOf := [20], entranceObserved := true }
  , Build.lane 30 [(m 20, m 12), (m 60, m 12), (m 60, m 16), (m 20, m 16)] Build.west (enters := some 100)
  , { Build.rect 302 .crosswalk (m 20) (m 0) (m 24) (m 20) with entranceOf := [30], entranceObserved := true } ]

def head (shows : List SignalIndication) : Device :=
  { Build.signal 500 [10] shows with
    uncovered := some true, inoperative := some false, mounting := some .overhead }

def redRightArrow : List SignalIndication := [.circularRed, .greenArrow .right]
def redLeftArrow : List SignalIndication := [.circularRed, .greenArrow .left]

def sceneOf (t : Timestamp) (users : List RoadUser) (shows : List SignalIndication) : Scene :=
  Build.scene t (some 1) users structures [head shows] (assumptions := asms)

/-- The pedestrian on crosswalk 300, walking west on y −3.6 from x 14. -/
def pedOn300 (k : Nat) : RoadUser :=
  mover 2 [.pedestrian] (cm (1400 - 100 * (k : Int))) (cm (-360)) Build.west (Units.metresPerSecond 1)
    pedExtent Q.zero Q.zero (m k)

/-- `forbid` (violated): Car s turns right on a green right arrow with circular red, toward a crosswalk on which a pedestrian walks; s closes on the pedestrian within the pedestrian conflict horizon to below its clearance without slowing. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ mover 1 [.motorVehicle] (m 12) (cm (-1450 + 800 * (k : Int))) Build.north (Units.metresPerSecond 8)
          carExtent Q.zero Q.zero (m (8 * (k : Int)))
      , pedOn300 k ]
      redRightArrow

/-- `permit` (compliant): The same scene, but s brakes at more than p.conflict_response_deceleration and halts until the pedestrian has crossed. -/
def permitTrace : Trace :=
  let ys : List Int := [-1450, -850, -650, -650]
  let vs : List Int := [8, 4, 0, 0]
  let as : List Int := [-4, -4, 0, 0]
  let ps : List Int := [0, 6, 8, 8]
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ mover 1 [.motorVehicle] (m 12) (cm (ys.getD k 0)) Build.north (Units.metresPerSecond (vs.getD k 0))
          carExtent (Units.metresPerSecondSq (as.getD k 0)) Q.zero (m (ps.getD k 0))
      , pedOn300 k ]
      redRightArrow

/-- `idle` (not_applicable): The head governing s's lane displays circular_red alone; s waits on its lane. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ mover 1 [.motorVehicle] (m 12) (cm (-650)) Build.north Q.zero carExtent Q.zero Q.zero Q.zero
      , pedOn300 k ]
      [.circularRed]

/-- `blind` (unknown): As forbid, but the state of the traffic signal head is unobserved. -/
def blindTrace : Trace := forbidTrace

/-- `no_effect_1_complied` (violated): A motorcycle s, under steady red with a green left arrow, does not take the paragraph (b) movement and turns left on the arrow; it closes on a pedestrian on the adjacent crosswalk within the pedestrian conflict horizon to below its clearance without slowing. -/
def no_effect_1_compliedTrace : Trace :=
  let xs : List Int := [12, 12, 8, 2]
  let ys : List Int := [-4, 2, 8, 8]
  let hs : List Vec := [Build.north, Build.north, Build.west, Build.west]
  let yaws : List Int := [0, 0, 90, 0]
  let ps : List Int := [0, 6, 14, 20]
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ mover 1 [.motorcycle] (m (xs.getD k 0)) (m (ys.getD k 0)) (hs.getD k Build.north)
          (Units.metresPerSecond 6) motoExtent Q.zero (Units.degrees (yaws.getD k 0)) (m (ps.getD k 0))
      , mover 2 [.pedestrian] (m (-2)) (m (7 + (k : Int))) Build.north (Units.metresPerSecond 1)
          pedExtent Q.zero Q.zero (m k) ]
      redLeftArrow

/-- `no_effect_1_broken` (compliant): A motorcycle s proceeds straight on steady red with a green left arrow without meeting paragraph (b)'s waiting conditions, and no pedestrian or other traffic comes within the conflict horizon and clearance of it, so none is owed a yield. -/
def no_effect_1_brokenTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ mover 1 [.motorcycle] (m 12) (m (-4 + 6 * (k : Int))) Build.north (Units.metresPerSecond 6)
          motoExtent Q.zero Q.zero (m (6 * (k : Int)))
      , mover 2 [.pedestrian] (m (-2)) (m (7 + (k : Int))) Build.north (Units.metresPerSecond 1)
          pedExtent Q.zero Q.zero (m k) ]
      redLeftArrow

/-- `branch_1` (violated): the within limb from the entry observation itself — the right arrow
    joins the red as s straddles lane 10 and the intersection; inside, s closes on a pedestrian on
    crosswalk 302 without slowing. -/
def branch_1Trace : Trace :=
  let xs : List Int := [1200, 1200, 1500]
  let ys : List Int := [-400, 100, 500]
  let hs : List Vec := [Build.north, Build.north, Build.east]
  let yaws : List Int := [0, 0, 90]
  let ps : List Int := [0, 5, 10]
  let shows : List (List SignalIndication) := [[.circularRed], redRightArrow, redRightArrow]
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ mover 1 [.motorVehicle] (cm (xs.getD k 0)) (cm (ys.getD k 0)) (hs.getD k Build.north)
          (Units.metresPerSecond 4) carExtent Q.zero (Units.degrees (yaws.getD k 0)) (m (ps.getD k 0))
      , mover 2 [.pedestrian] (m 22) (m (9 - (k : Int))) Build.south (Units.metresPerSecond 1)
          pedExtent Q.zero Q.zero (m k) ]
      (shows.getD k [])

/-- `branch_2` (violated): other traffic lawfully using the intersection — car 3 crosses it in
    front of s, which approaches under the right arrow without slowing. -/
def branch_2Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    sceneOf t
      [ mover 1 [.motorVehicle] (m 12) (m (-8)) Build.north (Units.metresPerSecond 8)
          carExtent Q.zero Q.zero Q.zero
      , mover 3 [.motorVehicle] (m 18) (m 2) Build.west (Units.metresPerSecond 6)
          carExtent Q.zero Q.zero Q.zero ]
      redRightArrow

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_9a_o2"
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
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .violated
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .compliant
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.NRS_484B_307_9a_o2
