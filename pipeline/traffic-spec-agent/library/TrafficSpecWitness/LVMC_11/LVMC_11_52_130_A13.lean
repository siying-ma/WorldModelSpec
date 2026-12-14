/-
  Witnesses for LVMC_11_52_130_A13.

  Geometry (the witnesses' own figures, appearing nowhere in the rule): a highway region 100
  spanning x ∈ [-100, 200] m, y ∈ [-10, 14] m; an eastbound lane 1 on it, y ∈ [0, 4] m, running
  either through the whole highway (entering no intersection) or ending at x = 25 m as an
  approach to intersection 200 (x ∈ [25, 45] m). The subject s (track 1) is a motor vehicle,
  5 m × 2 m, centred on y = 2 m, heading east. Each roadside device stands at (20, -2) m and
  governs lane 1: with s at rest at x = 15 m its body (x ∈ [12.5, 17.5], y ∈ [1, 3]) lies about
  3.9 m from the device, well inside thirty feet (9.144 m); at x = -30 m it lies about 48 m away.
  A stop line (x ∈ [18, 19]) or a crosswalk (x ∈ [19, 23]) marks lane 1's entrance where the lane
  enters the intersection; a railway crossing lies at x ∈ [26, 30]. Scenes are 1 s apart.

  The rule's `requiredBy halt` ranges over one small member rule written here: a case requiring a
  halt where a flagger's stop direction governs a travel region the road user occupies.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A13
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A13

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule `requiredBy halt` ranges over in these witnesses: a flagger directing a road
    user to stop requires its halt. -/
def memberFlaggerStop : Rule :=
  { id := "W_LVMC_11_52_130_A13_flagger_stop"
    laws := ["W-LVMC-11-52-130-A13-member"]
    binders := [ { name := "s", cls := .tt } ]
    applicability := .tt
    obligation := .tt
    cases :=
      [ { name := "flagger_stop"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
          when :=
            .existsDevice (.lit "human_direction") "f"
              (.and (.atom "dev_human_direction_role" [.var "f", .lit "flagger"] [])
                (.and (.atom "dev_human_direction_indication" [.var "f", .lit "stop"] [])
                  (.existsRegion (.lit "travel_region") "r"
                    (.and (.atom "dev_governs" [.var "f", .var "r"] [])
                          (.atom "rel_occupies" [.var "s", .var "r"] []))))) } ] }

-- ---------------------------------------------------------------------------------------------
-- Structures
-- ---------------------------------------------------------------------------------------------

def hwy : Structure := Build.rect 100 .highway (m (-100)) (m (-10)) (m 200) (m 14)

/-- Lane 1 running through, entering no intersection. -/
def laneOpen : Structure :=
  { Build.lane 1 [(m (-100), m 0), (m 200, m 0), (m 200, m 4), (m (-100), m 4)] Build.east
      (entersNone := true) with ways := some [100] }

/-- Lane 1 as an approach to intersection 200. -/
def laneApproach : Structure :=
  { Build.lane 1 [(m (-100), m 0), (m 25, m 0), (m 25, m 4), (m (-100), m 4)] Build.east
      (enters := some 200) with ways := some [100] }

def junction : Structure :=
  { Build.rect 200 .intersection (m 25) (m (-10)) (m 45) (m 14) with ways := some [100] }

def stopLine : Structure :=
  { Build.rect 300 .stopLine (m 18) (m 0) (m 19) (m 4) with
      entranceOf := [1], entranceObserved := true, markedBy := some .pavement, ways := some [100] }

def crosswalk : Structure :=
  { Build.rect 310 .crosswalk (m 19) (m (-10)) (m 23) (m 14) with
      entranceOf := [1], entranceObserved := true, marked := some true, ways := some [100] }

def railCrossing : Structure :=
  { Build.rect 400 .railwayCrossing (m 26) (m (-10)) (m 30) (m 14) with
      crossingKind := some .railroad, ways := some [100] }

def openRoad : List Structure := [hwy, laneOpen]
def approach : List Structure := [hwy, laneApproach, junction]

-- ---------------------------------------------------------------------------------------------
-- Devices
-- ---------------------------------------------------------------------------------------------

/-- A device placed at the roadside at (20, -2). -/
def roadside (d : Device) : Device := { d with position := some (m 20, m (-2)), mounting := some .roadside }

def speedSign : Device := roadside (Build.speedLimit 50 [1] (Units.mph 35) .maximum)
def redSignal : Device := roadside { Build.signal 51 [1] [.circularRed] with uncovered := some true }
def regSign : Device := roadside { Build.sign 52 .regulatorySign [1] with code := some .keepRight, conditions := some {} }
def yieldSign : Device := roadside (Build.sign 53 .yieldSign [1])
def stopSign : Device := roadside (Build.sign 54 .stopSign [1])
def railLightsOn : Device :=
  roadside { Build.device 55 .railwaySignalOrGate [1] with railLights := some .flashing, gate := some .up }
def railGateDown : Device :=
  roadside { Build.device 55 .railwaySignalOrGate [1] with railLights := some .dark, gate := some .down }
def laneControl : Device := roadside { Build.device 56 .laneControlSignal [1] with laneControl := some .greenDownArrow }
def beacon : Device := roadside { Build.device 57 .speedLimitBeacon [1] with flashing := some true }
def crossingWarning : Device := roadside { Build.device 58 .crossingWarningSignal [1] with active := some false }
def zone : Device := roadside (Build.zoneSign 59 [1] .school false (some {}))
def temporaryControl : Device := roadside (Build.device 60 .temporaryTrafficControl [1])
def police : Device :=
  { Build.device 61 .humanDirection [1] with humanRole := some .policeOfficer, humanIndication := some .stop }
def flagger : Device :=
  { Build.device 62 .humanDirection [1] with humanRole := some .flagger, humanIndication := some .stop }

-- ---------------------------------------------------------------------------------------------
-- Road users and traces
-- ---------------------------------------------------------------------------------------------

def subjectAt (x : Q) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 2) Build.east v (cm 250, m 1, cm 75)

/-- s at rest at `x` for three scenes, among `structs`, `devs` and the `others`. -/
def restingAt (x : Q) (structs : List Structure) (devs : List Device) (others : List RoadUser := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) (subjectAt x (mps 0) :: others) structs devs

/-- `forbid` (violated): A roadside speed limit sign governs the lane s occupies on highway h; s comes to rest with its body well within thirty feet of the sign's position, no other road user and no device directing a halt in the scene. -/
def forbidTrace : Trace := restingAt (m 15) openRoad [speedSign]

/-- `permit` (compliant): Same scene; s drives past the sign without halting (10 m/s, x = 0, 10, 20 m). -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt (m (10 * k)) (mps 10)] openRoad [speedSign]

/-- `idle` (not_applicable): s is at rest more than thirty feet from every roadside device. -/
def idleTrace : Trace := restingAt (m (-30)) openRoad [speedSign]

/-- `blind` (unknown): As forbid, but the sign's mounting is not recorded. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): A roadside traffic signal head governing s's lane shows circular_red; s halts within the stop-point tolerance of the stop line marking its lane, within thirty feet of the head: exception (d). -/
def branch_1Trace : Trace := restingAt (m 15) (approach ++ [stopLine]) [redSignal]

/-- `branch_2` (compliant): s halts within thirty feet of the roadside sign behind a vehicle standing in its path ahead within the queue standstill gap: exception (a). The leader stands at x = 22 m: a 2 m body gap. -/
def branch_2Trace : Trace :=
  restingAt (m 15) openRoad [speedSign]
    [Build.user 2 [.motorVehicle] (m 22, m 2) Build.east (mps 0) (cm 250, m 1, cm 75)]

/-- `purpose_standing_or_parking_halt` (violated): On a lane governed by a roadside regulatory sign, with no other road user and no device or officer directing a halt, s comes to rest with its body within thirty feet of the sign and stands there. -/
def purpose_standing_or_parking_haltTrace : Trace := restingAt (m 15) openRoad [regSign]

/-- `purpose_standing_or_parking_move` (compliant): The same situation, but s creeps past the sign at a walking pace without coming to rest, then drives on (1 m/s, x = 15, 16, 17 m). -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt (m (15 + k)) (mps 1)] openRoad [regSign]

/-- `branch_3` (compliant): exception (a), second limb: s at rest near the speed sign while a car
    crosses toward it from the north at 4 m/s, its centre passing through s's centre within the
    conflict horizon; it is not in s's path ahead. -/
def branch_3Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [subjectAt (m 15) (mps 0),
       Build.user 2 [.motorVehicle] (m 15, m (11 - 4 * k)) Build.south (mps 4) (cm 250, m 1, cm 75)]
      openRoad [speedSign]

/-- `branch_4` (compliant): exception (b): near a roadside yield sign, a flagger's stop direction
    governs s's lane, and the member rule requires s's halt. -/
def branch_4Trace : Trace := restingAt (m 15) openRoad [yieldSign, flagger]

/-- `branch_5` (compliant): exception (c): near the speed sign, a police officer directs s's lane
    to stop. -/
def branch_5Trace : Trace := restingAt (m 15) openRoad [speedSign, police]

/-- `branch_6` (compliant): exception (d), railway: a roadside railway signal with lights flashing
    (gate up) governs s's lane; s halts 8.5 m short of the railway crossing. -/
def branch_6Trace : Trace := restingAt (m 15) (openRoad ++ [railCrossing]) [railLightsOn]

/-- `branch_7` (compliant): exception (d): a roadside stop sign governs s's approach lane; s halts
    1.5 m short of the crosswalk marking the lane's entrance. -/
def branch_7Trace : Trace := restingAt (m 15) (approach ++ [crosswalk]) [stopSign]

/-- `branch_8` (compliant): exception (d): the red signal, no line marked; s halts with its front
    0.5 m short of the intersection its lane enters. -/
def branch_8Trace : Trace := restingAt (m 22) approach [redSignal]

/-- `branch_9` (compliant): exception (d), railway: the railway gate is down (lights dark); s halts
    8.5 m short of the crossing. -/
def branch_9Trace : Trace := restingAt (m 15) (openRoad ++ [railCrossing]) [railGateDown]

/-- `branch_10` (violated): s at rest within thirty feet of a roadside lane control signal. -/
def branch_10Trace : Trace := restingAt (m 15) openRoad [laneControl]

/-- `branch_11` (violated): s at rest within thirty feet of a roadside speed limit beacon. -/
def branch_11Trace : Trace := restingAt (m 15) openRoad [beacon]

/-- `branch_12` (violated): s at rest within thirty feet of a roadside crossing warning signal. -/
def branch_12Trace : Trace := restingAt (m 15) openRoad [crossingWarning]

/-- `branch_13` (violated): s at rest within thirty feet of a roadside zone sign. -/
def branch_13Trace : Trace := restingAt (m 15) openRoad [zone]

/-- `branch_14` (violated): s at rest within thirty feet of a roadside temporary traffic control
    device. -/
def branch_14Trace : Trace := restingAt (m 15) openRoad [temporaryControl]

/-- The roadway 5 (y ∈ [-4, 4]) recorded as the eastbound approach segment to intersection 200,
    with lane 1 (y ∈ [0, 4], recorded as entering no intersection) and lane 8 (y ∈ [-4, 0],
    entering 200) on it; a stop line marks the roadway's entrance. -/
def roadwayApproach : List Structure :=
  [ hwy,
    { Build.rect 5 .roadway (m (-100)) (m (-4)) (m 25) (m 4) with
        lane := some { entersIntersection := some 200 }, ways := some [100] },
    { Build.lane 1 [(m (-100), m 0), (m 25, m 0), (m 25, m 4), (m (-100), m 4)] Build.east
        (entersNone := true) with ways := some [100] },
    { Build.lane 8 [(m (-100), m (-4)), (m 25, m (-4)), (m 25, m 0), (m (-100), m 0)] Build.east
        (enters := some 200) with ways := some [100] },
    junction,
    { Build.rect 301 .stopLine (m 18) (m (-4)) (m 19) (m 4) with
        entranceOf := [5], entranceObserved := true, markedBy := some .pavement, ways := some [100] } ]

/-- `branch_15` (compliant): exception (d) through a carrier that is no lane: a roadside stop sign
    governs roadway 5, the approach to intersection 200; s occupies it and lane 1, which enters no
    intersection, not lane 8, which does; s halts 0.5 m short of the stop line marking the roadway's
    entrance. -/
def branch_15Trace : Trace := restingAt (m 15) roadwayApproach [roadside (Build.sign 54 .stopSign [5])]

/-- `branch_16` (compliant): exception (d): a roadside railway signal with lights flashing governs
    s's approach lane; s halts 0.5 m short of the stop line marking the lane; no crossing near. -/
def branch_16Trace : Trace := restingAt (m 15) (approach ++ [stopLine]) [railLightsOn]

/-- `branch_17` (violated): as branch_16, but the railway signal is dark and its gate up: it
    directs no halt. -/
def branch_17Trace : Trace :=
  restingAt (m 15) (approach ++ [stopLine])
    [roadside { Build.device 55 .railwaySignalOrGate [1] with railLights := some .dark, gate := some .up }]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A13"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberFlaggerStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.mounting"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated
  , witness "branch_15" branch_15Trace .compliant
  , witness "branch_16" branch_16Trace .compliant
  , witness "branch_17" branch_17Trace .violated ]

end TrafficSpecWitness.LVMC_11_52_130_A13
