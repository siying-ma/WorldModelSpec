/-
  Witnesses for NRS_484D_215_1_o2.

  Geometry: a highway (region 20) spanning x 0..400 m, y -5..13 m; on it a two-way roadway
  (region 10, x 0..400, y 0..8, lying on 20) and a shoulder (region 11, x 0..400, y -3..0, lying on
  20). s (track 1), a motor vehicle, drives east at 15 m/s in the near half of the roadway (y = 2;
  on the shoulder, y = -2, in branch_4); the other car (track 2) drives west at 15 m/s in the far
  half (y = 6). Bodies are 5 m by 2 m. Three instants at 1 s spacing. Within 500 feet
  (152.4 m): the other car starts 90 m ahead of s and the two close at 30 m/s, so the gap stays
  between about 25 and 85 m; beyond: it starts 230 m ahead (gap about 165 m at the closest instant).
  Night scenes: darkness, visibility 1000 m; fog: daylight, visibility 50 m (well below the
  304.8 m reading); device scene: daylight, visibility 1000 m, a lamps_on regulatory sign with an
  unconditional legend governing the roadway.
-/
import TrafficSpec.Rules.NRS_484D.NRS_484D_215_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484D_215_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def body : Q × Q × Q := (cm 250, m 1, cm 75)

def highway : Structure := Build.rect 20 .highway (m 0) (m (-5)) (m 400) (m 13)
def roadway : Structure := { Build.rect 10 .roadway (m 0) (m 0) (m 400) (m 8) with ways := some [20] }
def shoulder : Structure := { Build.rect 11 .shoulder (m 0) (m (-3)) (m 400) (m 0) with ways := some [20] }
def structures : List Structure := [highway, roadway, shoulder]

def night : Env := { darkness := some true, visibility := some (m 1000) }
def fog : Env := { darkness := some false, visibility := some (m 50) }
def clearDay : Env := { darkness := some false, visibility := some (m 1000) }

def lampsOnSign : Device :=
  { Build.sign 30 .regulatorySign [10] with code := some .lampsOn, conditions := some {} }

/-- s at instant k, at lateral offset y, with the headlamp state given. -/
def subj (k : Nat) (y : Int) (lamp : HeadlampState) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (m (10 + 15 * (k : Int)), m y) Build.east (Units.metresPerSecond 15) body)
    (fun g => { g with headlamp := some lamp })

/-- The other car at instant k, starting at x0 and driving west. -/
def other (k : Nat) (x0 : Int) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (x0 - 15 * (k : Int)), m 6) Build.west (Units.metresPerSecond 15) body

def sceneTrace (users : Nat → List RoadUser) (env : Env) (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (users k) structures devices (env := env)

/-- `forbid` (violated): Night (env.darkness true): s, a motor vehicle, travels on the roadway of a highway with sig.headlamp at high_beam; another car travels toward it in the opposing lane (rel.oncoming), the gap between their bodies under the literal 500 feet. -/
def forbidTrace : Trace :=
  sceneTrace (fun k => [subj k 2 .highBeam, other k 100]) night

/-- `permit` (compliant): The same night scene with s's sig.headlamp at low_beam. -/
def permitTrace : Trace :=
  sceneTrace (fun k => [subj k 2 .lowBeam, other k 100]) night

/-- `idle` (not_applicable): Night: s travels on the roadway with sig.headlamp at high_beam and no other road user is in the scene. -/
def idleTrace : Trace :=
  sceneTrace (fun k => [subj k 2 .highBeam]) night

/-- `blind` (unknown): Night: another car lies ahead of s within the literal 500 feet in the opposing lane, but the relation of their headings is not observed; s uses high_beam. -/
def blindTrace : Trace :=
  sceneTrace (fun k => [subj k 2 .highBeam, other k 100]) night

/-- `branch_1` (not_applicable): Night: the oncoming car is farther than the literal 500 feet from s; s uses high_beam. -/
def branch_1Trace : Trace :=
  sceneTrace (fun k => [subj k 2 .highBeam, other k 240]) night

/-- `branch_2` (violated): Night: an oncoming car is within the literal 500 feet; s's headlamps are off. -/
def branch_2Trace : Trace :=
  sceneTrace (fun k => [subj k 2 .off, other k 100]) night

/-- `branch_3` (violated): Daylight (env.darkness false) but fog: env.visibility below the borrowed 1,000 feet; an oncoming car is within the literal 500 feet and s uses high_beam. -/
def branch_3Trace : Trace :=
  sceneTrace (fun k => [subj k 2 .highBeam, other k 100]) fog

/-- `branch_4` (violated): Night: s drives on the shoulder of the highway with high_beam; an oncoming car within 500 feet. -/
def branch_4Trace : Trace :=
  sceneTrace (fun k => [subj k (-2) .highBeam, other k 100]) night

/-- `branch_5` (violated): Clear daylight, but a lamps_on sign with an unconditional legend governs the roadway s drives on; an oncoming car within 500 feet; s uses high_beam. -/
def branch_5Trace : Trace :=
  sceneTrace (fun k => [subj k 2 .highBeam, other k 100]) clearDay [lampsOnSign]

/-- `branch_6` (not_applicable): Clear daylight, no lamps_on sign: none of the lamp times holds; an oncoming car within 500 feet; s uses high_beam. -/
def branch_6Trace : Trace :=
  sceneTrace (fun k => [subj k 2 .highBeam, other k 100]) clearDay

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484D_215_1_o2"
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
  , witness "blind" blindTrace (.unknown []) ["rel.oncoming", "kin.velocity"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .notApplicable ]

end TrafficSpecWitness.NRS_484D_215_1_o2
