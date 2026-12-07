/-
  Witnesses for NRS_484B_267_2d.

  Geometry (every figure is the witness's own and appears nowhere in the rule): a straight
  eastbound carriageway; the emergency vehicle e (track 2) runs along y = 0 (right lane), s
  (track 1) along y = 3.5 m (left lane). Both bodies are 5 m long (half-length 2.5 m), 1.8 m wide.
  Scenes are 1 s apart from t = 0.

  The approach of t1 is read on the centres under constant velocities: with a lateral offset of
  3.5 m the distance at closest approach is 3.5 m (clearance 5 m), and the time to it is the
  longitudinal gap over the closing speed, kept well within the 8 s horizon.

  - forbid: e at 15 m/s, s at 22 m/s; s's centre 17, 10, 3 m behind e's: the bodies overlap by 2 m
    at the third scene, s still closing (time to closest approach 3/7 s).
  - permit: s at 17 m/s, 14, 12, 10 m behind (closing at 2 m/s, 7 s to 5 s from closest approach),
    wholly behind throughout.
  - idle: as forbid, e's warning lamps observed, none lit.
  - blind: as forbid, e's warning lamps unobserved (`sig.warning_lamp` masked).
  - branch_1: e heads west toward s, 60 m ahead, then 23 m: closing, opposed headings.
  - branch_2: s 9 m behind e (wholly behind), then 9 m ahead (wholly ahead): the abreast phase
    falls between the samples; having pulled ahead, s has eased off to 10 m/s so that e is still
    closing on it (time to closest approach 1.8 s).
  - branch_3: as forbid, with lanes and a police officer directing traffic (proceed) who governs
    the left lane s occupies: the exception lifts the duty.
  - branch_4: as forbid, e an official vehicle of a regulatory agency.
  - branch_5: s at rest in the left lane while e, flashing, comes up beside it (overlap 2 m at the
    third scene): s is not driving, so it does not drive abreast.
  - branch_6: e at rest, flashing, its left indicator lit and visible from s (preparing to move),
    while s comes up beside it: e is not moving in s's direction of travel, item (d) not engaged.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2d
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2d

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def ext : Q × Q × Q := (cm 250, cm 90, cm 75)

def flashingRedFront : List WarningLamp := [{ colour := .red, mode := .flashing, facing := .front }]

/-- The police car (track 2) at `x` on y = 0, with the given heading, speed and lamps. -/
def police (x : Int) (h : Vec) (v : Int) (lamps : Option (List WarningLamp)) : RoadUser :=
  { Build.withSignals (Build.user 2 [.emergencyVehicle] (m x, Q.zero) h (Units.metresPerSecond v) ext)
      (fun g => { g with warningLamps := lamps }) with emergencyKind := some .police }

/-- An official vehicle of a regulatory agency (track 2) at `x` on y = 0, flashing red to the front. -/
def regulatory (x : Int) (v : Int) : RoadUser :=
  { Build.withSignals (Build.user 2 [.motorVehicle, .officialVehicle] (m x, Q.zero) Build.east
        (Units.metresPerSecond v) ext)
      (fun g => { g with warningLamps := some flashingRedFront }) with officialKind := some .regulatoryAgency }

/-- s (track 1) at `x` on y = 3.5 m, eastbound. -/
def subj (x : Int) (v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, cm 350) Build.east (Units.metresPerSecond v) ext

def ki (k : Nat) : Int := Int.ofNat k

/-- `forbid` (violated): A police car of the authorized emergency vehicle aggregate moves at 15 m/s in the right lane with a lit flashing red front lamp; s, in the left lane of the same direction at 22 m/s, comes up alongside it so that their bodies overlap along s's heading. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (22 * ki k - 17) 22, police (15 * ki k) Build.east 15 (some flashingRedFront) ]
      [ ]
      [ ]

/-- `permit` (compliant): Same scene; s slows to the police car's speed and stays wholly behind it (overlap negative) while approaching. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (17 * ki k - 14) 17, police (15 * ki k) Build.east 15 (some flashingRedFront) ]
      [ ]
      [ ]

/-- `idle` (not_applicable): The police car's warning lamps are all off while s comes alongside it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (22 * ki k - 17) 22, police (15 * ki k) Build.east 15 (some []) ]
      [ ]
      [ ]

/-- `blind` (unknown): As in forbid, but the police car's warning lamps are not observed by the source. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (22 * ki k - 17) 22, police (15 * ki k) Build.east 15 none ]
      [ ]
      [ ]

/-- `branch_1` (not_applicable): The police car with a flashing red front lamp moves in the opposite direction toward s; their headings are opposed, so it is not moving in s's direction of travel. -/
def branch_1Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (22 * ki k) 22, police (60 - 15 * ki k) Build.west 15 (some flashingRedFront) ]
      [ ]
      [ ]

/-- `branch_2` (violated): As in forbid, but the samples skip the abreast phase: s is wholly behind the police car at one observation and wholly ahead of it at the next (overtaking). -/
def branch_2Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ (if k == 0 then subj (-9) 25 else subj 24 10)
      , police (15 * ki k) Build.east 15 (some flashingRedFront) ]
      [ ]
      [ ]

def rightLane : Structure := Build.rect 10 .lane (m (-100)) (cm (-175)) (m 200) (cm 175)
def leftLane : Structure := Build.rect 11 .lane (m (-100)) (cm 175) (m 200) (cm 525)

def officer : Device :=
  { Build.device 1 .humanDirection [11] (some (m 40, cm 700)) with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

/-- `branch_3` (not_applicable): as forbid, but a police officer directing traffic (proceed) governs the left lane s occupies. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (22 * ki k - 17) 22, police (15 * ki k) Build.east 15 (some flashingRedFront) ]
      [ rightLane, leftLane ]
      [ officer ]

/-- `branch_4` (violated): as forbid, the flashing vehicle an official vehicle of a regulatory agency. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj (22 * ki k - 17) 22, regulatory (15 * ki k) 15 ]
      [ ]
      [ ]

/-- `branch_5` (compliant): s at rest in the left lane while the flashing police car comes up beside it. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj 0 0, police (if k == 0 then -18 else if k == 1 then -9 else -3) Build.east 15 (some flashingRedFront) ]
      [ ]
      [ ]

/-- `branch_6` (not_applicable): the flashing police car at rest, left indicator lit and visible from s (preparing to move), while s comes up beside it: not moving in s's direction of travel. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ subj (if k == 0 then -30 else if k == 1 then -15 else -3) 15
        , Build.withSignals (police 0 Build.east 0 (some flashingRedFront))
            (fun g => { g with turnIndicator := some .left }) ]
        [ ]
        [ ])
      [ Build.relation 1 2 (fun r => { r with visible := some true }) ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_267_2d"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 2000))
  , witness "permit" permitTrace .compliant (window := some (0, 2000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 2000))
  , witness "blind" blindTrace (.unknown []) ["sig.warning_lamp"] (window := some (0, 2000))
  , witness "branch_1" branch_1Trace .notApplicable (window := some (0, 1000))
  , witness "branch_2" branch_2Trace .violated (window := some (0, 1000))
  , witness "branch_3" branch_3Trace .notApplicable (window := some (0, 2000))
  , witness "branch_4" branch_4Trace .violated (window := some (0, 2000))
  , witness "branch_5" branch_5Trace .compliant (window := some (0, 2000))
  , witness "branch_6" branch_6Trace .notApplicable (window := some (0, 2000)) ]

end TrafficSpecWitness.NRS_484B_267_2d
