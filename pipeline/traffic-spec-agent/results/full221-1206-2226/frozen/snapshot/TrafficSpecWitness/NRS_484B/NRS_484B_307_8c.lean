/-
  Witnesses for NRS_484B_307_8c.

  Geometry (metres, +x east, +y north). Every figure here is the witness's own.
  - Highways: h1 (id 1) north–south, x ∈ [−8, 8]; h2 (id 2) east–west, y ∈ [−8, 8]. The
    intersection x (id 3) is the square [−8, 8]², lying on both.
  - Layout A (right turn): two northbound lanes of h1 south of x, c (id 4, x ∈ [4, 8], ordinal 2 of
    2, the rightmost) and c' (id 5, x ∈ [0, 4], ordinal 1 of 2), both entering x; a pavement stop
    line (id 11) at y ∈ [−9, −8.6] marking both. h2 two-way: eastbound approach e_in (id 7, west of
    x) and exit e_out (id 8, east of x), westbound approach w_in (id 9, east of x) and exit w_out
    (id 10, west of x); a marked crosswalk (id 12) at x ∈ [8, 12] across h2, marking w_in's entrance.
    Devices: the red head (1) on c and c', a green head (2) on e_in and w_in, a pedestrian head (3)
    directing the crosswalk.
  - Subject (track 1, a car, half-length 2.25 m, half-width 0.9 m), sampled every 50 ms: at rest at
    (6, −11.5) for k = 0..9 (front 0.25 m short of the stop line), then 4 m/s north (enters x at
    k = 16), turns right in one sample at k = 38 (yaw −1800 °/s, −90°), then 4 m/s east at
    y = −5.9; it leaves x at k = 59; 61 scenes.
  - forbid/blind: a pedestrian (track 2) walking north at 1.5 m/s along x = 11.6 on the crosswalk
    under walk, on a collision course with the subject from k = 38 on (closest approach 0 m at
    1 s from k = 45), while the subject moves at constant speed.
  - purpose_device_instruction_on/off: a car (track 2) eastbound at 8 m/s along y = −4 from e_in
    under green, on a collision course with the northbound subject from k = 10 (closest approach
    0 m in 1.825 s); off: the same scenes with no device at all (the gate's paired control of the
    device_instruction purpose requires the second witness to hold no device), so no head governs c.
  - Layout B (branch_1, left turn): h1 a one-way northbound roadway (id 6) south of x with lanes
    cL (id 4, ordinal 1 of 2) and cR (id 5); h2 one-way westbound: approach roadway east of x (id 7,
    green head) and exit roadway west of x (id 8). The subject halts at (−4, −11.5), proceeds into
    x, stands at (−4, −6.1) from k = 37 to 77 while a westbound car (track 2, 8 m/s, y = −4) is on a
    closest approach of 2.1 m to it, then turns left (yaw +1800 °/s at k = 78) and leaves x at
    k = 109; 111 scenes.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n

-- Binders ↦ tracks: s ↦ 1

def carExt : Q × Q × Q := (cm 225, cm 90, cm 75)
def pedExt : Q × Q × Q := (cm 30, cm 30, cm 90)
def v4 : Q := Units.metresPerSecond 4
def v8 : Q := Units.metresPerSecond 8
def walkSpeed : Q := Units.centimetres 150

def car (track : TrackId) (pos : Vec) (heading : Vec) (speed yaw : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] pos heading speed carExt) fun kk =>
    { kk with yawRate := some yaw, accelLongitudinal := some Q.zero }

def pedestrian (track : TrackId) (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user track [.pedestrian] pos heading speed pedExt

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def laneOn (id : RegionId) (b : List Vec) (dir : Vec) (left right : Option RegionId) (ord cnt : Nat)
    (enters : Option RegionId) (way : RegionId) : Structure :=
  { Build.lane id b dir left right (some ord) (some cnt) none enters enters.isNone with ways := some [way] }

-- ---------------------------------------------------------------------------------------------
-- Layout A
-- ---------------------------------------------------------------------------------------------
def hwyNS : Structure := Build.rect 1 .highway (m (-8)) (m (-60)) (m 8) (m 60)
def hwyEW : Structure := Build.rect 2 .highway (m (-60)) (m (-8)) (m 60) (m 8)
def junction : Structure := { Build.rect 3 .intersection (m (-8)) (m (-8)) (m 8) (m 8) with ways := some [1, 2] }

def laneC : Structure := laneOn 4 (box (m 4) (m (-60)) (m 8) (m (-8))) Build.north (some 5) none 2 2 (some 3) 1
def laneC2 : Structure := laneOn 5 (box (m 0) (m (-60)) (m 4) (m (-8))) Build.north none (some 4) 1 2 (some 3) 1
def eIn : Structure := laneOn 7 (box (m (-60)) (m (-8)) (m (-8)) (m 0)) Build.east none none 1 1 (some 3) 2
def eOut : Structure := laneOn 8 (box (m 8) (m (-8)) (m 60) (m 0)) Build.east none none 1 1 none 2
def wIn : Structure := laneOn 9 (box (m 8) (m 0) (m 60) (m 8)) Build.west none none 1 1 (some 3) 2
def wOut : Structure := laneOn 10 (box (m (-60)) (m 0) (m (-8)) (m 8)) Build.west none none 1 1 none 2
def stopA : Structure :=
  { Build.rect 11 .stopLine (m 0) (cm (-900)) (m 8) (cm (-860)) with
    entranceOf := [4, 5], entranceObserved := true, ways := some [1], markedBy := some .pavement }
def crossE : Structure :=
  { Build.rect 12 .crosswalk (m 8) (m (-8)) (m 12) (m 8) with
    entranceOf := [9], entranceObserved := true, ways := some [2], marked := some true }
def medianE : Structure :=
  { Build.rect 15 .medianOrDivider (m 8) (cm (-50)) (m 60) (cm 50) with ways := some [2] }
/-- h2 one-way eastbound (branch_2): approach west of x and exit east of x. -/
def owEastIn : Structure :=
  { Build.rect 13 .oneWayRoadway (m (-60)) (m (-8)) (m (-8)) (m 8) with
    lane := some { direction := some Build.east, entersIntersection := some 3 }, ways := some [2] }
def owEastOut : Structure :=
  { Build.rect 14 .oneWayRoadway (m 8) (m (-8)) (m 60) (m 8) with
    lane := some { direction := some Build.east, entersNoIntersection := true }, ways := some [2] }

def structsA : List Structure := [hwyNS, hwyEW, junction, laneC, laneC2, eIn, eOut, wIn, wOut, stopA, crossE]

def redHead (governs : List RegionId) (shows : List SignalIndication) : Device :=
  { Build.signal 1 governs shows with governsCrossing := some [] }
def greenHead (governs : List RegionId) (crossing : List RegionId := []) : Device :=
  { Build.signal 2 governs [.circularGreen] with governsCrossing := some crossing }
def pedHead (state : PedSignalState) (countdown : Bool) : Device :=
  { Build.device 3 .pedestrianSignal [] with
    governsCrossing := some [12], pedState := some state, countdown := some countdown }

def devsA : List Device := [redHead [4, 5] [.circularRed], greenHead [7, 9], pedHead .walk false]

/-- The subject of layout A: halt at the stop line, proceed north, turn right at k = 38, go east. -/
def subjA (k : Nat) : RoadUser :=
  let ki : Int := k
  if k ≤ 9 then car 1 (cm 600, cm (-1150)) Build.north Q.zero Q.zero
  else if k ≤ 37 then car 1 (cm 600, cm (-1150 + 20 * (ki - 9))) Build.north v4 Q.zero
  else if k == 38 then car 1 (cm (600 + 20 * (ki - 37)), cm (-590)) Build.east v4 (Units.degrees (-1800))
  else car 1 (cm (600 + 20 * (ki - 37)), cm (-590)) Build.east v4 Q.zero

/-- The idle subject: the same path, moving from the first scene, never halting. -/
def subjIdle (k : Nat) : RoadUser :=
  let ki : Int := k
  if k ≤ 37 then car 1 (cm 600, cm (-1330 + 20 * ki)) Build.north v4 Q.zero
  else subjA k

/-- A pedestrian on the crosswalk walking north at 1.5 m/s along x = 11.6. -/
def pedA (k : Nat) : RoadUser :=
  let ki : Int := k
  pedestrian 2 (mm 11600, mm (-7400 + 75 * (ki - 45))) Build.north walkSpeed

/-- A car eastbound from e_in at 8 m/s along y = −4, on a collision course with the northbound
    subject from k = 10. -/
def carOnA (k : Nat) : RoadUser :=
  let ki : Int := k
  car 2 (cm (-860 + 40 * (ki - 10)), cm (-400)) Build.east v8 Q.zero

/-- A car eastbound from e_in at 8 m/s along y = −4, wholly within x from k = 38, in conflict with
    the subject only once the subject heads east (it closes on it from behind, 1.9 m beside). -/
def carLateA (k : Nat) : RoadUser :=
  let ki : Int := k
  car 2 (cm (-1700 + 40 * (ki - 9)), cm (-400)) Build.east v8 Q.zero

def traceOf (n : Nat) (structs : List Structure) (devs : List Device) (subj : Nat → RoadUser)
    (others : Nat → List RoadUser) : Trace :=
  Build.trace n 0 (Units.milliseconds 50) fun k t => Build.scene t (some 1) (subj k :: others k) structs devs

/-- `forbid` (violated): A car halts at the stop line of the rightmost lane of c under circular_red alone, then turns right onto an undivided two-way street at constant speed while a pedestrian crossing that street's crosswalk under a walk indication is on a closest approach to it within the pedestrian horizon below the pedestrian clearance. -/
def forbidTrace : Trace := traceOf 61 structsA devsA subjA fun k => [pedA k]

/-- `permit` (compliant): The same car halts at the stop line and turns right onto the undivided two-way street with no other road user in the scene. -/
def permitTrace : Trace := traceOf 61 structsA devsA subjA fun _ => []

/-- `idle` (not_applicable): The head governing c displays circular_green; the car turns right without halting. -/
def idleTrace : Trace :=
  traceOf 61 structsA [redHead [4, 5] [.circularGreen], greenHead [7, 9], pedHead .walk false] subjIdle fun _ => []

/-- `blind` (unknown): The car halts at the stop line under circular_red alone and turns right while a pedestrian crossing under walk is on a conflicting closest approach, but the lane ordinal and count of its lane are not observed. -/
def blindTrace : Trace := forbidTrace

/-- `purpose_device_instruction_on` (violated): A car in the rightmost lane of c, governed by a head displaying circular_red alone, halts at the stop line and turns right onto an undivided two-way street at constant speed while a car proceeding on that street's circular_green is on a closest approach to it within p.conflict_horizon below p.conflict_clearance. -/
def purpose_device_instruction_onTrace : Trace := traceOf 61 structsA devsA subjA fun k => [carOnA k]

/-- `purpose_device_instruction_off` (not_applicable): The same car, halt, turn and closest approach, but no head governs c: the red head governs only the neighbouring lane. -/
def purpose_device_instruction_offTrace : Trace :=
  traceOf 61 structsA [] subjA fun k => [carOnA k]

-- ---------------------------------------------------------------------------------------------
-- Layout B
-- ---------------------------------------------------------------------------------------------
def roadNorthB : Structure :=
  { Build.rect 6 .oneWayRoadway (m (-8)) (m (-60)) (m 8) (m (-8)) with
    lane := some { direction := some Build.north, entersIntersection := some 3 }, ways := some [1] }
def roadWestInB : Structure :=
  { Build.rect 7 .oneWayRoadway (m 8) (m (-8)) (m 60) (m 8) with
    lane := some { direction := some Build.west, entersIntersection := some 3 }, ways := some [2] }
def roadWestOutB : Structure :=
  { Build.rect 8 .oneWayRoadway (m (-60)) (m (-8)) (m (-8)) (m 8) with
    lane := some { direction := some Build.west, entersNoIntersection := true }, ways := some [2] }
def laneLB : Structure := laneOn 4 (box (m (-8)) (m (-60)) (m 0) (m (-8))) Build.north none (some 5) 1 2 (some 3) 1
def laneRB : Structure := laneOn 5 (box (m 0) (m (-60)) (m 8) (m (-8))) Build.north (some 4) none 2 2 (some 3) 1
def stopB : Structure :=
  { Build.rect 11 .stopLine (m (-8)) (cm (-900)) (m 8) (cm (-860)) with
    entranceOf := [4, 5, 6], entranceObserved := true, ways := some [1], markedBy := some .pavement }

def structsB : List Structure :=
  [hwyNS, hwyEW, junction, roadNorthB, roadWestInB, roadWestOutB, laneLB, laneRB, stopB]
def devsB : List Device := [redHead [4, 5] [.circularRed], greenHead [7]]

/-- The subject of layout B: halt at the stop line, proceed into x, stand while the westbound car
    passes, turn left at k = 78, go west. -/
def subjB (k : Nat) : RoadUser :=
  let ki : Int := k
  if k ≤ 9 then car 1 (cm (-400), cm (-1150)) Build.north Q.zero Q.zero
  else if k ≤ 36 then car 1 (cm (-400), cm (-1150 + 20 * (ki - 9))) Build.north v4 Q.zero
  else if k ≤ 77 then car 1 (cm (-400), cm (-610)) Build.north Q.zero Q.zero
  else if k == 78 then car 1 (cm (-420), cm (-610)) Build.west v4 (Units.degrees 1800)
  else car 1 (cm (-400 - 20 * (ki - 77)), cm (-610)) Build.west v4 Q.zero

/-- The westbound car on h2 under green, 8 m/s along y = −4. -/
def carB (k : Nat) : RoadUser :=
  let ki : Int := k
  car 2 (cm (1220 - 40 * (ki - 36)), cm (-400)) Build.west v8 Q.zero

/-- `branch_1` (compliant): A car in the leftmost lane of a one-way roadway halts at the stop line under circular_red alone and turns left onto a one-way roadway running to its left; a car on that roadway proceeding on circular_green is on a conflicting closest approach and the turning car halts until it passes. -/
def branch_1Trace : Trace := traceOf 111 structsB devsB subjB fun k => [carB k]

-- branch_2 (compliant): the right turn of layout A onto a one-way roadway running to the right, no other road user.
def branch_2Trace : Trace :=
  traceOf 61 [hwyNS, hwyEW, junction, laneC, laneC2, owEastIn, owEastOut, stopA]
    [redHead [4, 5] [.circularRed], greenHead [13]] subjA fun _ => []

-- branch_3 (not_applicable): layout A with a median dividing h2: the intersecting highway is not two-directional.
def branch_3Trace : Trace := traceOf 61 (structsA ++ [medianE]) devsA subjA fun _ => []

-- branch_4 (not_applicable): the head on c shows circular_red with a green right arrow: not a red signal alone.
def branch_4Trace : Trace :=
  traceOf 61 structsA [redHead [4, 5] [.circularRed, .greenArrow .right], greenHead [7, 9], pedHead .walk false]
    subjA fun _ => []

-- branch_5 (violated): as forbid, the pedestrian head showing dont_walk_flashing with its countdown.
def branch_5Trace : Trace :=
  traceOf 61 structsA [redHead [4, 5] [.circularRed], greenHead [7, 9], pedHead .dontWalkFlashing true]
    subjA fun k => [pedA k]

-- branch_6 (violated): as forbid, no pedestrian head: the green traffic head directs the crosswalk.
def branch_6Trace : Trace :=
  traceOf 61 structsA [redHead [4, 5] [.circularRed], greenHead [7, 9] [12]] subjA fun k => [pedA k]

-- branch_7 (violated): a car that entered x from e_in under green closes on the subject from behind once it heads east.
def branch_7Trace : Trace := traceOf 61 structsA devsA subjA fun k => [carLateA k]

/-- Layout B's subject turning left without standing: north to (−4, −6.1) at k = 36, left turn at
    k = 37, then 4 m/s west; it leaves x at k = 68. -/
def subjB8 (k : Nat) : RoadUser :=
  let ki : Int := k
  if k ≤ 36 then subjB k
  else if k == 37 then car 1 (cm (-420), cm (-610)) Build.west v4 (Units.degrees 1800)
  else car 1 (cm (-400 - 20 * (ki - 36)), cm (-610)) Build.west v4 Q.zero

-- branch_8 (violated): layout B, the subject turns left at constant speed while the westbound car under green closes on it from behind (from k = 57, 2.1 m beside, within 3 s).
def branch_8Trace : Trace := traceOf 70 structsB devsB subjB8 fun k => [carB k]

/-- A median on h1 (not on the intersecting highway) and a highway far away on which x does not lie. -/
def medianNS : Structure :=
  { Build.rect 15 .medianOrDivider (m (-1)) (m (-60)) (cm (-20)) (m (-8)) with ways := some [1] }
def hwyFar : Structure := Build.rect 16 .highway (m 100) (m (-60)) (m 120) (m 60)

-- branch_9 (violated): as forbid, with a median dividing h1 only and a distant highway x does not lie on.
def branch_9Trace : Trace := traceOf 61 (structsA ++ [medianNS, hwyFar]) devsA subjA fun k => [pedA k]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_8c"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"]
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated ]

end TrafficSpecWitness.NRS_484B_307_8c
