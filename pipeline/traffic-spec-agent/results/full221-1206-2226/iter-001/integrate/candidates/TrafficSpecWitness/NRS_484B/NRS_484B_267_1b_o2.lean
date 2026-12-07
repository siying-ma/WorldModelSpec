/-
  Witnesses for NRS_484B_267_1b_o2.

  Geometry (the witness's own figures; none appears in the rule). A straight eastbound highway
  (region 100, y ∈ [-4, 8] m) with a right lane 101 (y ∈ [0, 3.5]), a left lane 102
  (y ∈ [3.5, 7]) and a paved shoulder 103 (y ∈ [-3.5, 0]) on the right, the lanes and the shoulder
  on the highway. A regulatory sign 200 of code shoulder_use_permitted governs the shoulder.
  Four observations, one second apart (t = 0, 1, 2, 3 s).

  s (track 1, a motor vehicle, half-extent 2.5 × 1 m): in the right lane at x = 0 then 5 m (y = 1.75,
  5 m/s), then at rest on the shoulder at (8, -1.5) from t = 2 s.
  e (track 2, a police car of the emergency vehicle class, red flashing front lamp lit): in the right
  lane at y = 1.75, 15 m/s east, at x = -60, -45, -30, -15 m. Its closest approach to s, under
  constant velocities, is at 6 s / 5 s (distance 0) while s drives, and at 2.5 s / 1.5 s at a centre
  distance of 3.25 m once s stands on the shoulder: within the reading's 8 s and 5 m (immediate),
  and beyond its 2.5 m conflict clearance (no conflict with other traffic).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_1b_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_1b_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def car : Q × Q × Q := (cm 250, m 1, cm 80)

/-- The carriageway: highway 100, right lane 101, left lane 102, shoulder 103. -/
def structures (paved : Bool := true) (onWay : Bool := true) : List Structure :=
  [ Build.rect 100 .highway (m (-300)) (m (-4)) (m 400) (m 8)
  , { Build.rect 101 .lane (m (-300)) (m 0) (m 400) (cm 350) with ways := some [100] }
  , { Build.rect 102 .lane (m (-300)) (cm 350) (m 400) (m 7) with ways := some [100] }
  , { Build.rect 103 .shoulder (m (-300)) (cm (-350)) (m 400) (m 0) with
        paved := some paved, ways := some (if onWay then [100] else []) } ]

/-- The shoulder-use sign governing the shoulder. -/
def shoulderSign : Device :=
  { Build.sign 200 .regulatorySign [103] with code := some .shoulderUsePermitted, conditions := some {} }

def redFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }

/-- The subject at a position and speed. -/
def sUser (p : Vec) (v : Q) : RoadUser :=
  { Build.user 1 [.motorVehicle] p Build.east v car with sig := { warningLamps := some [] } }

/-- The police car at x, red flashing front lamp lit or not. -/
def police (x : Q) (lit : Bool := true) : RoadUser :=
  { Build.user 2 [.emergencyVehicle] (x, cm 175) Build.east (Units.metresPerSecond 15) car with
      emergencyKind := some .police
      sig := { warningLamps := some (if lit then [redFront] else []), siren := some lit } }

/-- An official vehicle of a regulatory agency at x, red flashing front lamp lit. -/
def officialCar (x : Q) : RoadUser :=
  { Build.user 2 [.motorVehicle, .officialVehicle] (x, cm 175) Build.east (Units.metresPerSecond 15) car with
      officialKind := some .regulatoryAgency
      sig := { warningLamps := some [redFront] } }

/-- s drives in the right lane, then halts on the shoulder from k = 2. -/
def sToShoulder (k : Nat) : RoadUser :=
  match k with
  | 0 => sUser (m 0, cm 175) (Units.metresPerSecond 5)
  | 1 => sUser (m 5, cm 175) (Units.metresPerSecond 5)
  | _ => sUser (m 8, cm (-150)) Q.zero

/-- s drives in the right lane, then halts in it at the roadway edge from k = 2. -/
def sInLane (k : Nat) : RoadUser :=
  match k with
  | 0 => sUser (m 0, cm 175) (Units.metresPerSecond 5)
  | 1 => sUser (m 5, cm 175) (Units.metresPerSecond 5)
  | _ => sUser (m 8, cm 120) Q.zero

/-- The emergency vehicle's x position at observation k. -/
def eX (k : Nat) : Q := m (-60 + 15 * (k : Int))

def mkTrace (s : Nat → RoadUser) (e : Nat → RoadUser) (devices : List Device)
    (extra : Nat → List RoadUser := fun _ => []) (structs : List Structure := structures) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) ([s k, e k] ++ extra k) structs devices

/-- `forbid` (violated): A police car of the authorized emergency vehicle class, red flashing front lamp lit, approaches s from behind; s, driving in the right lane, moves onto the paved shoulder that a shoulder_use_permitted sign governs and halts there; no other road user conflicts with it and no device or officer directs a halt. -/
def forbidTrace : Trace :=
  mkTrace sToShoulder (fun k => police (eX k)) [shoulderSign]

/-- `permit` (compliant): Same, but s halts in the right lane at the roadway edge, not on the signed shoulder. -/
def permitTrace : Trace :=
  mkTrace sInLane (fun k => police (eX k)) [shoulderSign]

/-- `idle` (not_applicable): No emergency vehicle shows a lit warning lamp. -/
def idleTrace : Trace :=
  mkTrace sToShoulder (fun k => police (eX k) false) [shoulderSign]

/-- `blind` (unknown): As forbid, but which regions the shoulder-use sign governs is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): As forbid, but the shoulder carries no shoulder_use_permitted sign. -/
def branch_1Trace : Trace :=
  mkTrace sToShoulder (fun k => police (eX k)) []

/-- `branch_2` (compliant): As forbid, but s was already halted on the signed shoulder before the
    emergency vehicle's approach began (at t = 0 the police car, 208 m behind, reaches s only after
    the 8 s horizon). -/
def branch_2Trace : Trace :=
  mkTrace (fun _ => sUser (m 8, cm (-150)) Q.zero)
    (fun k => police (match k with | 0 => m (-200) | 1 => m (-100) | 2 => m (-85) | _ => m (-70)))
    [shoulderSign]

/-- A police officer governing the right lane and the shoulder, with an indication. -/
def officer (i : HumanIndication) : Device :=
  { Build.device 203 .humanDirection [101, 103] with
      humanRole := some .policeOfficer, humanIndication := some i }

/-- `branch_3` (not_applicable): As forbid, but a police officer governing the lane and the shoulder
    signals s to proceed: otherwise directed by a law enforcement officer. -/
def branch_3Trace : Trace :=
  mkTrace sToShoulder (fun k => police (eX k)) [shoulderSign, officer .proceed]

/-- `branch_4` (compliant): As forbid, but a police officer governing the shoulder directs s to stop. -/
def branch_4Trace : Trace :=
  mkTrace sToShoulder (fun k => police (eX k)) [shoulderSign, officer .stop]

/-- `branch_5` (compliant): As forbid, but a stop sign governs the shoulder. -/
def branch_5Trace : Trace :=
  mkTrace sToShoulder (fun k => police (eX k)) [shoulderSign, Build.sign 201 .stopSign [103]]

/-- `branch_6` (compliant): As forbid, but a signal head showing circular red governs the shoulder. -/
def branch_6Trace : Trace :=
  mkTrace sToShoulder (fun k => police (eX k)) [shoulderSign, Build.signal 202 [103] [.circularRed]]

/-- `branch_7` (compliant): As forbid, but another car on the shoulder closes on s from behind
    (5 m/s, 6 m behind at the halt): a conflict with other traffic. -/
def branch_7Trace : Trace :=
  mkTrace sToShoulder (fun k => police (eX k)) [shoulderSign]
    (fun k => [{ Build.user 3 [.motorVehicle] (m (-8 + 5 * (k : Int)), cm (-150)) Build.east
                   (Units.metresPerSecond 5) car with sig := { warningLamps := some [] } }])

/-- `branch_8` (compliant): As forbid, but the shoulder is unpaved. -/
def branch_8Trace : Trace :=
  mkTrace sToShoulder (fun k => police (eX k)) [shoulderSign] (structs := structures (paved := false))

/-- `branch_9` (compliant): As forbid, but the shoulder lies on no highway. -/
def branch_9Trace : Trace :=
  mkTrace sToShoulder (fun k => police (eX k)) [shoulderSign] (structs := structures (onWay := false))

/-- `branch_10` (violated): As forbid, but the approaching vehicle is an official vehicle of a
    regulatory agency, red flashing front lamp lit. -/
def branch_10Trace : Trace :=
  mkTrace sToShoulder (fun k => officialCar (eX k)) [shoulderSign]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_1b_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 3000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .violated ]

end TrafficSpecWitness.NRS_484B_267_1b_o2
