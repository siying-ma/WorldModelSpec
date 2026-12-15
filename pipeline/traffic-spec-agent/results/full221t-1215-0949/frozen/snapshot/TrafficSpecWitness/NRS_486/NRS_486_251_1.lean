/-
  Witnesses for NRS_486_251_1.

  Geometry: one highway region, an axis-aligned rectangle from (-50, -10) to (250, 10) m. The
  motorcycle (track 1, half-extent 1 × 0.4 × 0.7 m) rides east along y = 0 at 12 m/s, three
  observations 1 s apart (x = 0, 12, 24 m), inside the highway. Off-highway branch: the same ride
  along y = 50, outside every region. At-rest branch: speed 0 at x = 0.
  Light: night is env.darkness true; day is env.darkness false. Visibility is 5000 m (clear) or
  100 m (fog), against the text's 1,000 ft (304.8 m). The halt tolerance (0.1 m/s) is kept far
  from both 12 m/s and 0 m/s. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_486.NRS_486_251_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_486_251_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 1 .highway (m (-50)) (m (-10)) (m 250) (m 10)

def nightClear : Env := { darkness := some true, visibility := some (m 5000) }
def dayClear : Env := { darkness := some false, visibility := some (m 5000) }
def dayFog : Env := { darkness := some false, visibility := some (m 100) }

/-- The motorcycle at observation `k`, on the line `y`, at `speed`, with its lamps set by `f`. -/
def rider (k : Nat) (y : Q) (speed : Q) (f : Signals → Signals) : RoadUser :=
  let x : Q := Q.mul speed (Q.ofInt (Int.ofNat k))
  Build.withSignals
    (Build.user 1 [.motorcycle] (x, y) Build.east speed (m 1, cm 40, cm 70))
    f

def ride (env : Env) (y : Q) (speed : Q) (f : Signals → Signals) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [rider k y speed f] [highway] [] (env := env)

/-- `forbid` (violated): At night, motorcycle s rides on a highway at 12 m/s with its headlamp off and its tail lamp lit. -/
def forbidTrace : Trace :=
  ride nightClear Q.zero (Units.metresPerSecond 12)
    fun g => { g with headlamp := some .off, positionLamp := some true }

/-- `permit` (compliant): At night, motorcycle s rides on a highway with its low-beam headlamp and tail lamp lit. -/
def permitTrace : Trace :=
  ride nightClear Q.zero (Units.metresPerSecond 12)
    fun g => { g with headlamp := some .lowBeam, positionLamp := some true }

/-- `idle` (not_applicable): In daylight with clear visibility, motorcycle s rides on a highway with its lamps off. -/
def idleTrace : Trace :=
  ride dayClear Q.zero (Units.metresPerSecond 12)
    fun g => { g with headlamp := some .off, positionLamp := some false }

/-- `blind` (unknown): At night, motorcycle s rides on a highway with its tail lamp lit, but its headlamp state is not observed. -/
def blindTrace : Trace :=
  ride nightClear Q.zero (Units.metresPerSecond 12)
    fun g => { g with positionLamp := some true }

/-- `branch_1` (violated): in daylight but in fog (visibility 100 m), s rides on a highway with its lamps off. -/
def branch1Trace : Trace :=
  ride dayFog Q.zero (Units.metresPerSecond 12)
    fun g => { g with headlamp := some .off, positionLamp := some false }

/-- `branch_2` (violated): at night, s rides on a highway with its low beam lit but its position and tail lamps off. -/
def branch2Trace : Trace :=
  ride nightClear Q.zero (Units.metresPerSecond 12)
    fun g => { g with headlamp := some .lowBeam, positionLamp := some false }

/-- `branch_3` (not_applicable): at night, s stands still on a highway with its lamps off: not operated. -/
def branch3Trace : Trace :=
  ride nightClear Q.zero Q.zero
    fun g => { g with headlamp := some .off, positionLamp := some false }

/-- `branch_4` (not_applicable): at night, s rides off any highway with its lamps off. -/
def branch4Trace : Trace :=
  ride nightClear (m 50) (Units.metresPerSecond 12)
    fun g => { g with headlamp := some .off, positionLamp := some false }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_486_251_1"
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
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .notApplicable ]

end TrafficSpecWitness.NRS_486_251_1
