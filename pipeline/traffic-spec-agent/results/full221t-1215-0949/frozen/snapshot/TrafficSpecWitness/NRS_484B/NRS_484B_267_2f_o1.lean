/-
  Witnesses for NRS_484B_267_2f_o1.

  Geometry (the witness's own figures, appearing nowhere in the rule): a straight eastbound
  carriageway along the x axis; lane 100 (the right lane) spans y ∈ [-3.5, 0] m, lane 102 (left)
  y ∈ [0, 3.5] m; branch_6 adds lane 104, y ∈ [3.5, 7] m, and branch_1 a shoulder 103,
  y ∈ [-6, -3.5] m. Every trace has three observations 0.5 s apart; positions advance with the
  stated velocities. Road users have half-extents 2 m × 1 m × 0.75 m.

  s (track 1): a motor vehicle, normally at (10·t, -1.75) m eastbound at 10 m/s.
  e (track 2): the emergency (or official) vehicle; in `forbid` it is 10 m behind s in lane 100 at
  15 m/s, closing at 5 m/s (closest approach 0 m, 2 s → 1 s ahead, well inside the 8 s horizon and
  the 5 m clearance), a red flashing front warning lamp lit.

  `permit`: s at rest at the right-hand edge of lane 100 (y = -2.4 m); e passes in lane 102
  (y = 1 m), closest approach 3.4 m. `branch_*` vary one leaf each (see the comments below).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2f_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2f_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

/-- The sampling interval of every trace. -/
def dt : Q := Units.milliseconds 500

/-- The position along x at observation `k` of a body starting at `x0` with speed `v` along x. -/
def adv (x0 v : Q) (k : Nat) : Q := Q.add x0 (Q.mul v (Q.mul (Q.ofInt (Int.ofNat k)) dt))
def advW (x0 v : Q) (k : Nat) : Q := Q.sub x0 (Q.mul v (Q.mul (Q.ofInt (Int.ofNat k)) dt))

def ext : Q × Q × Q := (m 2, m 1, cm 75)

-- Structures
def lane100 : Structure :=
  Build.lane 100 [(m (-400), cm (-350)), (m 400, cm (-350)), (m 400, m 0), (m (-400), m 0)] Build.east
def lane102 : Structure :=
  Build.lane 102 [(m (-400), m 0), (m 400, m 0), (m 400, cm 350), (m (-400), cm 350)] Build.east
def lane104 : Structure :=
  Build.lane 104 [(m (-400), cm 350), (m 400, cm 350), (m 400, m 7), (m (-400), m 7)] Build.east
def shoulder103 : Structure := Build.rect 103 .shoulder (m (-400)) (m (-6)) (m 400) (cm (-350))

def baseStructures : List Structure := [lane100, lane102]

-- Road users
def redFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }
def blueFront : WarningLamp := { colour := .blue, mode := .flashing, facing := .front }

def withLamps (u : RoadUser) (ls : Option (List WarningLamp)) : RoadUser :=
  Build.withSignals u (fun g => { g with warningLamps := ls })

/-- s driving east in lane 100 at 10 m/s. -/
def sDriving (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (adv (m 0) (mps 10) k, cm (-175)) Build.east (mps 10) ext

/-- An authorized emergency vehicle (police) at a position, heading and speed, with lamps. -/
def emergency (pos : Vec) (h : Vec) (v : Q) (ls : Option (List WarningLamp)) : RoadUser :=
  withLamps { Build.user 2 [.emergencyVehicle] pos h v ext with emergencyKind := some .police } ls

/-- An official vehicle of a kind at a position, heading and speed, with lamps. -/
def official (kind : OfficialKind) (pos : Vec) (h : Vec) (v : Q) (ls : Option (List WarningLamp)) : RoadUser :=
  withLamps { Build.user 2 [.officialVehicle] pos h v ext with officialKind := some kind } ls

/-- e 10 m behind s in lane 100, 15 m/s east. -/
def eBehindPos (k : Nat) : Vec := (adv (m (-10)) (mps 15) k, cm (-175))

def mkTrace (users : Nat → List RoadUser) (structs : List Structure) (devs : List Device := []) : Trace :=
  Build.trace 3 0 dt fun k t => Build.scene t (some 1) (users k) structs devs

/-- `forbid` (violated): e, of the authorized emergency vehicle aggregate, moves with a lit red flashing front warning lamp behind s in s's lane, s ahead of e along e's heading; s and e approach each other within p.siren_warning_horizon to below p.siren_warning_clearance; s keeps driving in its lane at speed, neither yielding nor moving toward the right-hand edge, so NRS_484B_267_1a is violated; no police officer's direction governs. -/
def forbidTrace : Trace :=
  mkTrace (fun k => [sDriving k, emergency (eBehindPos k) Build.east (mps 15) (some [redFront])])
    baseStructures

/-- `permit` (compliant): the forbid scene, but s has moved to a position at the right-hand edge clear of any intersection and is at rest there, complying with NRS_484B_267_1a, NRS_484B_267_1b_o1, NRS_484B_267_1b_o2 and NRS_484B_267_1c. -/
def permitTrace : Trace :=
  mkTrace (fun k =>
      [ Build.user 1 [.motorVehicle] (m 0, cm (-240)) Build.east (mps 0) ext
      , emergency (adv (m (-20)) (mps 15) k, m 1) Build.east (mps 15) (some [redFront]) ])
    baseStructures

/-- `idle` (not_applicable): s travels a lane alone; no other road user is in the scene. -/
def idleTrace : Trace :=
  mkTrace (fun k => [sDriving k]) baseStructures

/-- `blind` (unknown): the forbid scene with e's warning lamps unobserved. -/
def blindTrace : Trace :=
  mkTrace (fun k => [sDriving k, emergency (eBehindPos k) Build.east (mps 15) none])
    baseStructures

/-- `branch_1` (not_applicable): e, with its lamp lit, is at rest on the shoulder ahead of s: it approaches nobody, so clause (1) does not apply. (e faces west, toward s, so s lies ahead of it and the centres close within the horizon to 3 m: only e's rest fails.) -/
def branch_1Trace : Trace :=
  mkTrace (fun k => [sDriving k, emergency (m 30, cm (-475)) Build.west (mps 0) (some [redFront])])
    (baseStructures ++ [shoulder103])

/-- `branch_2` (not_applicable): e, with its red flashing front lamp lit, is at rest in s's lane ahead of s, its driver giving a hand signal and its turn indicator on, visible from s, while s closes on it: e is preparing to move but does not approach s's vehicle, so clause (1) does not apply. -/
def branch_2Trace : Trace :=
  mkTrace (fun k =>
      [ sDriving k
      , Build.withSignals (emergency (m 30, cm (-175)) Build.east (mps 0) (some [redFront]))
          (fun g => { g with handSignal := some .left, turnIndicator := some .left }) ])
    baseStructures

/-- `branch_3` (not_applicable): e moves east in s's lane 20 m ahead of s at 5 m/s, lamp lit; s
    closes on it from behind: s is not ahead of e, so e does not approach s's vehicle. -/
def branch_3Trace : Trace :=
  mkTrace (fun k => [sDriving k, emergency (adv (m 20) (mps 5) k, cm (-175)) Build.east (mps 5) (some [redFront])])
    baseStructures

/-- `branch_4` (violated): the forbid scene with e an official vehicle of a regulatory agency. -/
def branch_4Trace : Trace :=
  mkTrace (fun k => [sDriving k, official .regulatoryAgency (eBehindPos k) Build.east (mps 15) (some [redFront])])
    baseStructures

/-- `branch_5` (not_applicable): the forbid scene with a police officer directing traffic in lane
    100, which s occupies. -/
def policeDevice : Device :=
  { Build.device 10 .humanDirection [100] (some (m 60, cm (-175))) with
      humanRole := some .policeOfficer, humanIndication := some .proceed }
def branch_5Trace : Trace :=
  mkTrace (fun k => [sDriving k, emergency (eBehindPos k) Build.east (mps 15) (some [redFront])])
    baseStructures [policeDevice]

/-- `branch_6` (not_applicable): e passes in lane 104, 7 m to the left of s: the closest approach
    stays above the clearance. -/
def branch_6Trace : Trace :=
  mkTrace (fun k => [sDriving k, emergency (adv (m (-10)) (mps 15) k, cm 525) Build.east (mps 15) (some [redFront])])
    (baseStructures ++ [lane104])

/-- `branch_7` (not_applicable): e 300 m behind s in its lane, closing at 5 m/s: the closest
    approach lies 60 s ahead, beyond the horizon. -/
def branch_7Trace : Trace :=
  mkTrace (fun k => [sDriving k, emergency (adv (m (-300)) (mps 15) k, cm (-175)) Build.east (mps 15) (some [redFront])])
    baseStructures

/-- `branch_8` (not_applicable): the forbid scene with e showing a blue flashing front lamp only. -/
def branch_8Trace : Trace :=
  mkTrace (fun k => [sDriving k, emergency (eBehindPos k) Build.east (mps 15) (some [blueFront])])
    baseStructures

/-- `branch_9` (not_applicable): the forbid scene with e an official vehicle of highway
    maintenance, not of a regulatory agency. -/
def branch_9Trace : Trace :=
  mkTrace (fun k => [sDriving k, official .highwayMaintenance (eBehindPos k) Build.east (mps 15) (some [redFront])])
    baseStructures

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_2f_o1"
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
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_267_2f_o1
