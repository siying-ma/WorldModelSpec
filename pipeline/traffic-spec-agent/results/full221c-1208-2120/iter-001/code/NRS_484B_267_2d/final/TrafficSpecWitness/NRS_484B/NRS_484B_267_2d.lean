/-
  Witnesses for NRS_484B_267_2d.

  Geometry: a straight eastbound carriageway of two lanes, L1 (region 101, y from -3.5 m to 0) and
  L2 (region 102, y from 0 to 3.5 m), from x = -100 m to x = 400 m, both directed east. s (track 1),
  a car, drives along the centre of L1 (y = -1.75 m); e (track 2) along the centre of L2
  (y = 1.75 m), so the centres are 3.5 m apart across the heading (below the reading's 5 m
  clearance). Both bodies are 4 m long, 2 m wide. Observations every second.

  - forbid: e at 12 m/s starting 20 m ahead of s; s at 16 m/s closes for 5 s (closest approach
    5 s ahead at first, within the 8 s horizon, at 3.5 m), then holds 12 m/s abreast of e (the
    projections share 4 m) from t = 5 s to t = 8 s.
  - permit: the same start; s slows to 12 m/s at t = 2 s and stays 12 m behind e (projections
    8 m apart).
  - idle: as forbid's geometry, e listed emergency but its lamps observed and none lit.
  - blind: forbid, the warning lamps masked.
  - branch_1: forbid, with a police officer (device 201, indication proceed) governing L1.
  - branch_2: e an official vehicle of kind regulatory_agency at 12 m/s starting 6 m ahead of s;
    s at 24 m/s is wholly behind at t = 0 (projections 2 m apart) and wholly ahead at t = 1 s.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2d
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2d

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (m 2, m 1, cm 75)

def laneL1 : Structure :=
  Build.lane 101 [(m (-100), cm (-350)), (m 400, cm (-350)), (m 400, Q.zero), (m (-100), Q.zero)] Build.east
def laneL2 : Structure :=
  Build.lane 102 [(m (-100), Q.zero), (m 400, Q.zero), (m 400, cm 350), (m (-100), cm 350)] Build.east
def lanes : List Structure := [laneL1, laneL2]

def redFlashingFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }

/-- s, a car in L1 at x and speed v. -/
def subjectAt (x : Q) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, cm (-175)) Build.east v carExtent

/-- e, a police emergency vehicle in L2, with the given warning lamps. -/
def emergencyAt (x : Q) (lamps : List WarningLamp) : RoadUser :=
  let u := Build.user 2 [.motorVehicle, .emergencyVehicle] (x, cm 175) Build.east
    (Units.metresPerSecond 12) carExtent
  Build.withSignals { u with emergencyKind := some .police } fun g => { g with warningLamps := some lamps }

/-- e, an official vehicle of a regulatory agency in L2, its red front lamp flashing. -/
def regulatorAt (x : Q) : RoadUser :=
  let u := Build.user 2 [.motorVehicle, .officialVehicle] (x, cm 175) Build.east
    (Units.metresPerSecond 12) carExtent
  Build.withSignals { u with officialKind := some .regulatoryAgency }
    fun g => { g with warningLamps := some [redFlashingFront] }

/-- forbid's subject: 16 m/s up to t = 5 s, then 12 m/s abreast of e. -/
def forbidSubjectX (k : Nat) : Q := if k ≤ 5 then m (16 * (k : Int)) else m (80 + 12 * ((k : Int) - 5))
def forbidSubjectV (k : Nat) : Q := if k < 5 then Units.metresPerSecond 16 else Units.metresPerSecond 12
def eX (k : Nat) : Q := m (20 + 12 * (k : Int))

def officer : Device :=
  { Build.device 201 .humanDirection [101] with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

/-- `forbid` (violated): e, listed ru.emergency_vehicle (kind police), moves at 12 m/s in lane L2 showing a lit flashing red front warning lamp; s, a car, moves at 16 m/s in neighbouring lane L1 in the same direction, closes from 20 m behind and drives with its body abreast of e's for 3 s; no officer in the scene. -/
def forbidTrace : Trace :=
  Build.trace 9 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt (forbidSubjectX k) (forbidSubjectV k), emergencyAt (eX k) [redFlashingFront] ]
      lanes
      [ ]

/-- `permit` (compliant): The same approach, but s slows to 12 m/s and stays wholly behind e. -/
def permitTrace : Trace :=
  Build.trace 9 0 (Units.seconds 1) fun k t =>
    let x := if k ≤ 2 then m (16 * (k : Int)) else m (32 + 12 * ((k : Int) - 2))
    let v := if k < 2 then Units.metresPerSecond 16 else Units.metresPerSecond 12
    Build.scene t (some 1)
      [ subjectAt x v, emergencyAt (eX k) [redFlashingFront] ]
      lanes
      [ ]

/-- `idle` (not_applicable): e, an emergency vehicle, moves in L2 with no warning lamp lit while s drives abreast of it. -/
def idleTrace : Trace :=
  Build.trace 9 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt (forbidSubjectX k) (forbidSubjectV k), emergencyAt (eX k) [] ]
      lanes
      [ ]

/-- `blind` (unknown): As forbid, but e's warning lamps are not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As forbid, but a police officer directing traffic with indication proceed governs the lane s occupies. -/
def branch_1Trace : Trace :=
  Build.trace 9 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt (forbidSubjectX k) (forbidSubjectV k), emergencyAt (eX k) [redFlashingFront] ]
      lanes
      [ officer ]

/-- `branch_2` (violated): e, an official vehicle of kind regulatory_agency with a lit flashing red front lamp, moves in L2; s comes up from wholly behind it and draws wholly ahead of it between two observations. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectAt (m (24 * (k : Int))) (Units.metresPerSecond 24), regulatorAt (m (6 + 12 * (k : Int))) ]
      lanes
      [ ]

/-- `branch_3` (violated): e (police, lamp lit) at 12 m/s starts 18 m ahead; s at 16 m/s comes
    abreast at t = 4 s (the last observation at which the centres still approach) and then holds
    12 m/s 2 m ahead of e's rear, abreast, to t = 14 s; s's speed is unobserved from t = 4 s to
    t = 12 s and observed at t = 13 s and 14 s, beyond the horizon after the approach, where only
    the bodies having stayed abreast since it keep the duty engaged. -/
def branch_3SubjectX (k : Nat) : Q := if k ≤ 5 then m (16 * (k : Int)) else m (80 + 12 * ((k : Int) - 5))
def branch_3Trace : Trace :=
  Build.trace 15 0 (Units.seconds 1) fun k t =>
    let u := subjectAt (branch_3SubjectX k) (forbidSubjectV k)
    let s := if 4 ≤ k ∧ k ≤ 12 then Build.withKin u fun g => { g with speed := none } else u
    Build.scene t (some 1)
      [ s, emergencyAt (m (18 + 12 * (k : Int))) [redFlashingFront] ]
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
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_267_2d
