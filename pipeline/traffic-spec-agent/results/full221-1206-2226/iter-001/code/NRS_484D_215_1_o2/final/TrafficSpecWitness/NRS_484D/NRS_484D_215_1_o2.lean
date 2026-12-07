/-
  Witnesses for NRS_484D_215_1_o2.

  Geometry (all figures the witness's own): a highway region 100 spanning x 0..600 m, y -10..10 m;
  on it (ways = [100]) a roadway 101 at y -7..7 m and a shoulder 102 at y 7..10 m. The subject s
  (track 1), a motor vehicle 5 m long and 2 m wide, drives east at 10 m/s in the south half of the
  roadway (centre y = -3.5 m) from x = 10 m; the other car o (track 2), of the same size, drives
  west at 10 m/s in the north half (y = 3.5 m) from x = 100 m (about 85 m away, well under the
  literal 500 feet = 152.4 m) or, in `branch_1`, from x = 400 m (over 300 m away). Three
  observations one second apart. Night scenes set darkness true and visibility 2000 m (not below
  the borrowed 1,000 feet = 304.8 m), so darkness alone makes it a lamp time.
-/
import TrafficSpec.Rules.NRS_484D.NRS_484D_215_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484D_215_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hwyId : RegionId := 100
def roadwayId : RegionId := 101
def shoulderId : RegionId := 102

def structures : List Structure :=
  [ Build.rect hwyId .highway (m 0) (m (-10)) (m 600) (m 10)
  , { Build.rect roadwayId .roadway (m 0) (m (-7)) (m 600) (m 7) with ways := some [hwyId] }
  , { Build.rect shoulderId .shoulder (m 0) (m 7) (m 600) (m 10) with ways := some [hwyId] } ]

def carExtent : Q × Q × Q := (cm 250, cm 100, cm 75)

/-- The subject at instant `k`: heading east at `speed` m/s, lateral position `y`, beam `hl`. -/
def sUser (k : Nat) (hl : HeadlampState) (speed : Int) (y : Q) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (m (10 + speed * (k : Int)), y) Build.east
      (Units.metresPerSecond speed) carExtent)
    (fun g => { g with headlamp := some hl })

/-- The other car at instant `k`: heading west at 10 m/s in the north half of the roadway. -/
def oUser (k : Nat) (x0 : Int) : RoadUser :=
  Build.withSignals
    (Build.user 2 [.motorVehicle] (m (x0 - 10 * (k : Int)), cm 350) Build.west
      (Units.metresPerSecond 10) carExtent)
    (fun g => { g with headlamp := some .lowBeam })

def night : Env := { darkness := some true, visibility := some (m 2000) }
def dayClear : Env := { darkness := some false, visibility := some (m 2000) }
def dayFog : Env := { darkness := some false, visibility := some (m 100) }

/-- A lamps_on regulatory sign with an unrestricted legend, governing the roadway. -/
def lampsOnSign : Device :=
  { Build.sign 200 .regulatorySign [roadwayId] with code := some .lampsOn, conditions := some {} }

/-- A three-instant trace: the subject with beam `hl`, speed `speed`, lateral `y`; the other car
    from `other` (none: absent); environment `env`; devices `devs`. -/
def mkTrace (hl : HeadlampState) (other : Option Int) (env : Env := night)
    (speed : Int := 10) (y : Q := cm (-350)) (devs : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (sUser k hl speed y :: (match other with | some x0 => [oUser k x0] | none => []))
      structures
      devs
      (env := env)

/-- `forbid` (violated): Night (env.darkness true): s, a motor vehicle, travels on the roadway of a highway with sig.headlamp at high_beam; another car travels toward it in the opposing lane (rel.oncoming), the gap between their bodies under the literal 500 feet. -/
def forbidTrace : Trace := mkTrace .highBeam (some 100)

/-- `permit` (compliant): The same night scene with s's sig.headlamp at low_beam. -/
def permitTrace : Trace := mkTrace .lowBeam (some 100)

/-- `idle` (not_applicable): Night: s travels on the roadway with sig.headlamp at high_beam and no other road user is in the scene. -/
def idleTrace : Trace := mkTrace .highBeam none

/-- `blind` (unknown): Night: another car lies ahead of s within the literal 500 feet in the opposing lane, but the relation of their headings is not observed; s uses high_beam. -/
def blindTrace : Trace := mkTrace .highBeam (some 100)

/-- `branch_1` (not_applicable): Night: the oncoming car is farther than the literal 500 feet from s; s uses high_beam. -/
def branch_1Trace : Trace := mkTrace .highBeam (some 400)

/-- `branch_2` (violated): Night: an oncoming car is within the literal 500 feet; s's headlamps are off. -/
def branch_2Trace : Trace := mkTrace .off (some 100)

/-- `branch_3` (not_applicable): Night: s stands at rest on the roadway with high_beam while a car
    approaches within 500 feet: s is not being operated (f3). -/
def branch_3Trace : Trace := mkTrace .highBeam (some 100) (speed := 0)

/-- `branch_4` (violated): Night: s travels on the shoulder (y = 8.5 m) with high_beam; an oncoming
    car on the roadway within 500 feet (f4's shoulder limb). -/
def branch_4Trace : Trace := mkTrace .highBeam (some 100) (y := cm 850)

/-- `branch_5` (violated): Daylight, but fog: visibility 100 m, below 1,000 feet; s uses high_beam
    toward an oncoming car within 500 feet (f5, time (b)). -/
def branch_5Trace : Trace := mkTrace .highBeam (some 100) (env := dayFog)

/-- `branch_6` (violated): Daylight, clear, but a lamps_on sign with an unrestricted legend governs
    the roadway; s uses high_beam toward an oncoming car within 500 feet (f5, time (c)). -/
def branch_6Trace : Trace := mkTrace .highBeam (some 100) (env := dayClear) (devs := [lampsOnSign])

/-- `branch_7` (not_applicable): Daylight, clear, no sign: none of the times of NRS 484D.100; s uses
    high_beam toward an oncoming car within 500 feet. -/
def branch_7Trace : Trace := mkTrace .highBeam (some 100) (env := dayClear)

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
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .notApplicable ]

end TrafficSpecWitness.NRS_484D_215_1_o2
