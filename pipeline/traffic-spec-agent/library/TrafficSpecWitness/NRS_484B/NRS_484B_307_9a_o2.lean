/-
  Witnesses for NRS_484B_307_9a_o2.

  One map for every witness (metres, +x east, +y north):
  - intersection 3: x ∈ [-8, 8], y ∈ [0, 16];
  - lane 1: northbound approach, x ∈ [0, 4], y ∈ [-60, 0], entering 3 (the subject's carrier);
  - lane 7: southbound approach from the north, x ∈ [-4, 0], y ∈ [16, 76], entering 3;
  - lane 2: eastbound approach of the intersecting way, x ∈ [-60, -8], y ∈ [0, 4], entering 3;
  - crosswalk 5: x ∈ [-8, 8], y ∈ [-4, 0], marking the entrance of lane 1 (near side);
  - crosswalk 6: x ∈ [-8, 8], y ∈ [16, 20], marking the entrance of lane 7 (far side);
  - stop line 8: x ∈ [0, 4], y ∈ [-5, -4.5], marking the entrance of lane 1;
  - head 10 governs lane 1; head 11 governs lane 2.
  Track 1 is the subject (a car of half-extents 2.25 × 0.9 m, or a motorcycle of 1.1 × 0.4 m),
  heading north along x = 2; track 2 a pedestrian walking west (half-extent 0.3 m); track 3 a car
  crossing the intersection westward. Observations one second apart. Both assumptions are
  declared true in every scene.

  Against the reading (pedestrian horizon 3 s, clearance 3 m; general horizon 3 s, clearance
  2.5 m; response deceleration 1.5 m/s²; halt tolerance 0.1 m/s), the conflicts below reach
  closest-approach distances of at most 2.3 m (pedestrians) and 0 m (track 3) within 2.2 s, and
  the non-conflicts either do not approach (closest approach in the past) or stay 4 m or more
  apart; the braking subject decelerates at 2 or 3 m/s².
  Every figure here is the witness's own and appears nowhere in the rule.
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

def structures : List Structure :=
  [ Build.rect 3 .intersection (m (-8)) (m 0) (m 8) (m 16)
  , Build.lane 1 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m 0), (m 0, m 0)] Build.north (enters := some 3)
  , Build.lane 7 [(m (-4), m 16), (m 0, m 16), (m 0, m 76), (m (-4), m 76)] Build.south (enters := some 3)
  , Build.lane 2 [(m (-60), m 0), (m (-8), m 0), (m (-8), m 4), (m (-60), m 4)] Build.east (enters := some 3)
  , { Build.rect 5 .crosswalk (m (-8)) (m (-4)) (m 8) (m 0) with entranceOf := [1], entranceObserved := true }
  , { Build.rect 6 .crosswalk (m (-8)) (m 16) (m 8) (m 20) with entranceOf := [7], entranceObserved := true }
  , { Build.rect 8 .stopLine (m 0) (m (-5)) (m 4) (cm (-450)) with entranceOf := [1], entranceObserved := true } ]

def redOnly : List SignalIndication := [.circularRed]
def redRight : List SignalIndication := [.circularRed, .greenArrow .right]
def redLeft : List SignalIndication := [.circularRed, .greenArrow .left]
def greenOnly : List SignalIndication := [.circularGreen]

def sceneOf (t : Timestamp) (users : List RoadUser) (head10 head11 : List SignalIndication) : Scene :=
  Build.scene t (some 1) users structures
    [Build.signal 10 [1] head10, Build.signal 11 [2] head11] (assumptions := asms)

def carHalf : Q × Q × Q := (cm 225, cm 90, cm 75)
def motoHalf : Q × Q × Q := (cm 110, cm 40, cm 70)

/-- The subject at (2, y) heading north at speed `v` with longitudinal acceleration `a`. -/
def subj (classes : List RoadUserClass) (half : Q × Q × Q) (y v a : Q) : RoadUser :=
  Build.withKin (Build.user 1 classes (m 2, y) Build.north v half)
    (fun k => { k with accelLongitudinal := some a })

/-- The pedestrian at (x, y) heading west at speed `v`. -/
def ped (x y v : Q) : RoadUser :=
  Build.user 2 [.pedestrian] (x, y) Build.west v (cm 30, cm 30, cm 90)

def walk : Q := Units.micrometresPerSecond 1500000

def pick (xs : List Q) (k : Nat) : Q := xs.getD k Q.zero

/-- `forbid` (violated): Car s turns right on a green right arrow with circular red, toward a crosswalk on which a pedestrian walks; s closes on the pedestrian within the pedestrian conflict horizon to below its clearance without slowing. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ subj [.motorVehicle] carHalf (pick [cm (-1070), cm (-570), cm (-70)] k) (Units.metresPerSecond 5) (Units.metresPerSecondSq 0)
      , ped (pick [cm 650, cm 500, cm 350] k) (cm (-360)) walk ]
      redRight redOnly

/-- `permit` (compliant): The same scene, but s brakes at more than p.conflict_response_deceleration and halts until the pedestrian has crossed. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ subj [.motorVehicle] carHalf
          (pick [cm (-1070), cm (-720), cm (-620), cm (-620), cm (-620), cm (-620)] k)
          (pick [Units.metresPerSecond 5, Units.metresPerSecond 2] k)
          (pick [Units.metresPerSecondSq (-3), Units.metresPerSecondSq (-3)] k)
      , ped (pick [cm 650, cm 500, cm 350, cm 200, cm 50, cm (-100)] k) (cm (-360)) walk ]
      redRight redOnly

/-- `idle` (not_applicable): The head governing s's lane displays circular_red alone; s waits on its lane. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ subj [.motorVehicle] carHalf (cm (-620)) (Units.metresPerSecond 0) (Units.metresPerSecondSq 0)
      , ped (pick [cm 650, cm 500, cm 350] k) (cm (-360)) walk ]
      redOnly redOnly

/-- `blind` (unknown): As forbid, but the state of the traffic signal head is unobserved. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): A motorcycle s has been at rest at the stop line of its approach lane since the steady red with a green left arrow began, the head keeping that indication while the green indications of the intersecting way's heads began twice; s then moves off straight ahead into the intersection, and as a pedestrian on the adjacent crosswalk comes within the pedestrian conflict horizon and below its clearance, s decelerates at more than p.conflict_response_deceleration: the case of paragraph (b) holds and s yields. -/
def branch_1Trace : Trace :=
  Build.trace 13 0 (Units.seconds 1) fun k t =>
    let ys := [cm (-620), cm (-620), cm (-620), cm (-620), cm (-620), cm (-620), cm (-620), cm (-620),
               cm (-520), cm (-420), cm (-420), cm (-120), cm 200]
    let vs := [m 0, m 0, m 0, m 0, m 0, m 0, m 0, m 0,
               Units.metresPerSecond 2, m 0, m 0, Units.metresPerSecond 3, Units.metresPerSecond 3]
    let as := [m 0, m 0, m 0, m 0, m 0, m 0, m 0, m 0, Units.metresPerSecondSq (-2), m 0, m 0, m 0, m 0]
    let px := [cm 550, cm 550, cm 550, cm 550, cm 550, cm 550, cm 550, cm 550,
               cm 400, cm 250, cm 100, cm (-50), cm (-200)]
    let pv := if k < 8 then m 0 else walk
    let h11 := if k == 2 || k == 3 || k == 5 || k == 6 then greenOnly else redOnly
    sceneOf t
      [ subj [.motorcycle] motoHalf (pick ys k) (pick vs k) (pick as k)
      , ped (pick px k) (cm (-200)) pv ]
      (if k == 0 then redOnly else redLeft) h11

/-- `branch_2` (violated): A motorcycle s, under steady red with a green left arrow, proceeds straight ahead from its approach lane without having stopped and waited as paragraph (b) requires, so its case does not hold, and it closes on a pedestrian on the adjacent crosswalk within the pedestrian conflict horizon to below its clearance without slowing. -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ subj [.motorcycle] motoHalf (pick [cm (-1200), cm (-400), cm 400, cm 1200] k)
          (Units.metresPerSecond 8) (Units.metresPerSecondSq 0)
      , ped (pick [cm 600, cm 600, cm 600, cm 450] k) (m 18) (if k < 2 then m 0 else walk) ]
      (if k == 0 then redOnly else redLeft) redOnly

/-- `branch_3` (violated): car s reaches the intersection under circular red alone; the green
    right arrow lights at the observation at which s enters the intersection, and within it s
    closes on car 3 crossing the intersection, within the conflict horizon to below the conflict
    clearance, without slowing (the latest entry, not the observation before it, selects the
    carrier; other traffic lawfully using the intersection). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [ subj [.motorVehicle] carHalf (pick [cm (-750), cm (-150), cm 450] k)
          (Units.metresPerSecond 6) (Units.metresPerSecondSq 0)
      , Build.user 3 [.motorVehicle] (pick [m 13, m 9, m 5] k, m 9) Build.west
          (Units.metresPerSecond 4) carHalf ]
      (if k == 0 then redOnly else redRight) redOnly

def witness (name : String) (τ : Trace) (expected : Verdict) (lastMs : Nat)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_9a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastMs)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 2000
  , witness "permit" permitTrace .compliant 5000
  , witness "idle" idleTrace .notApplicable 2000
  , witness "blind" blindTrace (.unknown []) 2000 ["dev.traffic_signal"]
  , witness "branch_1" branch_1Trace .compliant 12000
  , witness "branch_2" branch_2Trace .violated 3000
  , witness "branch_3" branch_3Trace .violated 2000 ]

end TrafficSpecWitness.NRS_484B_307_9a_o2
