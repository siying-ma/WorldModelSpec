/-
  Witnesses for NRS_484B_250_4_o1.

  Geometry (metres, +x east, +y north). The car (track 1, a motor vehicle, half-extent 2 × 1 × 1)
  drives east along y = 2. Lane 10 runs x ∈ [-80, 0], y ∈ [0, 4], direction east, and enters the
  intersection 20 (x ∈ [0, 20], y ∈ [-16, 20]). The pavement stop line 30 lies at x ∈ [-16, -15]
  and the marked crosswalk 31 at x ∈ [-9, -5], both recorded as marking lane 10 (entrance lists
  observed). Signal head 40 governs lane 10: dark, uncovered and inoperative (green and operative in
  `idle`). Observations are 1 s apart; each scene lists the car's reference-point x and speed.
  With the reading's 5 m stop-point tolerance, the car halts with its front 1 m short of the line
  (`permit`), or drives at 8 m/s with its front 11 m from the line one observation and 3 m the next
  (`forbid`). Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_4_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- One observation of the car: reference-point x, speed, and whether it is backing. -/
structure Frame where
  x : Q
  v : Q
  back : Bool := false

def fr (xcm : Int) (v : Int) : Frame := { x := cm xcm, v := Units.metresPerSecond v }
def bk (xcm : Int) (v : Int) : Frame := { x := cm xcm, v := Units.metresPerSecond v, back := true }

def car (f : Frame) : RoadUser :=
  let u := Build.user 1 [.motorVehicle] (f.x, m 2) Build.east f.v (m 2, m 1, m 1)
  if f.back then Build.withKin u (fun k => { k with velocity := some (Build.scale Build.west f.v) })
  else u

def laneL : Structure :=
  Build.lane 10 [(m (-80), m 0), (m 0, m 0), (m 0, m 4), (m (-80), m 4)] Build.east (enters := some 20)
def junction : Structure := Build.rect 20 .intersection (m 0) (m (-16)) (m 20) (m 20)
def stopLine : Structure :=
  { Build.rect 30 .stopLine (m (-16)) (m 0) (m (-15)) (m 4) with
    markedBy := some .pavement, entranceOf := [10], entranceObserved := true }
def crosswalk : Structure :=
  { Build.rect 31 .crosswalk (m (-9)) (m 0) (m (-5)) (m 4) with
    marked := some true, entranceOf := [10], entranceObserved := true }
/-- A roadway segment recorded as a directed approach to the intersection (no lanes written). -/
def roadwaySeg : Structure :=
  { Build.rect 11 .roadway (m (-80)) (m 0) (m 0) (m 4) with
    lane := some { direction := some Build.east, entersIntersection := some 20 } }
/-- A roadway segment beneath lane 10, also recorded as entering the intersection. -/
def roadwayUnder : Structure :=
  { Build.rect 12 .roadway (m (-80)) (m (-4)) (m 0) (m 8) with
    lane := some { direction := some Build.east, entersIntersection := some 20 } }
/-- A cross-street lane entering the intersection from the south. -/
def crossLane : Structure :=
  Build.lane 50 [(m 5, m (-60)), (m 15, m (-60)), (m 15, m (-16)), (m 5, m (-16))] Build.north (enters := some 20)

def deadHead (id : DeviceId) (gov : List RegionId) : Device :=
  { Build.signal id gov [.dark] with uncovered := some true, inoperative := some true }
def greenHead (id : DeviceId) (gov : List RegionId) : Device :=
  { Build.signal id gov [.circularGreen] with uncovered := some true, inoperative := some false }

def mainStructures : List Structure := [laneL, junction, stopLine, crosswalk]

def drive (frames : List Frame) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace frames.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (frames.getD k (fr 0 0))] structs devs

def span (frames : List Frame) : Option (Timestamp × Timestamp) :=
  some (0, ((frames.length - 1 : Nat) : Int) * 1000)

/-- Drives through at 8 m/s: front 11 m short of the line, then 3 m, then past it; enters at the last. -/
def forbidFrames : List Frame :=
  [fr (-4500) 8, fr (-3700) 8, fr (-2900) 8, fr (-2100) 8, fr (-1300) 8, fr (-500) 8, fr 300 8]

/-- Comes to rest with its front 1 m short of the line, creeps onto the line, then drives in. -/
def permitFrames : List Frame :=
  [fr (-4500) 8, fr (-3700) 8, fr (-2900) 7, fr (-2200) 4, fr (-1900) 0, fr (-1900) 0,
   fr (-1750) 2, fr (-1200) 5, fr (-750) 5, fr (-250) 5, fr 250 5]

/-- Already within the line's stopping zone at the first observation, moving; enters. -/
def historyFrames : List Frame :=
  [fr (-2000) 6, fr (-1400) 6, fr (-800) 6, fr (-250) 6, fr 300 6]

/-- `forbid` (violated): The single uncovered signal head governing a car's lane is inoperative; a pavement stop line marks the lane; the car enters the intersection at 8 m/s without coming to rest. -/
def forbidTrace : Trace := drive forbidFrames mainStructures [deadHead 40 [10]]

/-- `permit` (compliant): In the same scene the car comes to rest just short of the stop line, then enters. -/
def permitTrace : Trace := drive permitFrames mainStructures [deadHead 40 [10]]

/-- `idle` (not_applicable): The head governing the lane shows circular_green and is not inoperative when the car enters. -/
def idleTrace : Trace := drive forbidFrames mainStructures [greenHead 40 [10]]

/-- `blind` (unknown): The head is inoperative; the car's speed is unrecorded over its approach and it enters. -/
def blindTrace : Trace := drive forbidFrames mainStructures [deadHead 40 [10]]

/-- `history_boundary` (violated): The recording begins with the car already within the stop line's stopping zone, moving; the head is inoperative; the car enters without a recorded halt. -/
def history_boundaryTrace : Trace := drive historyFrames mainStructures [deadHead 40 [10]]

-- Branches.

/-- branch_1 (compliant): no stop line; the crosswalk marks the lane; the car halts 2 m short of
    it, creeps to 0.5 m, then enters. -/
def branch1Frames : List Frame :=
  [fr (-3700) 8, fr (-2900) 8, fr (-2100) 6, fr (-1500) 3, fr (-1300) 0, fr (-1300) 0,
   fr (-1150) 2, fr (-700) 4, fr (-250) 4, fr 250 5]
def branch1Trace : Trace := drive branch1Frames [laneL, junction, crosswalk] [deadHead 40 [10]]

/-- branch_2 (violated): no stop line; the car halts 11 m short of the crosswalk, then drives
    through without halting near it. -/
def branch2Frames : List Frame :=
  [fr (-3600) 8, fr (-2800) 6, fr (-2200) 0, fr (-2200) 0, fr (-1300) 8, fr (-600) 7, fr 150 7]
def branch2Trace : Trace := drive branch2Frames [laneL, junction, crosswalk] [deadHead 40 [10]]

/-- branch_3 (violated): no stop line; the car halts with its front on the crosswalk, then again
    past it, then enters. -/
def branch3Frames : List Frame :=
  [fr (-3400) 8, fr (-2600) 8, fr (-1800) 8, fr (-1000) 0, fr (-1000) 0, fr (-600) 4,
   fr (-250) 0, fr (-250) 0, fr 250 5]
def branch3Trace : Trace := drive branch3Frames [laneL, junction, crosswalk] [deadHead 40 [10]]

/-- branch_4 (compliant): a roadway segment with no lanes, no line and no crosswalk; the head
    governs the intersection; the car halts 3 m short of it, creeps, then enters. -/
def branch4Frames : List Frame :=
  [fr (-3600) 8, fr (-2800) 8, fr (-2000) 8, fr (-1200) 7, fr (-500) 0, fr (-500) 0,
   fr (-350) 1, fr 100 4]
def branch4Trace : Trace := drive branch4Frames [roadwaySeg, junction] [deadHead 41 [20]]

/-- branch_5 (violated): the same roadway approach; the car halts 20 m short of the intersection,
    then drives in without halting near it. -/
def branch5Frames : List Frame :=
  [fr (-3600) 8, fr (-2800) 6, fr (-2200) 0, fr (-2200) 0, fr (-600) 8, fr 200 8]
def branch5Trace : Trace := drive branch5Frames [roadwaySeg, junction] [deadHead 41 [20]]

/-- branch_6 (violated): the car halts with its reference point past the stop line, within the
    tolerance of it, then enters. -/
def branch6Frames : List Frame :=
  [fr (-3700) 8, fr (-2900) 8, fr (-2100) 8, fr (-1300) 0, fr (-1300) 0, fr (-500) 8, fr 300 8]
def branch6Trace : Trace := drive branch6Frames mainStructures [deadHead 40 [10]]

/-- branch_7 (violated): the car halts at the line, backs out of its stopping zone, then drives
    through without halting again. -/
def branch7Frames : List Frame :=
  [fr (-3700) 8, fr (-2900) 8, fr (-2100) 8, fr (-1900) 0, fr (-1900) 0, bk (-2600) 5,
   fr (-2600) 0, fr (-1800) 8, fr (-1000) 8, fr (-250) 8, fr 300 8]
def branch7Trace : Trace := drive branch7Frames mainStructures [deadHead 40 [10]]

/-- branch_8 (compliant): a roadway segment beneath the lane is also recorded as entering the
    intersection and governed by the head; the car halts at the lane's stop line: the roadway is
    no approach carrier while the lane is. -/
def branch8Trace : Trace :=
  drive permitFrames [laneL, roadwayUnder, junction, stopLine, crosswalk] [deadHead 40 [10, 12]]

/-- branch_9 (not_applicable): the lane's head is dark, but another head governing the
    intersection shows green and is operative. -/
def branch9Trace : Trace :=
  drive forbidFrames mainStructures [deadHead 40 [10], greenHead 42 [20]]

/-- branch_10 (not_applicable): the only head governs the cross street's lane, not the car's lane
    or the intersection. -/
def branch10Trace : Trace :=
  drive forbidFrames (mainStructures ++ [crossLane]) [deadHead 43 [50]]

/-- branch_11 (violated): the car halts at the line and enters, backs out, then re-enters
    without halting again. -/
def branch11Frames : List Frame :=
  [fr (-3700) 8, fr (-2900) 8, fr (-2100) 8, fr (-1900) 0, fr (-1900) 0, fr (-1200) 7,
   fr (-500) 7, fr 100 6, bk (-250) 3, fr (-250) 0, fr 250 5]
def branch11Trace : Trace := drive branch11Frames mainStructures [deadHead 40 [10]]

/-- branch_12 (not_applicable): the dark head governs only the roadway segment beneath the lane;
    the car's lane enters the intersection, so the roadway is no approach carrier, and no head
    governs the lane or the intersection. -/
def branch12Trace : Trace :=
  drive forbidFrames [laneL, roadwayUnder, junction, stopLine, crosswalk] [deadHead 40 [12]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_250_4_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := span forbidFrames)
  , witness "permit" permitTrace .compliant (window := span permitFrames)
  , witness "idle" idleTrace .notApplicable (window := span forbidFrames)
  , witness "blind" blindTrace (.unknown []) ["kin.speed"] (window := span forbidFrames)
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "The approach start, where the car was last outside the stop line's stopping zone upstream, lies before the recording's first observation.") (window := span historyFrames)
  , witness "branch_1" branch1Trace .compliant (window := span branch1Frames)
  , witness "branch_2" branch2Trace .violated (window := span branch2Frames)
  , witness "branch_3" branch3Trace .violated (window := span branch3Frames)
  , witness "branch_4" branch4Trace .compliant (window := span branch4Frames)
  , witness "branch_5" branch5Trace .violated (window := span branch5Frames)
  , witness "branch_6" branch6Trace .violated (window := span branch6Frames)
  , witness "branch_7" branch7Trace .violated (window := span branch7Frames)
  , witness "branch_8" branch8Trace .compliant (window := span permitFrames)
  , witness "branch_9" branch9Trace .notApplicable (window := span forbidFrames)
  , witness "branch_10" branch10Trace .notApplicable (window := span forbidFrames)
  , witness "branch_11" branch11Trace .violated (window := span branch11Frames)
  , witness "branch_12" branch12Trace .notApplicable (window := span forbidFrames) ]

end TrafficSpecWitness.NRS_484B_250_4_o1
