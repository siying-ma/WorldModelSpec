/-
  Witnesses for NRS_484B_607_1b.

  Geometry (every figure is the witness's own and appears nowhere in the rule): one highway
  (region 100, x ∈ [-100, 300] m, y ∈ [-10, 10] m) carrying, all eastbound, lane 1
  (y ∈ [-1.75, 1.75]), lane 2 (y ∈ [-5.25, -1.75]) and a shoulder (region 3,
  y ∈ [-8.75, -5.25]), each recorded on the highway. Vehicles are 4 m × 1.8 m bodies heading east.
  Three observations 0.5 s apart; every position follows the speed (and, braking, the
  deceleration). s (track 1) drives lane 1 at 10 m/s (15 m/s in branch_7), so it comes up to what
  lies within 110 m (165 m) ahead under p.incident_approach_time = 11 s.

  - forbid / blind: a stalled car (track 2, ru.disabled) stands in lane 1 25 m ahead; s closes at
    10 m/s with zero acceleration: the centres meet within 1.5–2.5 s, closest distance 0 m
    (< 2.5 m). blind masks kin.accel_longitudinal.
  - permit: the same, s braking at 3 m/s² (more than 1.5 m/s²).
  - idle: s alone in lane 1.
  - branch_1: a car at rest 25 m ahead in lane 1, not disabled, no lamp lit: no traffic incident.
  - branch_2: a tow car at rest on the shoulder 40 m ahead, amber flashing lamp; s passes in lane 1,
    7 m across: closest approach ≥ 7 m.
  - branch_3: an emergency vehicle at rest 25 m ahead in lane 1, red flashing lamp facing front:
    violated as forbid.
  - branch_4: as branch_3, the red flashing lamp facing rear only: no traffic incident.
  - branch_5: a tow car at rest on the shoulder 40 m ahead, blue steady lamp only: compliant.
  - branch_6: a tow car at rest on the shoulder 40 m ahead, no lamp: no traffic incident.
  - branch_7: a truck in lane 2 30 m ahead moving at 5 m/s with an amber flashing lamp; s, at
    15 m/s, is the flow (gap ≈ 26 m ≤ 60 m); 5 < 15 − 2.2; s passes 3.5 m across: compliant.
  - branch_8: a car at rest on the shoulder 80 m ahead with an amber flashing lamp, no traffic
    within 60 m of it (gap ≥ 66 m): stopped, so an incident; s passes 7 m across: compliant.
  - branch_9: the forbid scene with a police officer directing lane 1: not applicable.
  - branch_10: s creeps at 0.05 m/s (at rest within 0.1 m/s) beside a stalled car in lane 2 0.4 m
    ahead; a car (track 3) closes on s from 20 m behind at 10 m/s: compliant by being at rest.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_607_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_607_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- The sampling interval. -/
def dt : Q := Units.milliseconds 500

/-- Seconds elapsed at observation `k`. -/
def tk (k : Nat) : Q := Q.mul (Q.ofInt (Int.ofNat k)) dt

/-- Position along the way at observation `k` of a body starting at `x0` at speed `v`. -/
def along (x0 v : Q) (k : Nat) : Q := Q.add x0 (Q.mul v (tk k))

/-- Half extents of a car: half-length 2 m, half-width 0.9 m, half-height 0.75 m. -/
def car : Q × Q × Q := (m 2, cm 90, cm 75)

def yLane1 : Q := Q.zero
def yLane2 : Q := cm (-350)
def yShoulder : Q := cm (-700)

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def road : List Structure :=
  [ Build.rect 100 .highway (m (-100)) (m (-10)) (m 300) (m 10)
  , { Build.lane 1 (box (m (-100)) (cm (-175)) (m 300) (cm 175)) Build.east with ways := some [100] }
  , { Build.lane 2 (box (m (-100)) (cm (-525)) (m 300) (cm (-175))) Build.east with ways := some [100] }
  , { Build.rect 3 .shoulder (m (-100)) (cm (-875)) (m 300) (cm (-525)) with ways := some [100] } ]

def lamp (c : LampColour) (md : LampMode) (f : Facing) : WarningLamp := { colour := c, mode := md, facing := f }

/-- A road user moving east at constant speed `v` from `x0` on the line `y`, not disabled, its
    acceleration observed `a`, with the lamps listed lit. -/
def mover (id : TrackId) (cls : List RoadUserClass) (x0 y v a : Q) (lamps : List WarningLamp)
    (k : Nat) : RoadUser :=
  let u := Build.user id cls (along x0 v k, y) Build.east v car
  Build.withSignals
    (Build.withKin { u with disabled := some false } (fun g => { g with accelLongitudinal := some a }))
    (fun g => { g with warningLamps := some lamps })

/-- s at a steady speed in lane 1. -/
def subj (v : Q) (k : Nat) : RoadUser := mover 1 [.motorVehicle] Q.zero yLane1 v Q.zero [] k

/-- s braking at 3 m/s² from 10 m/s in lane 1. -/
def braking (k : Nat) : RoadUser :=
  let t := tk k
  let a := Units.metresPerSecondSq 3
  let v := Q.sub (mps 10) (Q.mul a t)
  let x := Q.sub (Q.mul (mps 10) t) (Q.mul (Q.half a) (Q.mul t t))
  let u := Build.user 1 [.motorVehicle] (x, yLane1) Build.east v car
  Build.withSignals
    (Build.withKin { u with disabled := some false } (fun g => { g with accelLongitudinal := some (Q.neg a) }))
    (fun g => { g with warningLamps := some [] })

/-- A stalled car at rest in lane 1, 25 m ahead of s's start. -/
def stalled (k : Nat) : RoadUser :=
  { mover 2 [.motorVehicle] (m 25) yLane1 Q.zero Q.zero [] k with disabled := some true }

def roadTrace (users : Nat → List RoadUser) (devices : List Device := []) : Trace :=
  Build.trace 3 0 dt fun k t => Build.scene t (some 1) (users k) road devices

/-- `forbid` (violated): e, a vehicle of the vehicle aggregate recorded ru.disabled, is at rest in s's lane ahead within the distance s covers in p.incident_approach_time; s moves toward it with kin.accel_longitudinal zero; s and e approach each other within p.conflict_horizon to a closest-approach centre distance below p.conflict_clearance; no police officer's direction governs. -/
def forbidTrace : Trace := roadTrace fun k => [subj (mps 10) k, stalled k]

/-- `permit` (compliant): the forbid scene, but s decelerates at more than p.conflict_response_deceleration. -/
def permitTrace : Trace := roadTrace fun k => [braking k, stalled k]

/-- `idle` (not_applicable): s travels a lane of a highway alone; no other road user is in the scene. -/
def idleTrace : Trace := roadTrace fun k => [subj (mps 10) k]

/-- `blind` (unknown): the forbid scene with s's kin.accel_longitudinal unobserved; s moves above p.halt_speed_tolerance. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): e, a vehicle of the vehicle aggregate not recorded disabled and showing no lamp, is at rest in s's lane ahead; it is no traffic incident. -/
def branch_1Trace : Trace :=
  roadTrace fun k => [subj (mps 10) k, mover 2 [.motorVehicle] (m 25) yLane1 Q.zero Q.zero [] k]

/-- `branch_2` (compliant): e, a tow car at rest on the shoulder with a lit amber flashing lamp, lies ahead of s; s passes in a lane two lanes from the shoulder at steady speed, approaching no road user to below p.conflict_clearance within p.conflict_horizon. -/
def branch_2Trace : Trace :=
  roadTrace fun k =>
    [subj (mps 10) k, mover 2 [.towCar] (m 40) yShoulder Q.zero Q.zero [lamp .amber .flashing .rear] k]

/-- `branch_3` (violated): an authorized emergency vehicle at rest in s's lane ahead, a red flashing lamp facing front; s closes on it at steady speed. -/
def branch_3Trace : Trace :=
  roadTrace fun k =>
    [subj (mps 10) k, mover 2 [.emergencyVehicle] (m 25) yLane1 Q.zero Q.zero [lamp .red .flashing .front] k]

/-- `branch_4` (not_applicable): as branch_3, its red flashing lamp facing rear only: no traffic incident. -/
def branch_4Trace : Trace :=
  roadTrace fun k =>
    [subj (mps 10) k, mover 2 [.emergencyVehicle] (m 25) yLane1 Q.zero Q.zero [lamp .red .flashing .rear] k]

/-- `branch_5` (compliant): a tow car at rest on the shoulder ahead with a blue steady lamp only; s passes in lane 1. -/
def branch_5Trace : Trace :=
  roadTrace fun k =>
    [subj (mps 10) k, mover 2 [.towCar] (m 40) yShoulder Q.zero Q.zero [lamp .blue .steady .side] k]

/-- `branch_6` (not_applicable): a tow car at rest on the shoulder ahead with no lamp lit: no traffic incident. -/
def branch_6Trace : Trace :=
  roadTrace fun k => [subj (mps 10) k, mover 2 [.towCar] (m 40) yShoulder Q.zero Q.zero [] k]

/-- `branch_7` (compliant): a truck in lane 2 ahead moving well below the flow s forms, amber flashing lamp; s passes 3.5 m across. -/
def branch_7Trace : Trace :=
  roadTrace fun k =>
    [subj (mps 15) k, mover 2 [.truck] (m 30) yLane2 (mps 5) Q.zero [lamp .amber .flashing .rear] k]

/-- `branch_8` (compliant): a car at rest on the shoulder 80 m ahead, amber flashing lamp, no traffic within reach of it; s passes in lane 1. -/
def branch_8Trace : Trace :=
  roadTrace fun k =>
    [subj (mps 10) k, mover 2 [.motorVehicle] (m 80) yShoulder Q.zero Q.zero [lamp .amber .flashing .rear] k]

/-- `branch_9` (not_applicable): the forbid scene with a police officer directing lane 1. -/
def officer : Device :=
  { Build.device 50 .humanDirection [1] (some (m 15, m 3)) with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

def branch_9Trace : Trace := roadTrace (fun k => [subj (mps 10) k, stalled k]) [officer]

/-- `branch_10` (compliant): s at rest within tolerance beside a stalled car just ahead in lane 2; a car closes on s from behind. -/
def branch_10Trace : Trace :=
  roadTrace fun k =>
    [ subj (Units.micrometresPerSecond 50000) k
    , { mover 2 [.motorVehicle] (cm 40) yLane2 Q.zero Q.zero [] k with disabled := some true }
    , mover 3 [.motorVehicle] (m (-20)) yLane1 (mps 10) Q.zero [] k ]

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
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_607_1b
