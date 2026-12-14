/-
  Witnesses for NRS_484B_350_1a.

  Geometry (the witness's own figures, none of them in the rule): one eastbound lane (region 10),
  x from 0 to 300 m, y from 0 to 4 m. Vehicle track 1, a motor vehicle 5 m × 1.8 m, centred on
  y = 2 m, starting at x = 20 m and heading east. A person directing traffic (device 20, kind
  human_direction) stands at (120, 6) and governs the lane; its role and indication vary by witness.

  Instants: a trace of 21 observations every 0.5 s (0 … 10 s); the judged window is 5 s … 10 s, so
  every judged observation has more than the immediate stop window (4.5 s in the reading) of
  history behind it. branch_1 is 13 observations (0 … 6 s), the guard raising stop at 3 s.

  Speeds: drive 12 m/s, creep 1 m/s (walking pace), halt 0 m/s; the halt tolerance (0.1 m/s in the
  reading) is broken by both moving speeds by a wide margin and kept by the halt.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_350_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_350_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- Sampling interval. -/
def dt : Q := Units.milliseconds 500

/-- Seconds elapsed at observation `k`. -/
def tk (k : Nat) : Q := Q.mul (Q.ofInt (Int.ofNat k)) dt

/-- The eastbound lane, region 10. -/
def lane10 : Structure :=
  Build.lane 10 [(m 0, m 0), (m 300, m 0), (m 300, m 4), (m 0, m 4)] Build.east

/-- A person directing traffic on lane 10 with a role and an indication. -/
def director (role : HumanRole) (ind : HumanIndication) : Device :=
  { Build.device 20 .humanDirection [10] (some (m 120, m 6)) with
    humanRole := some role
    humanIndication := some ind }

/-- The vehicle at position x with speed v and cumulative path length. -/
def vehicle (x v path : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 2) Build.east v (cm 250, cm 90, cm 75) (some path)

/-- The vehicle at constant speed v from x = 20 m, at observation k. -/
def cruise (v : Q) (k : Nat) : RoadUser :=
  vehicle (Q.add (m 20) (Q.mul v (tk k))) v (Q.mul v (tk k))

/-- A scene with the lane, the given devices and the vehicle. -/
def sceneWith (t : Timestamp) (devs : List Device) (u : RoadUser) : Scene :=
  Build.scene t (some 1) [u] [lane10] devs

/-- 21 observations, 0 … 10 s, the vehicle at constant speed v, the given devices throughout. -/
def steady (devs : List Device) (v : Q) : Trace :=
  Build.trace 21 0 dt fun k t => sceneWith t devs (cruise v k)

def guardStop : Device := director .schoolCrossingGuard .stop

/-- `forbid` (violated): A school crossing guard holds up a stop sign governing the lane a vehicle travels; the direction has lasted longer than the immediate stop window and the vehicle keeps driving. -/
def forbidTrace : Trace := steady [guardStop] (mps 12)

/-- `permit` (compliant): The same scene, but the vehicle has come to rest and stays at rest while the stop direction lasts. -/
def permitTrace : Trace := steady [guardStop] Q.zero

/-- `idle` (not_applicable): The school crossing guard's direction governing the vehicle's lane is proceed. -/
def idleTrace : Trace := steady [director .schoolCrossingGuard .proceed] (mps 12)

/-- `blind` (unknown): As in forbid, but which travel regions the guard's direction governs is not observed. -/
def blindTrace : Trace :=
  steady [{ guardStop with governs := [], governsObserved := false }] (mps 12)

/-- The braking vehicle of branch_1: 10 m/s until 3 s, then slowing at 2 m/s². -/
def braking (k : Nat) : RoadUser :=
  if k ≤ 6 then cruise (mps 10) k
  else
    let τ := tk (k - 6)
    let x := Q.sub (Q.add (m 50) (Q.mul (mps 10) τ)) (Q.mul τ τ)
    vehicle x (Q.sub (mps 10) (Q.mul (Units.metresPerSecondSq 2) τ)) (Q.sub x (m 20))

/-- `branch_1` (not_applicable): The guard has just raised the stop sign, less than the immediate stop window ago, and the vehicle is still braking. -/
def branch_1Trace : Trace :=
  Build.trace 13 0 dt fun k t =>
    sceneWith t [director .schoolCrossingGuard (if k < 6 then .proceed else .stop)] (braking k)

/-- `branch_2` (not_applicable): A flagger, not a school crossing guard, directs stop on the vehicle's lane: no other role is read as the guard. -/
def branch_2Trace : Trace := steady [director .flagger .stop] (mps 12)

/-- `stop_guard_directs_stop_halt` (compliant): A school crossing guard's stop direction has governed the vehicle's lane for longer than the immediate stop window; the vehicle is at rest. -/
def stop_guard_directs_stop_haltTrace : Trace := steady [guardStop] Q.zero

/-- `stop_guard_directs_stop_drive` (violated): The same situation, the vehicle driving on at an urban speed. -/
def stop_guard_directs_stop_driveTrace : Trace := steady [guardStop] (mps 12)

/-- `stop_guard_directs_stop_creep` (violated): The same situation, the vehicle creeping forward at a walking pace. -/
def stop_guard_directs_stop_creepTrace : Trace := steady [guardStop] (mps 1)

/-- `purpose_device_instruction_on` (violated): A school crossing guard's stop direction governs the lane of a vehicle that keeps driving after the immediate stop window. -/
def purpose_device_instruction_onTrace : Trace := steady [guardStop] (mps 12)

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with no school crossing guard's direction recorded: the vehicle keeps driving and nothing addresses it. -/
def purpose_device_instruction_offTrace : Trace := steady [] (mps 12)

/-- The judged instants of the 10 s traces: every one with the whole look-back window behind it. -/
def judged : Option (Timestamp × Timestamp) := some (5000, 10000)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := judged) : Scenario :=
  { name := name
    rule := "NRS_484B_350_1a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .notApplicable (window := some (0, 6000))
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "stop_guard_directs_stop_halt" stop_guard_directs_stop_haltTrace .compliant
  , witness "stop_guard_directs_stop_drive" stop_guard_directs_stop_driveTrace .violated
  , witness "stop_guard_directs_stop_creep" stop_guard_directs_stop_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_350_1a
