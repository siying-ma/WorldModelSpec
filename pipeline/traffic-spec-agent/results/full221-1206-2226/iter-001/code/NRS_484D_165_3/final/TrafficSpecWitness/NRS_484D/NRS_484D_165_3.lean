/-
  Witnesses for NRS_484D_165_3.

  Geometry (the witness's own figures, nowhere in the rule): a highway (region 10) spanning
  x ∈ [-50, 50] m, y ∈ [-10, 10] m; its roadway (region 11) y ∈ [-4, 4] m and its shoulder
  (region 12) y ∈ [4, 7] m, both lying on the highway; a lane (region 13) y ∈ [-4, 0] m inside the
  roadway. Track 1, a motor vehicle 4.5 m × 1.8 m, stands at (0, -2) m on the roadway (in the lane)
  or at (0, 5.5) m on the shoulder, heading east; at rest its speed is 0 m/s (against the reading's
  0.1 m/s tolerance), moving it runs at 10 m/s. Night is env.darkness true; daylight false. Clear
  air is a visibility of 5000 m, dense fog 50 m, against the literal 1,000 feet (304.8 m). Three
  instants, one second apart.
-/
import TrafficSpec.Rules.NRS_484D.NRS_484D_165_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484D_165_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 10 .highway (m (-50)) (m (-10)) (m 50) (m 10)
def roadway : Structure := { Build.rect 11 .roadway (m (-50)) (m (-4)) (m 50) (m 4) with ways := some [10] }
def shoulder : Structure := { Build.rect 12 .shoulder (m (-50)) (m 4) (m 50) (m 7) with ways := some [10] }
def lane : Structure := { Build.rect 13 .lane (m (-50)) (m (-4)) (m 50) (m 0) with ways := some [10] }

def structures : List Structure := [highway, roadway, shoulder, lane]

/-- A `lamps_on` regulatory sign governing the lane, its legend unconditional. -/
def lampsOnSign : Device :=
  { Build.sign 20 .regulatorySign [13] with code := some .lampsOn, conditions := some {} }

/-- Track 1, a car at `pos` heading east at `speed`, its position lamps `lit`. -/
def car (pos : Vec) (speed : Q) (lit : Bool) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] pos Build.east speed (cm 225, cm 90, cm 75))
    (fun g => { g with positionLamp := some lit })

def onRoadway : Vec := (m 0, m (-2))
def onShoulder : Vec := (m 0, cm 550)

def night : Env := { darkness := some true, visibility := some (m 5000) }
def day : Env := { darkness := some false, visibility := some (m 5000) }
def fog : Env := { darkness := some false, visibility := some (m 50) }

def sceneTrace (u : RoadUser) (devs : List Device) (env : Env) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [u] structures devs (env := env)

/-- `forbid` (violated): Night (env.darkness true): s, a car, stands at rest on the roadway of a highway with sig.position_lamp unlit. -/
def forbidTrace : Trace := sceneTrace (car onRoadway Q.zero false) [] night

/-- `permit` (compliant): The same night scene with sig.position_lamp lit. -/
def permitTrace : Trace := sceneTrace (car onRoadway Q.zero true) [] night

/-- `idle` (not_applicable): Daylight (env.darkness false), env.visibility above the literal 1,000 feet, no lamps_on sign: s stands at rest on the roadway with its lamps unlit. -/
def idleTrace : Trace := sceneTrace (car onRoadway Q.zero false) [] day

/-- `blind` (unknown): env.darkness is not observed, env.visibility is above the literal 1,000 feet, no lamps_on sign is present; s stands at rest on the roadway with its position lamps unlit. -/
def blindTrace : Trace := sceneTrace (car onRoadway Q.zero false) [] { visibility := some (m 5000) }

/-- `branch_1` (not_applicable): Daylight, clear air: a lamps_on sign governs the lane s stands on, but there is no darkness and the visibility is above the literal 1,000 feet, so the light is sufficient. -/
def branch_1Trace : Trace := sceneTrace (car onRoadway Q.zero false) [lampsOnSign] day

/-- `branch_2` (violated): Daylight with dense fog (env.visibility below the literal 1,000 feet): s stands at rest on the shoulder of a highway with its position lamps unlit. -/
def branch_2Trace : Trace := sceneTrace (car onShoulder Q.zero false) [] fog

/-- `branch_3` (not_applicable): Night: s moves along the roadway with its lamps unlit; it is neither parked nor stopped. -/
def branch_3Trace : Trace := sceneTrace (car onRoadway (Units.metresPerSecond 10) false) [] night

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484D_165_3"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable ]

end TrafficSpecWitness.NRS_484D_165_3
