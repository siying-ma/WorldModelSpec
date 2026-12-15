/-
  Witnesses for NRS_484B_267_1c.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - An eastbound two-lane carriageway: lane 11 (y ∈ [-1.75, 1.75] m) and the right-hand lane 12
    (y ∈ [-5.25, -1.75] m), x ∈ [-500, 100] m.
  - s (track 1, motor vehicle) runs at the right-hand side of lane 12, centre y = -4 m.
  - e (track 2) comes from behind in lane 11, centre y = 0, braking uniformly at 2.5 m/s² from
    40 m/s at t = 0 s to 15 m/s at t = 10 s; at t = 10 s it is 10 m behind x = 0.
    x_e(k) = -(10 + 15 r + 1.25 r²) m with r = 10 - k.
  - Observations every 1 s, t = 0 … 10 s; judged window t = 8 … 10 s (the approach has then held
    for the 8 s of p.pull_over_time since t = 0).
  - With s at rest at x = 0 the time of closest approach falls from 7.1 s (t = 0) to 0.7 s
    (t = 10), always within the 8 s horizon; the centre distance at closest approach is the
    lateral 4 m, below the 5 m clearance. With s rolling at 10 m/s from t = 8 s the time of
    closest approach is 4.5 s … 6 s, so the approach holds alike in halt, drive and creep.
  - The approach holds from the first observation, so it never rises in the recording and
    NRS_484B_267_1b_o1 (engaged at the rise) is never engaged: complied with throughout.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- e's position along x at observation k (m): -(10 + 15 r + 1.25 r²), r = 10 - k. -/
def eX (k : Nat) : Q :=
  let r : Int := 10 - (k : Int)
  Units.millimetres (-(40 + 60 * r + 5 * r * r) * 250)

/-- e's speed at observation k: 40 - 2.5 k m/s. -/
def eSpeed (k : Nat) : Q :=
  Units.micrometresPerSecond ((80 - 5 * (k : Int)) * 500000)

def redFlashingFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }

/-- The emergency vehicle (or official vehicle) e. -/
def eUser (k : Nat) (classes : List RoadUserClass) (lamps : List WarningLamp)
    (official : Option OfficialKind := none) : RoadUser :=
  let u := Build.withSignals
    (Build.user 2 classes (eX k, m 0) Build.east (eSpeed k) (cm 250, cm 100, cm 100))
    (fun g => { g with warningLamps := some lamps })
  { u with officialKind := official }

def emergency (k : Nat) : RoadUser := eUser k [.emergencyVehicle] [redFlashingFront]

def sUser (x v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m (-4)) Build.east v (cm 230, cm 90, cm 75)

def lanes : List Structure :=
  [ Build.rect 11 .lane (m (-500)) (cm (-175)) (m 100) (cm 175)
  , Build.rect 12 .lane (m (-500)) (cm (-525)) (m 100) (cm (-175)) ]

def mkTrace (sMotion : Nat → Q × Q) (e : Nat → RoadUser) (devices : List Device := []) : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sUser (sMotion k).1 (sMotion k).2, e k] lanes devices

/-- s at rest at x = 0 throughout. -/
def haltMotion (_k : Nat) : Q × Q := (m 0, m 0)

/-- s at rest until t = 8 s, then along the edge at 10 m/s. -/
def driveMotion (k : Nat) : Q × Q :=
  if k < 8 then (m 0, m 0) else (m (10 * ((k : Int) - 8)), Units.metresPerSecond 10)

/-- s at rest until t = 8 s, then creeping at 0.3 m/s. -/
def creepMotion (k : Nat) : Q × Q :=
  if k < 8 then (m 0, m 0) else (cm (30 * ((k : Int) - 8)), Units.micrometresPerSecond 300000)

/-- s rolling at 5 m/s along the edge throughout, from x = -30 m. -/
def rollMotion (k : Nat) : Q × Q := (m (-30 + 5 * (k : Int)), Units.metresPerSecond 5)

/-- s at 2 m/s at t = 0, at rest at x = 0 from t = 1 s. -/
def stopMotion (k : Nat) : Q × Q :=
  if k = 0 then (m (-1), Units.metresPerSecond 2) else (m 0, m 0)

/-- `forbid` (violated): Emergency vehicle e with a red flashing front lamp approaches s from behind; the immediate approach holds from t=0 for longer than p.pull_over_time; s, having moved to the right edge, keeps rolling at 5 m/s after p.pull_over_time while e still approaches. -/
def forbidTrace : Trace := mkTrace rollMotion emergency

/-- `permit` (compliant): Same; s moves to the right edge, parallel, clear of intersections, comes to rest before p.pull_over_time has elapsed and stays at rest until e passes it. -/
def permitTrace : Trace := mkTrace stopMotion emergency

/-- `idle` (not_applicable): No emergency vehicle shows a lit warning lamp. -/
def idleTrace : Trace := mkTrace rollMotion (fun k => eUser k [.emergencyVehicle] [])

/-- `blind` (unknown): As forbid, but e's warning lamps are unobserved. -/
def blindTrace : Trace := mkTrace rollMotion emergency

/-- `stop_until_passed_halt` (compliant): Emergency vehicle e with a red flashing front lamp approaches s from behind, its immediate approach holding throughout; s reaches the right-hand edge, parallel and clear of intersections, within p.pull_over_time and is at rest (speed within p.halt_speed_tolerance) at every observation from then until the approach ends. -/
def stop_until_passed_haltTrace : Trace := mkTrace haltMotion emergency

/-- `stop_until_passed_drive` (violated): Same situation; s reaches the edge within p.pull_over_time but continues along it at 10 m/s after p.pull_over_time while e still approaches. -/
def stop_until_passed_driveTrace : Trace := mkTrace driveMotion emergency

/-- `stop_until_passed_creep` (violated): Same situation; s reaches the edge within p.pull_over_time but creeps along it at a speed just above p.halt_speed_tolerance after p.pull_over_time while e still approaches. -/
def stop_until_passed_creepTrace : Trace := mkTrace creepMotion emergency

/-- `branch_1` (not_applicable): as forbid, but a police officer directs traffic in lane 12,
    which s occupies (c6 lifts the duty). -/
def officer : Device :=
  { Build.device 50 .humanDirection [12] with
      humanRole := some .policeOfficer
      humanIndication := some .proceed }

def branch_1Trace : Trace := mkTrace rollMotion emergency [officer]

/-- `branch_2` (violated): as forbid, but e is an official vehicle of a regulatory agency (no
    emergency vehicle), with the same red flashing front lamp. -/
def branch_2Trace : Trace :=
  mkTrace rollMotion (fun k => eUser k [.motorVehicle, .officialVehicle] [redFlashingFront]
    (some .regulatoryAgency))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_1c"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (8000, 10000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["sig.warning_lamp"]
  , witness "stop_until_passed_halt" stop_until_passed_haltTrace .compliant
  , witness "stop_until_passed_drive" stop_until_passed_driveTrace .violated
  , witness "stop_until_passed_creep" stop_until_passed_creepTrace .violated
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.NRS_484B_267_1c
