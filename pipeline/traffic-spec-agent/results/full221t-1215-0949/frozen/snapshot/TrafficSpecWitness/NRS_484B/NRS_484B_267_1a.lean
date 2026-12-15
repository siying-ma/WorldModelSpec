/-
  Witnesses for NRS_484B_267_1a.

  Geometry (+x east, +y north), three observations 0.5 s apart (t = 0, 500, 1000 ms):
  - track 2, the emergency (or regulatory-agency) vehicle: westbound along y = 0 at 15 m/s, from
    x = 40 m (x = 40 − 7.5·k), half-extent 3 × 1 × 1.5 m.
  - track 1, s: northbound at x = 10 m from y = −12 m at 6 m/s (y = −12 + 3·k), half-extent
    2.5 × 1 × 0.8 m; its centre meets the other's path at t = 2 s from the first observation:
    closest centre distance 0 m within 2 s (conflict bound 2.5 m within 3 s, warning bound 5 m
    within 8 s: both broken by a clear margin).
  - region 100: s's northbound lane, x ∈ [8, 12] m, y ∈ [−20, −1] m.
  - permit: s stands (speed 0) at (10, 2) heading west, north of the ambulance's path, which passes
    it at a centre distance of 2 m.
  - branch_1: device 200, a police officer governing lane 100, indicating proceed.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def redFlashingFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }

/-- The approaching vehicle at observation `k`, with its classes and lamps. -/
def approacher (k : Nat) (classes : List RoadUserClass) (lamps : Option (List WarningLamp)) : RoadUser :=
  Build.withSignals
    (Build.user 2 classes (cm (4000 - 750 * (k : Int)), m 0) Build.west (Units.metresPerSecond 15)
      (cm 300, cm 100, cm 150))
    (fun g => { g with warningLamps := lamps })

def ambulance (k : Nat) (lamps : Option (List WarningLamp)) : RoadUser :=
  { approacher k [.emergencyVehicle, .motorVehicle] lamps with emergencyKind := some .ambulance }

def regulatory (k : Nat) : RoadUser :=
  { approacher k [.officialVehicle, .motorVehicle] (some [redFlashingFront]) with
      officialKind := some .regulatoryAgency }

/-- s crossing the path northbound at 6 m/s. -/
def movingS (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 10, cm (-1200 + 300 * (k : Int))) Build.north (Units.metresPerSecond 6)
    (cm 250, cm 100, cm 80)

/-- s standing at the right edge of the ambulance's path. -/
def standingS : RoadUser :=
  Build.user 1 [.motorVehicle] (m 10, m 2) Build.west (Units.metresPerSecond 0)
    (cm 250, cm 100, cm 80)

def sLane : Structure := Build.rect 100 .lane (m 8) (m (-20)) (m 12) (m (-1))

def officer : Device :=
  { Build.device 200 .humanDirection [100] with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

def sceneTrace (f : Nat → List RoadUser) (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) (f k) [sLane] devices

/-- `forbid` (violated): An ambulance of the authorized emergency vehicle class, its red flashing front lamp lit, approaches s head-on at 15 m/s; s turns left across its path at 6 m/s, closest approach 1 m in 2 s. -/
def forbidTrace : Trace :=
  sceneTrace fun k => [movingS k, ambulance k (some [redFlashingFront])]

/-- `permit` (compliant): Same ambulance; s is at rest at the right edge while the ambulance passes. -/
def permitTrace : Trace :=
  sceneTrace fun k => [standingS, ambulance k (some [redFlashingFront])]

/-- `idle` (not_applicable): The ambulance shows no lit warning lamp. -/
def idleTrace : Trace :=
  sceneTrace fun k => [movingS k, ambulance k (some [])]

/-- `blind` (unknown): As forbid, but the ambulance's warning lamps are not observed. -/
def blindTrace : Trace :=
  Build.masked (Build.manifest ["sig.warning_lamp"]) forbidTrace

/-- `branch_1` (not_applicable): As forbid, but a person in the role police_officer governing s's lane indicates proceed. -/
def branch_1Trace : Trace :=
  sceneTrace (fun k => [movingS k, ambulance k (some [redFlashingFront])]) [officer]

/-- `branch_2` (violated): As forbid, with a vehicle of class ru.official_vehicle kind regulatory_agency, red flashing front lamp lit, in place of the ambulance. -/
def branch_2Trace : Trace :=
  sceneTrace fun k => [movingS k, regulatory k]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_1a"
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
  , witness "blind" blindTrace (.unknown []) ["sig.warning_lamp"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.NRS_484B_267_1a
