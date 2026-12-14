/-
  Witnesses for LVMC_11_38_120_B.

  One motor vehicle (track 1, half extents 2.25 m × 0.9 m × 0.75 m) drives east along y = 0 at
  10 m/s (well above the at-rest tolerance), starting at x = 0, for three observations one second
  apart; in `branch_2` it stands at x = 0 with speed zero. No structure is needed: the rule reads the
  vehicle's class, speed and lamps and the scene's light and visibility. The environment is stated
  in every scene: darkness true or false, and the visibility distance either 1000 m (far beyond
  five hundred feet, 152.4 m) or 50 m (far below it). Every figure here is the witness's own.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_38_120_B
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_38_120_B

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The vehicle at instant `k`, moving at `speed` (m/s), with its headlamp and tail lamp. -/
def vehicle (k : Nat) (speed : Int) (head : HeadlampState) (tail : Bool) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (m (speed * k), m 0) Build.east (Units.metresPerSecond speed)
      (cm 225, cm 90, cm 75) (some (m (speed * k))))
    (fun g => { g with headlamp := some head, positionLamp := some tail })

def nightClear : Env := { darkness := some true, visibility := some (m 1000) }
def dayClear : Env := { darkness := some false, visibility := some (m 1000) }
def dayFog : Env := { darkness := some false, visibility := some (m 50) }

def sceneTrace (speed : Int) (head : HeadlampState) (tail : Bool) (env : Env) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ vehicle k speed head tail ] [ ] [ ] (env := env)

/-- `forbid` (violated): Vehicle s moves under env.darkness with sig.headlamp off (tail lamp lit). -/
def forbidTrace : Trace := sceneTrace 10 .off true nightClear

/-- `permit` (compliant): Vehicle s moves under env.darkness with sig.headlamp low_beam and sig.position_lamp lit. -/
def permitTrace : Trace := sceneTrace 10 .lowBeam true nightClear

/-- `idle` (not_applicable): Vehicle s moves in daylight (env.darkness false) with visibility well beyond five hundred feet, lamps off. -/
def idleTrace : Trace := sceneTrace 10 .off false dayClear

/-- `blind` (unknown): Vehicle s moves under env.darkness; its headlamp state is unobserved
    (masked in the manifest); its tail lamp is lit, so the headlamp decides. -/
def blindTrace : Trace := sceneTrace 10 .lowBeam true nightClear

/-- `branch_1` (violated): In daylight, fog brings env.visibility below five hundred feet; vehicle s moves with sig.headlamp on and sig.position_lamp unlit. -/
def branch_1Trace : Trace := sceneTrace 10 .lowBeam false dayFog

/-- `branch_2` (not_applicable): Vehicle s stands at rest under env.darkness with lamps off. -/
def branch_2Trace : Trace := sceneTrace 0 .off false nightClear

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_38_120_B"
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
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_38_120_B
