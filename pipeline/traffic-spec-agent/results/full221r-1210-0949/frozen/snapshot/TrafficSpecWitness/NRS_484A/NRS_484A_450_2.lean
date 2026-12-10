/-
  Witnesses for NRS_484A_450_2.

  Geometry (metres, +x east): intersection 10 is the rectangle x ∈ [0, 20], y ∈ [-10, 10]. Lane 1
  (x ∈ [-60, 0], y ∈ [0, 4], direction east) and lane 2 (y ∈ [4, 8], same) both enter it. The
  crosswalk 20 spans x ∈ [-4, 0], y ∈ [-10, 10]; where it is present its entrance list is observed
  (marking lane 1, or nothing). The pavement stop line 30 is the strip x ∈ [-6, -5.5] across lane 1.
  In branch_2 only, stop line 31 (a sign's stopping place) marks lane 1 and pavement line 32 marks
  lane 2, both at x ∈ [-1.5, -1.2]. In branch_4 only, roadway 3 (x ∈ [-60, 0], y ∈ [0, 8]) is a
  directed approach segment entering the intersection, lane 4 (lane 1's footprint) is recorded as
  entering no intersection, and lane 2 enters it. Stop sign 100 governs the carrier the scene names.
  The car (track 1, a motor vehicle) is 4 m long and 2 m wide, its reference point at y = 2,
  heading east; one observation per second. Its positions and speeds are listed per witness; a
  negative speed is a reverse at that magnitude. With p.stop_point_tolerance = 5 m and
  p.halt_speed_tolerance = 0.1 m/s, every halt here is at 0 m/s, 1 m from the mark, and every
  approach starts more than 5 m upstream of the mark (except history_boundary, which starts 3 m from it).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484A.NRS_484A_450_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484A_450_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def intersection : Structure := Build.rect 10 .intersection (m 0) (m (-10)) (m 20) (m 10)
def lane1 : Structure :=
  Build.lane 1 [(m (-60), m 0), (m 0, m 0), (m 0, m 4), (m (-60), m 4)] Build.east (enters := some 10)
def lane2 : Structure :=
  Build.lane 2 [(m (-60), m 4), (m 0, m 4), (m 0, m 8), (m (-60), m 8)] Build.east (enters := some 10)
def crosswalk (marks : List RegionId) : Structure :=
  { Build.rect 20 .crosswalk (m (-4)) (m (-10)) (m 0) (m 10) with
      entranceOf := marks, entranceObserved := true, marked := some true }
def stopLine : Structure :=
  { Build.rect 30 .stopLine (cm (-600)) (m 0) (cm (-550)) (m 4) with
      entranceOf := [1], entranceObserved := true, markedBy := some .pavement }
def roadway : Structure :=
  { Build.rect 3 .roadway (m (-60)) (m 0) (m 0) (m 8) with
      lane := some { direction := some Build.east, entersIntersection := some 10 } }
def stopSign (governs : List RegionId) : Device := Build.sign 100 .stopSign governs

/-- The car at `x` metres east, moving at `v` m/s (negative: reversing at that magnitude). -/
def car (x v : Int) : RoadUser :=
  if v < 0 then
    Build.withKin (Build.user 1 [.motorVehicle] (m x, m 2) Build.east (Units.metresPerSecond (-v)) (m 2, m 1, m 1))
      (fun k => { k with velocity := some (Build.scale Build.west (Units.metresPerSecond (-v))) })
  else Build.user 1 [.motorVehicle] (m x, m 2) Build.east (Units.metresPerSecond v) (m 2, m 1, m 1)

/-- A trace of the car through the listed (position, speed) pairs, one second apart. -/
def drive (pts : List (Int × Int)) (structs : List Structure) (devs : List Device)
    (f : RoadUser → RoadUser := id) : Trace :=
  Build.trace pts.length 0 (Units.seconds 1) fun k t =>
    let (x, v) := pts.getD k (0, 0)
    Build.scene t (some 1) [f (car x v)] structs devs

/-- Rolling through at 5 m/s: in the zone at -10, on the crosswalk at -5, entering at 0. -/
def rollThrough : List (Int × Int) := [(-20, 5), (-15, 5), (-10, 5), (-5, 5), (0, 5), (5, 5)]

def crossScene : List Structure := [intersection, lane1, lane2, crosswalk [1]]

/-- `forbid` (violated): A car on a lane governed by a stop sign, with a crosswalk recorded as marking the lane's entrance, rolls through the crosswalk into the intersection at 5 m/s without coming to rest. -/
def forbidTrace : Trace := drive rollThrough crossScene [stopSign [1]]

/-- `permit` (compliant): The car comes to rest 1 m short of that crosswalk, off it, then enters the intersection. -/
def permitTrace : Trace :=
  drive [(-20, 5), (-15, 5), (-10, 3), (-7, 0), (-7, 0), (-5, 2), (0, 5), (5, 5)] crossScene [stopSign [1]]

/-- `idle` (not_applicable): The car enters the intersection from a lane no stop sign governs. -/
def idleTrace : Trace := drive rollThrough crossScene [stopSign [2]]

/-- `blind` (unknown): The car enters from the stop-sign lane with its speed unrecorded over the approach, so no halt can be found or excluded. -/
def blindTrace : Trace :=
  drive rollThrough crossScene [stopSign [1]] (fun u => Build.withKin u (fun k => { k with speed := none }))

/-- `branch_1` (compliant): No crosswalk marks the lane; a pavement stop line does; the car comes to rest just short of the line and then enters. -/
def branch_1Trace : Trace :=
  drive [(-25, 5), (-20, 5), (-14, 3), (-9, 0), (-9, 0), (-5, 3), (0, 5), (5, 5)]
    [intersection, lane1, lane2, crosswalk [], stopLine] [stopSign [1]]

/-- `branch_2` (compliant): no crosswalk is present, and no stop line marked on the pavement marks
    the lane (the line marking it is a sign's stopping place; the pavement line beside it marks
    lane 2); the car comes to rest 1 m short of the intersection and then enters. -/
def signLine : Structure :=
  { Build.rect 31 .stopLine (cm (-150)) (m 0) (cm (-120)) (m 4) with
      entranceOf := [1], entranceObserved := true, markedBy := some .sign }
def otherLine : Structure :=
  { Build.rect 32 .stopLine (cm (-150)) (m 4) (cm (-120)) (m 8) with
      entranceOf := [2], entranceObserved := true, markedBy := some .pavement }
def branch_2Trace : Trace :=
  drive [(-20, 5), (-15, 5), (-9, 3), (-3, 0), (-3, 0), (2, 5), (7, 5)]
    [intersection, lane1, lane2, signLine, otherLine] [stopSign [1]]

/-- `branch_3` (violated): the car halts short of the crosswalk and enters, backs out of the
    intersection onto the crosswalk, and enters again without a new halt (the halt lies before the
    previous entry). -/
def branch_3Trace : Trace :=
  drive [(-15, 5), (-10, 3), (-7, 0), (-7, 0), (0, 5), (-5, -3), (0, 3), (5, 5)] crossScene [stopSign [1]]

/-- `branch_4` (violated): the lane the car occupies (4) is recorded as entering no intersection,
    and the lane beside it (2), which enters the intersection, is not occupied; the stop sign
    governs the roadway segment recorded as entering the intersection, and the car rolls into it
    without coming to rest. -/
def lane4 : Structure :=
  Build.lane 4 [(m (-60), m 0), (m 0, m 0), (m 0, m 4), (m (-60), m 4)] Build.east (entersNone := true)
def branch_4Trace : Trace := drive rollThrough [intersection, roadway, lane4, lane2] [stopSign [3]]

/-- `branch_5` (violated): the car comes to rest short of the pavement stop line, backs up more
    than 5 m from it (a new approach starts), then rolls over the line into the intersection. -/
def branch_5Trace : Trace :=
  drive [(-25, 5), (-20, 5), (-14, 3), (-9, 0), (-9, 0), (-14, -3), (-9, 4), (-4, 5), (0, 5), (5, 5)]
    [intersection, lane1, lane2, crosswalk [], stopLine] [stopSign [1]]

/-- `history_boundary` (violated): The recording begins with the car already inside the crosswalk's stopping zone, moving at 3 m/s; it enters the intersection without a recorded halt. -/
def history_boundaryTrace : Trace :=
  drive [(-9, 3), (-6, 3), (-3, 3), (0, 3), (3, 3)] crossScene [stopSign [1]]

/-- `purpose_device_instruction_on` (violated): A stop sign governs the car's lane; the car enters the intersection without coming to rest. -/
def purpose_device_instruction_onTrace : Trace := drive rollThrough crossScene [stopSign [1]]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes without the stop sign: the car enters without coming to rest. -/
def purpose_device_instruction_offTrace : Trace := drive rollThrough crossScene []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484A_450_2"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "The approach start, where the car was last outside the crosswalk's stopping zone upstream, lies before the recording's first observation.")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484A_450_2
