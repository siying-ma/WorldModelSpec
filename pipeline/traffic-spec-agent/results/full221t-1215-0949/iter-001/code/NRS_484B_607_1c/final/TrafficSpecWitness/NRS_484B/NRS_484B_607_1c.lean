/-
  Witnesses for NRS_484B_607_1c.

  Geometry (every figure is the witness's own and appears nowhere in the rule): a highway (region
  100) from x = -50 m to 200 m, y = -3 m to 7 m, carrying two eastbound lanes, lane 10
  (y = -1.75 m … 1.75 m) and lane 11 (y = 1.75 m … 5.25 m), each lying on the highway. Each trace is
  one observation (no rule leaf looks back in time). The subject s (track 1, a motor vehicle,
  4.5 m × 2 m) is at the origin heading east in lane 10. The incident road user e (track 2,
  6 m × 2.5 m) stands, or moves, 52 m ahead in lane 10, so the gap between the bodies is 46.5 m.

  With the run's reading (reaction 1.5 s; 4.5, 3.4, 1.5 m/s² dry, wet, ice): at 20 m/s s's
  stopping distance on dry pavement is 74.4 m (> 46.5 m, violated); at 14 m/s it is 42.8 m dry
  (≤ 46.5 m, compliant), 49.8 m wet and 86.3 m icy (both > 46.5 m, violated). 52 m lies within the
  11 s approach distance at either speed.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_607_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_607_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 100 .highway (m (-50)) (m (-3)) (m 200) (m 7)
def lane10 : Structure :=
  { Build.lane 10 [(m (-50), cm (-175)), (m 200, cm (-175)), (m 200, cm 175), (m (-50), cm 175)] Build.east
      (left := some 11) with ways := some [100] }
def lane11 : Structure :=
  { Build.lane 11 [(m (-50), cm 175), (m 200, cm 175), (m 200, cm 525), (m (-50), cm 525)] Build.east
      (right := some 10) with ways := some [100] }
def roads : List Structure := [highway, lane10, lane11]

def dry : Env := { wetRoad := some false, iceOrSnow := some false }
def wet : Env := { wetRoad := some true, iceOrSnow := some false }
def icy : Env := { wetRoad := some false, iceOrSnow := some true }

def lamp (c : LampColour) (md : LampMode) (f : Facing) : WarningLamp := { colour := c, mode := md, facing := f }

/-- The subject at the origin, heading east in lane 10. -/
def subj (v : Q) : RoadUser :=
  { Build.user 1 [.motorVehicle] (m 0, m 0) Build.east v (cm 250, m 1, cm 75) with
      disabled := some false, sig := { warningLamps := some [] } }

/-- The incident road user (track 2), 52 m ahead in lane 10 unless placed otherwise. -/
def other (classes : List RoadUserClass) (v : Q) (lamps : List WarningLamp) (disabled : Bool)
    (pos : Vec := (m 52, m 0)) : RoadUser :=
  { Build.user 2 classes pos Build.east v (m 3, cm 125, m 2) with
      disabled := some disabled, sig := { warningLamps := some lamps } }

def towAmber : RoadUser := other [.motorVehicle, .towCar] (mps 0) [lamp .amber .flashing .rear] false

def one (users : List RoadUser) (env : Env) (devices : List Device := []) : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users roads devices (env := env)

/-- `forbid` (violated): e, a tow car at rest in s's lane ahead with a lit amber flashing warning lamp, lies in s's path ahead within the distance s covers in p.incident_approach_time; the road is dry; s's speed times p.perception_reaction_time plus its speed squared over twice p.stopping_deceleration_dry exceeds rel.surface_gap(s, e). -/
def forbidTrace : Trace := one [subj (mps 20), towAmber] dry

/-- `permit` (compliant): the forbid scene, but s has slowed so that its stopping distance on the dry road is within the gap to e. -/
def permitTrace : Trace := one [subj (mps 14), towAmber] dry

/-- `idle` (not_applicable): s travels a lane of a highway alone; no other road user is in the scene. -/
def idleTrace : Trace := one [subj (mps 20)] dry

/-- `blind` (unknown): the forbid scene with the surface gap between s and e unobserved, and the extents of the road users unobserved so that the gap cannot be computed from them. -/
def blindTrace : Trace := one [subj (mps 20), towAmber] dry

/-- `branch_1` (violated): the permit scene with env.wet_road holding: the stopping distance at p.stopping_deceleration_wet exceeds the gap although the dry one would not. -/
def branch_1Trace : Trace := one [subj (mps 14), towAmber] wet

/-- The police officer directing traffic in lane 10. -/
def officer : Device :=
  { Build.device 300 .humanDirection [10] with humanRole := some .policeOfficer, humanIndication := some .proceed }

/-- `branch_2` (not_applicable): the forbid scene with a police officer's direction governing the lane s occupies. -/
def branch_2Trace : Trace := one [subj (mps 20), towAmber] dry [officer]

/-- `branch_3` (violated): the permit scene on an icy road: the stopping distance at p.stopping_deceleration_ice exceeds the gap. -/
def branch_3Trace : Trace := one [subj (mps 14), towAmber] icy

/-- `branch_4` (violated): (a) an authorized emergency vehicle at rest showing only a red flashing lamp facing front, s too fast. -/
def branch_4Trace : Trace :=
  one [subj (mps 20), { other [.motorVehicle, .emergencyVehicle] (mps 0) [lamp .red .flashing .front] false with
        emergencyKind := some .police }] dry

/-- `branch_5` (violated): (b) a tow car at rest showing only a nonflashing blue lamp, s too fast. -/
def branch_5Trace : Trace :=
  one [subj (mps 20), other [.motorVehicle, .towCar] (mps 0) [lamp .blue .steady .rear] false] dry

/-- `branch_6` (violated): (h) a truck moving at 5 m/s, slower than the traffic flow (s at 20 m/s), with an amber flashing lamp, s too fast. -/
def branch_6Trace : Trace :=
  one [subj (mps 20), other [.motorVehicle, .truck] (mps 5) [lamp .amber .flashing .rear] false] dry

/-- `branch_7` (violated): (j) a stalled car at rest with no lamp lit, s too fast. -/
def branch_7Trace : Trace :=
  one [subj (mps 20), other [.motorVehicle] (mps 0) [] true] dry

/-- `branch_8` (not_applicable): a tow car at rest with no lamp lit and not stalled is no traffic incident. -/
def branch_8Trace : Trace :=
  one [subj (mps 20), other [.motorVehicle, .towCar] (mps 0) [] false] dry

/-- `branch_9` (compliant): s creeps at 8 cm/s (within the halt tolerance) 5 cm behind a queued car in
    its lane, with a stalled car abreast in lane 11: s is at rest, so prepared to stop. -/
def branch_9Trace : Trace :=
  one [subj (cm 8), other [.motorVehicle] (mps 0) [] true (pos := (cm 50, cm 350)),
       { Build.user 3 [.motorVehicle] (cm 505, m 0) Build.east (mps 0) (cm 250, m 1, cm 75) with
         disabled := some false, sig := { warningLamps := some [] } }] dry

/-- `branch_10` (violated): (e) a public utility vehicle moving at 5 m/s, slower than the flow, with an amber flashing lamp, s too fast. -/
def branch_10Trace : Trace :=
  one [subj (mps 20), { other [.motorVehicle, .officialVehicle] (mps 5) [lamp .amber .flashing .rear] false with
        officialKind := some .utility }] dry

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_607_1c"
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
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .violated ]

end TrafficSpecWitness.NRS_484B_607_1c
