/-
  Witnesses for NRS_484B_307_8a_o1.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
  - lane 10 (the carrier c): y ∈ [0, 4], from x = -80 east to its end (x = -4 where a crosswalk
    lies before the intersection, x = 0 where none does), direction east, entering intersection 20;
    lane 11 beside it at y ∈ [4, 8], same direction, also entering 20.
  - intersection 20: x ∈ [0, 20], y ∈ [-12, 20].
  - crosswalk 30: x ∈ [-4, 0] across both lanes; stop line 31 (pavement): x ∈ [-6, -5.5] across
    both lanes (x ∈ [-2.5, -2] where no crosswalk is built); each records which lanes it marks.
  - head 100: a traffic signal governing lanes 10 and 11 unless stated otherwise.
  - the car (track 1, motor vehicle): 4.5 m long, 1.8 m wide, centred on y = 2, heading east;
    one observation per second. Its body is 2.25 m ahead of its reference point.
  Against the reading (stop-point tolerance 5 m, halt speed 0.1 m/s): the approach start is a
  centre at x = -20 (front 11.75 m short of the stop line); the halt is a centre at x = -9 with
  speed 0 (front 0.75 m short of the stop line), or x = -5 (front 2.75 m short of the
  intersection) where nothing marks the lane; moving speeds are at least 1 m/s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- The car, centre at `x` cm east, `v` m/s. -/
def car (x : Int) (v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm x, m 2) Build.east (mps v) (cm 225, cm 90, cm 75)

/-- Lane 10 (c) ending at `endX` cm. -/
def lane10 (endX : Int) : Structure :=
  Build.lane 10 [(m (-80), m 0), (cm endX, m 0), (cm endX, m 4), (m (-80), m 4)] Build.east
    (enters := some 20)
def lane11 (endX : Int) : Structure :=
  Build.lane 11 [(m (-80), m 4), (cm endX, m 4), (cm endX, m 8), (m (-80), m 8)] Build.east
    (enters := some 20)
def inter : Structure := Build.rect 20 .intersection (m 0) (m (-12)) (m 20) (m 20)

def marking (st : Structure) (ls : List RegionId) : Structure :=
  { st with entranceOf := ls, entranceObserved := true }

/-- The crosswalk before the intersection, marking `ls`. -/
def cw (ls : List RegionId) : Structure := marking (Build.rect 30 .crosswalk (m (-4)) (m 0) (m 0) (m 8)) ls
/-- The stop line before the crosswalk, marking `ls`. -/
def sl (ls : List RegionId) : Structure :=
  marking { Build.rect 31 .stopLine (cm (-600)) (m 0) (cm (-550)) (m 8) with markedBy := some .pavement } ls

/-- The layout with a stop line and a crosswalk marking both lanes. -/
def fullLayout : List Structure := [lane10 (-400), lane11 (-400), inter, sl [10, 11], cw [10, 11]]

def redHead : Device := Build.signal 100 [10, 11] [.circularRed]

/-- A trace of the car at the listed (centre cm, speed m/s) samples, one per second. -/
def run (pts : List (Int × Int)) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace pts.length 0 (Units.seconds 1) fun k t =>
    let (x, v) := pts.getD k (0, 0)
    Build.scene t (some 1) [car x v] structs devs

/-- Driving through at 5 m/s: from far upstream into the crosswalk (-500) and the intersection. -/
def throughPts : List (Int × Int) := [(-2000, 5), (-1500, 5), (-1000, 5), (-500, 5), (0, 5), (500, 5)]

/-- `forbid` (violated): A car approaches x on lane c, governed by a head displaying circular_red alone, with a crosswalk recorded as marking c's entrance; it passes from beyond the stop-point tolerance upstream into the crosswalk without its speed ever falling within p.halt_speed_tolerance. -/
def forbidTrace : Trace :=
  run throughPts [lane10 (-400), lane11 (-400), inter, cw [10, 11]] [redHead]

/-- `permit` (compliant): The car halts within p.stop_point_tolerance short of the stop line recorded as marking c, then, the head still displaying circular_red alone, moves on and enters the crosswalk and x for a right turn. -/
def permitTrace : Trace :=
  run [(-2000, 5), (-1500, 5), (-1100, 3), (-900, 0), (-900, 0), (-700, 2), (-500, 2), (-250, 2), (-150, 1), (300, 4)]
    fullLayout [redHead]

/-- `idle` (not_applicable): The head governing c displays circular_green when the car enters the crosswalk and x without halting. -/
def idleTrace : Trace :=
  run throughPts fullLayout [Build.signal 100 [10, 11] [.circularGreen]]

/-- `blind` (unknown): The car enters x under circular_red alone after slowing near a line ahead of it, but which carriers the line and the crosswalk mark is not observed and no halt is recorded at a place known to govern. -/
def blindTrace : Trace :=
  run [(-2000, 5), (-1500, 4), (-1100, 2), (-900, 0), (-900, 0), (-500, 4), (-100, 5), (400, 5)]
    fullLayout [redHead]

/-- The layout of the purpose pair: a stop line marking both lanes, no crosswalk. -/
def purposeLayout : List Structure :=
  [lane10 0, lane11 0, inter,
   marking { Build.rect 31 .stopLine (cm (-250)) (m 0) (cm (-200)) (m 8) with markedBy := some .pavement } [10, 11]]

/-- `purpose_device_instruction_on` (violated): A car on c, governed by a head displaying circular_red alone, with a stop line recorded as marking c, passes from beyond the tolerance upstream over the stop line and into x without halting. -/
def purpose_device_instruction_onTrace : Trace :=
  run throughPts purposeLayout [Build.signal 100 [10] [.circularRed]]

/-- `purpose_device_instruction_off` (not_applicable): The same car makes the same passage without halting, but no head governs c: the red head governs only the neighbouring lane. -/
def purpose_device_instruction_offTrace : Trace :=
  -- the purpose control holds the paired witness to the same scenes without any device: no head
  -- governs c (nor any other lane)
  run throughPts purposeLayout []

/-- `history_boundary` (violated): The recording begins with the car already on c inside the stopping zone of the crosswalk, rolling; it enters the crosswalk under circular_red alone, no halt being recorded. -/
def history_boundaryTrace : Trace :=
  run [(-1000, 3), (-750, 3), (-500, 3), (-350, 2)]
    [lane10 (-400), lane11 (-400), inter, cw [10, 11]] [redHead]

/-- `branch_1` (compliant): No stop line and no crosswalk is recorded as marking c (their entrance lists observed and excluding c); the car halts short of x within the tolerance and then enters x under circular_red alone. -/
def branch_1Trace : Trace :=
  run [(-2000, 5), (-1500, 5), (-1000, 3), (-500, 0), (-500, 0), (-100, 3), (400, 4)]
    [lane10 0, lane11 0, inter,
     -- a stop line across lane 11 only, marking lane 11
     marking { Build.rect 31 .stopLine (cm (-250)) (m 4) (cm (-200)) (m 8) with markedBy := some .pavement } [11],
     -- a crosswalk on the far side of the intersection, marking no carrier
     marking (Build.rect 30 .crosswalk (m 20) (m 0) (m 24) (m 8)) []]
    [redHead]

/-- `branch_2` (not_applicable): the head shows circular red together with a green right arrow (no
    steady red alone); the car drives through without halting. -/
def branch_2Trace : Trace :=
  run throughPts fullLayout [Build.signal 100 [10, 11] [.circularRed, .greenArrow .right]]

/-- `branch_3` (not_applicable): the head is dark; the car drives through without halting. -/
def branch_3Trace : Trace :=
  run throughPts fullLayout [Build.signal 100 [10, 11] [.dark]]

/-- `branch_4` (violated): the car halts at the stop line, backs far upstream (a new approach
    starts), then drives into the crosswalk without halting again; the recording ends before it
    reaches the intersection. A stop line across lane 11 only and a mid-block crosswalk marking
    no carrier lie where the car backs to: they do not end its stopping zone. -/
def branch_4Trace : Trace :=
  run [(-2000, 5), (-1500, 5), (-1100, 2), (-900, 0), (-900, 0), (-1400, 3), (-2000, 0),
       (-1500, 5), (-1000, 5), (-500, 5), (-350, 2)]
    (fullLayout ++
      [ marking { Build.rect 33 .stopLine (cm (-1600)) (m 4) (cm (-1550)) (m 8) with markedBy := some .pavement } [11]
      , marking (Build.rect 34 .crosswalk (m (-24)) (m 0) (m (-21)) (m 8)) [] ])
    [redHead]

/-- `branch_5` (compliant): after the halt at the stop line the car crosses the crosswalk and
    reaches the intersection between two observations, leaving the lane at the same observation. -/
def branch_5Trace : Trace :=
  run [(-2000, 5), (-1500, 5), (-1100, 3), (-900, 0), (-900, 0), (-700, 2), (-100, 5), (400, 5)]
    fullLayout [redHead]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_8a_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 11000)   -- every instant of the trace (no trace here is longer)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.entrance_of"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "the approach start, the car's last observation on c outside the stopping zone upstream of the crosswalk, lies before the first observation of the recording")
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant ]

end TrafficSpecWitness.NRS_484B_307_8a_o1
