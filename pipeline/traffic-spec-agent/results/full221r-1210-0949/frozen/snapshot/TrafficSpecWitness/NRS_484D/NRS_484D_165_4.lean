/-
  Witnesses for NRS_484D_165_4.

  Geometry: a straight east-bound roadway, the rectangle x ∈ [0, 200] m, y ∈ [0, 8] m. Track 1 is
  a car (motor vehicle, a member of DEF-NRS-484A-320::vehicle), half-extent 2.4 m × 0.9 m × 0.75 m,
  centred at y = 2 m. Three observations, one second apart.
  - standing scenes: the car is at x = 50 m with speed 0 m/s (clearly below the reading's halt
    tolerance of 0.1 m/s) and no door open (`doorsOpen := some []`);
  - the moving scene: the car drives east at 10 m/s (100 times the tolerance), starting at
    x = 20 m, doors closed.
  Only the headlamp state differs between the standing scenes: high_beam (forbid), low_beam
  (permit), unobserved (blind, the atom also masked) and off (branch_1).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484D.NRS_484D_165_4
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484D_165_4

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def roadway : Structure := Build.rect 100 .roadway (m 0) (m 0) (m 200) (m 8)

def carExtent : Q × Q × Q := (cm 240, cm 90, cm 75)

/-- The car standing at x = 50 m, doors closed, headlamps as given. -/
def standingCar (lamp : Option HeadlampState) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (m 50, m 2) Build.east (Units.metresPerSecond 0) carExtent)
    (fun g => { g with headlamp := lamp, doorsOpen := some [] })

def standingTrace (lamp : Option HeadlampState) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ standingCar lamp ] [ roadway ] [ ]

/-- `forbid` (violated): s, a car, stands at rest with every door closed and sig.headlamp at high_beam. -/
def forbidTrace : Trace := standingTrace (some .highBeam)

/-- `permit` (compliant): s stands at rest with every door closed and sig.headlamp at low_beam. -/
def permitTrace : Trace := standingTrace (some .lowBeam)

/-- `idle` (not_applicable): s moves along a roadway with sig.headlamp at high_beam. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.withSignals
          (Build.user 1 [.motorVehicle] (m (20 + 10 * (k : Int)), m 2) Build.east
            (Units.metresPerSecond 10) carExtent (some (m (10 * (k : Int)))))
          (fun g => { g with headlamp := some .highBeam, doorsOpen := some [] }) ]
      [ roadway ]
      [ ]

/-- `blind` (unknown): s stands at rest with every door closed; its headlamp state is not observed. -/
def blindTrace : Trace := standingTrace none

/-- `branch_1` (not_applicable): s stands at rest with every door closed and sig.headlamp off. -/
def branch_1Trace : Trace := standingTrace (some .off)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484D_165_4"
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
  , witness "branch_1" branch_1Trace .notApplicable ]

end TrafficSpecWitness.NRS_484D_165_4
