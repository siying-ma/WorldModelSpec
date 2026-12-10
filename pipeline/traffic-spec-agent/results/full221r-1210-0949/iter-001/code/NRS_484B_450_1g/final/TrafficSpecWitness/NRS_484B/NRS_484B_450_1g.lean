/-
  Witnesses for NRS_484B_450_1g.

  Geometry (all figures the witness's own; +x east, +y north, metres):
  - an eastbound lane 10, y ∈ [0, 4]; in the mid-block scenes it runs x ∈ [−100, 100] and is
    recorded as entering no intersection; in the junction scenes (branch_1, branch_7, branch_8) it
    runs x ∈ [−100, 0] and enters intersection 20 (x ∈ [0, 20], y ∈ [−10, 14]);
  - s (track 1) is a car, half-extent 2 m × 1 m, heading east on the lane centre y = 2;
  - the signal head 30 stands roadside at (0, −1) (branch_1: (−2, −1), with s at x = −8 behind a
    stop line at x ∈ [−5.5, −5], 6 m short of the intersection), south of the lane;
    with s's centre at x = −7 the body's front is 5 m short of the head and the outline–head
    distance is √(5² + 2²) ≈ 5.4 m, inside 30 ft (9.144 m); at x = −45 it is ≈ 43 m; at x = +7
    the head lies behind s along the lane's direction;
  - other road users: track 2, a car of the same size.
  The traces are three observations; every instant decides alike. The rule looks back at nothing.
  `setMembers` holds one small rule requiring a halt where a flagger directs stop on a travel
  region the road user occupies (s6's "in compliance with law"), decided false where no flagger is.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1g
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1g

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Int) : List Vec :=
  [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def carSize : Q × Q × Q := (m 2, m 1, cm 75)

/-- s at (x, 2) heading east at `speed`. -/
def subj (x : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 2) Build.east speed carSize

def still : Q := Units.metresPerSecond 0

/-- The mid-block lane: enters no intersection. -/
def laneMid : Structure := Build.lane 10 (box (-100) 0 100 4) Build.east (entersNone := true)

/-- The junction approach lane: enters intersection 20. -/
def laneJ : Structure := Build.lane 10 (box (-100) 0 0 4) Build.east (enters := some 20)
def junction : Structure := Build.rect 20 .intersection (m 0) (m (-10)) (m 20) (m 14)

/-- A signal head of kind `k` at `pos`, governing the lane. -/
def headOf (k : DeviceKind) (pos : Vec) (mount : Option DeviceMounting := some .roadside) : Device :=
  { Build.device 30 k [10] (some pos) with mounting := mount }

def trafficHead (shows : List SignalIndication) (pos : Vec := (m 0, m (-1)))
    (mount : Option DeviceMounting := some .roadside) : Device :=
  { headOf .trafficSignal pos mount with indications := some shows }

/-- The mid-block scene: s at `x` with `speed`, the green roadside head, extra users and devices. -/
def midScene (t : Timestamp) (x speed : Q) (others : List RoadUser := []) (devs : List Device := [])
    (head : Device := trafficHead [.circularGreen]) : Scene :=
  Build.scene t (some 1) (subj x speed :: others) [laneMid] (head :: devs)

/-- `forbid` (violated): s, a car, stands in its lane 5 m short of a roadside traffic signal head that lies ahead along the lane direction; no other road user is in the scene, no officer directs it, and no stop sign or red indication governs its lane: the duty binds s alone and it is violated. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => midScene t (m (-7)) still

/-- `permit` (compliant): The same scene with s moving at 10 m/s past the head's position: within 30 feet upon the approach but not at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    midScene t (m (-7 + 2 * (k : Int))) (Units.metresPerSecond 10)

/-- `idle` (not_applicable): s stands 40 m short of the nearest signal head: not within 30 feet of any signal. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => midScene t (m (-45)) still

/-- `blind` (unknown): As in forbid, but the source does not record the head's mounting: whether it is located at the side of the highway is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    midScene t (m (-7)) still (head := trafficHead [.circularGreen] (mount := none))

/-- `purpose_standing_or_parking_halt` (violated): The forbid situation: s comes to rest in its lane within 30 feet upon the approach to the roadside head and stays there, no exception holding: it stands at the place, violated. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => midScene t (m (-7)) still

/-- `purpose_standing_or_parking_move` (compliant): The same situation with s creeping forward past the head, faster than the halt tolerance: it neither stops, stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    midScene t (m (-7 + (k : Int))) (Units.metresPerSecond 1)

/-- `branch_1` (compliant): s stands at the stop line marking its lane's entrance into an intersection, the near-side roadside head 6 m ahead displaying circular_red and governing that lane: halted in compliance with the device. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subj (m (-8)) still]
      [ laneJ, junction
      , { Build.rect 21 .stopLine (cm (-550)) (m 0) (m (-5)) (m 4) with
            entranceOf := [10], entranceObserved := true, markedBy := some .pavement } ]
      [ trafficHead [.circularRed] (pos := (m (-2), m (-1))) ]

/-- `branch_2` (compliant): s stands within 30 feet upon the approach, 2 m behind a halted car directly in its path ahead: halted to avoid conflict with other traffic. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    midScene t (m (-7)) still [Build.user 2 [.motorVehicle] (m (-1), m 2) Build.east still carSize]

/-- `branch_3` (not_applicable): s stands 5 m past the roadside head, the head lying behind it along its lane's direction: not upon the approach to it. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => midScene t (m 7) still

/-- `branch_4` (compliant): as forbid, with a car 10 m to s's left heading south at 5 m/s straight at s's centre: s halted to avoid conflict with other traffic on a conflicting course (closest approach). -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 200) fun k t =>
    midScene t (m (-7)) still
      [Build.user 2 [.motorVehicle] (m (-7), m (12 - (k : Int))) Build.south (Units.metresPerSecond 5) carSize]

/-- `branch_5` (compliant): as forbid, with a police officer directing stop on s's lane. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    midScene t (m (-7)) still []
      [ { Build.device 32 .humanDirection [10] with
            humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_6` (compliant): as forbid, with a flagger directing stop on s's lane: a rule of the set requires the halt (in compliance with law); no police officer directs it. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    midScene t (m (-7)) still []
      [ { Build.device 33 .humanDirection [10] with
            humanRole := some .flagger, humanIndication := some .stop } ]

/-- `branch_7` (compliant): s stands at the crosswalk marking its lane's entrance, 7 m short of the intersection, a stop sign governing the lane, the roadside head showing green. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subj (m (-9)) still]
      [ laneJ, junction
      , { Build.rect 22 .crosswalk (m (-8)) (m 0) (m (-5)) (m 4) with
            entranceOf := [10], entranceObserved := true, marked := some true } ]
      [ trafficHead [.circularGreen], Build.sign 31 .stopSign [10] ]

/-- `branch_8` (compliant): s stands 3 m short of the intersection its lane enters, no line or crosswalk recorded, a stop sign governing the lane, the roadside head showing green. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subj (m (-5)) still]
      [ laneJ, junction ]
      [ trafficHead [.circularGreen], Build.sign 31 .stopSign [10] ]

/-- `branch_9` (violated): s stands on a roadway written without lanes, directed east, 5 m short of the roadside head ahead along it. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [subj (m (-7)) still]
      [ { Build.rect 11 .roadway (m (-100)) (m 0) (m 100) (m 4) with
            lane := some { direction := some Build.east, entersNoIntersection := true } } ]
      [ { Build.device 30 .trafficSignal [11] (some (m 0, m (-1))) with
            mounting := some .roadside, indications := some [.circularGreen] } ]

/-- `branch_10` (violated): as forbid, the head a roadside pedestrian signal head. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    midScene t (m (-7)) still (head := { headOf .pedestrianSignal (m 0, m (-1)) with
      pedState := some .dontWalkSteady })

/-- `branch_11` (violated): as forbid, the head a roadside railway crossing signal. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    midScene t (m (-7)) still (head := { headOf .railwaySignalOrGate (m 0, m (-1)) with
      railLights := some .dark })

/-- A roadside head of kind `k` at `pos`, its display recorded. -/
def headKind (k : DeviceKind) (pos : Vec) : Device :=
  match k with
  | .pedestrianSignal => { headOf k pos with pedState := some .dontWalkSteady }
  | .railwaySignalOrGate => { headOf k pos with railLights := some .dark }
  | _ => trafficHead [.circularGreen] pos

/-- In line: a wide car (half-width 1.5 m) at rest on the lane centre, its front 9.08 m short of a
    head standing on its centre line (inside 30 ft = 9.144 m; the corner reading alone would fail:
    (2·9.08)² + 3² > (2·9.144)²). -/
def inLineTrace (k : DeviceKind) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [Build.user 1 [.motorVehicle] (cm (-1108), m 2) Build.east still (m 2, cm 150, cm 75)]
      [laneMid] [headKind k (m 0, m 2)]

/-- Beside: a truck (half-length 6 m) at rest, its centre 0.5 m short of a head 9.2 m to its right,
    the lateral gap 8.2 m (inside 30 ft; the corner reading alone would fail:
    (1 − 12)² + (18.4 − 2)² > (2·9.144)²). -/
def besideTrace (k : DeviceKind) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [Build.user 1 [.truck] (cm (-50), m 2) Build.east still (m 6, m 1, cm 150)]
      [laneMid] [headKind k (m 0, cm (-720))]

/-- `branch_12` (violated): a traffic signal head in line ahead, 9.08 m from the body's front. -/
def branch_12Trace : Trace := inLineTrace .trafficSignal
/-- `branch_13` (violated): a traffic signal head beside a truck's front half, 8.2 m to the side. -/
def branch_13Trace : Trace := besideTrace .trafficSignal
/-- `branch_14` (violated): as branch_12 with a pedestrian signal head. -/
def branch_14Trace : Trace := inLineTrace .pedestrianSignal
/-- `branch_15` (violated): as branch_13 with a pedestrian signal head. -/
def branch_15Trace : Trace := besideTrace .pedestrianSignal
/-- `branch_16` (violated): as branch_12 with a railway crossing signal. -/
def branch_16Trace : Trace := inLineTrace .railwaySignalOrGate
/-- `branch_17` (violated): as branch_13 with a railway crossing signal. -/
def branch_17Trace : Trace := besideTrace .railwaySignalOrGate

/-- The rule of the set `requiredBy .halt` ranges over here: a flagger directing stop on a travel
    region the road user occupies requires it to halt. -/
def flaggerHalt : Rule :=
  let s : Arg := .var "s"
  let atRest : Formula := .derived "drv_motion_at_rest" [s] [.param "p.halt_speed_tolerance"]
  { id := "member_flagger_halt"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "h"
        (.and (.atom "dev_human_direction_role" [.var "h", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "h", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "rel_occupies" [s, .var "r"] [])
                (.atom "dev_governs" [.var "h", .var "r"] [])))))
    obligation := atRest
    cases := [ { name := "halt_for_flagger", kind := .requires .halt, shown := atRest } ] }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1g"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [flaggerHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.mounting"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated
  , witness "branch_15" branch_15Trace .violated
  , witness "branch_16" branch_16Trace .violated
  , witness "branch_17" branch_17Trace .violated ]

end TrafficSpecWitness.NRS_484B_450_1g
