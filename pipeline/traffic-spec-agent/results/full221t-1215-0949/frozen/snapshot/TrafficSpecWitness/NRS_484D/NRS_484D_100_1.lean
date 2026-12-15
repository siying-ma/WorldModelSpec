/-
  Witnesses for NRS_484D_100_1.

  Geometry (the witness's own figures, nowhere in the rule): a highway 10, the rectangle
  x ∈ [-60, 60], y ∈ [-10, 10]; on it a roadway 11, y ∈ [-6, 6], and a lane 12, y ∈ [0, 6], both
  lying on the highway (`ways := [10]`). The subject, track 1, a motor vehicle (half extents 2 m ×
  1 m × 0.75 m), drives east along y = 3 at 10 m/s from x = -20 (one observation a second), or,
  in `branch_3`, stands at x = 0 with speed zero. Clear air is 5000 m of visibility, fog 100 m
  (the literal is 1,000 ft = 304.8 m). In `branch_2` a regulatory sign 20, code lamps_on, legend
  read with no restriction, governs lane 12.
-/
import TrafficSpec.Rules.NRS_484D.NRS_484D_100_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484D_100_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 10 .highway (m (-60)) (m (-10)) (m 60) (m 10)
def roadway : Structure :=
  { Build.rect 11 .roadway (m (-60)) (m (-6)) (m 60) (m 6) with ways := some [10] }
def lane : Structure :=
  { Build.rect 12 .lane (m (-60)) (m 0) (m 60) (m 6) with ways := some [10] }

def structures : List Structure := [highway, roadway, lane]

/-- The subject: moving east at 10 m/s, or at rest, with the given lamps. -/
def subject (k : Nat) (moving : Bool) (head : HeadlampState) (pos : Bool) : RoadUser :=
  let x : Q := if moving then m (-20 + 10 * (k : Int)) else m 0
  let v : Q := if moving then Units.metresPerSecond 10 else Q.zero
  Build.withSignals
    (Build.user 1 [.motorVehicle] (x, m 3) Build.east v (m 2, m 1, cm 75))
    (fun g => { g with headlamp := some head, positionLamp := some pos })

def night : Env := { darkness := some true, visibility := some (m 5000) }
def day : Env := { darkness := some false, visibility := some (m 5000) }
def fog : Env := { darkness := some false, visibility := some (m 100) }
def noon : CivilTime := { year := 2026, month := 6, day := 15, weekday := 0, minuteOfDay := 720 }

def lampsOnSign : Device :=
  { Build.sign 20 .regulatorySign [12] with
      code := some .lampsOn, conditions := some {}, position := some (m 0, m 7) }

def mk (n : Nat) (moving : Bool) (head : HeadlampState) (pos : Bool) (env : Env)
    (devices : List Device := []) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subject k moving head pos] structures devices (env := env)

/-- `forbid` (violated): Night (env.darkness true): s, a car of the vehicle aggregate, moves on a roadway lying on a highway with sig.headlamp off and sig.position_lamp unlit. -/
def forbidTrace : Trace := mk 3 true .off false night

/-- `permit` (compliant): The same night scene with sig.headlamp at low_beam. -/
def permitTrace : Trace := mk 3 true .lowBeam false night

/-- `idle` (not_applicable): Daylight (env.darkness false), env.visibility well above the literal 1,000 feet, no lamps_on sign governs any region s overlaps: s moves on a highway with its lamps off. -/
def idleTrace : Trace := mk 3 true .off false day

/-- `blind` (unknown): env.darkness is not observed, env.visibility is above the literal 1,000 feet and no lamps_on sign is present; s moves on a highway with its lamps off. -/
def blindTrace : Trace := mk 3 true .off false night

/-- `branch_1` (violated): Daylight with fog: env.visibility below the literal 1,000 feet; s moves on a highway with its lamps off. -/
def branch_1Trace : Trace := mk 3 true .off false fog

/-- `branch_2` (violated): Daylight, clear air: a dev.regulatory_sign of code lamps_on with empty conditions governs the lane s occupies on a highway; s moves with its lamps off. -/
def branch_2Trace : Trace :=
  mk 3 true .off false { day with civilTime := some noon } [lampsOnSign]

/-- `branch_3` (not_applicable): Night: s is at rest on the roadway of a highway with its lamps off, so NRS_484D_165_3 applies to it and its parked-vehicle provisions govern instead. -/
def branch_3Trace : Trace := mk 5 false .off false night

/-- `branch_4` (compliant): Night: s moves on a highway with its headlamps off but its position
    lamps lit. -/
def branch_4Trace : Trace := mk 3 true .off true night

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484D_100_1"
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
  , witness "blind" blindTrace (.unknown []) ["env.darkness"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant ]

end TrafficSpecWitness.NRS_484D_100_1
