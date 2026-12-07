/-
  Witnesses for NRS_484B_620_2.

  Geometry: an eastbound lane 10, x ∈ [0, 300] m, y ∈ [-2, 2] m, and a second eastbound lane 11
  beside it, y ∈ [2, 6] m. Car 1 (a motor vehicle, half-extent 2 × 1 × 1 m) drives east along
  y = 0 from x = 20 m, 10 m further at each of three instants one second apart, so its body lies
  in lane 10 only. Devices: zone sign 21 (speed_zone unless stated), speed limit sign 20 (kind
  zone, 20 m/s unless stated), both governing lane 10 unless stated; beacon 30 where stated. Every
  trace declares asm.within_city_limits false except branch_1. Forbid runs at 25 m/s (5 m/s over
  the 20 m/s limit), permit at 18 m/s (2 m/s under). Every figure here is the witness's own and
  appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_620_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_620_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def lane10 : Structure :=
  Build.lane 10 [(m 0, m (-2)), (m 300, m (-2)), (m 300, m 2), (m 0, m 2)] Build.east
def lane11 : Structure :=
  Build.lane 11 [(m 0, m 3), (m 300, m 3), (m 300, m 6), (m 0, m 6)] Build.east

/-- A three-instant trace of car 1 under the given devices. -/
def mkTrace (speed : Q) (devices : List Device) (inCity : Bool := false) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (20 + 10 * (k : Int)), m 0) Build.east speed (m 2, m 1, m 1) ]
      [ lane10, lane11 ]
      devices
      (assumptions := [("asm.within_city_limits", inCity)])

def zone (governs : List RegionId := [10]) (kind : ZoneKind := .speedZone) : Device :=
  Build.zoneSign 21 governs kind false (some {})
def limit (governs : List RegionId := [10]) (kind : SpeedSignKind := .zone) : Device :=
  Build.speedLimit 20 governs (Units.metresPerSecond 20) kind
def beacon (flashing : Bool) (governs : List RegionId := [10]) : Device :=
  { Build.device 30 .speedLimitBeacon governs with flashing := some flashing }

/-- `forbid` (violated): A car travels at 25 m/s in a lane governed by a speed_zone zone sign and a zone speed limit sign of value 20 m/s; the trace declares asm.within_city_limits false. -/
def forbidTrace : Trace := mkTrace (Units.metresPerSecond 25) [zone, limit]

/-- `permit` (compliant): As in forbid, the car travels at 18 m/s. -/
def permitTrace : Trace := mkTrace (Units.metresPerSecond 18) [zone, limit]

/-- `idle` (not_applicable): A car travels at 25 m/s in a lane no speed_zone zone sign governs; the trace declares asm.within_city_limits false. -/
def idleTrace : Trace := mkTrace (Units.metresPerSecond 25) [zone (kind := .school), limit]

/-- `blind` (unknown): As in forbid, the car's speed is unobserved. -/
def blindTrace : Trace := mkTrace (Units.metresPerSecond 25) [zone, limit]

/-- `branch_1` (not_applicable): As in forbid, but the trace declares asm.within_city_limits true: the highway is a street, not a road. -/
def branch_1Trace : Trace := mkTrace (Units.metresPerSecond 25) [zone, limit] (inCity := true)

/-- `branch_2` (not_applicable): as forbid, with a speed limit beacon governing the lane, dark: the limit is not in effect. -/
def branch_2Trace : Trace := mkTrace (Units.metresPerSecond 25) [zone, limit, beacon false]

/-- `branch_3` (violated): as forbid, with the beacon flashing: the limit is in effect. -/
def branch_3Trace : Trace := mkTrace (Units.metresPerSecond 25) [zone, limit, beacon true]

/-- `branch_4` (not_applicable): as forbid, but the speed sign states a minimum. -/
def branch_4Trace : Trace := mkTrace (Units.metresPerSecond 25) [zone, limit (kind := .minimum)]

/-- `branch_5` (not_applicable): as forbid, but both signs govern the neighbouring lane 11, not the car's. -/
def branch_5Trace : Trace := mkTrace (Units.metresPerSecond 25) [zone [11], limit [11]]

/-- `branch_6` (violated): as forbid, with a dark beacon governing only the neighbouring lane 11: the limit on the car's lane stays in effect. -/
def branch_6Trace : Trace := mkTrace (Units.metresPerSecond 25) [zone, limit, beacon false [11]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_620_2"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated ]

end TrafficSpecWitness.NRS_484B_620_2
