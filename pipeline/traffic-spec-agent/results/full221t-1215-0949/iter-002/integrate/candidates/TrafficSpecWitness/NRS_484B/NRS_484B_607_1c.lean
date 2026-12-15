/-
  Witnesses for NRS_484B_607_1c.

  Geometry (the witness's own figures, nowhere in the rule): one highway region 1 (x -50…600,
  y -2…10) carrying two eastbound lanes, lane 2 (y 0…4) and lane 3 (y 4…8), each lying on the
  highway. s (track 1) is a car (half-length 2.5 m, half-width 1 m) on lane 2's centre line
  (y = 2), starting at x = 0 and heading east. The incident vehicle e (track 2, half-length 3 m)
  stands with its centre at x = 124 on lane 2, so the gap between the bodies is 118.5 m at the
  first instant. Three instants 100 ms apart; every body moves by its speed times the elapsed
  time. The road is observed dry and ice-free unless a scene says otherwise.

  Stopping distances under the run's reading (1.5 s; 4.5 / 3.4 / 1.5 m/s²):
    30 m/s dry: 45 + 100 = 145 m > 118.5 m (forbid and the incident branches).
    25 m/s dry: 37.5 + 69.4 = 106.9 m ≤ 113.5 m, the smallest gap at that speed (permit);
           wet: 37.5 + 91.9 = 129.4 m > 118.5 m (branch_1); ice: 37.5 + 208.3 = 245.8 m (branch_3).
  The approach distance at 25 m/s over 11 s is 275 m, so e (124 m ahead) is being approached.
  No measured relation is supplied: Core computes bearings, gaps and headings from the bodies.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_607_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_607_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- A position along x after k instants of 100 ms at speed v. -/
def xAt (x0 : Q) (v : Q) (k : Nat) : Q := Q.add x0 (Q.mul v (Units.milliseconds (100 * (k : Int))))

def carExtent : Q × Q × Q := (cm 250, m 1, m 1)
def bigExtent : Q × Q × Q := (m 3, m 1, m 1)

def highwayId : RegionId := 1
def lane1 : RegionId := 2
def lane2 : RegionId := 3

def structures : List Structure :=
  [ Build.rect highwayId .highway (m (-50)) (m (-2)) (m 600) (m 10)
  , { Build.lane lane1 [(m (-50), m 0), (m 600, m 0), (m 600, m 4), (m (-50), m 4)] Build.east
        with ways := some [highwayId] }
  , { Build.lane lane2 [(m (-50), m 4), (m 600, m 4), (m 600, m 8), (m (-50), m 8)] Build.east
        with ways := some [highwayId] } ]

def lamp (c : LampColour) (md : LampMode) (f : Facing) : WarningLamp := { colour := c, mode := md, facing := f }

/-- The subject, on lane 2 at speed v. -/
def subj (v : Q) (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (xAt (m 0) v k, m 2) Build.east v carExtent

/-- A road user other than s: classes, centre at (x0 + v·t, y), lamps lit, disabled or not. -/
def other (track : TrackId) (cls : List RoadUserClass) (x0 y : Q) (v : Q) (lamps : List WarningLamp)
    (disabled : Bool) (k : Nat) : RoadUser :=
  { Build.withSignals (Build.user track cls (xAt x0 v k, y) Build.east v bigExtent)
      (fun sg => { sg with warningLamps := some lamps })
    with disabled := some disabled }

def dry : Env := { wetRoad := some false, iceOrSnow := some false }

def towAmber (k : Nat) : RoadUser :=
  other 2 [.towCar] (m 124) (m 2) (mps 0) [lamp .amber .flashing .rear] false k

def sceneOf (users : List RoadUser) (devices : List Device := []) (env : Env := dry) (t : Timestamp) : Scene :=
  Build.scene t (some 1) users structures devices (env := env)

/-- `forbid` (violated): e, a tow car at rest in s's lane ahead with a lit amber flashing warning lamp, lies in s's path ahead within the distance s covers in p.incident_approach_time; the road is dry; s's speed times p.perception_reaction_time plus its speed squared over twice p.stopping_deceleration_dry exceeds rel.surface_gap(s, e). -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [subj (mps 30) k, towAmber k] (t := t)

/-- `permit` (compliant): the forbid scene, but s has slowed so that its stopping distance on the dry road is within the gap to e. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [subj (mps 25) k, towAmber k] (t := t)

/-- `idle` (not_applicable): s travels a lane of a highway alone; no other road user is in the scene. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [subj (mps 25) k] (t := t)

/-- `blind` (unknown): the forbid scene with the surface gap between s and e unobserved, and the extents of the road users unobserved so that the gap cannot be computed from them. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): the permit scene with env.wet_road holding: the stopping distance at p.stopping_deceleration_wet exceeds the gap although the dry one would not. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [subj (mps 25) k, towAmber k] (env := { wetRoad := some true, iceOrSnow := some false }) (t := t)

/-- `branch_2` (not_applicable): the forbid scene with a police officer's direction governing the lane s occupies. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [subj (mps 30) k, towAmber k]
      [ { Build.device 1 .humanDirection [lane1] (some (m 140, m 2))
            with humanRole := some .policeOfficer } ] (t := t)

/-- `branch_3` (violated): the permit scene on an icy road: the stopping distance at p.stopping_deceleration_ice exceeds the gap. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [subj (mps 25) k, towAmber k] (env := { wetRoad := some false, iceOrSnow := some true }) (t := t)

/-- `branch_4` (violated): (a) e an authorized emergency vehicle at rest with a red flashing lamp facing front, no amber lamp. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [subj (mps 30) k,
             other 2 [.emergencyVehicle] (m 124) (m 2) (mps 0) [lamp .red .flashing .front] false k] (t := t)

/-- `branch_5` (violated): (b) e a tow car at rest showing only a steady blue lamp. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [subj (mps 30) k,
             other 2 [.towCar] (m 124) (m 2) (mps 0) [lamp .blue .steady .rear] false k] (t := t)

/-- `branch_6` (violated): (h) e a car moving at 5 m/s with an amber flashing lamp beside o, a car at 25 m/s in the next lane: slower than the flow. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [subj (mps 30) k,
             other 2 [.motorVehicle] (m 124) (m 2) (mps 5) [lamp .amber .flashing .rear] false k,
             other 3 [.motorVehicle] (m 124) (m 6) (mps 25) [] false k] (t := t)

/-- `branch_7` (violated): (h) e a car at rest with an amber flashing lamp, no other traffic within reach of it. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [subj (mps 30) k,
             other 2 [.motorVehicle] (m 124) (m 2) (mps 0) [lamp .amber .flashing .rear] false k] (t := t)

/-- `branch_8` (violated): (j) e a stalled car, no lamp lit. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [subj (mps 30) k,
             other 2 [.motorVehicle] (m 124) (m 2) (mps 0) [] true k] (t := t)

/-- `branch_9` (not_applicable): e a tow car at rest with no lamp lit and not disabled: no traffic incident. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [subj (mps 30) k,
             other 2 [.towCar] (m 124) (m 2) (mps 0) [] false k] (t := t)

/-- `branch_10` (compliant): s creeping at 0.05 m/s (at rest within tolerance) past a tow car with an amber flashing lamp in the next lane; a car stands 5 cm ahead of s, closer than s's stopping distance: s at rest complies. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    sceneOf [Build.user 1 [.motorVehicle] (xAt (m 0) (Units.micrometresPerSecond 50000) k, m 2)
               Build.east (Units.micrometresPerSecond 50000) carExtent,
             other 2 [.towCar] (cm 30) (m 6) (mps 0) [lamp .amber .flashing .rear] false k,
             { Build.withSignals (Build.user 3 [.motorVehicle] (cm 505, m 2) Build.east (mps 0) carExtent)
                 (fun sg => { sg with warningLamps := some [] })
               with disabled := some false }] (t := t)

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
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .compliant ]

end TrafficSpecWitness.NRS_484B_607_1c
