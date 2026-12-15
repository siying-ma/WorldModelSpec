/-
  Witnesses for NRS_484B_607_1b.

  Geometry: one highway (region 100) running east, x from -100 m to 400 m, y from -3 m to 10.5 m.
  On it a shoulder (region 1, y -3 m to 0 m) and three eastbound lanes, L1 (region 2, y 0 to 3.5 m),
  L2 (region 3, y 3.5 to 7 m) and L3 (region 4, y 7 to 10.5 m); every one lies on the highway.
  Bodies are 5 m long and 2 m wide (half-extents 2.5 m, 1 m, 0.75 m), all heading east. A lane's
  centre is at y 1.75 m (L1) or 8.75 m (L3); the shoulder's at y -1.5 m.
  Every trace has three observations 0.5 s apart (two in branch_6), positions consistent with the
  speeds. s is track 1, the incident road user e track 2, any other road user track 3.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_607_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_607_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def hwId : RegionId := 100

def highway : Structure := Build.rect hwId .highway (m (-100)) (m (-3)) (m 400) (cm 1050)
def shoulder : Structure := { Build.rect 1 .shoulder (m (-100)) (m (-3)) (m 400) (m 0) with ways := some [hwId] }
def laneOf (id : RegionId) (y0 y1 : Q) : Structure :=
  { Build.lane id [(m (-100), y0), (m 400, y0), (m 400, y1), (m (-100), y1)] Build.east
      with ways := some [hwId] }
def lane1 : Structure := laneOf 2 (m 0) (cm 350)
def lane2 : Structure := laneOf 3 (cm 350) (m 7)
def lane3 : Structure := laneOf 4 (m 7) (cm 1050)
def structures : List Structure := [highway, shoulder, lane1, lane2, lane3]

def yL1 : Q := cm 175
def yL3 : Q := cm 875
def yShoulder : Q := cm (-150)

def body : Q × Q × Q := (cm 250, m 1, cm 75)

/-- A road user heading east at `(x, y)` with `speed` and longitudinal acceleration `accel`. -/
def mover (track : TrackId) (classes : List RoadUserClass) (x y speed accel : Q) : RoadUser :=
  Build.withKin (Build.user track classes (x, y) Build.east speed body)
    (fun k => { k with accelLongitudinal := some accel })

/-- `x0 + k·dx`. -/
def px (k : Nat) (x0 dx : Q) : Q := Q.add x0 (Q.mul (Q.ofInt (Int.ofNat k)) dx)

def dt : Q := Units.milliseconds 500

/-- s in L1 at 10 m/s with no acceleration, 5 m further each observation. -/
def sCruising (k : Nat) : RoadUser := mover 1 [.motorVehicle] (px k (m 0) (m 5)) yL1 (mps 10) (m 0)

/-- A disabled motor vehicle at rest in L1, 25 m east of s's start, showing no warning lamp. -/
def eStalled : RoadUser :=
  { Build.withSignals (mover 2 [.motorVehicle] (m 25) yL1 (mps 0) (m 0))
      (fun g => { g with warningLamps := some [] })
    with disabled := some true }

def forbidScene (k : Nat) (t : Timestamp) : Scene :=
  Build.scene t (some 1) [sCruising k, eStalled] structures []

/-- `forbid` (violated): e, a vehicle of the vehicle aggregate recorded ru.disabled, is at rest in s's lane ahead within the distance s covers in p.incident_approach_time; s moves toward it with kin.accel_longitudinal zero; s and e approach each other within p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance; no police officer's direction governs. -/
def forbidTrace : Trace :=
  Build.trace 3 0 dt forbidScene

/-- s decelerating at 3 m/s² from 10 m/s: x = 10t − 1.5t². -/
def sBraking (k : Nat) : RoadUser :=
  match k with
  | 0 => mover 1 [.motorVehicle] (m 0) yL1 (mps 10) (Units.metresPerSecondSq (-3))
  | 1 => mover 1 [.motorVehicle] (mm 4625) yL1 (Units.micrometresPerSecond 8500000) (Units.metresPerSecondSq (-3))
  | _ => mover 1 [.motorVehicle] (mm 8500) yL1 (mps 7) (Units.metresPerSecondSq (-3))

/-- `permit` (compliant): the forbid scene, but s decelerates at more than p.conflict_response_deceleration. -/
def permitTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [sBraking k, eStalled] structures []

/-- `idle` (not_applicable): s travels a lane of a highway alone; no other road user is in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [sCruising k] structures []

/-- `blind` (unknown): the forbid scene with s's kin.accel_longitudinal unobserved; s moves above p.halt_speed_tolerance. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): e, a vehicle of the vehicle aggregate not recorded disabled and showing no lamp, is at rest in s's lane ahead; it is no traffic incident. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [sCruising k, { eStalled with disabled := some false }] structures []

/-- `branch_2` (compliant): e, a tow car at rest on the shoulder with a lit amber flashing lamp, lies ahead of s; s passes in a lane two lanes from the shoulder at steady speed, approaching no road user to below p.conflict_clearance within p.conflict_horizon. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    let s := mover 1 [.motorVehicle] (px k (m 0) (m 5)) yL3 (mps 10) (m 0)
    let e : RoadUser :=
      { Build.withSignals (mover 2 [.towCar] (m 25) yShoulder (mps 0) (m 0))
          (fun g => { g with warningLamps := some [{ colour := .amber, mode := .flashing, facing := .rear }] })
        with disabled := some false }
    Build.scene t (some 1) [s, e] structures []

/-- `branch_3` (violated): (a) e, a police emergency vehicle at rest in s's lane ahead with a red
    flashing lamp facing front, not disabled; s moves toward it at steady speed into a conflict. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    let e : RoadUser :=
      { Build.withSignals (mover 2 [.emergencyVehicle] (m 25) yL1 (mps 0) (m 0))
          (fun g => { g with warningLamps := some [{ colour := .red, mode := .flashing, facing := .front }] })
        with disabled := some false, emergencyKind := some .police }
    Build.scene t (some 1) [sCruising k, e] structures []

/-- `branch_4` (violated): (h) e, a motor vehicle not disabled moving at 3 m/s in s's lane with an
    amber flashing lamp, s (the flow, 15 m/s, same way, within reach) closing on it into a conflict:
    e is slower than the normal flow, not at rest. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    let s := mover 1 [.motorVehicle] (px k (m 0) (cm 750)) yL1 (mps 15) (m 0)
    let e : RoadUser :=
      { Build.withSignals (mover 2 [.motorVehicle] (px k (m 25) (cm 150)) yL1 (mps 3) (m 0))
          (fun g => { g with warningLamps := some [{ colour := .amber, mode := .flashing, facing := .rear }] })
        with disabled := some false }
    Build.scene t (some 1) [s, e] structures []

/-- `branch_5` (not_applicable): the forbid scene, with a police officer's direction governing L1,
    the lane s occupies: the exception lifts the duty. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    let officer : Device :=
      { Build.device 50 .humanDirection [2] with
          humanRole := some .policeOfficer, humanIndication := some .proceed }
    Build.scene t (some 1) [sCruising k, eStalled] structures [officer]

/-- `branch_6` (compliant): s at rest within tolerance (0.05 m/s) in L1, a disabled vehicle on the
    shoulder 0.3 m ahead of it; another vehicle comes up behind s in L1 at 10 m/s into a conflict
    with s, which s, at rest, meets. -/
def branch_6Trace : Trace :=
  Build.trace 2 0 dt fun k t =>
    let s := mover 1 [.motorVehicle] (px k (m 0) (mm 25)) yL1 (Units.micrometresPerSecond 50000) (m 0)
    let e : RoadUser :=
      { Build.withSignals (mover 2 [.motorVehicle] (cm 30) yShoulder (mps 0) (m 0))
          (fun g => { g with warningLamps := some [] })
        with disabled := some true }
    let o := mover 3 [.motorVehicle] (px k (m (-20)) (m 5)) yL1 (mps 10) (m 0)
    Build.scene t (some 1) [s, e, o] structures []

/-- `branch_7` (violated): (h) e, a motor vehicle not disabled, at rest in s's lane with an amber
    flashing lamp; s moves toward it at steady speed into a conflict. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 dt fun k t =>
    let e : RoadUser :=
      { Build.withSignals (mover 2 [.motorVehicle] (m 25) yL1 (mps 0) (m 0))
          (fun g => { g with warningLamps := some [{ colour := .amber, mode := .flashing, facing := .rear }] })
        with disabled := some false }
    Build.scene t (some 1) [sCruising k, e] structures []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_607_1b"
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
  , witness "blind" blindTrace (.unknown []) ["kin.accel_longitudinal"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated ]

end TrafficSpecWitness.NRS_484B_607_1b
