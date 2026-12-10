/-
  Witnesses for NRS_484B_403_2.

  Geometry (every figure the witness's own; none appears in the rule). One vehicle, track 1, half
  extent 2 m × 1 m × 0.75 m, sampled every second from t = 0. A turn to the opposite direction is
  five samples of yaw rate 36 °/s (the later sample's rate held over the interval before it): the
  heading change over the window reaches 144 ° at the fourth turning sample (the recognition, above
  the 135 ° bound by 9 °) and 180 ° at the fifth; headings are rational directions near 37°, 72°,
  108°, 143° and 180° from east. A right-angle turn is three samples of −30 °/s: −90 °, well below
  the bound. Every straight sample has yaw rate 0 (|0| ≤ the 1 °/s resolution: not under way).

  - forbid / purpose_on / blind: lane 10 (x 0–100, y 0–20, eastbound, enters no intersection),
    governed by no_u_turn sign 1 with an empty legend; s turns in it around (33–36, 12).
  - permit: the same, s turns right through 90 ° and drives south within the lane.
  - idle: s's lane 10 is governed by no sign; the no_u_turn sign governs lane 11 (y 30–40).
  - branch_1: approach lane 10 (x 0–40, y 0–8) enters intersection 20 (x 40–80, y −20–28) and is
    governed by the sign; s enters 20 at t = 3 s while overlapping 10, then turns wholly inside 20.
  - branch_2: as forbid, the sign's legend reads 07:00–09:00, the civil time is 12:00.
  - occasion_c1: lanes 10 (y 0–10, governed) and 11 (y 10–20, not governed); s begins its turn in
    10 (t = 3, 4 s), straddles at 5 s, completes it in 11 (recognition at 6 s, not under the sign).
  - occasion_c1_outside: same lanes; s changes lanes at constant heading (yaw 0) by t = 4 s and
    turns in 11 from t = 6 s; the judged instants are t = 4 s onwards.
  - purpose_off: as purpose_on, with no device in the scene (Core's paired control).
  - branch_3: as purpose_on, the sign's code is no_left_turn.
  - branch_4: branch_1's map; s enters 20 through 10 at t = 3 s and drives straight east across it
    (yaw 0); judged at t = 4–7 s, wholly inside 20.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_403_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_403_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

/-- A direction (unitless; the footprint reads it as a direction). -/
def dir (a b : Int) : Vec := (Units.ratio a 1, Units.ratio b 1)
def at_ (x y : Int) : Vec := (m x, m y)

/-- The vehicle at a position, heading and yaw rate (°/s). -/
def veh (p : Vec) (h : Vec) (yaw : Int) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] p h (Units.metresPerSecond 3) (m 2, m 1, cm 75))
    fun k => { k with yawRate := some (Units.degrees yaw) }

def mkTrace (n : Nat) (pose : Nat → Vec × Vec × Int) (structs : List Structure) (devs : List Device)
    (env : Env := {}) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun k t =>
    match pose k with
    | (p, h, w) => Build.scene t (some 1) [veh p h w] structs devs (env := env)

/-- A regulatory sign of a code, governing the regions listed, with its legend's conditions. -/
def regSign (governs : List RegionId) (code : SignCode := .noUTurn) (cond : Conditions := {}) : Device :=
  { Build.sign 1 .regulatorySign governs with code := some code, conditions := some cond }

def wideLane : Structure :=
  Build.lane 10 [(m 0, m 0), (m 100, m 0), (m 100, m 20), (m 0, m 20)] Build.east (entersNone := true)

/-- Left turn to the opposite direction inside the wide lane. -/
def uTurnPose : Nat → Vec × Vec × Int
  | 0 => (at_ 20 12, Build.east, 0)
  | 1 => (at_ 25 12, Build.east, 0)
  | 2 => (at_ 30 12, Build.east, 0)
  | 3 => (at_ 33 12, dir 4 3, 36)
  | 4 => (at_ 35 12, dir 1 3, 36)
  | 5 => (at_ 36 12, dir (-1) 3, 36)
  | 6 => (at_ 35 12, dir (-4) 3, 36)
  | 7 => (at_ 33 12, Build.west, 36)
  | 8 => (at_ 28 12, Build.west, 0)
  | 9 => (at_ 23 12, Build.west, 0)
  | _ => (at_ 18 12, Build.west, 0)

/-- Right turn through a right angle, then on southward inside the wide lane. -/
def rightTurnPose : Nat → Vec × Vec × Int
  | 0 => (at_ 20 12, Build.east, 0)
  | 1 => (at_ 25 12, Build.east, 0)
  | 2 => (at_ 30 12, Build.east, 0)
  | 3 => (at_ 33 12, dir 2 (-1), -30)
  | 4 => (at_ 35 12, dir 1 (-2), -30)
  | 5 => (at_ 36 11, Build.south, -30)
  | 6 => (at_ 36 10, Build.south, 0)
  | 7 => (at_ 36 8, Build.south, 0)
  | 8 => (at_ 36 6, Build.south, 0)
  | 9 => (at_ 36 5, Build.south, 0)
  | _ => (at_ 36 4, Build.south, 0)

/-- `forbid` (violated): A no_u_turn sign with no conditions governs s's lane; s, on that lane, turns until heading the opposite way within the window. -/
def forbidTrace : Trace := mkTrace 11 uTurnPose [wideLane] [regSign [10]]

/-- `permit` (compliant): As forbid, but s turns right through a right angle and drives on: no turn to the opposite direction. -/
def permitTrace : Trace := mkTrace 11 rightTurnPose [wideLane] [regSign [10]]

/-- `idle` (not_applicable): s makes the same turn on a lane no no_u_turn sign governs, and enters no intersection through a governed lane. -/
def idleTrace : Trace :=
  mkTrace 11 uTurnPose
    [ wideLane
    , Build.lane 11 [(m 0, m 30), (m 100, m 30), (m 100, m 40), (m 0, m 40)] Build.east (entersNone := true) ]
    [regSign [11]]

/-- `blind` (unknown): As forbid, but s's yaw rate is missing within the window. -/
def blindTrace : Trace := forbidTrace

/-- Approach lane 10 into intersection 20; s enters 20 through 10 and turns inside 20. -/
def throughPose : Nat → Vec × Vec × Int
  | 0 => (at_ 25 4, Build.east, 0)
  | 1 => (at_ 31 4, Build.east, 0)
  | 2 => (at_ 37 4, Build.east, 0)
  | 3 => (at_ 41 4, Build.east, 0)
  | 4 => (at_ 47 4, Build.east, 0)
  | 5 => (at_ 52 4, Build.east, 0)
  | 6 => (at_ 55 5, dir 4 3, 36)
  | 7 => (at_ 57 7, dir 1 3, 36)
  | 8 => (at_ 57 9, dir (-1) 3, 36)
  | 9 => (at_ 55 10, dir (-4) 3, 36)
  | 10 => (at_ 53 10, Build.west, 36)
  | 11 => (at_ 50 10, Build.west, 0)
  | _ => (at_ 48 10, Build.west, 0)

/-- `branch_1` (violated): The no_u_turn sign governs the approach lane of x; s enters x through that lane and turns to the opposite direction within x. -/
def branch_1Trace : Trace :=
  mkTrace 13 throughPose
    [ Build.lane 10 [(m 0, m 0), (m 40, m 0), (m 40, m 8), (m 0, m 8)] Build.east (enters := some 20)
    , Build.rect 20 .intersection (m 40) (m (-20)) (m 80) (m 28) ]
    [regSign [10]]

/-- Straight through: approach lane 10 into intersection 20, no turn. -/
def straightPose : Nat → Vec × Vec × Int
  | 0 => (at_ 25 4, Build.east, 0)
  | 1 => (at_ 31 4, Build.east, 0)
  | 2 => (at_ 37 4, Build.east, 0)
  | 3 => (at_ 41 4, Build.east, 0)
  | 4 => (at_ 47 4, Build.east, 0)
  | 5 => (at_ 53 4, Build.east, 0)
  | 6 => (at_ 59 4, Build.east, 0)
  | _ => (at_ 65 4, Build.east, 0)

/-- `branch_4` (compliant): the no_u_turn sign governs the approach lane of x; s enters x through it
    and drives straight across x: judged only while wholly inside x, under the device through the
    governed approach, and no turn. -/
def branch_4Trace : Trace :=
  mkTrace 8 straightPose
    [ Build.lane 10 [(m 0, m 0), (m 40, m 0), (m 40, m 8), (m 0, m 8)] Build.east (enters := some 20)
    , Build.rect 20 .intersection (m 40) (m (-20)) (m 80) (m 28) ]
    [regSign [10]]

/-- `branch_2` (not_applicable): The sign's stated hours do not include the civil time, so its conditions do not hold, and s makes the turn under it. -/
def branch_2Trace : Trace :=
  mkTrace 11 uTurnPose [wideLane]
    [regSign [10] .noUTurn { windows := [{ startMinute := 420, endMinute := 540 }] }]
    (env := { civilTime := some { year := 2026, month := 3, day := 4, weekday := 2, minuteOfDay := 720 } })

/-- Two adjacent eastbound lanes: 10 (y 0–10) and 11 (y 10–20), neither entering an intersection. -/
def twoLanes : List Structure :=
  [ Build.lane 10 [(m 0, m 0), (m 100, m 0), (m 100, m 10), (m 0, m 10)] Build.east (left := some 11) (entersNone := true)
  , Build.lane 11 [(m 0, m 10), (m 100, m 10), (m 100, m 20), (m 0, m 20)] Build.east (right := some 10) (entersNone := true) ]

/-- The turn begins in lane 10 and is completed in lane 11. -/
def splitPose : Nat → Vec × Vec × Int
  | 0 => (at_ 20 5, Build.east, 0)
  | 1 => (at_ 25 5, Build.east, 0)
  | 2 => (at_ 30 5, Build.east, 0)
  | 3 => (at_ 33 5, dir 4 3, 36)
  | 4 => (at_ 35 6, dir 1 3, 36)
  | 5 => (at_ 35 10, dir (-1) 3, 36)
  | 6 => (at_ 34 14, dir (-4) 3, 36)
  | 7 => (at_ 32 15, Build.west, 36)
  | 8 => (at_ 28 15, Build.west, 0)
  | _ => (at_ 24 15, Build.west, 0)

/-- `occasion_c1` (violated): s begins its turn on the governed lane and completes it on a lane the sign does not govern: it was under the device for part of the turn. -/
def occasion_c1Trace : Trace := mkTrace 10 splitPose twoLanes [regSign [10]]

/-- Lane change at constant heading into lane 11, then the whole turn in lane 11. -/
def laterPose : Nat → Vec × Vec × Int
  | 0 => (at_ 20 4, Build.east, 0)
  | 1 => (at_ 25 4, Build.east, 0)
  | 2 => (at_ 30 7, Build.east, 0)
  | 3 => (at_ 35 10, Build.east, 0)
  | 4 => (at_ 40 14, Build.east, 0)
  | 5 => (at_ 45 15, Build.east, 0)
  | 6 => (at_ 48 15, dir 4 3, 36)
  | 7 => (at_ 50 15, dir 1 3, 36)
  | 8 => (at_ 50 16, dir (-1) 3, 36)
  | 9 => (at_ 49 16, dir (-4) 3, 36)
  | 10 => (at_ 47 16, Build.west, 36)
  | 11 => (at_ 43 16, Build.west, 0)
  | _ => (at_ 39 16, Build.west, 0)

/-- `occasion_c1_outside` (not_applicable): s drives along the governed lane, moves into an adjacent lane the sign does not govern that enters no intersection from it, and only then makes its turn: it was under the device only before the turn began. -/
def occasion_c1_outsideTrace : Trace := mkTrace 13 laterPose twoLanes [regSign [10]]

/-- `purpose_device_instruction_on` (violated): A no_u_turn sign with no conditions governs s's lane and instructs it; s, on that lane, turns until heading the opposite way within the window. -/
def purpose_device_instruction_onTrace : Trace := mkTrace 11 uTurnPose [wideLane] [regSign [10]]

/-- `purpose_device_instruction_off` (not_applicable): The same situation and the same turn, but the sign on the lane is a regulatory sign of another code, so no device instructs s against the turn. -/
def purpose_device_instruction_offTrace : Trace :=
  mkTrace 11 uTurnPose [wideLane] []

/-- `branch_3` (not_applicable): the same turn under a regulatory sign of another code (no_left_turn)
    governing s's lane: no device indicates that a U-turn is prohibited. (The planned
    purpose_off narrative's scene; Core's paired purpose control requires purpose_off to hold no
    device at all, so it lives here.) -/
def branch_3Trace : Trace :=
  mkTrace 11 uTurnPose [wideLane] [regSign [10] .noLeftTurn]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_403_2"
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
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "occasion_c1" occasion_c1Trace .violated
  , witness "occasion_c1_outside" occasion_c1_outsideTrace .notApplicable (window := some (4000, 12000))
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .compliant (window := some (4000, 7000)) ]

end TrafficSpecWitness.NRS_484B_403_2
