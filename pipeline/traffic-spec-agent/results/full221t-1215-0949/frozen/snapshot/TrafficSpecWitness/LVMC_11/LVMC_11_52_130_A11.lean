/-
  Witnesses for LVMC_11_52_130_A11.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - intersection 1: the square x ∈ [0, 20] m, y ∈ [-10, 10] m;
  - lane 2: the eastbound approach x ∈ [-100, 0] m, y ∈ [-4, 0] m, entering intersection 1;
  - s (track 1): a car, half-extents 2.5 × 1 × 0.75 m, heading east on y = -2 m; its front lies
    2 m (centre x = -4.5 m) from the intersection unless a scene says otherwise. Fifteen feet is
    4.572 m.
  - a stop line 3 (x ∈ [-3.3, -3.0] m) or a crosswalk 4 (x ∈ [-3, 0] m) marks lane 2's entrance
    where a scene builds it.
  Three instants, 1 s apart unless a moving body sets a shorter step.
  Every witness names, in `setMembers`, one small rule standing for the library: a lane control
  signal showing red_x over the lane s occupies requires s to halt (case `red_x`).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A11
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A11

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A car heading east on the lane's centre line, its centre at `xCm` centimetres. -/
def car (track : TrackId) (xCm : Int) (speed : Q) (halfLenCm : Int := 250) : RoadUser :=
  Build.user track [.motorVehicle] (cm xCm, m (-2)) Build.east speed (cm halfLenCm, m 1, cm 75)

def intersection : Structure := Build.rect 1 .intersection (m 0) (m (-10)) (m 20) (m 10)

def lane : Structure :=
  Build.lane 2 [(m (-100), m (-4)), (m 0, m (-4)), (m 0, m 0), (m (-100), m 0)] Build.east
    (enters := some 1)

def stopLine (x0 x1 : Int) : Structure :=
  { Build.rect 3 .stopLine (cm x0) (m (-4)) (cm x1) (m 0) with
      entranceOf := [2], entranceObserved := true, markedBy := some .pavement }

def crosswalk : Structure :=
  { Build.rect 4 .crosswalk (m (-3)) (m (-10)) (m 0) (m 0) with
      entranceOf := [2], entranceObserved := true, marked := some true }

def base : List Structure := [intersection, lane]

/-- The library's stand-in: a lane control signal's red X over the lane s occupies requires a halt. -/
def memberRedX : Rule :=
  let atRest : Formula := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
  { id := "MEMBER_lane_control_red_x"
    laws := []
    binders := [ { name := "s", cls := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability :=
      .existsRegion (.lit "travel_region") "c"
        (.and (.atom "rel_occupies" [.var "s", .var "c"] [])
          (.existsDevice (.lit "lane_control_signal") "d"
            (.and (.atom "dev_governs" [.var "d", .var "c"] [])
              (.atom "dev_lane_control_signal_state" [.var "d", .lit "red_x"] []))))
    obligation := atRest
    cases := [ { name := "red_x", kind := .requires .halt, shown := atRest } ] }

/-- `forbid` (violated): s, a car, is at rest with its front 2 m from an intersection; no other road user, device or officer is in the scene. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (-450) Q.zero] base []

/-- `permit` (compliant): s is at rest at the stop line marking its lane's entrance, 3 m from the intersection, while a traffic signal head governing its lane displays circular_red. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (-550) Q.zero] (base ++ [stopLine (-330) (-300)])
      [Build.signal 10 [2] [.circularRed]]

/-- `idle` (not_applicable): s is at rest 40 m from the nearest intersection. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (-4250) Q.zero] base []

/-- `blind` (unknown): s is 2 m from an intersection, alone, its speed not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (-450) Q.zero] base []

/-- `branch_1` (compliant): s is at rest 4 m from an intersection, 1 m behind a car halted at the stop line in its lane: the car lies in its path ahead within the queue gap. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (-650) Q.zero, car 2 (-160) Q.zero 140]
      (base ++ [stopLine (-50) (-20)]) []

/-- `branch_2` (compliant): s moves through the area within fifteen feet of the intersection at 8 m/s. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 250) fun k t =>
    Build.scene t (some 1) [car 1 (-600 + 200 * (k : Int)) (Units.metresPerSecond 8)] base []

/-- `branch_3` (compliant): s is at rest 2 m from the intersection while a car behind it in its lane closes on it at 4 m/s, its centre reaching s's within the conflict horizon. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) [car 1 (-450) Q.zero, car 2 (-1400 + 200 * (k : Int)) (Units.metresPerSecond 4)]
      base []

/-- `branch_4` (compliant): s is at rest 2 m from the intersection under a lane control signal showing a red X over its lane: a rule of the library requires it to halt. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (-450) Q.zero] base
      [{ Build.device 11 .laneControlSignal [2] with laneControl := some .redX }]

/-- `branch_5` (compliant): s is at rest 2 m from the intersection as a police officer directing its lane signals stop. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (-450) Q.zero] base
      [{ Build.device 12 .humanDirection [2] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_6` (compliant): s is at rest at the crosswalk marking its lane's entrance, 3 m from the intersection, its lane governed by a stop sign. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (-550) Q.zero] (base ++ [crosswalk])
      [Build.sign 13 .stopSign [2]]

/-- `branch_7` (compliant): s is at rest 2 m from the intersection while a railway signal governing its lane flashes, its gate up. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (-450) Q.zero] base
      [{ Build.device 14 .railwaySignalOrGate [2] with railLights := some .flashing, gate := some .up }]

/-- `branch_8` (compliant): s is at rest 2 m from the intersection while a railway gate governing its lane is down, its lights dark. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car 1 (-450) Q.zero] base
      [{ Build.device 14 .railwaySignalOrGate [2] with railLights := some .dark, gate := some .down }]

/-- `purpose_standing_or_parking_halt` (violated): s is alone, at rest 2 m from an intersection. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun _k t =>
    Build.scene t (some 1) [car 1 (-450) Q.zero] base []

/-- `purpose_standing_or_parking_move` (compliant): The same scene, s moving at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) [car 1 (-650 + 150 * (k : Int)) (Units.metresPerSecond 3)] base []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A11"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberRedX] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A11
