/-
  Witnesses for NRS_484B_267_1c.

  Geometry (every figure the witness's own; none appears in the rule):
  - A one-way carriageway heading east: four lanes 3.5 m wide, x from -400 m to 200 m;
    lane 10 (rightmost) y ∈ [-1.75, 1.75], lane 11 y ∈ [1.75, 5.25], lane 12 y ∈ [5.25, 8.75],
    lane 13 y ∈ [8.75, 12.25].
  - s (track 1), a motor vehicle at the right-hand edge, centre (0, 0), heading east; at rest at
    every observation up to t = 7 s; from t = 8 s it moves at the witness's speed (0 for the halt,
    0.5 m/s creep, 5 m/s forbid, 10 m/s drive).
  - e (track 2), a police emergency vehicle (or, in branch_1, an official vehicle of a regulatory
    agency) in lane 11 (y = 3.5 m), heading east from behind and decelerating at 2.5 m/s²:
    x = -270 + 40 t - 1.25 t² m, speed 40 - 2.5 t m/s. Its time to closest approach to s stays
    between about 0.6 s and 6.75 s at every observation t = 0 … 9 s (horizon 8 s), whatever s
    does, and the closest-approach distance is the lateral 3.5 m (clearance 5 m): the immediate
    approach holds from t = 0, so it has held for p.pull_over_time (8 s) at t = 8 s and 9 s.
  - Observations every 1 s from t = 0 to 9 s; the witnesses speak about t = 8 s and 9 s.
  - The approach never rises inside the trace (it holds from the first observation), so
    NRS_484B_267_1b_o1 is not engaged in these witnesses.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1; the emergency vehicle e is track 2.

def redFlashingFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }

def lanes : List Structure :=
  [ Build.lane 10 [(m (-400), cm (-175)), (m 200, cm (-175)), (m 200, cm 175), (m (-400), cm 175)]
      Build.east (some 11) none
  , Build.lane 11 [(m (-400), cm 175), (m 200, cm 175), (m 200, cm 525), (m (-400), cm 525)]
      Build.east (some 12) (some 10)
  , Build.lane 12 [(m (-400), cm 525), (m 200, cm 525), (m 200, cm 875), (m (-400), cm 875)]
      Build.east (some 13) (some 11)
  , Build.lane 13 [(m (-400), cm 875), (m 200, cm 875), (m 200, cm 1225), (m (-400), cm 1225)]
      Build.east none (some 12) ]

def ext : Q × Q × Q := (m 2, m 1, cm 75)

/-- s: at rest until t = 7 s, then at `v` from t = 8 s. -/
def subjectAt (k : Nat) (v : Q) : RoadUser :=
  let started := k ≥ 8
  let x : Q := if started then Q.mul v (Q.ofInt ((k : Int) - 8)) else Q.zero
  Build.user 1 [.motorVehicle] (x, Q.zero) Build.east (if started then v else Q.zero) ext

/-- e at observation k, decelerating from behind in the lane centred at `y`. -/
def emergencyAt (k : Nat) (y : Q) (lamps : Option (List WarningLamp)) (official : Bool) : RoadUser :=
  let kk : Int := k
  let x : Q := cm (-27000 + 4000 * kk - 125 * kk * kk)
  let v : Q := Units.micrometresPerSecond (40000000 - 2500000 * kk)
  let base := Build.user 2 (if official then [.officialVehicle, .motorVehicle] else [.emergencyVehicle, .motorVehicle])
    (x, y) Build.east v ext
  let typed : RoadUser :=
    if official then { base with officialKind := some .regulatoryAgency }
    else { base with emergencyKind := some .police }
  Build.withSignals typed fun sg => { sg with warningLamps := lamps }

/-- The scene family: s's speed after t = 8 s, e's lamps, class and lane, the devices. -/
def gen (v : Q) (lamps : Option (List WarningLamp)) (official : Bool := false) (y : Q := cm 350)
    (devs : List Device := []) : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ subjectAt k v, emergencyAt k y lamps official ] lanes devs

def lit : Option (List WarningLamp) := some [redFlashingFront]
def dark : Option (List WarningLamp) := some []

def halt : Q := Q.zero
def creep : Q := Units.micrometresPerSecond 500000   -- 0.5 m/s, five times the tolerance
def roll : Q := Units.metresPerSecond 5
def drive : Q := Units.metresPerSecond 10

/-- `forbid` (violated): e approaches with a red flashing front lamp; s keeps rolling at 5 m/s from t = 8 s. -/
def forbidTrace : Trace := gen roll lit

/-- `permit` (compliant): s at rest at the right-hand edge at every observation while e approaches. -/
def permitTrace : Trace := gen halt lit

/-- `idle` (not_applicable): e shows no lit warning lamp (observed: none lit). -/
def idleTrace : Trace := gen roll dark

/-- `blind` (unknown): as forbid; e's warning lamps unobserved (masked in the manifest). -/
def blindTrace : Trace := gen roll lit

/-- `stop_until_passed_halt` (compliant): s at rest throughout. -/
def stop_until_passed_haltTrace : Trace := gen halt lit

/-- `stop_until_passed_drive` (violated): s moves along the edge at 10 m/s from t = 8 s. -/
def stop_until_passed_driveTrace : Trace := gen drive lit

/-- `stop_until_passed_creep` (violated): s creeps along the edge at 0.5 m/s from t = 8 s. -/
def stop_until_passed_creepTrace : Trace := gen creep lit

/-- `purpose_device_instruction_on` (violated): e's lamp lit; s creeps at 0.5 m/s from t = 8 s. -/
def purpose_device_instruction_onTrace : Trace := gen creep lit

/-- `purpose_device_instruction_off` (not_applicable): same motion; e shows no lit warning lamp. -/
def purpose_device_instruction_offTrace : Trace := gen creep dark

/-- `branch_1` (violated): e is an official vehicle of a regulatory agency with the red flashing
    front lamp; s creeps from t = 8 s. -/
def branch_1Trace : Trace := gen creep lit (official := true)

/-- The police officer directing traffic in lane 10, which s occupies. -/
def officer : Device :=
  { Build.device 20 .humanDirection [10] with humanRole := some .policeOfficer, humanIndication := some .proceed }

/-- `branch_2` (not_applicable): as drive, but a police officer's direction governs lane 10, which
    s occupies: the exception lifts the duty. -/
def branch_2Trace : Trace := gen drive lit (devs := [officer])

/-- `branch_3` (not_applicable): as creep, but e runs in lane 13 (y = 10.5 m): the centres approach
    no closer than 10.5 m, not below the clearance. -/
def branch_3Trace : Trace := gen creep lit (y := cm 1050)

/-- `branch_4` (not_applicable): e (lamp lit, lane 11) is ahead of s and drawing away at 25 m/s:
    the centres do not approach each other; s creeps from t = 8 s. -/
def branch_4Trace : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    let kk : Int := k
    let e0 := Build.user 2 [.emergencyVehicle, .motorVehicle] (m (20 + 25 * kk), cm 350) Build.east
      (Units.metresPerSecond 25) ext
    let e := Build.withSignals { e0 with emergencyKind := some .police } fun sg => { sg with warningLamps := lit }
    Build.scene t (some 1) [ subjectAt k creep, e ] lanes []

def window : Option (Timestamp × Timestamp) := some (8000, 9000)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_1c"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["sig.warning_lamp"]
  , witness "stop_until_passed_halt" stop_until_passed_haltTrace .compliant
  , witness "stop_until_passed_drive" stop_until_passed_driveTrace .violated
  , witness "stop_until_passed_creep" stop_until_passed_creepTrace .violated
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_267_1c
