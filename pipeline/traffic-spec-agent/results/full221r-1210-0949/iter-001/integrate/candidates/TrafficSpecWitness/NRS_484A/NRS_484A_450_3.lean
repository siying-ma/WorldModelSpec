/-
  Witnesses for NRS_484A_450_3.

  Geometry (the witness's own figures, none of them in the rule). The subject car (track 1,
  half-extents 2 × 1 × 1 m) travels north at x = 2 m on lane 10 (x ∈ [0, 4], y ∈ [-100, 0],
  direction north, recorded as entering intersection 20). Intersection 20 is the rectangle
  x ∈ [-8, 8], y ∈ [0, 16]: the car's footprint overlaps it once its centre reaches y = -2.
  Marks, by configuration:
    A  stop line 30 marked on the pavement, y ∈ [-6, -5], recorded as marking lane 10;
    B  crosswalk 40, y ∈ [-5, -1], recorded as marking lane 10;
    C  no mark: the place is the lane's entrance end at y = 0;
    D  stop line 30 at y ∈ [-7, -6] and crosswalk 40 at y ∈ [-5, -1], both marking lane 10.
  Yield sign 50 governs the approach carrier. One observation per second.
  The cross car (track 2) runs west at y = 4 m at 6 m/s from x = 36 m: from the subject at
  y = -12 m (6 m/s) it closes to a 0 m centre distance at closest approach 2.7 s ahead, and
  from y = -6 m 1.7 s ahead — well inside the 3 s horizon and below the 2.5 m clearance.
  `go`: 6 m/s throughout, centres -30, -24, -18, -12, -6, 0 m (entry at the last).
  The approach start (last observation upstream outside the 5 m zone of the mark) is y = -18 m
  for A, B and D, y = -12 m for C.
-/
import TrafficSpec.Rules.NRS_484A.NRS_484A_450_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484A_450_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def ext : Q × Q × Q := (m 2, m 1, m 1)

/-- The subject car at centre (2 m, y cm), heading north at v m/s. -/
def subj (y v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 2, cm y) Build.north (Units.metresPerSecond v) ext

/-- The cross car at (x cm, y cm), heading west at v m/s. -/
def crossCar (x y v : Int) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm x, cm y) Build.west (Units.metresPerSecond v) ext

def laneC : TrafficSpec.Structure :=
  Build.lane 10 [(m 0, m (-100)), (m 4, m (-100)), (m 4, m 0), (m 0, m 0)] Build.north (enters := some 20)

/-- A roadway recorded as a directed approach segment into the intersection. -/
def roadwayR : TrafficSpec.Structure :=
  { Build.rect 11 .roadway (m 0) (m (-100)) (m 8) (m 0) with
    lane := some ({ direction := some Build.north, entersIntersection := some 20 } : LaneInfo) }

def isect : TrafficSpec.Structure := Build.rect 20 .intersection (m (-8)) (m 0) (m 8) (m 16)

def stopLine (y0 y1 : Int) (carriers : List RegionId) : TrafficSpec.Structure :=
  { Build.rect 30 .stopLine (m 0) (cm y0) (m 4) (cm y1) with
    markedBy := some .pavement, entranceOf := carriers, entranceObserved := true }

def crosswalk : TrafficSpec.Structure :=
  { Build.rect 40 .crosswalk (m (-8)) (m (-5)) (m 8) (m (-1)) with
    marked := some true, entranceOf := [10], entranceObserved := true }

def yieldOn (r : RegionId) : Device := Build.sign 50 .yieldSign [r]

def cfgA : List TrafficSpec.Structure := [laneC, isect, stopLine (-600) (-500) [10]]
def cfgB : List TrafficSpec.Structure := [laneC, isect, crosswalk]
def cfgC : List TrafficSpec.Structure := [laneC, isect]
def cfgD : List TrafficSpec.Structure := [laneC, isect, stopLine (-700) (-600) [10], crosswalk]

/-- A trace: the subject's centre y (cm) and speed (m/s) per observation; the cross car from
    (x0 cm, y0 cm) west at v m/s, if any. -/
def mkTrace (sPath : List (Int × Int)) (cross? : Option (Int × Int × Int))
    (structs : List TrafficSpec.Structure) (devs : List Device) : Trace :=
  Build.trace sPath.length 0 (Units.seconds 1) fun k t =>
    let (y, v) := sPath.getD k (0, 0)
    let others := match cross? with
      | some (x0, y0, vx) => [crossCar (x0 - vx * 100 * (k : Int)) y0 vx]
      | none => []
    Build.scene t (some 1) (subj y v :: others) structs devs

def goPath : List (Int × Int) := [(-3000, 6), (-2400, 6), (-1800, 6), (-1200, 6), (-600, 6), (0, 6)]

/-- The conflicting cross car. -/
def conflictCross : Option (Int × Int × Int) := some (3600, 400, 6)

/-- `forbid` (violated): A car on a yield-sign lane with a stop line approaches while a car on the cross street closes on it within the conflict horizon below the conflict clearance; it enters the intersection at 6 m/s without coming to rest. -/
def forbidTrace : Trace := mkTrace goPath conflictCross cfgA [yieldOn 10]

/-- `permit` (compliant): In the same situation the car comes to rest at the stop line, waits until the cross car passes, then enters.
    It halts with its centre at -9 m (front 1 m short of the line) for three observations. -/
def permitTrace : Trace :=
  mkTrace [(-3000, 6), (-2400, 6), (-1800, 6), (-1200, 6), (-900, 0), (-900, 0), (-900, 0),
           (-800, 2), (-500, 4), (0, 6)] conflictCross cfgA [yieldOn 10]

/-- `idle` (not_applicable): The car enters from the yield-sign lane with no other road user in the scene. -/
def idleTrace : Trace := mkTrace goPath none cfgA [yieldOn 10]

/-- `blind` (unknown): With the conflicting cross car present, the car's speed is unrecorded over its approach and it enters. -/
def blindTrace : Trace := mkTrace goPath conflictCross cfgA [yieldOn 10]

/-- `history_boundary` (violated): The recording begins with the car already within the stop line's stopping zone, moving, while the cross car closes on it; it enters without a recorded halt. -/
def history_boundaryTrace : Trace :=
  mkTrace [(-1200, 6), (-600, 6), (0, 6)] (some (1800, 400, 6)) cfgA [yieldOn 10]

/-- `purpose_device_instruction_on` (violated): A yield sign governs the car's lane; a cross car closes on it within the conflict horizon; the car enters without coming to rest. -/
def purpose_device_instruction_onTrace : Trace := mkTrace goPath conflictCross cfgA [yieldOn 10]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes without the yield sign: the car enters without coming to rest. -/
def purpose_device_instruction_offTrace : Trace := mkTrace goPath conflictCross cfgA []

/-- `branch_1` (compliant): a crosswalk marks the lane; the car halts 2 m short of it, then enters. -/
def branch_1Trace : Trace :=
  mkTrace [(-3000, 6), (-2400, 6), (-1800, 6), (-1200, 6), (-900, 0), (-900, 0), (-900, 0),
           (-800, 2), (-500, 4), (0, 6)] conflictCross cfgB [yieldOn 10]

/-- `branch_2` (violated): a crosswalk marks the lane; the car halts with its front on the crosswalk
    (short of the intersection within the tolerance), then enters. -/
def branch_2Trace : Trace :=
  mkTrace [(-3000, 6), (-2400, 6), (-1800, 6), (-1200, 6), (-650, 0), (-650, 0), (-650, 0),
           (-500, 2), (-250, 3), (100, 6)] conflictCross cfgB [yieldOn 10]

/-- `branch_3` (compliant): no crosswalk or stop line; the car halts 3 m short of the intersection,
    then enters. -/
def branch_3Trace : Trace :=
  mkTrace [(-3000, 6), (-2400, 6), (-1800, 6), (-1200, 6), (-500, 0), (-500, 0), (-500, 0),
           (-400, 2), (-100, 4)] conflictCross cfgC [yieldOn 10]

/-- `branch_4` (violated): a stop line and a crosswalk both mark the lane; the car halts on the stop
    line with its front on the crosswalk, then enters: the crosswalk is the place. -/
def branch_4Trace : Trace :=
  mkTrace [(-3000, 6), (-2400, 6), (-1800, 6), (-1200, 6), (-650, 0), (-650, 0), (-650, 0),
           (-500, 2), (-250, 3), (100, 6)] conflictCross cfgD [yieldOn 10]

/-- `branch_5` (violated): the stop line marks the lane; the car halts past it, 1 m short of the
    intersection, then enters. -/
def branch_5Trace : Trace :=
  mkTrace [(-3000, 6), (-2400, 6), (-1800, 6), (-1200, 6), (-300, 0), (-300, 0), (-300, 0),
           (100, 4)] conflictCross cfgA [yieldOn 10]

/-- `branch_6` (not_applicable): the car drives on lane 10, which enters the intersection, inside a
    roadway also recorded as entering it; the yield sign governs only the roadway, which is no
    approach carrier while an occupied lane enters the intersection. -/
def branch_6Trace : Trace :=
  mkTrace goPath conflictCross [laneC, roadwayR, isect, stopLine (-600) (-500) [10, 11]] [yieldOn 11]

/-- `branch_7` (violated): no lane is written; the car approaches on a roadway recorded as entering
    the intersection, governed by the yield sign, and enters without coming to rest. -/
def branch_7Trace : Trace :=
  mkTrace goPath conflictCross [roadwayR, isect, stopLine (-600) (-500) [11]] [yieldOn 11]

/-- `branch_8` (not_applicable): a fast cross car closes on the car only at the first observation,
    before the approach start (centre -18 m, outside the stop line's zone); no conflict after it. -/
def branch_8Trace : Trace := mkTrace goPath (some (950, -2700, 15)) cfgA [yieldOn 10]

/-- `branch_9` (not_applicable): as `branch_8`, the crosswalk marking the lane: the approach start
    is at -18 m, after the only conflict. -/
def branch_9Trace : Trace := mkTrace goPath (some (950, -2700, 15)) cfgB [yieldOn 10]

/-- `branch_10` (not_applicable): as `branch_8`, no mark: the approach start is at -12 m (10 m from
    the intersection), after the only conflict. -/
def branch_10Trace : Trace := mkTrace goPath (some (950, -2700, 15)) cfgC [yieldOn 10]

/-- `branch_11` (compliant): the yield sign governs both lane 10 and the roadway beneath it, both
    recorded as entering the intersection; the stop line marks the lane only. The car halts at the
    stop line (7 m from the intersection), moves off, and a cross car (from x = 63.5 m) closes on
    it at -5 m; it enters. Through the lane the halt was made; the roadway is no approach carrier
    while the occupied lane enters (were it one, no halt within 5 m of the intersection follows
    its approach start). -/
def branch_11Trace : Trace :=
  mkTrace [(-3000, 6), (-2400, 6), (-1800, 6), (-1200, 6), (-900, 0), (-900, 0), (-900, 0),
           (-800, 2), (-500, 4), (0, 6)] (some (6350, 400, 6))
    [laneC, roadwayR, isect, stopLine (-600) (-500) [10]] [Build.sign 50 .yieldSign [10, 11]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484A_450_3"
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
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "The approach start, where the car was last outside the stop line's stopping zone upstream, lies before the recording's first observation.")
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .compliant ]

end TrafficSpecWitness.NRS_484A_450_3
