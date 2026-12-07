/-
  Witnesses for NRS_484B_267_2d.

  Geometry (the witness's own figures, nowhere in the rule): a straight eastbound carriageway, x east,
  y north. Lane 10 (right) spans y 0 … 3.5 m, lane 11 (left) y 3.5 … 7 m, lane 12 y 7 … 10.5 m,
  all from x = -100 m to x = 300 m. Every body is 5 m long and 2 m wide (half-extents 2.5, 1, 0.75).
  Track 1 is s, track 2 the police car (or regulatory-agency vehicle) e. e drives in lane 10 at
  y = 1.75 m, s in lane 11 at y = 5.25 m: a lateral centre offset of 3.5 m, inside the reading's
  5 m clearance; every closest approach used lies within the 8 s horizon (times below).
  Unless stated, observations are 1 s apart, three of them.

  forbid: e x = 20 + 15k at 15 m/s; s x = 4 + 22k at 22 m/s. Centre gaps 16, 9, 2 m (s behind),
    overlap -11, -4, +3 m; closest approach in 16/7, 9/7, 2/7 s at 3.5 m. Abreast at k = 2.
  permit: e as forbid; s x = 12.5 + 16k at 16 m/s: gaps 7.5, 6.5, 5.5 m, overlap -2.5, -1.5,
    -0.5 m (wholly behind); closest approach in 7.5, 6.5, 5.5 s at 3.5 m.
  idle: as forbid, e's warning lamps observed, none lit.
  blind: as forbid, e's warning lamps masked by the manifest.
  branch_1: s eastbound in lane 10, e westbound in lane 11 (headings opposed).
  branch_2: two observations 2 s apart: e x 40 → 70 at 15 m/s; s x 34 (28 m/s) → 76 (14 m/s):
    wholly behind (overlap -1 m) then wholly ahead (overlap -1 m), e closing at 1 m/s at the
    second observation (closest approach in 6 s at 3.5 m).
  branch_3: e at rest at x = 50 with its left indicator on; s as forbid.
  branch_4: as forbid, with a police officer directing (indication proceed) governing lane 11.
  branch_5: as forbid, e an official vehicle of a regulatory agency (no emergency vehicle).
  branch_6: s at rest at x = 48 in lane 11; e x = 16 + 15k: e's centre 32, 17, 2 m behind s's,
    overlap +3 m at k = 2 with s at rest.
  branch_7: as forbid, s in lane 12 at y = 9.25 m: closest approach 7.5 m, beyond the clearance.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2d
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2d

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def body : Q × Q × Q := (cm 250, m 1, cm 75)

def laneBox (id : RegionId) (y0 y1 : Q) (dir : Vec) : Structure :=
  Build.lane id [(m (-100), y0), (m 300, y0), (m 300, y1), (m (-100), y1)] dir

def lanes : List Structure :=
  [ laneBox 10 (m 0) (cm 350) Build.east
  , laneBox 11 (cm 350) (m 7) Build.east
  , laneBox 12 (m 7) (cm 1050) Build.east ]

def opposedLanes : List Structure :=
  [ laneBox 10 (m 0) (cm 350) Build.east
  , laneBox 11 (cm 350) (m 7) Build.west ]

def redFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }

def eY : Q := cm 175
def sY : Q := cm 525

/-- The police car, with its observed warning lamps. -/
def police (x y : Q) (h : Vec) (v : Q) (lamps : List WarningLamp) : RoadUser :=
  { Build.withSignals (Build.user 2 [.emergencyVehicle, .motorVehicle] (x, y) h v body)
      (fun g => { g with warningLamps := some lamps })
    with emergencyKind := some .police }

/-- An official vehicle of a regulatory agency, lamps lit. -/
def regulatory (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  { Build.withSignals (Build.user 2 [.officialVehicle, .motorVehicle] (x, y) h v body)
      (fun g => { g with warningLamps := some [redFront] })
    with officialKind := some .regulatoryAgency }

def car (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) h v body

def eX (k : Nat) : Q := m (20 + 15 * (k : Int))
def sX (k : Nat) : Q := m (4 + 22 * (k : Int))

/-- `forbid` (violated): A police car of the authorized emergency vehicle aggregate moves at 15 m/s in the right lane with a lit flashing red front lamp; s, in the left lane of the same direction at 22 m/s, comes up alongside it so that their bodies overlap along s's heading. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (sX k) sY Build.east (Units.metresPerSecond 22)
      , police (eX k) eY Build.east (Units.metresPerSecond 15) [redFront] ]
      lanes
      [ ]

/-- `permit` (compliant): Same scene; s slows to the police car's speed and stays wholly behind it (overlap negative) while approaching. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (cm (1250 + 1600 * (k : Int))) sY Build.east (Units.metresPerSecond 16)
      , police (eX k) eY Build.east (Units.metresPerSecond 15) [redFront] ]
      lanes
      [ ]

/-- `idle` (not_applicable): The police car's warning lamps are all off while s comes alongside it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (sX k) sY Build.east (Units.metresPerSecond 22)
      , police (eX k) eY Build.east (Units.metresPerSecond 15) [] ]
      lanes
      [ ]

/-- `blind` (unknown): As in forbid, but the police car's warning lamps are not observed by the source. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (sX k) sY Build.east (Units.metresPerSecond 22)
      , police (eX k) eY Build.east (Units.metresPerSecond 15) [redFront] ]
      lanes
      [ ]

/-- `branch_1` (not_applicable): The police car with a flashing red front lamp moves in the opposite direction toward s; their headings are opposed, so it is not moving in s's direction of travel. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (sX k) eY Build.east (Units.metresPerSecond 22)
      , police (m (120 - 15 * (k : Int))) sY Build.west (Units.metresPerSecond 15) [redFront] ]
      opposedLanes
      [ ]

/-- `branch_2` (violated): As in forbid, but the samples skip the abreast phase: s is wholly behind the police car at one observation and wholly ahead of it at the next (overtaking), the police car still closing on s at that observation. -/
def branch_2Trace : Trace :=
  Build.trace 2 0 (Units.seconds 2) fun k t =>
    Build.scene t (some 1)
      (if k = 0 then
        [ car (m 34) sY Build.east (Units.metresPerSecond 28)
        , police (m 40) eY Build.east (Units.metresPerSecond 15) [redFront] ]
      else
        [ car (m 76) sY Build.east (Units.metresPerSecond 14)
        , police (m 70) eY Build.east (Units.metresPerSecond 15) [redFront] ])
      lanes
      [ ]

/-- `branch_3` (not_applicable): The police car with a flashing red front lamp is at rest, its left turn indicator lit (preparing to move), while s comes up beside it: it is not moving in s's direction of travel, so item (d) is not engaged. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (sX k) sY Build.east (Units.metresPerSecond 22)
      , Build.withSignals (police (m 50) eY Build.east (Units.metresPerSecond 0) [redFront])
          (fun g => { g with turnIndicator := some .left }) ]
      lanes
      [ ]

/-- `branch_4` (not_applicable): as forbid, but a police officer directing traffic (indication
    proceed) governs the lane s occupies: the duty is lifted by the officer's direction. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (sX k) sY Build.east (Units.metresPerSecond 22)
      , police (eX k) eY Build.east (Units.metresPerSecond 15) [redFront] ]
      lanes
      [ { Build.device 20 .humanDirection [11] (some (m 120, cm 350)) with
            humanRole := some .policeOfficer, humanIndication := some .proceed } ]

/-- `branch_5` (violated): as forbid, but the vehicle is an official vehicle of a regulatory agency
    (no emergency vehicle) with a flashing red front lamp. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (sX k) sY Build.east (Units.metresPerSecond 22)
      , regulatory (eX k) eY Build.east (Units.metresPerSecond 15) ]
      lanes
      [ ]

/-- `branch_6` (compliant): s stands at rest in the left lane while the police car comes up beside
    it: their bodies overlap along s's heading, but s is not driving abreast. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 48) sY Build.east (Units.metresPerSecond 0)
      , police (m (16 + 15 * (k : Int))) eY Build.east (Units.metresPerSecond 15) [redFront] ]
      lanes
      [ ]

/-- `branch_7` (not_applicable): as forbid, but s drives two lanes over (7.5 m between the paths of
    the centres): s is not approaching the police car within the clearance. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (sX k) (cm 925) Build.east (Units.metresPerSecond 22)
      , police (eX k) eY Build.east (Units.metresPerSecond 15) [redFront] ]
      lanes
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_2d"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_267_2d
