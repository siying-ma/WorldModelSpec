/-
  Witnesses for NRS_484B_267_2d.

  Carriageway: two eastbound lanes, L1 (region 101, y from 1.75 m to 5.25 m, the left lane) and
  L2 (region 102, y from -1.75 m to 1.75 m), x from -100 m to 400 m. s (track 1) is a car centred
  on y = 3.5 m in L1; e (track 2) is centred on y = 0 in L2. Both bodies are 5 m long, 2 m wide
  (half-extents 2.5 m, 1 m, 0.75 m), so the bodies overlap along s's heading where the centres are
  less than 5 m apart along x. Observations every second from t = 0.

  forbid: e at x = 12k (12 m/s), s at x = -20 + 16k (16 m/s), k = 0..6. At k = 0 the centres
  approach within 5 s to 3.5 m (horizon 8 s, clearance 5 m); s is abreast of e at k = 4, 5, 6
  (centre offsets -4, 0, 4 m) and never wholly ahead of it.
  permit: s closes at 16 m/s for one second (x = -20, -4), then runs at 12 m/s 16 m behind e.
  idle: as forbid, e's warning lamps observed and none lit.
  blind: as forbid, the warning lamps masked.
  branch_1: as forbid, a police officer (indication proceed) governs L1.
  branch_2: e an official vehicle of kind regulatory_agency at x = 10k (10 m/s); s at x = -22 + 25k
  (25 m/s): wholly behind at k = 0, 1 (offsets -22, -7 m), wholly ahead at k = 2 (offset 8 m), never
  abreast at an observation.
  branch_3: s closes at 16 m/s until abreast at k = 4 (approach at k = 4: 1 s to 3.5 m), then runs
  abreast at 12 m/s (centres level) up to k = 15; judged at k = 13..15, more than the horizon after
  the last approach, so the duty continues only because the bodies stayed abreast since it.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2d
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2d

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneL1 : Structure :=
  Build.lane 101 [(m (-100), cm 175), (m 400, cm 175), (m 400, cm 525), (m (-100), cm 525)]
    Build.east none (some 102)
def laneL2 : Structure :=
  Build.lane 102 [(m (-100), cm (-175)), (m 400, cm (-175)), (m 400, cm 175), (m (-100), cm 175)]
    Build.east (some 101) none

def lanes : List Structure := [laneL1, laneL2]

def body : Q × Q × Q := (cm 250, m 1, cm 75)

def redFront : List WarningLamp := [{ colour := .red, mode := .flashing, facing := .front }]

/-- s, a car in L1 at x with speed v (m/s). -/
def sAt (x v : Int) : RoadUser :=
  { Build.user 1 [.motorVehicle] (m x, cm 350) Build.east (Units.metresPerSecond v) body with
    sig := { warningLamps := some [] } }

/-- e, an emergency vehicle (police) in L2 at x with speed v, showing the lamps given. -/
def eEmergency (x v : Int) (lamps : List WarningLamp) : RoadUser :=
  { Build.user 2 [.emergencyVehicle] (m x, Q.zero) Build.east (Units.metresPerSecond v) body with
    emergencyKind := some .police
    sig := { warningLamps := some lamps } }

/-- e, an official vehicle of a regulatory agency in L2 at x with speed v, showing the lamps given. -/
def eOfficial (x v : Int) (lamps : List WarningLamp) : RoadUser :=
  { Build.user 2 [.officialVehicle] (m x, Q.zero) Build.east (Units.metresPerSecond v) body with
    officialKind := some .regulatoryAgency
    sig := { warningLamps := some lamps } }

def officer : Device :=
  { Build.device 201 .humanDirection [101] with
    humanRole := some .policeOfficer
    humanIndication := some .proceed }

/-- The forbid geometry with e's lamps and the devices given. -/
def closingTrace (lamps : List WarningLamp) (devices : List Device) : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    let ki : Int := k
    Build.scene t (some 1)
      [ sAt (-20 + 16 * ki) 16, eEmergency (12 * ki) 12 lamps ]
      lanes
      devices

/-- `forbid` (violated): e, listed ru.emergency_vehicle (kind police), moves at 12 m/s in lane L2 showing a lit flashing red front warning lamp; s, a car, moves at 16 m/s in neighbouring lane L1 in the same direction, closes from 20 m behind and drives with its body abreast of e's for 3 s; no officer in the scene. -/
def forbidTrace : Trace := closingTrace redFront []

/-- `permit` (compliant): The same approach, but s slows to 12 m/s and stays wholly behind e. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    let ki : Int := k
    let s := if k = 0 then sAt (-20) 16 else if k = 1 then sAt (-4) 16 else sAt (-4 + 12 * (ki - 1)) 12
    Build.scene t (some 1)
      [ s, eEmergency (12 * ki) 12 redFront ]
      lanes
      []

/-- `idle` (not_applicable): e, an emergency vehicle, moves in L2 with no warning lamp lit while s drives abreast of it. -/
def idleTrace : Trace := closingTrace [] []

/-- `blind` (unknown): As forbid, but e's warning lamps are not observed. -/
def blindTrace : Trace := closingTrace redFront []

/-- `branch_1` (not_applicable): As forbid, but a police officer directing traffic with indication proceed governs the lane s occupies. -/
def branch_1Trace : Trace := closingTrace redFront [officer]

/-- `branch_2` (violated): e, an official vehicle of kind regulatory_agency with a lit flashing red front lamp, moves in L2; s comes up from wholly behind it and draws wholly ahead of it between two observations. -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let ki : Int := k
    Build.scene t (some 1)
      [ sAt (-22 + 25 * ki) 25, eOfficial (10 * ki) 10 redFront ]
      lanes
      []

/-- `branch_3` (violated): s closes on the lit emergency vehicle, comes abreast and stays abreast at
    its speed; judged more than the horizon after the last approach, the duty continues because the
    bodies have been abreast since it. -/
def branch_3Trace : Trace :=
  Build.trace 16 0 (Units.seconds 1) fun k t =>
    let ki : Int := k
    let s := if k < 5 then sAt (-20 + 16 * ki) 16 else sAt (12 * ki) 12
    Build.scene t (some 1)
      [ s, eEmergency (12 * ki) 12 redFront ]
      lanes
      []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (window : Option (Timestamp × Timestamp) := none)
    (boundary : String := "") : Scenario :=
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
  [ witness "forbid" forbidTrace .violated (window := some (0, 6000))
  , witness "permit" permitTrace .compliant (window := some (0, 5000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 6000))
  , witness "blind" blindTrace (.unknown []) ["sig.warning_lamp"] (window := some (0, 6000))
  , witness "branch_1" branch_1Trace .notApplicable (window := some (0, 6000))
  , witness "branch_2" branch_2Trace .violated (window := some (0, 3000))
  , witness "branch_3" branch_3Trace .violated (window := some (13000, 15000)) ]

end TrafficSpecWitness.NRS_484B_267_2d
