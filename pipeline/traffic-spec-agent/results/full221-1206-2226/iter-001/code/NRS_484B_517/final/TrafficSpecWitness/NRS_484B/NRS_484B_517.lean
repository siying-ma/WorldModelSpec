/-
  Witnesses for NRS_484B_517.

  Geometry (the witness's own figures, none of them in the rule): a curb zone (region 10) along the
  south edge of an eastbound street, x 0…20 m, y 0…3 m, of kind bus_stop or taxicab_stand. The
  subject s (track 1) is a car 4.5 m × 1.8 m heading east, its reference point at (10, 1.5), so its
  footprint lies within the zone. Scenes are 1 s apart.

  Device scenes (branch_3 … branch_7): the zone is shortened to x 0…13 m; an eastbound lane
  (region 20, y 3…6.5 m) enters an intersection (region 30, x 14…30 m, y −5…15 m); a pavement stop
  line (region 40, x 13…13.3 m) records that it marks the lane's entrance. s stands at (10, 2.8), its
  footprint over both the zone and the lane, its front 0.75 m short of the stop line.

  permit / branch_1: 31 scenes (0 … 30 s); s arrives at 3 m/s at t = 0, is at rest from t = 1 s, its
  curb door open from t = 10 s; the window is 25 … 30 s (at rest 24–29 s, door open 15–20 s).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_517
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_517

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A passenger-car-sized body: half-length 2.25 m, half-width 0.9 m, half-height 0.75 m. -/
def carBody : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The curb zone of a kind, x 0…`x1`, y 0…3 m. -/
def zone (kind : CurbZoneKind) (x1 : Q := m 20) : Structure :=
  { Build.rect 10 .curbZone (m 0) (m 0) x1 (m 3) with curbKind := some kind }

def withDoors (u : RoadUser) (ds : List DoorSide) : RoadUser :=
  Build.withSignals u fun g => { g with doorsOpen := some ds }

/-- The subject at rest at (10, `y`), doors as given. -/
def subjectAtRest (classes : List RoadUserClass) (y : Q := cm 150) (doors : List DoorSide := []) :
    RoadUser :=
  withDoors (Build.user 1 classes (m 10, y) Build.east (m 0) carBody) doors

/-- The scene of forbid / purpose_standing_or_parking_halt: a car at rest on a bus stop. -/
def carAtRestOnBusStop (t : Timestamp) : Scene :=
  Build.scene t (some 1) [subjectAtRest [.motorVehicle]] [zone .busStop] []

/-- `forbid` (violated): A car (not a bus) is at rest for two minutes, doors closed, on a bus_stop curb zone; no other road user, officer or device. -/
def forbidTrace : Trace :=
  Build.trace 121 0 (Units.seconds 1) fun _k t => carAtRestOnBusStop t

/-- The permit scene at instant `k`: s arrives at k = 0, rests from k = 1, its curb door open from
    k = 10; `others` are added. -/
def loadingScene (k : Nat) (t : Timestamp) (others : List RoadUser) : Scene :=
  let s : RoadUser :=
    if k == 0 then withDoors (Build.user 1 [.motorVehicle] (m 7, cm 150) Build.east (m 3) carBody) []
    else subjectAtRest [.motorVehicle] (doors := if k ≥ 10 then [.curb] else [])
  Build.scene t (some 1) (s :: others) [zone .taxicabStand] []

/-- `permit` (compliant): A passenger car is at rest on a taxicab_stand curb zone for 30 s with its curb door opened 20 s ago; no bus or taxicab is behind it. -/
def permitTrace : Trace :=
  Build.trace 31 0 (Units.seconds 1) fun k t => loadingScene k t []

/-- `idle` (not_applicable): A bus is at rest on a bus_stop curb zone. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ withDoors (Build.user 1 [.bus] (m 10, cm 150) Build.east (m 0) (cm 600, cm 125, cm 150)) [] ]
      [ zone .busStop ]
      [ ]

/-- `blind` (unknown): As forbid, but the car's speed is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => carAtRestOnBusStop t

/-- `branch_1` (violated): As permit, but a taxicab is halted 6 m behind the car with the car in its path ahead. -/
def branch_1Trace : Trace :=
  Build.trace 31 0 (Units.seconds 1) fun k t =>
    -- the taxicab's front at x = 1.75, 6 m behind the car's rear (x = 7.75)
    loadingScene k t [ withDoors (Build.user 2 [.taxicab] (cm (-50), cm 150) Build.east (m 0) carBody) [] ]

/-- `branch_2` (compliant): A car is at rest on a bus_stop curb zone, doors closed, held behind a vehicle stopped 2 m ahead in its path. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAtRest [.motorVehicle]
        -- its rear at x = 14.25, 2 m ahead of the car's front (x = 12.25)
      , withDoors (Build.user 2 [.motorVehicle] (cm 1650, cm 150) Build.east (m 0) carBody) [] ]
      [ zone .busStop ]
      [ ]

/-- The device scenes' structures: the shortened bus stop, the lane, the intersection, the stop line. -/
def approachStructures : List Structure :=
  [ zone .busStop (m 13)
  , Build.lane 20 [(m 0, m 3), (m 14, m 3), (m 14, cm 650), (m 0, cm 650)] Build.east
      (enters := some 30)
  , Build.rect 30 .intersection (m 14) (m (-5)) (m 30) (m 15)
  , { Build.rect 40 .stopLine (m 13) (m 3) (cm 1330) (cm 650) with
        entranceOf := [20], entranceObserved := true, markedBy := some .pavement } ]

/-- A car at rest on the bus stop and the lane, short of the stop line, with the given devices. -/
def approachTrace (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ subjectAtRest [.motorVehicle] (cm 280) ] approachStructures devices

/-- `branch_3` (compliant): the car stands on the bus stop at a police officer's stop direction governing its lane. -/
def branch_3Trace : Trace :=
  approachTrace
    [ { Build.device 50 .humanDirection [20] with
          humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_4` (compliant): the car stands on the bus stop at the stop line of a stop-sign-controlled approach. -/
def branch_4Trace : Trace :=
  approachTrace [ Build.sign 80 .stopSign [20] ]

/-- `branch_5` (compliant): the car stands on the bus stop at the stop line of an approach whose signal shows circular red. -/
def branch_5Trace : Trace :=
  approachTrace [ Build.signal 70 [20] [.circularRed] ]

/-- `branch_6` (compliant): the car stands on the bus stop while a railway gate governing its lane is down (lights dark). -/
def branch_6Trace : Trace :=
  approachTrace
    [ { Build.device 60 .railwaySignalOrGate [20] with railLights := some .dark, gate := some .down } ]

/-- `branch_7` (compliant): the car stands on the bus stop while a railway signal governing its lane flashes (gate up). -/
def branch_7Trace : Trace :=
  approachTrace
    [ { Build.device 60 .railwaySignalOrGate [20] with railLights := some .flashing, gate := some .up } ]

/-- `branch_8` (compliant): the car stands on the bus stop while a car passes it westbound 2 m to its
    left (centre to centre) at 5 m/s, closing to its closest approach within 2.5 s. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAtRest [.motorVehicle]
      , withDoors (Build.user 2 [.motorVehicle] (Q.sub (cm 2250) (m (5 * k)), cm 350) Build.west (m 5)
          carBody) [] ]
      [ zone .busStop ]
      [ ]

/-- `branch_9` (not_applicable): a taxicab at rest on a taxicab stand. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ subjectAtRest [.taxicab] ] [ zone .taxicabStand ] [ ]

/-- `purpose_standing_or_parking_halt` (violated): As forbid: the car is at rest on the bus stop. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => carAtRestOnBusStop t

/-- `purpose_standing_or_parking_move` (compliant): Same scene, but the car moves along the bus stop at 4 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ withDoors (Build.user 1 [.motorVehicle] (m (6 + 4 * k), cm 150) Build.east (m 4) carBody) [] ]
      [ zone .busStop ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_517"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant (window := some (25000, 30000))
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .violated (window := some (25000, 30000))
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.NRS_484B_517
