/-
  Witnesses for NRS_484B_517.

  Geometry (the witness's own figures, nowhere in the rule): a curb zone (region 10) along the
  north side of an east-bound lane, x 0..20 m, y 3..6 m, of kind bus_stop (or taxicab_stand in
  branch_4). The lane (region 11) is x -40..60 m, y 0..3 m; a second lane (region 12), y -3..0 m,
  is governed by devices that do not govern lane 11. The subject s (track 1), a car (half-extents
  2.5 × 1 × 0.75 m), stands at (8, 4.5) heading east, wholly on the curb zone; in branch_6 and
  branch_7 at (8, 3.5), across the lane and the zone. Other road users are track 2. Scenes every second
  (branch_3: every second for 70 s, beyond the 60 s passenger time).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_517
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_517

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)
def busExtent : Q × Q × Q := (m 6, cm 125, cm 150)

def zone (kind : CurbZoneKind) : Structure :=
  { Build.rect 10 .curbZone (m 0) (m 3) (m 20) (m 6) with curbKind := some kind }
def busStop : Structure := zone .busStop
def lane11 : Structure := Build.rect 11 .lane (m (-40)) (m 0) (m 60) (m 3)
def lane12 : Structure := Build.rect 12 .lane (m (-40)) (m (-3)) (m 60) (m 0)

def doors (u : RoadUser) (open_ : List DoorSide) : RoadUser :=
  Build.withSignals u fun g => { g with doorsOpen := some open_ }

/-- A road user of `classes` at rest at (x, y) heading east, doors as given. -/
def standing (track : TrackId) (classes : List RoadUserClass) (x y : Q) (ext : Q × Q × Q)
    (open_ : List DoorSide := []) : RoadUser :=
  doors (Build.user track classes (x, y) Build.east Q.zero ext) open_

def car (open_ : List DoorSide := []) : RoadUser := standing 1 [.motorVehicle] (m 8) (cm 450) carExtent open_

/-- `forbid` (violated): A car of no bus or taxicab class comes to rest on a bus_stop curb zone with doors closed; no other road user and no directing device in the scene: decided with s alone. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ car ] [ busStop ] [ ]

/-- `permit` (compliant): the car at rest on the bus stop, doors closed, held 1 m behind another car at rest directly ahead of it (within the queue standstill gap). -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car, standing 2 [.motorVehicle] (m 14) (cm 450) carExtent ]
      [ busStop ] [ ]

/-- `idle` (not_applicable): A bus comes to rest on a bus_stop curb zone: the rule does not apply to a bus there. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ standing 1 [.bus] (m 10) (cm 450) busExtent ] [ busStop ] [ ]

/-- `blind` (unknown): As forbid, but whether the car's footprint overlaps the curb zone is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): the car halts on the bus stop with its curb door open for 3 s, then drives
    off; a bus at rest 6.5 m behind it, off the zone, has the car in its path ahead. -/
def branch_1Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    let s : RoadUser :=
      if k < 3 then car [.curb]
      else doors (Build.user 1 [.motorVehicle] (m (8 + 3 * ((k : Int) - 2)), cm 450) Build.east
        (Units.metresPerSecond 3) carExtent) []
    Build.scene t (some 1)
      [ s, standing 2 [.bus] (m (-7)) (cm 450) busExtent ]
      [ busStop ] [ ]

/-- `branch_2` (violated): a trailer (of no passenger-vehicle class) at rest on the bus stop with a
    door open, nobody about: the loading exception does not reach it. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ standing 1 [.trailer] (m 8) (cm 450) carExtent [.curb] ] [ busStop ] [ ]

/-- `branch_3` (violated): the car stands on the bus stop with a door open for 70 s, longer than the
    passenger time: the halt is no longer expeditious loading. -/
def branch_3Trace : Trace :=
  Build.trace 71 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ car [.curb] ] [ busStop ] [ ]

/-- `branch_4` (violated): the car halts on a taxicab stand with a door open; a taxicab waits 6.5 m
    behind it, off the stand, with the car in its path ahead. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car [.curb], standing 2 [.taxicab] (m (-4)) (cm 450) carExtent ]
      [ zone .taxicabStand ] [ ]

/-- `branch_5` (compliant): the car at rest on the bus stop, doors closed; another car comes up
    behind it at 5 m/s, its centre reaching the car's within 2.2 s: the halt avoids a conflict. -/
def branch_5Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car,
        doors (Build.user 2 [.motorVehicle] (m (-3 + 5 * (k : Int)), cm 450) Build.east
          (Units.metresPerSecond 5) carExtent) [] ]
      [ busStop ] [ ]

/-- `branch_6` (compliant): the car at rest across lane 11 and the bus stop, doors closed; at each
    second one device governing lane 11 directs it to halt — a police officer's stop, a circular
    red, flashing railway lights, a lowered gate — the others showing no halt. -/
def branch_6Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let officer : Device :=
      { Build.device 20 .humanDirection [11] with
          humanRole := some .policeOfficer
          humanIndication := some (if k == 0 then .stop else .proceed) }
    let head : Device := Build.signal 22 [11] [if k == 1 then .circularRed else .circularGreen]
    let rail : Device :=
      { Build.device 23 .railwaySignalOrGate [11] with
          railLights := some (if k == 2 then .flashing else .dark)
          gate := some (if k == 3 then .down else .up) }
    Build.scene t (some 1)
      [ standing 1 [.motorVehicle] (m 8) (cm 350) carExtent ]
      [ busStop, lane11, lane12 ]
      [ officer, head, rail ]

/-- `branch_7` (compliant): the car at rest across lane 11 and the bus stop, doors closed, at a stop
    sign governing lane 11. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ standing 1 [.motorVehicle] (m 8) (cm 350) carExtent ]
      [ busStop, lane11, lane12 ]
      [ Build.sign 21 .stopSign [11] ]

/-- `purpose_standing_or_parking_halt` (violated): A car of no bus or taxicab class on a bus_stop curb zone comes to rest there with doors closed and stays; no other road user, no directing device: the halt is the standing the words forbid. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ car ] [ busStop ] [ ]

/-- `purpose_standing_or_parking_move` (compliant): In the same situation the car drives along the bus_stop curb zone without coming to rest: it does not stand or park there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ doors (Build.user 1 [.motorVehicle] (m (4 + 2 * (k : Int)), cm 450) Build.east
          (Units.metresPerSecond 2) carExtent) [] ]
      [ busStop ] [ ]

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
  [ witness "forbid" forbidTrace .violated (window := some (0, 2000))
  , witness "permit" permitTrace .compliant (window := some (0, 2000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 2000))
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"] (window := some (0, 2000))
  , witness "branch_1" branch_1Trace .violated (window := some (0, 4000))
  , witness "branch_2" branch_2Trace .violated (window := some (0, 2000))
  , witness "branch_3" branch_3Trace .violated (window := some (60000, 70000))
  , witness "branch_4" branch_4Trace .violated (window := some (0, 2000))
  , witness "branch_5" branch_5Trace .compliant (window := some (0, 1000))
  , witness "branch_6" branch_6Trace .compliant (window := some (0, 3000))
  , witness "branch_7" branch_7Trace .compliant (window := some (0, 2000))
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated (window := some (0, 2000))
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant (window := some (0, 2000)) ]

end TrafficSpecWitness.NRS_484B_517
