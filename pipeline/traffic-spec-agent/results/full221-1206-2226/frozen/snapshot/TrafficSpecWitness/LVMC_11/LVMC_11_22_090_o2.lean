/-
  Witnesses for LVMC_11_22_090_o2.

  Geometry: one parked car (track 1, a motor vehicle, the subject) at the origin, heading east,
  at rest, half-extent 2 m × 0.9 m × 0.75 m; no structures are needed (the rule reads only the
  car's class and its doors). Every trace samples 0 s … 90 s every 5 s (19 observations), so the
  run's 60 s passenger window has elapsed from t = 60 s on.

  - forbid: traffic-side door open at every observation, 0 s … 90 s: from 60 s it has been open
    throughout the window (30 s beyond the bound at the end).
  - permit: traffic-side door open only at 70 s … 80 s (10 s, well inside 60 s), closed before and
    after; at each open instant the window has elapsed and holds closed observations.
  - idle: only the curb-side door open throughout: the traffic-side door is decidedly closed.
  - blind: as forbid, with sig.door_open unobserved (masked in the manifest).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_22_090_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_22_090_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The parked car with the given doors open. -/
def car (doors : List DoorSide) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (m 0, m 0) Build.east (Units.metresPerSecond 0) (m 2, cm 90, cm 75))
    (fun g => { g with doorsOpen := some doors })

/-- A trace of 19 observations every 5 s (0 s … 90 s), the doors at step `k` given by `doors k`. -/
def carTrace (doors : Nat → List DoorSide) : Trace :=
  Build.trace 19 0 (Units.seconds 5) fun k t =>
    Build.scene t (some 1) [ car (doors k) ] [ ] [ ]

/-- `forbid` (violated): A parked car keeps its traffic-side door open continuously for longer than the passenger time window. -/
def forbidTrace : Trace := carTrace fun _ => [.traffic]

/-- `permit` (compliant): A parked car opens its traffic-side door, a passenger steps out, and the door closes well within the window; judged at an observation while the door is open. -/
def permitTrace : Trace :=
  carTrace fun k => if 14 ≤ k ∧ k ≤ 16 then [.traffic] else []

/-- `idle` (not_applicable): A parked car keeps only its curb-side door open for a long time. -/
def idleTrace : Trace := carTrace fun _ => [.curb]

/-- `blind` (unknown): A parked car's traffic-side door is open at the judged observation but its state is unobserved over the earlier part of the window. -/
def blindTrace : Trace := carTrace fun _ => [.traffic]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "LVMC_11_22_090_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (60000, 90000))
  , witness "permit" permitTrace .compliant (window := some (70000, 80000))
  , witness "idle" idleTrace .notApplicable (window := some (60000, 90000))
  , witness "blind" blindTrace (.unknown []) ["sig.door_open"] (window := some (60000, 90000)) ]

end TrafficSpecWitness.LVMC_11_22_090_o2
