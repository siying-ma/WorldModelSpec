/-
  Witnesses for NRS_484B_403_2.

  Geometry (metres, +x east, +y north), the same map in every scene:
    highway 100: the rectangle (-100,-20)–(300,20);
    lane 1 (A) eastbound (0,0)–(100,4), lane 2 (B) westbound (0,4)–(100,8),
    lane 3 (C) eastbound (100,0)–(200,4), lane 4 (D) westbound (100,4)–(200,8),
    lane 5 (E) eastbound (0,-10)–(200,-6), a lane s never enters.
  The sign 10 is a regulatory sign of code no_u_turn whose legend states no restriction
  (`conditions := some {}`); which lanes it governs is the witness's.
  s is track 1, a motor vehicle, half-extent 2 m × 1 m × 1 m. Observations every second.

  The U-turn (`uTurnPose x0 k0`): s drives east along y = 2 at 2 m/s, and from instant k0 turns left
  at 18 deg/s for ten observations at 0.8 m/s (a 180-degree change, the heading rotating 18 degrees
  per observation and the position integrated along it), sweeping from lane A (or C) into lane B
  (or D) around x0 .. x0+2.1, then drives on west along y ≈ 7.05. The heading change over the 20 s
  window first reaches 144 degrees (beyond the 135-degree band entry) at k0+7: the recognition, at
  which s's footprint lies wholly north of y = 4.8, in the westbound lane; at k0 .. k0+3 it overlaps
  the eastbound lane.
  The straight drive (`straightPose`): s drives east along y = 2 at 2 m/s from x = 20 with a
  lane-keeping correction (3 deg/s left for two seconds, then right for two), a 6-degree change at
  most: no U-turn, but the yaw rate exceeds the 1 deg/s resolution in the governed lane.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_403_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_403_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A pose of s: position, heading, speed, yaw rate (deg/s). -/
abbrev Pose := Q × Q × Vec × Q × Int

def um (n : Int) : Q := Units.micrometres n
def unitVec (c s : Int) : Vec := (Units.ratio c 1000000, Units.ratio s 1000000)

/-- The turn, observation j = 0 … 9 of it: heading 18·(j+1) degrees (cos, sin × 10⁶), and the
    offset from the turn's start (µm) after 0.8 m travelled along each heading in turn. -/
def turnCos : List Int := [951057, 809017, 587785, 309017, 0, -309017, -587785, -809017, -951057, -1000000]
def turnSin : List Int := [309017, 587785, 809017, 951057, 1000000, 951057, 809017, 587785, 309017, 0]
def turnDx : List Int := [760846, 1408060, 1878288, 2125502, 2125502, 1878288, 1408060, 760846, 0, -800000]
def turnDy : List Int := [247214, 717442, 1364656, 2125502, 2925502, 3686348, 4333562, 4803790, 5051004, 5051004]

/-- The U-turn starting at instant k0 from (x0, 2) (m), the position at k0 - 1. -/
def uTurnPose (x0 : Int) (k0 : Nat) (k : Nat) : Pose :=
  if k < k0 then (m (x0 - 2 * ((k0 - 1 - k : Nat) : Int)), m 2, Build.east, m 2, 0)
  else
    let j := k - k0
    if j < 10 then
      (Q.add (m x0) (um (turnDx.getD j 0)), Q.add (m 2) (um (turnDy.getD j 0)),
        unitVec (turnCos.getD j 0) (turnSin.getD j 0), cm 80, 18)
    else
      (Q.sub (m (x0 - 2 * ((j - 9 : Nat) : Int))) (cm 80), Q.add (m 2) (um 5051004),
        Build.west, m 2, 0)

/-- The straight drive through lane A with a lane-keeping correction: heading 3°, 6°, 3°, 0° at
    k = 5 … 8, 2 m travelled along it each second. -/
def straightPose (k : Nat) : Pose :=
  if k ≤ 4 then (m (20 + 2 * (k : Int)), m 2, Build.east, m 2, 0)
  else match k with
    | 5 => (um 29997260, um 2104672, unitVec 998630 52336, m 2, 3)
    | 6 => (um 31986304, um 2313728, unitVec 994522 104528, m 2, 3)
    | 7 => (um 33983564, um 2418400, unitVec 998630 52336, m 2, -3)
    | _ => (Q.add (um 33983564) (m (2 * ((k - 7 : Nat) : Int))), um 2418400, Build.east, m 2,
            if k = 8 then -3 else 0)

def car (p : Pose) : RoadUser :=
  let (x, y, h, v, w) := p
  Build.withKin (Build.user 1 [.motorVehicle] (x, y) h v (m 2, m 1, m 1))
    (fun k => { k with yawRate := some (Units.degrees w) })

def structures : List Structure :=
  [ Build.rect 100 .highway (m (-100)) (m (-20)) (m 300) (m 20)
  , Build.lane 1 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] Build.east
  , Build.lane 2 [(m 0, m 4), (m 100, m 4), (m 100, m 8), (m 0, m 8)] Build.west
  , Build.lane 3 [(m 100, m 0), (m 200, m 0), (m 200, m 4), (m 100, m 4)] Build.east
  , Build.lane 4 [(m 100, m 4), (m 200, m 4), (m 200, m 8), (m 100, m 8)] Build.west
  , Build.lane 5 [(m 0, m (-10)), (m 200, m (-10)), (m 200, m (-6)), (m 0, m (-6))] Build.east ]

/-- The no_u_turn sign, unconditional, governing the lanes listed. -/
def noUTurnSign (governs : List RegionId) : Device :=
  { Build.sign 10 .regulatorySign governs with code := some .noUTurn, conditions := some {} }

def sceneTrace (n : Nat) (pose : Nat → Pose) (devices : List Device) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [car (pose k)] structures devices

/-- `forbid` (violated): s drives in a lane governed by a no_u_turn sign without conditions and turns to the opposite direction there; no other road user is in the scene. -/
def forbidTrace : Trace := sceneTrace 25 (uTurnPose 40 5) [noUTurnSign [1, 2]]

/-- `permit` (compliant): s drives straight through the lane governed by the no_u_turn sign. -/
def permitTrace : Trace := sceneTrace 25 straightPose [noUTurnSign [1, 2]]

/-- `idle` (not_applicable): s makes a U-turn on a highway where no no_u_turn sign governs any region it occupies. -/
def idleTrace : Trace := sceneTrace 25 (uTurnPose 40 5) [noUTurnSign [5]]

/-- `blind` (unknown): s drives in the lane governed by the no_u_turn sign while its yaw rate is not observed. -/
def blindTrace : Trace := Build.masked (Build.manifest ["kin.yaw_rate"]) permitTrace

/-- `occasion_f2` (violated): s begins its U-turn in the lane the no_u_turn sign governs and completes it in a lane the sign does not govern: the sign governed its region for part of the turn only. -/
def occasion_f2Trace : Trace := sceneTrace 25 (uTurnPose 40 5) [noUTurnSign [1]]

/-- `occasion_f2_outside` (not_applicable): s passes through the lane the no_u_turn sign governs, leaves it, and only then, in a region the sign does not govern, begins and completes a U-turn. -/
def occasion_f2_outsideTrace : Trace := sceneTrace 45 (uTurnPose 150 30) [noUTurnSign [1]]

/-- `purpose_device_instruction_on` (violated): The forbid scene: s turns to the opposite direction in the lane the no_u_turn sign governs. -/
def purpose_device_instruction_onTrace : Trace := sceneTrace 25 (uTurnPose 40 5) [noUTurnSign [1, 2]]

/-- `purpose_device_instruction_off` (not_applicable): The same scenes with no no_u_turn sign: s makes the same U-turn. -/
def purpose_device_instruction_offTrace : Trace := sceneTrace 25 (uTurnPose 40 5) []

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Nat)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_403_2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, (last : Int) * 1000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 24
  , witness "permit" permitTrace .compliant 24
  , witness "idle" idleTrace .notApplicable 24
  , witness "blind" blindTrace (.unknown []) 24 ["kin.yaw_rate"]
  , witness "occasion_f2" occasion_f2Trace .violated 24
  , witness "occasion_f2_outside" occasion_f2_outsideTrace .notApplicable 44
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated 24
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable 24 ]

end TrafficSpecWitness.NRS_484B_403_2
