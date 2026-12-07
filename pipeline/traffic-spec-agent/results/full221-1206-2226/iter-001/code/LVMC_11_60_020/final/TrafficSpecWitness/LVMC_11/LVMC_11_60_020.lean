/-
  Witnesses for LVMC_11_60_020.

  Geometry (the witness's own figures; none appears in the rule). +x east, +y north. The curb lies
  along y = 0. A curb zone (region 10) is the rectangle x ∈ [0, 20], y ∈ [0, 2], of kind bus_stop
  or taxicab_stand as the scene says. Where a device scene needs a travel region, a lane (region 11)
  covers x ∈ [-50, 50], y ∈ [1, 5]. The subject (track 1) heads east with its reference point at
  y = 1.5 and half-extents 2.25 m × 0.9 m × 0.75 m, so its footprint (y ∈ [0.6, 2.4]) overlaps the
  zone and, where built, the lane. A halted body has speed 0 (tolerance 0.1 m/s); a moving one
  3 or 6 m/s. In `branch_2` a second car (track 2) stands with its rear 2 m ahead of the subject's
  front (queue standstill gap 4 m). Devices (20) govern the lane. Three observations 1 s apart.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_020
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_020

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- A road user of the given classes heading east at (x, 1.5 m), with the doors open listed. -/
def body (track : TrackId) (classes : List RoadUserClass) (x : Q) (speed : Q)
    (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user track classes (x, cm 150) Build.east speed carExtent)
    fun g => { g with doorsOpen := some doors }

def car (x : Q) (speed : Q) (doors : List DoorSide) : RoadUser :=
  body 1 [.motorVehicle] x speed doors

def busStop : Structure := { Build.rect 10 .curbZone (m 0) (m 0) (m 20) (m 2) with curbKind := some .busStop }
def taxiStand : Structure := { Build.rect 10 .curbZone (m 0) (m 0) (m 20) (m 2) with curbKind := some .taxicabStand }
def lane : Structure := Build.rect 11 .lane (m (-50)) (m 1) (m 50) (m 5)

/-- `forbid` (violated): A private passenger car stands with its doors closed in a bus_stop curb zone; no other road user and no device is in the scene. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10) Q.zero []] [busStop] []

/-- `permit` (compliant): A private passenger car drives through the bus_stop curb zone at 6 m/s without halting. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (m (4 + 6 * (k : Int))) (Units.metresPerSecond 6) []] [busStop] []

/-- `idle` (not_applicable): A bus (bus aggregate) stands with its doors closed in a bus_stop curb zone, and no taxicab stand is in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [body 1 [.bus] (m 10) Q.zero []] [busStop] []

/-- `blind` (unknown): A private car stands with doors closed, but the source does not report which regions its footprint overlaps. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10) Q.zero []] [busStop] []

/-- `branch_1` (violated): A bus stands with its doors closed in a taxicab_stand curb zone: the bus is relieved only in a bus stop. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [body 1 [.bus] (m 10) Q.zero []] [taxiStand] []

/-- `branch_2` (compliant): A private car halts with its curb-side door open in a bus_stop curb zone because a stopped vehicle lies 2 m ahead in its path: the halt is excepted from stopping and it is not standing. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 8) Q.zero [.curb]
      , body 2 [.motorVehicle] (cm 1450) Q.zero [] ]
      [busStop] []

/-- `branch_3` (violated): A private car halts with its curb-side door open in a bus_stop curb zone, alone in the scene and with no device directing it: it stops there. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10) Q.zero [.curb]] [busStop] []

/-- A car halted with its curb door open in the bus stop, on a lane governed by the device. -/
def directedTrace (d : Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10) Q.zero [.curb]] [busStop, lane] [d]

/-- `branch_4` (compliant): halted with a door open in the bus stop, its lane governed by a police officer showing stop. -/
def branch_4Trace : Trace :=
  directedTrace { Build.device 20 .humanDirection [11] with
    humanRole := some .policeOfficer, humanIndication := some .stop }

/-- `branch_5` (compliant): halted with a door open in the bus stop, its lane governed by a signal showing circular red. -/
def branch_5Trace : Trace := directedTrace (Build.signal 20 [11] [.circularRed])

/-- `branch_6` (compliant): halted with a door open in the bus stop, its lane governed by a stop sign. -/
def branch_6Trace : Trace := directedTrace (Build.sign 20 .stopSign [11])

/-- `branch_7` (compliant): halted with a door open in the bus stop, its lane governed by a railway signal with lights flashing, gate up. -/
def branch_7Trace : Trace :=
  directedTrace { Build.device 20 .railwaySignalOrGate [11] with
    railLights := some .flashing, gate := some .up }

/-- `branch_8` (compliant): halted with a door open in the bus stop, its lane governed by a railway gate down, lights dark. -/
def branch_8Trace : Trace :=
  directedTrace { Build.device 20 .railwaySignalOrGate [11] with
    railLights := some .dark, gate := some .down }

/-- `branch_9` (violated): a trailer (a vehicle, no taxicab) stands in a taxicab_stand curb zone. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [body 1 [.trailer] (m 10) Q.zero []] [taxiStand] []

/-- `purpose_standing_or_parking_halt` (violated): A private car with doors closed is at rest in a bus_stop curb zone, alone in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10) Q.zero []] [busStop] []

/-- `purpose_standing_or_parking_move` (compliant): The same private car in the same bus_stop zone is moving at 3 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (m (7 + 3 * (k : Int))) (Units.metresPerSecond 3) []] [busStop] []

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
