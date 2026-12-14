/-
  Witnesses for NRS_484D_220_1.

  Geometry: one eastbound lane (region 100), x from 0 to 300 m, y from -2 to 2 m. Car s (track 1,
  motor vehicle) is 4 m long and 2 m wide (half extents 2, 1, 1), centred on y = 0, starting at
  x = 50 m. Moving scenes: 12 m/s east, three observations 1 s apart (x = 50, 62, 74). Standing
  scene: speed 0, doors observed closed. Night scenes set `darkness := some true`; daylight scenes
  set `darkness := some false` and a visibility of 2000 m (well above the reading's 304.8 m), or
  of 50 m in fog (well below it). The lamps_on sign (device 10) governs lane 100, its legend read
  with no restriction (`conditions := some {}`). Every figure here is the witness's own.
-/
import TrafficSpec.Rules.NRS_484D.NRS_484D_220_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484D_220_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneR : Structure := Build.rect 100 .lane (m 0) (m (-2)) (m 300) (m 2)

def lampsOnSign : Device :=
  { Build.sign 10 .regulatorySign [100] with code := some .lampsOn, conditions := some {} }

def car (k : Nat) (speed : Q) (head : Option HeadlampState) (doors : Option (List DoorSide)) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (Q.add (m 50) (Q.mul speed (Q.ofInt k)), m 0) Build.east speed
      (m 2, m 1, m 1))
    (fun sg => { sg with headlamp := head, doorsOpen := doors })

def night : Env := { darkness := some true }
def day : Env := { darkness := some false, visibility := some (m 2000) }
def fog : Env := { darkness := some false, visibility := some (m 50) }

def mkTrace (speed : Q) (head : Option HeadlampState) (doors : Option (List DoorSide))
    (env : Env) (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car k speed head doors] [laneR] devices (env := env)

/-- `forbid` (violated): At night (env.darkness), car s drives at 12 m/s with its headlamps off. -/
def forbidTrace : Trace := mkTrace (Units.metresPerSecond 12) (some .off) none night

/-- `permit` (compliant): At night, car s drives at 12 m/s with low-beam headlamps. -/
def permitTrace : Trace := mkTrace (Units.metresPerSecond 12) (some .lowBeam) none night

/-- `idle` (not_applicable): In daylight with clear visibility and no lamps_on sign, car s drives with its headlamps off. -/
def idleTrace : Trace := mkTrace (Units.metresPerSecond 12) (some .off) none day

/-- `blind` (unknown): At night, car s drives at 12 m/s but its headlamp state is not observed. -/
def blindTrace : Trace := mkTrace (Units.metresPerSecond 12) none none night

/-- `branch_1` (not_applicable): At night, car s stands at rest at the curb with all doors closed and its headlamps off. -/
def branch_1Trace : Trace := mkTrace (Units.metresPerSecond 0) (some .off) (some []) night

/-- `branch_2` (violated): In daylight fog (visibility 50 m), car s drives at 12 m/s with its headlamps off. -/
def branch_2Trace : Trace := mkTrace (Units.metresPerSecond 12) (some .off) none fog

/-- `branch_3` (violated): In clear daylight, car s drives at 12 m/s with its headlamps off in a
    lane governed by an unconditional lamps_on sign. -/
def branch_3Trace : Trace := mkTrace (Units.metresPerSecond 12) (some .off) none day [lampsOnSign]

/-- `branch_4` (compliant): At night, car s drives at 12 m/s with high-beam headlamps. -/
def branch_4Trace : Trace := mkTrace (Units.metresPerSecond 12) (some .highBeam) none night

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484D_220_1"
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
  , witness "blind" blindTrace (.unknown []) ["sig.headlamp"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant ]

end TrafficSpecWitness.NRS_484D_220_1
