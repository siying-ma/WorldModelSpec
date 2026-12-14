/-
  Witnesses for NRS_484B_360_1.

  Geometry: one school bus (track 1; classes school bus, bus, motor vehicle; half-extent
  6 m × 1.25 m × 1.6 m) heading east along y = 0, observed at three instants one second apart.
  No structure or device is needed: the rule reads the bus's class, its declared trip and its speed.
    forbid — fact declared true, 60 mph (5 mph above the text's 55 mph), advancing 27 m/s.
    permit — fact declared true, 50 mph (5 mph below), advancing 22 m/s.
    idle   — fact declared false (deadhead run, no pupils), 60 mph.
    blind  — fact declared true, speed and velocity unobserved (kin.speed masked).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_360_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_360_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def factId : FactId := "fact.transporting_pupils_to_or_from_school"

def busExtent : Q × Q × Q := (m 6, cm 125, cm 160)

/-- The school bus at instant `k`, advancing `step` metres per second, at `speed`. -/
def bus (k : Nat) (step : Int) (speed : Q) : RoadUser :=
  Build.user 1 [.schoolBus, .bus, .motorVehicle] (m (step * k), m 0) Build.east speed busExtent

/-- `forbid` (violated): A school bus on a morning run carrying pupils to school travels at 60 mph. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ bus k 27 (Units.mph 60) ]
      [ ]
      [ ]
      (facts := [Build.fact factId [1] true])

/-- `permit` (compliant): The same bus on the same run travels at 50 mph. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ bus k 22 (Units.mph 50) ]
      [ ]
      [ ]
      (facts := [Build.fact factId [1] true])

/-- `idle` (not_applicable): The bus returns empty from school at 60 mph; the source records the trip as a deadhead run. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ { bus k 27 (Units.mph 60) with occupants := some 1 } ]
      [ ]
      [ ]
      (facts := [Build.fact factId [1] false])

/-- `blind` (unknown): The bus carries pupils to school; its speed is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.withKin (bus k 25 (Units.mph 55)) fun kin =>
          { kin with speed := none, velocity := none } ]
      [ ]
      [ ]
      (facts := [Build.fact factId [1] true])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_360_1"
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

end TrafficSpecWitness.NRS_484B_360_1
