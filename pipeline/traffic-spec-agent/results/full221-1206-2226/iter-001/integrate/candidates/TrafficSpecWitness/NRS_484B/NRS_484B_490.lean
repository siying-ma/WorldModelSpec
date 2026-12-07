/-
  Witnesses for NRS_484B_490.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - highway 100: rectangle x 0…1200 m, y −10…10 m.
  - lane 11 (eastbound) y 0…4 m and lane 12 (westbound) y −4…0 m, both lying on 100.
  - curb zone 21 (no_parking, on 100): x 40…80 m, y 3.5…4 m, built in branch_3 only.
  - s (track 1): a motor vehicle, half-extents 2.5 × 1 × 0.8 m, heading east, at (60, 2) m
    (footprint y 1…3: lane 11 and the highway only); at (60, 2.75) in branch_3 (footprint reaches
    y 3.75 and overlaps the curb zone).
  - zone sign 31: narrow_highway, not an end sign, empty conditions, governing lane 11 (lane 12
    in idle). Regulatory sign 32: no_parking, governing lane 11, empty conditions (a 07:00–09:00
    window in branch_2, the observation at 15:00).
  - Halts: 0 m/s with doors closed over 120 s (scenes 60 s apart); permit and branch_4/5 over 40 s
    (20 s apart) with a curb door open; branch_1 over 1500 s (100 s apart) with the curb door open,
    beyond the dwell time from 1300 s on. The move witness drives at 8 m/s, 480 m per scene.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_490
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_490

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hwy : Structure := Build.rect 100 .highway (m 0) (m (-10)) (m 1200) (m 10)

def laneE : Structure :=
  { Build.lane 11 [(m 0, m 0), (m 1200, m 0), (m 1200, m 4), (m 0, m 4)] Build.east with
    ways := some [100] }

def laneW : Structure :=
  { Build.lane 12 [(m 0, m (-4)), (m 1200, m (-4)), (m 1200, m 0), (m 0, m 0)] Build.west with
    ways := some [100] }

def curbNoParking : Structure :=
  { Build.rect 21 .curbZone (m 40) (cm 350) (m 80) (m 4) with
    curbKind := some .noParking, ways := some [100] }

def base : List Structure := [hwy, laneE, laneW]

def narrowSign (gov : List RegionId) : Device :=
  Build.zoneSign 31 gov .narrowHighway false (some {})

def noParkingSign (conds : Conditions) : Device :=
  { Build.sign 32 .regulatorySign [11] with code := some .noParking, conditions := some conds }

def devs : List Device := [narrowSign [11], noParkingSign {}]

def vehicle (x y : Q) (speed : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] (x, y) Build.east speed (cm 250, m 1, cm 80))
    fun g => { g with doorsOpen := some doors }

def sceneAt (t : Timestamp) (u : RoadUser) (structs : List Structure) (ds : List Device)
    (env : Env := {}) : Scene :=
  Build.scene t (some 1) [u] structs ds (env := env)

/-- s at rest at (60, 2), doors closed, for 120 s. -/
def haltTrace (ds : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 60) fun _k t =>
    sceneAt t (vehicle (m 60) (m 2) Q.zero []) base ds

/-- `forbid` (violated): s, a vehicle, is at rest for 120 s with its doors closed, its footprint overlapping highway h and a lane lying on h governed by a narrow_highway zone sign and by a no_parking regulatory sign with empty conditions; no other road user is in the scene. -/
def forbidTrace : Trace := haltTrace devs

/-- `permit` (compliant): As forbid, but s has been at rest 40 s with its curb door open. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 20) fun _k t =>
    sceneAt t (vehicle (m 60) (m 2) Q.zero [.curb]) base devs

/-- `idle` (not_applicable): As forbid, but no narrow_highway zone sign governs any region s overlaps. -/
def idleTrace : Trace := haltTrace [narrowSign [12], noParkingSign {}]

/-- `blind` (unknown): As forbid, but what the signs govern is not observed. -/
def blindTrace : Trace := haltTrace devs

/-- `purpose_standing_or_parking_halt` (violated): s, a vehicle, is at rest for 120 s with its doors closed in a lane on highway h governed by a narrow_highway zone sign and a no_parking regulatory sign with empty conditions; no other road user is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := haltTrace devs

/-- `purpose_standing_or_parking_move` (compliant): As purpose_standing_or_parking_halt, but s drives along the lane at 8 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 60) fun k t =>
    sceneAt t (vehicle (m (60 + 480 * (k : Int))) (m 2) (Units.metresPerSecond 8) []) base devs

/-- `purpose_device_instruction_on` (violated): As purpose_standing_or_parking_halt: the no_parking sign is erected and governs the lane s overlaps. -/
def purpose_device_instruction_onTrace : Trace := haltTrace devs

/-- `purpose_device_instruction_off` (not_applicable): As purpose_standing_or_parking_halt, but no sign or curb zone prohibiting parking is erected at the lane s overlaps. -/
def purpose_device_instruction_offTrace : Trace := haltTrace []

/-- `branch_1` (violated): As permit, but s has been at rest 1500 s with its curb door open: no longer temporary. -/
def branch_1Trace : Trace :=
  Build.trace 16 0 (Units.seconds 100) fun _k t =>
    sceneAt t (vehicle (m 60) (m 2) Q.zero [.curb]) base devs

/-- `branch_2` (not_applicable): As forbid, but the no_parking sign's conditions (a time window) do not hold at the observation and no curb zone prohibits parking. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 60) fun _k t =>
    sceneAt t (vehicle (m 60) (m 2) Q.zero []) base
      [narrowSign [11], noParkingSign { windows := [{ startMinute := 420, endMinute := 540 }] }]
      (env := { civilTime := some { year := 2026, month := 3, day := 4, weekday := 2, minuteOfDay := 900 } })

/-- `branch_3` (violated): As forbid, but no regulatory sign governs the lane; s's footprint overlaps a curb zone of kind no_parking lying on h. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 60) fun _k t =>
    sceneAt t (vehicle (m 60) (cm 275) Q.zero []) (base ++ [curbNoParking]) [narrowSign [11]]

/-- `branch_4` (compliant): As permit, but the curb door is open only at the first observation of
    the halt and closed after: the door opened earlier in the current halt. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 20) fun k t =>
    sceneAt t (vehicle (m 60) (m 2) Q.zero (if k == 0 then [.curb] else [])) base devs

/-- `branch_5` (compliant): As permit, but the curb door is closed until the last observation of
    the halt, where it opens: the door opens later in the current halt. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 20) fun k t =>
    sceneAt t (vehicle (m 60) (m 2) Q.zero (if k == 2 then [.curb] else [])) base devs

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_490"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 120000))
  , witness "permit" permitTrace .compliant (window := some (0, 40000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 120000))
  , witness "blind" blindTrace (.unknown []) ["dev.governs"] (window := some (0, 120000))
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
      (window := some (0, 120000))
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
      (window := some (0, 120000))
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
      (window := some (0, 120000))
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
      (window := some (0, 120000))
  , witness "branch_1" branch_1Trace .violated (window := some (0, 1500000))
  , witness "branch_2" branch_2Trace .notApplicable (window := some (0, 120000))
  , witness "branch_3" branch_3Trace .violated (window := some (0, 120000))
  , witness "branch_4" branch_4Trace .compliant (window := some (0, 40000))
  , witness "branch_5" branch_5Trace .compliant (window := some (0, 40000)) ]

end TrafficSpecWitness.NRS_484B_490
