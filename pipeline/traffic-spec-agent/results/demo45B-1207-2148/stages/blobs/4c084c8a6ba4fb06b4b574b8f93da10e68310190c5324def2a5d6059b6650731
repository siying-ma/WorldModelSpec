/-
  Witnesses for NRS_484B_600_1c.

  Geometry (every figure here is the witness's own and appears nowhere in the rule): a highway h
  (region 20), the rectangle x ∈ [0, 400], y ∈ [-10, 10]; a lane l (region 10) on it, the
  rectangle x ∈ [0, 400], y ∈ [-2, 2], recorded as lying on h. Road user x (track 1), a motor
  vehicle 4 m × 2 m, drives east along the lane's centre from (50, 0), advancing its speed each
  second; three observations one second apart. Devices: a speed limit sign (device 100) governing
  l, and in branch_1/branch_2 a speed limit beacon (device 101) governing l. Speeds are chosen a
  clear margin above or below the sign's value.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_600_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

def laneId : RegionId := 10
def highwayId : RegionId := 20

def highway : Structure := Build.rect highwayId .highway (m 0) (m (-10)) (m 400) (m 10)
def lane : Structure :=
  { Build.rect laneId .lane (m 0) (m (-2)) (m 400) (m 2) with ways := some [highwayId] }

/-- x at observation `k`, moving east at `v` m/s (`none`: its speed unobserved). -/
def userAt (v : Int) (observed : Bool) (k : Nat) : RoadUser :=
  let u := Build.user 1 [.motorVehicle] (m (50 + v * (k : Int)), m 0) Build.east
    (Units.metresPerSecond v) (m 2, m 1, cm 75)
  if observed then u else Build.withKin u (fun kn => { kn with speed := none })

def maxSign : Device := Build.speedLimit 100 [laneId] (Units.metresPerSecond 20) .maximum
def zoneSign : Device := Build.speedLimit 100 [laneId] (Units.metresPerSecond 11) .zone
def minSign : Device := Build.speedLimit 100 [laneId] (Units.metresPerSecond 20) .minimum
def beacon (flashing : Bool) : Device :=
  { Build.device 101 .speedLimitBeacon [laneId] with flashing := some flashing }

/-- A second lane l2 (region 11) beside l, x ∈ [0, 400], y ∈ [2, 6], on h; x never overlaps it. -/
def lane2Id : RegionId := 11
def lane2 : Structure :=
  { Build.rect lane2Id .lane (m 0) (m 2) (m 400) (m 6) with ways := some [highwayId] }

def sceneTrace (v : Int) (devices : List Device) (observed : Bool := true) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [userAt v observed k] [highway, lane, lane2] devices

/-- `forbid` (violated): x (ru.aggregate vehicle) occupies lane l lying on highway h; a dev.speed_limit_sign of kind maximum, value 20 m/s, governs l; no dev.speed_limit_beacon governs l; kin.speed 25 m/s. -/
def forbidTrace : Trace := sceneTrace 25 [maxSign]

/-- `permit` (compliant): As forbid, kin.speed 18 m/s. -/
def permitTrace : Trace := sceneTrace 18 [maxSign]

/-- `idle` (not_applicable): No speed limit sign governs any region x's footprint overlaps; kin.speed 40 m/s. -/
def idleTrace : Trace := sceneTrace 40 []

/-- `blind` (unknown): As forbid, but kin.speed of x is not observed. -/
def blindTrace : Trace := sceneTrace 25 [maxSign] (observed := false)

/-- `branch_1` (not_applicable): A dev.speed_limit_sign of kind zone, value 11 m/s, is the only speed limit sign governing l, and a dev.speed_limit_beacon governing l is not flashing; kin.speed 20 m/s: the limit is not in effect. -/
def branch_1Trace : Trace := sceneTrace 20 [zoneSign, beacon false]

/-- `branch_2` (violated): As branch_1, but the beacon is flashing; kin.speed 20 m/s. -/
def branch_2Trace : Trace := sceneTrace 20 [zoneSign, beacon true]

/-- `branch_3` (not_applicable): Only a dev.speed_limit_sign of kind minimum governs l; kin.speed 40 m/s. -/
def branch_3Trace : Trace := sceneTrace 40 [minSign]

/-- `branch_4` (violated): as branch_2 (zone sign 11 m/s and a flashing beacon govern l), and a
    second maximum sign (30 m/s) governs only l2: the zone sign is still the only sign governing l,
    so its limit is in effect; kin.speed 20 m/s. -/
def branch_4Trace : Trace :=
  sceneTrace 20 [zoneSign, beacon true,
    Build.speedLimit 102 [lane2Id] (Units.metresPerSecond 30) .maximum]

/-- `branch_5` (violated): two maximum signs (20 m/s and 30 m/s) govern l, and a non-flashing
    beacon governs only l2: no beacon governs l, so both limits are in effect; kin.speed 25 m/s
    exceeds the 20 m/s limit. -/
def branch_5Trace : Trace :=
  sceneTrace 25 [maxSign, Build.speedLimit 102 [laneId] (Units.metresPerSecond 30) .maximum,
    { Build.device 101 .speedLimitBeacon [lane2Id] with flashing := some false }]

/-- `purpose_device_instruction_on` (violated): x occupies lane l on highway h at kin.speed 25 m/s; a dev.speed_limit_sign of kind maximum, value 20 m/s, governs l and no beacon governs l. -/
def purpose_device_instruction_onTrace : Trace := sceneTrace 25 [maxSign]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes without the speed limit sign: x occupies l at kin.speed 25 m/s and no device governs l. -/
def purpose_device_instruction_offTrace : Trace := sceneTrace 25 []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_600_1c"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_600_1c
