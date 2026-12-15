/-
  Witnesses for NRS_484B_460.

  Geometry (metres, +x east, +y north), the witness's own figures:
  - highway 1: the rectangle x ∈ [-60, 60], y ∈ [-10, 10];
  - lane 2: x ∈ [-60, 40], y ∈ [-4, 0], directed east; recorded as entering no intersection, or,
    in the device witnesses, as entering intersection 5;
  - parking space 3: x ∈ [0, 3], y ∈ [2, 8], lying on highway 1, its stall axis north–south, its
    angle attribute 90°; angle-marked (or not, where an angle_parking sign governs it);
  - parking space 4 (idle only): the same rectangle, not angle-marked, no sign;
  - intersection 5: x ∈ [40, 52], y ∈ [-10, 10]; stop line 6: x ∈ [38, 39], y ∈ [-4, 0];
    crosswalk 7: x ∈ [38, 40], y ∈ [-4, 0]; each recorded as marking lane 2's entrance;
  - s (track 1), a motor vehicle 4.4 m long and 1.8 m wide: parked in space 3 at (1.5, 5), heading
    north (aligned: |cos| = 1) or east (perpendicular: cos = 0); or halted in lane 2 at (10, -2) or,
    before the intersection, at (35, -2) (front 0.8 m from stop line or crosswalk, 2.8 m from the
    intersection);
  - another car (track 2): halted 2.6 m ahead of s in the lane (branch_3), or approaching s from
    behind in the lane at 10 m/s, closest approach of the centres 0 m in 2 s (branch_9).
  Instants: three observations, 1 s apart (100 ms apart in branch_9).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_460
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_460

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 220, cm 90, cm 70)

/-- s parked in space 3 with the given heading, at the given speed. -/
def sInSpace (heading : Vec) (speed : Q := Q.zero) (x : Q := cm 150) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 5) heading speed carExtent

/-- s halted in lane 2 at abscissa x, heading east. -/
def sInLane (x : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m (-2)) Build.east Q.zero carExtent

def highway : Structure := Build.rect 1 .highway (m (-60)) (m (-10)) (m 60) (m 10)
def laneBox : List Vec := [(m (-60), m (-4)), (m 40, m (-4)), (m 40, m 0), (m (-60), m 0)]
def laneNone : Structure := Build.lane 2 laneBox Build.east (entersNone := true)
def laneEnters : Structure := Build.lane 2 laneBox Build.east (enters := some 5)

def space (marking : Bool) : Structure :=
  { Build.rect 3 .parkingSpace (m 0) (m 2) (m 3) (m 8) with
    ways := some [1], angleMarking := some marking,
    parkingAxis := some (m 0, m 1), parkingAngle := some (Units.degrees 90) }

def plainSpace : Structure :=
  { Build.rect 4 .parkingSpace (m 0) (m 2) (m 3) (m 8) with
    ways := some [1], angleMarking := some false,
    parkingAxis := some (m 0, m 1), parkingAngle := some (Units.degrees 90) }

def junction : Structure := Build.rect 5 .intersection (m 40) (m (-10)) (m 52) (m 10)
def stopLine : Structure :=
  { Build.rect 6 .stopLine (m 38) (m (-4)) (m 39) (m 0) with
    entranceOf := [2], entranceObserved := true, markedBy := some .pavement }
def crosswalk : Structure :=
  { Build.rect 7 .crosswalk (m 38) (m (-4)) (m 40) (m 0) with
    entranceOf := [2], entranceObserved := true, marked := some true }

/-- An angle_parking sign governing space 3, unconditional, with the given legend angle record. -/
def angleSign (legend : Option Q) : Device :=
  { Build.sign 10 .regulatorySign [] with
    code := some .angleParking, governsParkingSpace := some [3],
    conditions := some ({} : Conditions), legendAngle := some legend }

/-- The angle-marked highway with lane 2 entering no intersection. -/
def markedHighway : List Structure := [highway, laneNone, space true]
/-- The angle-marked highway with lane 2 entering intersection 5. -/
def junctionHighway (marks : List Structure) : List Structure :=
  [highway, laneEnters, space true, junction] ++ marks

def still (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s is at rest in a parking space with angle_marking true lying on the highway it is on, its heading nearly perpendicular to the space's axis; no other road user is in the scene and no officer or device governs its lane. -/
def forbidTrace : Trace := still [sInSpace Build.east] markedHighway []

/-- `permit` (compliant): s is at rest in a parking space with angle_marking true, its heading aligned with the space's axis within p.parking_angle_heading_tolerance. -/
def permitTrace : Trace := still [sInSpace Build.north] markedHighway []

/-- `idle` (not_applicable): s is at rest at the curb of a highway on which no parking space is governed by an angle_parking sign or has angle_marking true. -/
def idleTrace : Trace := still [sInLane 10] [highway, laneNone, plainSpace] []

/-- `blind` (unknown): s is at rest in a space with angle_marking true, alone in the scene, and its heading is not observed. -/
def blindTrace : Trace := still [sInSpace Build.east] markedHighway []

/-- `branch_1` (violated): s is at rest in the travel lane of a highway on which an angle-marked parking space lies, overlapping no parking space, alone in the scene. -/
def branch_1Trace : Trace := still [sInLane 10] markedHighway []

/-- `branch_2` (compliant): s is at rest in a space whose angle_marking is false, governed by an angle_parking sign with empty conditions and legend_angle none, its heading aligned with the space's axis. -/
def branch_2Trace : Trace :=
  still [sInSpace Build.north] [highway, laneNone, space false] [angleSign none]

/-- `branch_3` (compliant): s is at rest in the travel lane of such a highway directly behind a halted car in its path ahead, the surface gap within p.queue_standstill_gap. -/
def branch_3Trace : Trace :=
  still [sInLane 10, Build.user 2 [.motorVehicle] (m 17, m (-2)) Build.east Q.zero carExtent]
    markedHighway []

/-- `purpose_standing_or_parking_halt` (violated): The external situation of the forbid scenario, alone in the scene: s is at rest at the place the rule governs. -/
def purpose_standing_or_parking_haltTrace : Trace := still [sInSpace Build.east] markedHighway []

/-- `purpose_standing_or_parking_move` (compliant): The same scene as purpose_standing_or_parking_halt, s moving through the place at a speed above p.halt_speed_tolerance. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [sInSpace Build.east (Units.metresPerSecond 1) (Q.add (cm 50) (m (Int.ofNat k)))]
      markedHighway []

/-- `branch_4` (compliant): s halted in lane 2 before intersection 5, 0.8 m from the stop line
    marking the lane's entrance; a stop sign governs the intersection. -/
def branch_4Trace : Trace :=
  still [sInLane 35] (junctionHighway [stopLine]) [Build.sign 12 .stopSign [5]]

/-- `branch_5` (compliant): s halted before the crosswalk marking lane 2's entrance; a signal
    governing the lane shows circular red. -/
def branch_5Trace : Trace :=
  still [sInLane 35] (junctionHighway [crosswalk]) [Build.signal 13 [2] [.circularRed]]

/-- `branch_6` (compliant): no stop line or crosswalk on the approach; s halted 2.8 m before the
    intersection, which a signal showing flashing red governs. -/
def branch_6Trace : Trace :=
  still [sInLane 35] (junctionHighway []) [Build.signal 13 [5] [.flashingRed]]

/-- `branch_7` (compliant): no stop line or crosswalk on the approach; s halted 2.8 m before the
    intersection, on lane 2, which a stop sign governs. -/
def branch_7Trace : Trace :=
  still [sInLane 35] (junctionHighway []) [Build.sign 12 .stopSign [2]]

/-- `branch_8` (compliant): s halted in lane 2, which a police officer directing stop governs. -/
def branch_8Trace : Trace :=
  still [sInLane 10] markedHighway
    [{ Build.device 11 .humanDirection [2] with
       humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_9` (compliant): s halted in lane 2 while a car approaches it from behind at 10 m/s,
    the centres meeting within 2 s. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1)
      [ sInLane 10
      , Build.user 2 [.motorVehicle] (m (-10 + Int.ofNat k), m (-2)) Build.east
          (Units.metresPerSecond 10) carExtent ]
      markedHighway []

/-- `branch_10` (compliant): space 3 not angle-marked, governed by an unconditional angle_parking
    sign whose legend states 92°, within the resolution of the space's 90°; s aligned with the axis. -/
def branch_10Trace : Trace :=
  still [sInSpace Build.north] [highway, laneNone, space false] [angleSign (some (Units.degrees 92))]

/-- `branch_11` (violated): the same sign and space; s parked across the axis. -/
def branch_11Trace : Trace :=
  still [sInSpace Build.east] [highway, laneNone, space false] [angleSign (some (Units.degrees 92))]

/-- `branch_12` (compliant): s halted 2.8 m before intersection 5 on lane 2, which is recorded as
    entering no intersection, and on roadway segment 8 beneath it (x ∈ [-60, 40], y ∈ [-8, 0]),
    recorded as an approach to intersection 5 and governed by a stop sign; lane 9 beside s
    (y ∈ [-8, -4]) enters intersection 5 but s does not occupy it, so the roadway is s's approach. -/
def branch_12Trace : Trace :=
  still [sInLane 35]
    [ highway, laneNone, space true, junction
    , { Build.rect 8 .roadway (m (-60)) (m (-8)) (m 40) (m 0) with
        lane := some ({ entersIntersection := some 5 } : LaneInfo) }
    , Build.lane 9 [(m (-60), m (-8)), (m 40, m (-8)), (m 40, m (-4)), (m (-60), m (-4))]
        Build.east (enters := some 5) ]
    [Build.sign 12 .stopSign [8]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_460"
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
  , witness "blind" blindTrace (.unknown []) ["kin.heading", "rel.bearing", "rel.surface_gap"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .compliant ]

end TrafficSpecWitness.NRS_484B_460
