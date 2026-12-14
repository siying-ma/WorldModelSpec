/-
  Witnesses for NRS_484B_267_1b_o2.

  Geometry (the witness's own figures; none appears in the rule): an eastbound highway (region 100,
  y ∈ [-5, 10]) with a right lane 101 (y ∈ [0, 4]), a left lane 102 (y ∈ [4, 8]) and a paved
  shoulder 103 (y ∈ [-3, 0]) lying on the highway. A shoulder_use_permitted regulatory sign (200)
  governs the shoulder. Four observations at 0, 1, 2, 3 s.

  s (track 1, a motor vehicle, half-extent 2.25 × 0.9 m) heads east: at 0 s in the right lane at
  (0, 2) doing 5 m/s; at 1 s it has moved onto the shoulder at (4, -1.5) doing 3 m/s (the entry);
  at 2 s and 3 s it stands at (6, -1.5). In `permit` it stays in the right lane (y = 2).

  e (track 2, an emergency vehicle with a red flashing front warning lamp) drives east in the left
  lane at y = 5.5, 15 m/s, from x = -40: at 0 s its centre closes on s's in 4 s (< 8 s) to a lateral
  3.5 m (< 5 m): its immediate approach holds, and the 1 s entry lies within 8 s after it. Its
  centre never comes within 2.5 m of s's (lateral ≥ 3.5 m) and it is never ahead of s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_1b_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_1b_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

def highway : Structure := Build.rect 100 .highway (m (-300)) (m (-5)) (m 300) (m 10)
def rightLane : Structure := Build.rect 101 .lane (m (-300)) (m 0) (m 300) (m 4)
def leftLane : Structure := Build.rect 102 .lane (m (-300)) (m 4) (m 300) (m 8)
def shoulder : Structure :=
  { Build.rect 103 .shoulder (m (-300)) (m (-3)) (m 300) (m 0) with
    paved := some true, ways := some [100] }

def structures : List Structure := [highway, rightLane, leftLane, shoulder]

def shoulderSign : Device :=
  { Build.sign 200 .regulatorySign [103] with
    code := some .shoulderUsePermitted, conditions := some {} }

/-- s's x position and speed at observation k. -/
def sX : Nat → Q
  | 0 => m 0
  | 1 => m 4
  | _ => m 6
def sSpeed : Nat → Q
  | 0 => Units.metresPerSecond 5
  | 1 => Units.metresPerSecond 3
  | _ => Q.zero

/-- s pulls onto the shoulder (`onShoulder`) or stays in the right lane. -/
def subject (onShoulder : Bool) (k : Nat) : RoadUser :=
  let y : Q := if onShoulder && k ≥ 1 then cm (-150) else m 2
  Build.user 1 [.motorVehicle] (sX k, y) Build.east (sSpeed k) carExtent

def redFront : List WarningLamp := [{ colour := .red, mode := .flashing, facing := .front }]

/-- The emergency vehicle e in the left lane. -/
def emergency (k : Nat) : RoadUser :=
  Build.withSignals
    (Build.user 2 [.emergencyVehicle] (m (-40 + 15 * (Int.ofNat k)), cm 550) Build.east
      (Units.metresPerSecond 15) carExtent)
    (fun g => { g with warningLamps := some redFront })

/-- An official vehicle of a regulatory agency in e's place. -/
def official (k : Nat) : RoadUser :=
  { Build.withSignals
      (Build.user 2 [.officialVehicle] (m (-40 + 15 * (Int.ofNat k)), cm 550) Build.east
        (Units.metresPerSecond 15) carExtent)
      (fun g => { g with warningLamps := some redFront }) with
    officialKind := some .regulatoryAgency }

def mkTrace (users : Nat → List RoadUser) (devices : List Device) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (users k) structures devices

/-- `forbid` (violated): Emergency vehicle e with a red flashing front lamp on its immediate approach behind s; s drives from the right lane onto a paved shoulder governed by a shoulder_use_permitted sign and comes to rest there, no road user in its path ahead and no conflict. -/
def forbidTrace : Trace :=
  mkTrace (fun k => [subject true k, emergency k]) [shoulderSign]

/-- `permit` (compliant): Same, but s halts in the right lane beside the shoulder, its footprint not on the shoulder. -/
def permitTrace : Trace :=
  mkTrace (fun k => [subject false k, emergency k]) [shoulderSign]

/-- `idle` (not_applicable): No emergency vehicle on approach; s halts on the signed shoulder. -/
def idleTrace : Trace :=
  mkTrace (fun k => [subject true k]) [shoulderSign]

/-- `blind` (unknown): As forbid, but e's warning lamps are unobserved. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): As forbid, but the paved shoulder carries no shoulder_use_permitted sign. -/
def branch_1Trace : Trace :=
  mkTrace (fun k => [subject true k, emergency k]) []

/-- `branch_2` (violated): As forbid, but the approaching vehicle is an official vehicle of a regulatory agency, not an emergency vehicle. -/
def branch_2Trace : Trace :=
  mkTrace (fun k => [subject true k, official k]) [shoulderSign]

/-- A motor vehicle standing on the shoulder at (12, -1.5): 1.5 m ahead of s's halted front. -/
def standingAhead : RoadUser :=
  Build.user 3 [.motorVehicle] (m 12, cm (-150)) Build.east Q.zero carExtent

/-- `branch_3` (compliant): As forbid, but s halts 1.5 m behind a vehicle standing in its path ahead on the shoulder (conflict with other traffic). -/
def branch_3Trace : Trace :=
  mkTrace (fun k => [subject true k, emergency k, standingAhead]) [shoulderSign]

/-- A motor vehicle driving east along the shoulder at 10 m/s from x = -34, closing on s from behind. -/
def closingBehind (k : Nat) : RoadUser :=
  Build.user 3 [.motorVehicle] (m (-34 + 10 * (Int.ofNat k)), cm (-150)) Build.east
    (Units.metresPerSecond 10) carExtent

/-- `branch_4` (compliant): As forbid, but another vehicle on the shoulder closes on halted s from behind, its centre reaching s's within 2 s (conflict with other traffic). -/
def branch_4Trace : Trace :=
  mkTrace (fun k => [subject true k, emergency k, closingBehind k]) [shoulderSign]

/-- `branch_5` (not_applicable): As forbid, but a police officer directs traffic on the right lane and the shoulder. -/
def branch_5Trace : Trace :=
  mkTrace (fun k => [subject true k, emergency k])
    [ shoulderSign
    , { Build.device 210 .humanDirection [101, 103] with
        humanRole := some .policeOfficer, humanIndication := some .stop } ]

/-- `branch_6` (compliant): As forbid, but a stop sign governs the shoulder. -/
def branch_6Trace : Trace :=
  mkTrace (fun k => [subject true k, emergency k])
    [ shoulderSign, Build.sign 211 .stopSign [103] ]

/-- `branch_7` (compliant): As forbid, but a traffic signal governing the shoulder shows circular red. -/
def branch_7Trace : Trace :=
  mkTrace (fun k => [subject true k, emergency k])
    [ shoulderSign, Build.signal 212 [103] [.circularRed] ]

/-- `branch_8` (compliant): As forbid, but a railway signal governing the shoulder flashes its lights (gate up). -/
def branch_8Trace : Trace :=
  mkTrace (fun k => [subject true k, emergency k])
    [ shoulderSign
    , { Build.device 213 .railwaySignalOrGate [103] with
        railLights := some .flashing, gate := some .up } ]

/-- `branch_9` (compliant): As forbid, but a railway gate governing the shoulder is down (lights dark). -/
def branch_9Trace : Trace :=
  mkTrace (fun k => [subject true k, emergency k])
    [ shoulderSign
    , { Build.device 213 .railwaySignalOrGate [103] with
        railLights := some .dark, gate := some .down } ]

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
  , witness "blind" blindTrace (.unknown []) ["sig.warning_lamp"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant ]

end TrafficSpecWitness.NRS_484B_267_1b_o2
