/-
  Witnesses for NRS_484B_600_1e.

  Geometry: no structure is needed (the rule reads only the subject's class and speed). Track 1 is
  the judged road user, heading east from the origin, observed at t = 0, 1, 2 s; its x position
  advances by its speed each second. A car is 2 m half-length, 90 cm half-width, 75 cm
  half-height; the pedestrian 25 cm × 25 cm × 85 cm.
    forbid: car at 37 m/s (≈ 82.8 mph), above 80 mph (≈ 35.76 m/s) by about 1.2 m/s.
    permit: car at 30 m/s (≈ 67.1 mph), below 80 mph by about 5.8 m/s.
    idle:   pedestrian at 1.5 m/s: not a member of the vehicle aggregate, so the class is false.
    blind:  car whose speed (and velocity) is unobserved; `kin.speed` masked in the manifest.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1e
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_600_1e

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

def carExtent : Q × Q × Q := (m 2, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 25, cm 25, cm 85)

-- Binders ↦ tracks: s ↦ 1

/-- `forbid` (violated): A car travels at 37 m/s (about 83 mph). -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (37 * k), m 0) Build.east (Units.metresPerSecond 37) carExtent ]
      [ ]
      [ ]

/-- `permit` (compliant): A car travels at 30 m/s (about 67 mph). -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (30 * k), m 0) Build.east (Units.metresPerSecond 30) carExtent ]
      [ ]
      [ ]

/-- `idle` (not_applicable): The judged road user is a pedestrian walking at 1.5 m/s: no vehicle is judged. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.pedestrian] (cm (150 * k), m 0) Build.east (cm 150) pedExtent ]
      [ ]
      [ ]

/-- `blind` (unknown): A car's speed is unobserved. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.withKin
          (Build.user 1 [.motorVehicle] (m (37 * k), m 0) Build.east (Units.metresPerSecond 37) carExtent)
          (fun kn => { kn with speed := none, velocity := none }) ]
      [ ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_600_1e"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"] ]

end TrafficSpecWitness.NRS_484B_600_1e
