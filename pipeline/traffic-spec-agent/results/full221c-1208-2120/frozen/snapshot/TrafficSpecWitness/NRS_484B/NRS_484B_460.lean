/-
  Witnesses for NRS_484B_460.

  Geometry (metres, +x east, +y north), every figure the witness's own:
  - highway 1: the rectangle x 0..200, y -20..20.
  - parking space 10 on highway 1: a 45-degree stall, the parallelogram (20,6) (24,6) (29,11)
    (25,11), its axis (1,1), its angle attribute 45 deg; angle_marking true where the devices are
    markings, false where the angle is indicated by a sign or by nothing.
  - car s (track 1): half extents 2.2 m × 0.9 m × 0.75 m. In the space it stands at (24.5, 8.5);
    outside any space it stands along the curb at (60, 5) heading east (body y 4.1..5.9).
  - roadway 5 (x 0..200, y 0..4) for the officer and the railway device; lane 2 (x 0..100, y 0..4,
    eastbound, entering intersection 3 at x 100..120), stop line 4 (x 97..98) marking lane 2's
    entrance, for the stop sign and the signal: s halts at (94, 2), 0.8 m short of the line.
  - other road user o (track 2): approaching s from behind at 5 m/s (closest approach in 1–2 s,
    centres meeting), or standing 1.6 m ahead of s in its path.
  Three observations, 1 s apart (0.5 s for the approaching car).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_460
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_460

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 220, cm 90, cm 75)

def diag : Vec := (m 1, m 1)

def highway : Structure := Build.rect 1 .highway (m 0) (m (-20)) (m 200) (m 20)

/-- The 45-degree stall on highway 1. -/
def space (marked : Bool) : Structure :=
  { Build.region 10 .parkingSpace [(m 20, m 6), (m 24, m 6), (m 29, m 11), (m 25, m 11)] with
    ways := some [1]
    parkingAngle := some (Units.degrees 45)
    angleMarking := some marked
    parkingAxis := some diag
    designation := some .general }

def roadway : Structure := { Build.rect 5 .roadway (m 0) (m 0) (m 200) (m 4) with ways := some [1] }

def lane : Structure :=
  { Build.lane 2 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] Build.east (enters := some 3) with
    ways := some [1] }

def intersection : Structure := { Build.rect 3 .intersection (m 100) (m (-20)) (m 120) (m 20) with ways := some [1] }

def stopLine : Structure :=
  { Build.rect 4 .stopLine (m 97) (m 0) (m 98) (m 4) with
    ways := some [1], entranceOf := [2], entranceObserved := true, markedBy := some .pavement }

/-- An angle_parking sign governing space 10, its legend as given. -/
def angleSign (legend : Option (Option Q)) : Device :=
  { Build.device 40 .regulatorySign [] with
    code := some .angleParking
    governsParkingSpace := some [10]
    legendAngle := legend
    conditions := some {} }

/-- s at rest along the curb, outside any space. -/
def sCurb : RoadUser := Build.user 1 [.motorVehicle] (m 60, m 5) Build.east (m 0) carExtent
/-- s at rest in the stall, heading along its axis. -/
def sInStall : RoadUser := Build.user 1 [.motorVehicle] (cm 2450, cm 850) diag (m 0) carExtent

/-- `forbid` (violated): On a highway with marked angle spaces (angle_marking true), car s stands at rest parallel to the curb outside any space; no other road user, officer or device governs it. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sCurb] [highway, space true] []

/-- `permit` (compliant): Car s stands at rest in a marked angle space on that highway, its heading parallel to the space's axis. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sInStall] [highway, space true] []

/-- `idle` (not_applicable): Car s stands at rest on a highway on which no parking space has an angle marking or is governed by an angle_parking sign. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sCurb] [highway, space false] []

/-- `blind` (unknown): Car s stands at rest outside any space on a highway whose spaces have angle_marking false and whose angle_parking sign's governed spaces are not recorded (dev.governs_parking_space masked). -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sCurb] [highway, space false] [angleSign (some (some (Units.degrees 45)))]

/-- `branch_1` (violated): Car s stands at rest inside a marked angle space but heading across the space's axis. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [Build.user 1 [.motorVehicle] (cm 2450, cm 850) Build.east (m 0) carExtent]
      [highway, space true] []

/-- `branch_2` (compliant): Car s drives along the highway with marked angle spaces at 8 m/s. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [Build.user 1 [.motorVehicle] (m (40 + 8 * (k : Int)), m 5) Build.east (m 8) carExtent]
      [highway, space true] []

/-- `branch_3` (compliant): s at rest along the curb while car o closes on it from behind at 5 m/s (conflict with other traffic). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [sCurb, Build.user 2 [.motorVehicle] (cm (5000 + 250 * (k : Int)), m 5) Build.east (m 5) carExtent]
      [highway, space true] []

/-- `branch_4` (compliant): s at rest along the curb 1.6 m behind car o standing in its path ahead (queued). -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [sCurb, Build.user 2 [.motorVehicle] (m 66, m 5) Build.east (m 0) carExtent]
      [highway, space true] []

/-- s at rest on roadway 5 / lane 2. -/
def sOnRoadway : RoadUser := Build.user 1 [.motorVehicle] (m 60, m 2) Build.east (m 0) carExtent
def sAtLine : RoadUser := Build.user 1 [.motorVehicle] (m 94, m 2) Build.east (m 0) carExtent

/-- `branch_5` (compliant): s at rest on the roadway, a police officer directing stop for it. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sOnRoadway] [highway, space true, roadway]
      [{ Build.device 20 .humanDirection [5] with humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_6` (compliant): s at rest at the stop line of its lane, a stop sign governing the lane. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtLine] [highway, space true, lane, intersection, stopLine]
      [Build.sign 21 .stopSign [2]]

/-- `branch_7` (compliant): s at rest at the stop line of its lane, the lane's signal showing circular red. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAtLine] [highway, space true, lane, intersection, stopLine]
      [Build.signal 22 [2] [.circularRed]]

/-- `branch_8` (compliant): s at rest on the roadway, whose railway signal flashes (gate up). -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sOnRoadway] [highway, space true, roadway]
      [{ Build.device 30 .railwaySignalOrGate [5] with railLights := some .flashing, gate := some .up }]

/-- `branch_9` (compliant): s at rest on the roadway, whose railway gate is down (lights dark). -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sOnRoadway] [highway, space true, roadway]
      [{ Build.device 30 .railwaySignalOrGate [5] with railLights := some .dark, gate := some .down }]

/-- `branch_10` (compliant): the space is unmarked but governed by an angle_parking sign whose legend states 45 deg; s at rest in it along its axis. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sInStall] [highway, space false] [angleSign (some (some (Units.degrees 45)))]

/-- `branch_11` (compliant): as branch_10, the sign's legend stating no angle. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sInStall] [highway, space false] [angleSign (some none)]

/-- `purpose_standing_or_parking_halt` (violated): On the highway with marked angle spaces, car s comes to rest parallel to the curb outside any space; no other road user, officer or device. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sCurb] [highway, space true] []

/-- `purpose_standing_or_parking_move` (compliant): Same situation, but s creeps along the curb at 1 m/s without coming to rest. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [Build.user 1 [.motorVehicle] (m (60 + (k : Int)), m 5) Build.east (m 1) carExtent]
      [highway, space true] []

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
  , witness "blind" blindTrace (.unknown []) ["dev.governs_parking_space"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_460
