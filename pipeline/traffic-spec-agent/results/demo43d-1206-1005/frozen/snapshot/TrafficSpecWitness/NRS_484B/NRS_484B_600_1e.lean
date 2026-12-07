/-
  Witnesses for NRS_484B_600_1e.

  Geometry: one straight roadway, 0 … 400 m along x (east), −8 … 8 m across. Track 1 is the subject,
  heading east at the lane centre, observed at three instants 1 s apart, its position advancing with
  its speed. Bodies: a car 2.4 × 0.9 × 0.75 m half-extents; a bicycle 0.9 × 0.3 × 0.6 m.
  Speeds: forbid 40 m/s (≈ 89.5 mph, above 80 mph); permit 30 m/s (≈ 67.1 mph, below);
  idle a bicycle at 10 m/s; blind a car whose speed is masked. Every figure here is the witness's
  own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1e
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_600_1e

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

def roadway : Structure := Build.rect 100 .roadway (m 0) (m (-8)) (m 400) (m 8)

def carExtent : Q × Q × Q := (cm 240, cm 90, cm 75)
def bikeExtent : Q × Q × Q := (cm 90, cm 30, cm 60)

/-- A subject of the given classes heading east at `v` m/s along the roadway, at instant `k`. -/
def mover (classes : List RoadUserClass) (v : Int) (ext : Q × Q × Q) (k : Nat) : RoadUser :=
  Build.user 1 classes (m (20 + v * k), m 0) Build.east (Units.metresPerSecond v) ext

/-- `forbid` (violated): x (ru.aggregate vehicle) at kin.speed 40 m/s (above 80 mph). -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ mover [.motorVehicle] 40 carExtent k ]
      [ roadway ]
      [ ]

/-- `permit` (compliant): x at kin.speed 30 m/s (below 80 mph). -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ mover [.motorVehicle] 30 carExtent k ]
      [ roadway ]
      [ ]

/-- `idle` (not_applicable): The subject is a bicycle (excluded from DEF-NRS-484A-320::vehicle) at 10 m/s. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ mover [.bicycle] 10 bikeExtent k ]
      [ roadway ]
      [ ]

/-- `blind` (unknown): x is a vehicle whose kin.speed is not observed (masked in the manifest). -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ mover [.motorVehicle] 40 carExtent k ]
      [ roadway ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_600_1e"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"] ]

end TrafficSpecWitness.NRS_484B_600_1e
