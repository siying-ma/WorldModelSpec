/-
  Witnesses for NRS_484B_267_2c.

  Geometry (the witness's own figures): an eastbound two-lane carriageway, lane 10 (y ∈ [−1.75,
  1.75] m) and lane 11 to its north (y ∈ [1.75, 5.25] m), x from −50 m to 300 m. Track 1 is s, a
  motor vehicle 5 m long and 2 m wide, at y = 0 heading east. Track 2 is e, a fire engine (or a
  regulatory-agency official vehicle) 9 m long and 2.5 m wide, centre 37 m ahead of s's centre at
  the first observation, so the gap between the bodies is 30 m. Scenes every 0.5 s, three of them;
  positions follow the speeds. Reading values used: clearance 5 m, horizon 8 s, reaction 1.5 s,
  deceleration 4.5 m/s², halt tolerance 0.1 m/s.

  - forbid: s at 20 m/s, e at 2 m/s ahead in lane 10: gaps 30/21/12 m against a needed 74 m.
  - permit: s at 8 m/s: gaps 30/27/24 m against a needed 19.1 m.
  - idle: e's warning lamps all off (an observed empty list).
  - blind: forbid with sig.warning_lamp masked.
  - branch_1: e in lane 11 (y = 3.5 m), lateral offset 3.5 m > 2.25 m half sum of widths: not in
    s's path ahead, closest approach 3.5 m < 5 m: engaged, compliant.
  - branch_2: e is an official vehicle of kind regulatory_agency (no emergency class): violated.
  - branch_3: e at rest, visible from s, giving a hand signal (left): preparing to move; violated.
  - branch_4: e at rest, visible from s, no hand signal, turn indicator left: violated.
  - branch_5: forbid with a police officer directing (indication stop) governing lane 10, which s
    occupies: the exception lifts the duty, not applicable.
  - branch_6: one observation; s creeping at 0.1 m/s (at rest within the tolerance), e reversing
    toward it at 2 m/s, the gap 0.1 m: the stopping-distance bound fails, s is at rest: compliant.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The carriageway: lane 10 (s's) and lane 11 to its north. -/
def lanes : List Structure :=
  [ Build.rect 10 .lane (m (-50)) (cm (-175)) (m 300) (cm 175)
  , Build.rect 11 .lane (m (-50)) (cm 175) (m 300) (cm 525) ]

/-- s at x, heading east at speed v. -/
def sUser (x v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, Q.zero) Build.east v (cm 250, m 1, cm 75)

/-- The fire engine's red flashing front lamp, lit. -/
def redFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }

/-- A fire engine at (x, y), heading h at speed v, lamp lit, no hand signal, indicator off. -/
def fireEngine (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  let u := Build.user 2 [.emergencyVehicle, .fireApparatus] (x, y) h v (cm 450, cm 125, m 1)
  Build.withSignals { u with emergencyKind := some .fire } fun g =>
    { g with warningLamps := some [redFront], handSignal := some .noSignal, turnIndicator := some .off }

/-- A regulatory-agency official vehicle, otherwise as the fire engine. -/
def regulatoryVehicle (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  let u := Build.user 2 [.motorVehicle, .officialVehicle] (x, y) h v (cm 450, cm 125, m 1)
  Build.withSignals { u with officialKind := some .regulatoryAgency } fun g =>
    { g with warningLamps := some [redFront], handSignal := some .noSignal, turnIndicator := some .off }

/-- e is visible from s. -/
def visible : List MeasuredRelation :=
  [Build.relation 1 2 fun r => { r with visible := some true }]

/-- Position after k half-second steps at speed v (m/s), from x0. -/
def along (x0 : Q) (v : Int) (k : Nat) : Q := Q.add x0 (Q.mk' (v * Int.ofNat k) 2)

/-- The common scene: s at speed sv, e built by `mkE` from its x, devices `devs`. -/
def approachTrace (sv ev : Int) (eY : Q) (mkE : Q → Q → Vec → Q → RoadUser)
    (devs : List Device := []) : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ sUser (along Q.zero sv k) (Units.metresPerSecond sv)
        , mkE (along (m 37) ev k) eY Build.east (Units.metresPerSecond ev) ]
        lanes devs)
      visible

/-- `forbid` (violated): A fire engine of the authorized emergency vehicle aggregate moves slowly ahead in s's lane with a lit flashing red front lamp, 30 m ahead of s's front; s travels at 20 m/s, so its reaction distance plus braking distance (about 74 m) exceeds the gap. -/
def forbidTrace : Trace := approachTrace 20 2 Q.zero fireEngine

/-- `permit` (compliant): Same scene, but s travels at 8 m/s: its reaction distance plus braking distance (about 19 m) is within the 30 m gap. -/
def permitTrace : Trace := approachTrace 8 2 Q.zero fireEngine

/-- `idle` (not_applicable): The fire engine's warning lamps are all off. -/
def idleTrace : Trace :=
  approachTrace 20 2 Q.zero fun x y h v =>
    Build.withSignals (fireEngine x y h v) fun g => { g with warningLamps := some [] }

/-- `blind` (unknown): As in forbid, but the fire engine's warning lamps are not observed by the source. -/
def blindTrace : Trace := approachTrace 20 2 Q.zero fireEngine

/-- `branch_1` (compliant): The fire engine with a flashing red front lamp moves in the adjacent lane, beside and ahead of s, not in s's path ahead; s travels at 20 m/s while approaching it. -/
def branch_1Trace : Trace := approachTrace 20 2 (cm 350) fireEngine

/-- `branch_2` (violated): an official vehicle of a regulatory agency, lamp lit, moving ahead in s's lane; s at 20 m/s. -/
def branch_2Trace : Trace := approachTrace 20 2 Q.zero regulatoryVehicle

/-- `branch_3` (violated): the fire engine at rest, visible from s, its driver giving a left hand signal; s at 20 m/s. -/
def branch_3Trace : Trace :=
  approachTrace 20 0 Q.zero fun x y h v =>
    Build.withSignals (fireEngine x y h v) fun g => { g with handSignal := some .left }

/-- `branch_4` (violated): the fire engine at rest, visible from s, no hand signal, left turn indicator on; s at 20 m/s. -/
def branch_4Trace : Trace :=
  approachTrace 20 0 Q.zero fun x y h v =>
    Build.withSignals (fireEngine x y h v) fun g => { g with turnIndicator := some .left }

/-- A police officer directing traffic (stop) in lane 10. -/
def officer : Device :=
  { Build.device 20 .humanDirection [10] with
      humanRole := some .policeOfficer, humanIndication := some .stop }

/-- `branch_5` (not_applicable): as forbid, with a police officer directing traffic in s's lane. -/
def branch_5Trace : Trace := approachTrace 20 2 Q.zero fireEngine [officer]

/-- `branch_6` (compliant): s creeping at 0.1 m/s (at rest within the tolerance), the fire engine reversing toward it at 2 m/s, 0.1 m between the bodies. -/
def branch_6Trace : Trace :=
  Build.trace 1 0 (Units.milliseconds 500) fun _k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ sUser Q.zero (Units.ratio 1 10)
        , fireEngine (cm 710) Q.zero Build.west (Units.metresPerSecond 2) ]
        lanes [])
      visible

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_2c"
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
  , witness "blind" blindTrace (.unknown []) ["sig.warning_lamp"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .compliant ]

end TrafficSpecWitness.NRS_484B_267_2c
