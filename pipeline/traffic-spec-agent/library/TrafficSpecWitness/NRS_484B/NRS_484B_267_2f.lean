/-
  Witnesses for NRS_484B_267_2f.

  Geometry (the witness's own figures, none of them in the rule): an east-bound carriageway of two
  lanes, lane 10 (y ∈ [-4, 0], the right lane) and lane 11 (y ∈ [0, 4]), from x = -200 to 200 m.
  s (track 1) is a car, half extents 2 m × 1 m. e (track 2) is an ambulance (or, in branch_3 and
  branch_4, an official vehicle), half extents 3 m × 1 m. Observations every second.

  forbid: s drives at 10 m/s along y = -2; e follows in the same lane at 20 m/s from 30 m behind
  (gaps 30, 20, 10 m: closest approach at distance 0 within 3, 2, 1 s, well inside the 8 s
  horizon and the 5 m clearance). s neither stops nor pulls over: NRS_484B_267_1a is violated.
  permit: s stands at the right edge of lane 10 (y = -3, speed 0); e passes at 20 m/s along y = 1,
  closest centre distance 4 m (< 5 m); s stays at rest until e has passed.
  The scenes build no highway region: the rules of subsection 1 that need one are not engaged
  there, and their verdicts are read as the compositions read them.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2f
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2f

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def redFlashFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }

def lanes : List Structure :=
  [ Build.rect 10 .lane (m (-200)) (m (-4)) (m 200) (m 0)
  , Build.rect 11 .lane (m (-200)) (m 0) (m 200) (m 4) ]

def car (x y : Q) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) Build.east speed (m 2, m 1, cm 75)

def ambulance (x y : Q) (speed : Q) (lamps : Option (List WarningLamp)) : RoadUser :=
  Build.withSignals
    { Build.user 2 [.motorVehicle, .emergencyVehicle] (x, y) Build.east speed (m 3, m 1, m 1) with
      emergencyKind := some .ambulance }
    fun g => { g with warningLamps := lamps }

def official (x y : Q) (speed : Q) (kind : OfficialKind) : RoadUser :=
  Build.withSignals
    { Build.user 2 [.motorVehicle, .officialVehicle] (x, y) Build.east speed (m 3, m 1, m 1) with
      officialKind := some kind }
    fun g => { g with warningLamps := some [redFlashFront] }

def officer (governs : List RegionId) (role : HumanRole) : Device :=
  { Build.device 30 .humanDirection governs (some (m 60, m (-5))) with
    humanRole := some role, humanIndication := some .stop }

/-- s at 10 m/s along y = -2 from x = 0; e behind at 20 m/s from x = -30, at lateral `ey`. -/
def chase (e : Nat → Q → RoadUser) (devices : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (10 * k)) (m (-2)) (mps 10), e k (m (-30 + 20 * k)) ]
      lanes devices

/-- `forbid` (violated): An ambulance with a lit flashing red front lamp comes up behind s in s's lane, closing on it; s keeps driving in its lane, neither moving to the right-hand edge nor stopping, so NRS_484B_267_1b_o1 and NRS_484B_267_1c are violated. -/
def forbidTrace : Trace :=
  chase fun _ x => ambulance x (m (-2)) (mps 20) (some [redFlashFront])

/-- `permit` (compliant): Same scene; s moves to the right-hand edge clear of any intersection, stops and remains at rest until the ambulance has passed, complying with each rule of subsection 1. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 0) (m (-3)) (mps 0)
      , ambulance (m (-30 + 20 * k)) (m 1) (mps 20) (some [redFlashFront]) ]
      lanes []

/-- `idle` (not_applicable): The ambulance's warning lamps are all off while it comes up behind s. -/
def idleTrace : Trace :=
  chase fun _ x => ambulance x (m (-2)) (mps 20) (some [])

/-- `blind` (unknown): As in forbid, but the ambulance's warning lamps are not observed by the source. -/
def blindTrace : Trace :=
  chase fun _ x => ambulance x (m (-2)) (mps 20) none

/-- `branch_1` (not_applicable): An ambulance with a lit flashing red front lamp has come to rest ahead of s and stays at rest while s approaches it; item (f)(2), not (f)(1), governs, so this node does not apply. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (10 * k)) (m (-2)) (mps 10)
      , ambulance (m 50) (m (-2)) (mps 0) (some [redFlashFront]) ]
      lanes []

/-- `branch_2` (not_applicable): An ambulance with a lit flashing red front lamp stands at rest ahead of s, visible from s, its driver giving a hand signal and its turn indicator showing left (preparing to move), while s drives toward it; the ambulance does not approach s, so item (f)(1) does not apply. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.withRelations
      (Build.scene t (some 1)
        [ car (m (10 * k)) (m (-2)) (mps 10)
        , Build.withSignals (ambulance (m 50) (m (-2)) (mps 0) (some [redFlashFront]))
            fun g => { g with handSignal := some .left, turnIndicator := some .left } ]
        lanes [])
      [ Build.relation 1 2 fun r => { r with visible := some true } ]

/-- `branch_3` (violated): as forbid, but e is an official vehicle of a regulatory agency. -/
def branch_3Trace : Trace :=
  chase fun _ x => official x (m (-2)) (mps 20) .regulatoryAgency

/-- `branch_4` (not_applicable): as branch_3, but the official vehicle is a utility vehicle. -/
def branch_4Trace : Trace :=
  chase fun _ x => official x (m (-2)) (mps 20) .utility

/-- `branch_5` (not_applicable): as forbid, with a police officer directing traffic in s's lane. -/
def branch_5Trace : Trace :=
  chase (fun _ x => ambulance x (m (-2)) (mps 20) (some [redFlashFront])) [officer [10] .policeOfficer]

/-- `branch_6` (violated): as forbid, the police officer directing only the other lane. -/
def branch_6Trace : Trace :=
  chase (fun _ x => ambulance x (m (-2)) (mps 20) (some [redFlashFront])) [officer [11] .policeOfficer]

/-- `branch_7` (not_applicable): the ambulance overtakes on a path 8 m to s's left: its closest
    approach exceeds the clearance. -/
def branch_7Trace : Trace :=
  chase fun _ x => ambulance x (m 6) (mps 20) (some [redFlashFront])

/-- `branch_8` (not_applicable): the ambulance behind s drives slower than s: they do not close. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (10 * k)) (m (-2)) (mps 10)
      , ambulance (m (-30 + 5 * k)) (m (-2)) (mps 5) (some [redFlashFront]) ]
      lanes []

/-- `branch_9` (violated): as forbid, a flagger (no law enforcement officer) directing s's lane. -/
def branch_9Trace : Trace :=
  chase (fun _ x => ambulance x (m (-2)) (mps 20) (some [redFlashFront])) [officer [10] .flagger]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_2f"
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
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .violated ]

end TrafficSpecWitness.NRS_484B_267_2f
