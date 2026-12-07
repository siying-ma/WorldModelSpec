/-
  Witnesses for LVMC_11_60_020.

  Geometry (the witness's own figures; none appears in the rule). +x east, +y north.
  - Curb zone 10: x ∈ [0, 40], y ∈ [-3, 0], kind bus_stop (or taxicab_stand in branch_1).
  - Lane 11 (device witnesses only): x ∈ [-20, 60], y ∈ [0, 4], governed by the device 20.
  - Subject, track 1: a car (motor_vehicle) heading east, half-extents 2.5 × 1 × 0.75 m.
    In the curb-zone-only scenes it stands at (15, -1.5) (footprint y ∈ [-2.5, -0.5], wholly in
    the zone); in the device scenes at (15, -0.5) (y ∈ [-1.5, 0.5], across the zone and the lane).
  - Other vehicle, track 2: a car ahead in the subject's path, at rest; 2 m gap in branch_2,
    9 m gap in branch_9 (reading: queue standstill gap 4 m).
  - Speeds: at rest 0 m/s (reading: tolerance 0.1 m/s); moving 6 m/s (permit) and 3 m/s
    (purpose_…_move). Three instants, 1 s apart.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_020
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_020

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- Half-extents of a passenger car. -/
def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)

/-- A curb zone of a kind. -/
def curbZone (kind : CurbZoneKind) : Structure :=
  { Build.rect 10 .curbZone (m 0) (m (-3)) (m 40) (m 0) with curbKind := some kind }

/-- The travel lane beside the curb. -/
def laneBeside : Structure := Build.rect 11 .lane (m (-20)) (m 0) (m 60) (m 4)

/-- A car with the doors given. -/
def car (track : TrackId) (pos : Vec) (speed : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user track [.motorVehicle] pos Build.east speed carExtent)
    (fun s => { s with doorsOpen := some doors })

/-- The subject halted with its curb door open across the curb zone and the lane, with a device. -/
def deviceTrace (dev : Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 15, cm (-50)) (m 0) [.curb] ]
      [ curbZone .busStop, laneBeside ]
      [ dev ]

/-- `forbid` (violated): A private passenger car stands with its doors closed in a bus_stop curb zone; no other road user and no device is in the scene. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 15, cm (-150)) (m 0) [] ]
      [ curbZone .busStop ]
      [ ]

/-- `permit` (compliant): A private passenger car drives through the bus_stop curb zone at 6 m/s without halting. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (10 + 6 * k), cm (-150)) (m 6) [] ]
      [ curbZone .busStop ]
      [ ]

/-- `idle` (not_applicable): A bus (bus aggregate) stands with its doors closed in a bus_stop curb zone, and no taxicab stand is in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.withSignals
          (Build.user 1 [.bus, .motorVehicle] (m 15, cm (-150)) Build.east (m 0) (m 6, cm 125, cm 150))
          (fun s => { s with doorsOpen := some [] }) ]
      [ curbZone .busStop ]
      [ ]

/-- `blind` (unknown): A private car stands with doors closed, but the source does not report which regions its footprint overlaps. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 15, cm (-150)) (m 0) [] ]
      [ curbZone .busStop ]
      [ ]

/-- `branch_1` (violated): A trailer tracked as a road user of its own (a vehicle, of a class the reading decides is no taxicab) stands in a taxicab_stand curb zone, alone in the scene and with no device directing it: only a taxicab is relieved in a taxicab stand. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.withSignals
          (Build.user 1 [.trailer] (m 15, cm (-150)) Build.east (m 0) (m 3, m 1, cm 150))
          (fun s => { s with doorsOpen := some [] }) ]
      [ curbZone .taxicabStand ]
      [ ]

/-- `branch_2` (compliant): A private car halts with its curb-side door open in a bus_stop curb zone because a stopped vehicle lies 2 m ahead in its path: the halt is excepted from stopping and it is not standing. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 15, cm (-150)) (m 0) [.curb]
      , car 2 (m 22, cm (-150)) (m 0) [] ]
      [ curbZone .busStop ]
      [ ]

/-- `branch_3` (violated): A private car halts with its curb-side door open in a bus_stop curb zone, alone in the scene and with no device directing it: it stops there. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 15, cm (-150)) (m 0) [.curb] ]
      [ curbZone .busStop ]
      [ ]

/-- `branch_4` (compliant): the car halts, curb door open, across the bus stop and the lane a
    police officer showing stop directs. -/
def branch_4Trace : Trace :=
  deviceTrace { Build.device 20 .humanDirection [11] with
                humanRole := some .policeOfficer, humanIndication := some .stop }

/-- `branch_5` (compliant): the same halt, the lane governed by a signal showing circular red. -/
def branch_5Trace : Trace :=
  deviceTrace (Build.signal 20 [11] [.circularRed])

/-- `branch_6` (compliant): the same halt, the lane governed by a stop sign. -/
def branch_6Trace : Trace :=
  deviceTrace (Build.sign 20 .stopSign [11])

/-- `branch_7` (compliant): the same halt, the lane governed by a railway signal with its lights
    flashing and its gate up. -/
def branch_7Trace : Trace :=
  deviceTrace { Build.device 20 .railwaySignalOrGate [11] with
                railLights := some .flashing, gate := some .up }

/-- `branch_8` (compliant): the same halt, the lane governed by a railway gate that is down, its
    lights dark. -/
def branch_8Trace : Trace :=
  deviceTrace { Build.device 20 .railwaySignalOrGate [11] with
                railLights := some .dark, gate := some .down }

/-- `branch_9` (violated): the car halts, curb door open, in the bus stop with a stopped car in its
    path 9 m ahead: too far to hold it in place. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 15, cm (-150)) (m 0) [.curb]
      , car 2 (m 29, cm (-150)) (m 0) [] ]
      [ curbZone .busStop ]
      [ ]

/-- `purpose_standing_or_parking_halt` (violated): A private car with doors closed is at rest in a bus_stop curb zone, alone in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car 1 (m 15, cm (-150)) (m 0) [] ]
      [ curbZone .busStop ]
      [ ]

/-- `purpose_standing_or_parking_move` (compliant): The same private car in the same bus_stop zone is moving at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (12 + 3 * k), cm (-150)) (m 3) [] ]
      [ curbZone .busStop ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_60_020"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_60_020
