/-
  Witnesses for NRS_484B_330_1.

  Geometry: one eastbound lane (region 1), x from 0 to 200 m, y from 0 to 4 m. The subject (track 1)
  is a motor vehicle, 5 m long and 2 m wide, centred on y = 2 m, starting at x = 10 m and heading
  east. Devices: a flagger (device 10, human direction, role flagger) governing lane 1; cones
  (device 11, temporary traffic control) governing lane 1; a temporary traffic control zone sign
  (device 12) governing lane 1. Eight observations at 1 s spacing (0 … 7 s); every device is present
  from the first observation, so an indication has held over the 4.5 s window from 5 s on: each
  witness speaks about the instants 5 s … 7 s.
  Motions: driving at 8 m/s; creeping at 0.5 m/s; at rest; slowing 6 → 4 → 2 → 0 m/s by 3 s;
  accelerating at 1 m/s² from 4 m/s; driving straight at 5 m/s and turning 5° over the last second
  (yaw rate ±5 deg/s at 7 s).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_330_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_330_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneR : Structure :=
  Build.lane 1 [(m 0, m 0), (m 200, m 0), (m 200, m 4), (m 0, m 4)] Build.east

def flagger (ind : HumanIndication) : Device :=
  { Build.device 10 .humanDirection [1] with humanRole := some .flagger, humanIndication := some ind }

def cones : Device := Build.device 11 .temporaryTrafficControl [1]

def ttcSign (isEnd : Bool) : Device := Build.zoneSign 12 [1] .temporaryTrafficControl isEnd

def car (x v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 2) Build.east v (cm 250, cm 100, cm 75)

def kq (k : Nat) : Q := Q.ofInt (Int.ofNat k)

/-- Driving at constant speed `v` from x = 10 m. -/
def driving (v : Q) (k : Nat) : RoadUser := car (Q.add (m 10) (Q.mul (kq k) v)) v

/-- At rest at x = 20 m. -/
def resting (_k : Nat) : RoadUser := car (m 20) Q.zero

/-- Slowing 6, 4, 2, 0 m/s, then at rest. -/
def slowing (k : Nat) : RoadUser :=
  match k with
  | 0 => car (m 10) (Units.metresPerSecond 6)
  | 1 => car (m 15) (Units.metresPerSecond 4)
  | 2 => car (m 18) (Units.metresPerSecond 2)
  | _ => car (m 19) Q.zero

/-- Accelerating at 1 m/s² from 4 m/s. -/
def accelerating (k : Nat) : RoadUser :=
  Build.withKin
    (car (Q.add (m 10) (Q.add (Q.mul (kq k) (m 4)) (Q.mk' (Int.ofNat (k * k)) 2)))
         (Q.add (Units.metresPerSecond 4) (kq k)))
    fun kn => { kn with accelLongitudinal := some (Units.metresPerSecondSq 1) }

/-- Driving straight at 5 m/s (yaw rate zero) until 6 s; over the last second the heading turns
    5° (`sgn` 1 to the left, -1 to the right), the yaw rate at 7 s being ±5 deg/s. -/
def yawing (sgn : Int) (k : Nat) : RoadUser :=
  if k < 7 then
    Build.withKin (driving (Units.metresPerSecond 5) k) fun kn => { kn with yawRate := some Q.zero }
  else
    Build.withKin
      (Build.user 1 [.motorVehicle] (m 45, Q.add (m 2) (cm (sgn * 22)))
        (Q.mk' 99619 100000, Q.mk' (sgn * 8716) 100000) (Units.metresPerSecond 5) (cm 250, cm 100, cm 75))
      fun kn => { kn with yawRate := some (Units.degrees (sgn * 5)) }

def run (devices : List Device) (u : Nat → RoadUser) : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [u k] [laneR] devices

/-- `forbid` (violated): In a lane governed by cones, a flagger governing it shows stop for 6 s; s keeps driving at 8 m/s. -/
def forbidTrace : Trace := run [flagger .stop, cones] (driving (Units.metresPerSecond 8))

/-- `permit` (compliant): As forbid, but s comes to rest within 3 s of the stop indication. -/
def permitTrace : Trace := run [flagger .stop, cones] slowing

/-- `idle` (not_applicable): No flagger governs s's lane. -/
def idleTrace : Trace := run [cones] (driving (Units.metresPerSecond 8))

/-- `blind` (unknown): s keeps driving through a work zone; whether a flagger's direction governs its lane is not observed. -/
def blindTrace : Trace := run [flagger .stop, cones] (driving (Units.metresPerSecond 8))

/-- `stop_flagger_directs_stop_halt` (compliant): A flagger shows stop to s's lane in a cone-marked work area for 6 s; s is at rest. -/
def stop_flagger_directs_stop_haltTrace : Trace := run [flagger .stop, cones] resting

/-- `stop_flagger_directs_stop_drive` (violated): Same situation; s drives at 8 m/s. -/
def stop_flagger_directs_stop_driveTrace : Trace :=
  run [flagger .stop, cones] (driving (Units.metresPerSecond 8))

/-- `stop_flagger_directs_stop_creep` (violated): Same situation; s creeps at 0.5 m/s. -/
def stop_flagger_directs_stop_creepTrace : Trace :=
  run [flagger .stop, cones] (driving (cm 50))

/-- `branch_1` (violated): the flagger shows slow in a cone-marked area; s accelerates at 1 m/s². -/
def branch1Trace : Trace := run [flagger .slow, cones] accelerating

/-- `branch_2` (violated): the flagger shows turn(left); s turns right at 5 deg/s at 7 s. -/
def branch2Trace : Trace := run [flagger (.turn .left), cones] (yawing (-1))

/-- `branch_3` (violated): the flagger shows turn(right); s turns left at 5 deg/s at 7 s. -/
def branch3Trace : Trace := run [flagger (.turn .right), cones] (yawing 1)

/-- `branch_4` (violated): the flagger shows turn(straight); s turns left at 5 deg/s at 7 s. -/
def branch4Trace : Trace := run [flagger (.turn .straight), cones] (yawing 1)

/-- `branch_5` (violated): no cones, but a temporary traffic control zone sign governs the lane; the flagger shows stop; s drives at 8 m/s. -/
def branch5Trace : Trace := run [flagger .stop, ttcSign false] (driving (Units.metresPerSecond 8))

/-- `branch_6` (not_applicable): a flagger shows stop, but the lane is no marked work area or zone; s drives at 8 m/s. -/
def branch6Trace : Trace := run [flagger .stop] (driving (Units.metresPerSecond 8))

/-- `branch_7` (compliant): in a cone-marked area the flagger shows proceed; s drives at 8 m/s. -/
def branch7Trace : Trace := run [flagger .proceed, cones] (driving (Units.metresPerSecond 8))

/-- `branch_8` (not_applicable): the only zone sign governing the lane is a temporary traffic control end sign; the flagger shows stop; s drives at 8 m/s. -/
def branch8Trace : Trace := run [flagger .stop, ttcSign true] (driving (Units.metresPerSecond 8))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_330_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (5000, 7000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.human_direction"]
  , witness "stop_flagger_directs_stop_halt" stop_flagger_directs_stop_haltTrace .compliant
  , witness "stop_flagger_directs_stop_drive" stop_flagger_directs_stop_driveTrace .violated
  , witness "stop_flagger_directs_stop_creep" stop_flagger_directs_stop_creepTrace .violated
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .violated
  , witness "branch_4" branch4Trace .violated
  , witness "branch_5" branch5Trace .violated
  , witness "branch_6" branch6Trace .notApplicable
  , witness "branch_7" branch7Trace .compliant
  , witness "branch_8" branch8Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_330_1
