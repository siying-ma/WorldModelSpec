/-
  Witnesses for NRS_484D_165_3.

  Geometry: a highway region 10 spanning x ∈ [0, 200] m, y ∈ [-10, 10] m; its roadway 11 at
  y ∈ [-5, 5] m and its shoulder 12 at y ∈ [-8, -5] m, both lying on highway 10. The subject,
  track 1, is a motor vehicle (half extents 2.25 × 0.9 × 0.75 m) heading east, at rest (speed 0,
  far below the standstill tolerance) at (50, 0) on the roadway, or at (50, -6.5) wholly on the
  shoulder (footprint y ∈ [-7.4, -5.6]). Night is env.darkness true with clear air (visibility
  5000 m, far above 1,000 ft ≈ 304.8 m); daylight is darkness false with the same clear air; fog
  is visibility 50 m. Three instants, one second apart. Every figure here is the witness's own.
-/
import TrafficSpec.Rules.NRS_484D.NRS_484D_165_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484D_165_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

def highway : Structure := Build.rect 10 .highway (m 0) (m (-10)) (m 200) (m 10)
def roadway : Structure :=
  { Build.rect 11 .roadway (m 0) (m (-5)) (m 200) (m 5) with ways := some [10] }
def shoulder : Structure :=
  { Build.rect 12 .shoulder (m 0) (m (-8)) (m 200) (m (-5)) with ways := some [10] }

def structures : List Structure := [highway, roadway, shoulder]

def night : Env := { darkness := some true, visibility := some (m 5000) }
def day : Env := { darkness := some false, visibility := some (m 5000) }
def fog : Env := { darkness := some false, visibility := some (m 50) }

/-- The subject at `pos`, moving at `speed`, its position lamps lit or not. -/
def car (pos : Vec) (speed : Q) (lit : Bool) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] pos Build.east speed carExtent)
    (fun g => { g with positionLamp := some lit })

def onRoadway : Vec := (m 50, m 0)
def onShoulder : Vec := (m 50, cm (-650))

def standing (pos : Vec) (lit : Bool) (env : Env) (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car pos Q.zero lit] structures devices (env := env)

/-- `forbid` (violated): Night (env.darkness true), clear air: s, a car, stands at rest on the roadway of a highway with sig.position_lamp unlit. -/
def forbidTrace : Trace := standing onRoadway false night

/-- `permit` (compliant): The same night scene with sig.position_lamp lit. -/
def permitTrace : Trace := standing onRoadway true night

/-- `idle` (not_applicable): Daylight (env.darkness false), env.visibility above the literal 1,000 feet: s stands at rest on the roadway with its lamps unlit. -/
def idleTrace : Trace := standing onRoadway false day

/-- `blind` (unknown): env.darkness is not observed, env.visibility is above the literal 1,000 feet; s stands at rest on the roadway with its position lamps unlit. -/
def blindTrace : Trace := standing onRoadway false { visibility := some (m 5000) }

/-- A lamps_on sign governing the roadway. -/
def lampsOnSign : Device :=
  { Build.sign 20 .regulatorySign [11] with code := some .lampsOn, conditions := some {} }

/-- `branch_1` (not_applicable): Daylight, clear air: a lamps_on sign governs the lane s stands on, but there is no darkness and the visibility is above the literal 1,000 feet, so the light is sufficient and the duty does not arise. -/
def branch_1Trace : Trace := standing onRoadway false day [lampsOnSign]

/-- `branch_2` (violated): Daylight with dense fog (env.visibility below the literal 1,000 feet): s stands at rest on the shoulder of a highway with its position lamps unlit. -/
def branch_2Trace : Trace := standing onShoulder false fog

/-- `branch_3` (not_applicable): Night: s moves along the roadway with its lamps unlit; it is neither parked nor stopped. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car (m (50 + 15 * (k : Int)), m 0) (Units.metresPerSecond 15) false]
      structures [] (env := night)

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
