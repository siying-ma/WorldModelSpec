/-
  Witnesses for NRS_484B_250_4_o2.

  Geometry (every figure the witness's own): the intersection x (region 10) is the square
  [-10, 10] × [-10, 10] m. The subject's approach lane cS (11) runs north along x ∈ [0, 5],
  y ∈ [-60, -10] and enters x; the cross-street approach lane cW (12) runs east along
  x ∈ [-60, -10], y ∈ [-5, 0] and enters x. One traffic signal head (20) governs both lanes.

  Five observations one second apart (t = 0 … 4 s). The subject s (track 1, a motor vehicle,
  half-extent 2 × 1 × 1 m) heads north at x = 2.5 m: y = -25 (6 m/s), -18 (5 m/s), -13 (at rest),
  -13 (at rest), -11 (2 m/s). Its body reaches y = -9 at t = 4 s, so it enters x then from cS
  (its rear still on cS); its last halt began at t = 2 s.

  The other vehicle v (track 2, a motor vehicle, same extent) differs per witness:
  - forbid: at rest on cW at (-13, -2.5) from t = 0, 1 m from x (stop-point tolerance 5 m);
    its halt (4 s old at the entry) began before s's (2 s old).
  - blind / branch_1: crossing x eastward at y = -7, 2 m/s, at (-1.5, -7) at the entry; the
    centres meet at t + 2 s (horizon 3 s), distance 0 < 2.5 m.
  - branch_2: arrives on cW and halts at (-13, -2.5) only at t = 3 s, after s halted.
  - branch_3: within x ahead of s at (2.5, 6), heading north at 5 m/s: moving away, no approach.
  - branch_4: within x at (0, -2) heading east at 2 m/s: closest approach at 2.875 s, ≈ 4.6 m.
  - branch_5: at rest on cW from t = 0 at (-33, -2.5), 21 m from x.
  - branch_6: as in forbid, with the dark head recorded as governing x itself.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_4_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
def body : Q × Q × Q := (m 2, m 1, m 1)

-- Binders ↦ tracks: s ↦ 1

def xId : RegionId := 10
def cSId : RegionId := 11
def cWId : RegionId := 12
def headId : DeviceId := 20

def structures : List Structure :=
  [ Build.rect xId .intersection (m (-10)) (m (-10)) (m 10) (m 10)
  , Build.lane cSId [(m 0, m (-60)), (m 5, m (-60)), (m 5, m (-10)), (m 0, m (-10))] Build.north
      (enters := some xId)
  , Build.lane cWId [(m (-60), m (-5)), (m (-10), m (-5)), (m (-10), m 0), (m (-60), m 0)] Build.east
      (enters := some xId) ]

/-- The signal head, installed and uncovered but dark (inoperative). -/
def darkHead : Device :=
  { Build.signal headId [cSId, cWId] [.dark] with uncovered := some true, inoperative := some true }

/-- The signal head operating normally: red until the entry, green at it. -/
def liveHead (k : Nat) : Device :=
  { Build.signal headId [cSId, cWId] (if k < 4 then [.circularRed] else [.circularGreen]) with
      uncovered := some true, inoperative := some false }

def sY : Nat → Q
  | 0 => m (-25) | 1 => m (-18) | 2 => m (-13) | 3 => m (-13) | _ => m (-11)
def sSpeed : Nat → Q
  | 0 => mps 6 | 1 => mps 5 | 2 => mps 0 | 3 => mps 0 | _ => mps 2

/-- The subject: halts on cS short of x, then enters x at t = 4 s. -/
def subj (k : Nat) : RoadUser := Build.user 1 [.motorVehicle] (cm 250, sY k) Build.north (sSpeed k) body

def sceneWith (k : Nat) (t : Timestamp) (others : List RoadUser) (devs : List Device) : Scene :=
  Build.scene t (some 1) (subj k :: others) structures devs

/-- v at rest at the cross-street entrance throughout. -/
def vWaiting : RoadUser := Build.user 2 [.motorVehicle] (m (-13), cm (-250)) Build.east (mps 0) body

/-- v crossing x eastward at y = -7 on a path that meets s's. -/
def vCrossing (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm (-150 - 200 * (4 - (k : Int))), m (-7)) Build.east (mps 2) body

/-- `forbid` (violated): At a dark-signal intersection x, v comes to rest at the cross-street entrance; s then comes to rest at its own stop line and enters x while v still waits there. -/
def forbidTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => sceneWith k t [vWaiting] [darkHead]

/-- `permit` (compliant): At the dark-signal intersection s comes to rest at its stop line and enters x; no other road user is in the scene. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => sceneWith k t [] [darkHead]

/-- `idle` (not_applicable): The signal of x operates normally (not inoperative); s halts at red and enters on green. -/
def idleTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => sceneWith k t [] [liveHead k]

/-- `blind` (unknown): s halts and enters x while v is within x on a conflicting path; whether the governing head is inoperative is not observed. -/
def blindTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => sceneWith k t [vCrossing k] [darkHead]

/-- `branch_1` (violated): at the dark-signal intersection s enters while v, within x, crosses its
    path to a serious conflict (the blind scene with the head observed). -/
def branch1Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => sceneWith k t [vCrossing k] [darkHead]

def vLateX : Nat → Q
  | 0 => m (-19) | 1 => m (-16) | 2 => m (-14) | _ => m (-13)
def vLateSpeed : Nat → Q
  | 0 => mps 3 | 1 => mps 3 | 2 => mps 1 | _ => mps 0

/-- `branch_2` (compliant): v arrives on cW and halts there only after s halted; s goes first. -/
def branch2Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    sceneWith k t [Build.user 2 [.motorVehicle] (vLateX k, cm (-250)) Build.east (vLateSpeed k) body] [darkHead]

/-- `branch_3` (compliant): v is within x ahead of s, moving north away from it faster than s. -/
def branch3Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    sceneWith k t [Build.user 2 [.motorVehicle] (cm 250, m (6 - 5 * (4 - (k : Int)))) Build.north (mps 5) body]
      [darkHead]

/-- `branch_4` (compliant): v is within x crossing east ahead of s; the centres approach within the
    horizon but not below the clearance. -/
def branch4Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    sceneWith k t [Build.user 2 [.motorVehicle] (m (0 - 2 * (4 - (k : Int))), m (-2)) Build.east (mps 2) body]
      [darkHead]

/-- `branch_5` (compliant): v has been at rest on cW from the start, but far back from x. -/
def branch5Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    sceneWith k t [Build.user 2 [.motorVehicle] (m (-33), cm (-250)) Build.east (mps 0) body] [darkHead]

/-- The dark head recorded as governing the intersection itself, not its approach lanes. -/
def darkHeadOnX : Device :=
  { Build.signal headId [xId] [.dark] with uncovered := some true, inoperative := some true }

/-- `branch_6` (violated): the forbid scene with the dark head governing x itself. -/
def branch6Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => sceneWith k t [vWaiting] [darkHeadOnX]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_250_4_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 4000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.inoperative"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_3" branch3Trace .compliant
  , witness "branch_4" branch4Trace .compliant
  , witness "branch_5" branch5Trace .compliant
  , witness "branch_6" branch6Trace .violated ]

end TrafficSpecWitness.NRS_484B_250_4_o2
