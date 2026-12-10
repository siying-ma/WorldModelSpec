/-
  Witnesses for LVMC_11_40_080.

  Geometry (every figure is the witness's own and appears nowhere in the rule). Scenes every 50 ms.
  The rider (track 1) is 2 m long, 0.8 m wide, rides at 5 m/s (0.25 m per scene); its yaw rate is
  recorded at every scene (zero while riding straight).

  Intersection scenes: lane 10, northbound, x ∈ [0, 4], y ∈ [-30, 0], enters intersection 20,
  x ∈ [-10, 14], y ∈ [0, 20]. The rider starts at (2, -12) heading north and enters the
  intersection at scene 44 (y = -1, its front touching y = 0).
  - right turn: straight to (2, 3) at scene 60, then a quarter turn to the right over 60 scenes
    (-30 deg/s, -90° in all) along a quadratic arc to (10, 11) heading east, then 10 scenes east.
  - left turn: the mirror image, +30 deg/s, to (-6, 11) heading west.
  - straight: north throughout, to (2, 20.5).
  - U-turn in the intersection: straight to (2, 5) at scene 68, then a left half turn over 60
    scenes (+60 deg/s, +180°) to (-2, 5) heading south, then 10 scenes south: it never touches
    lane 10 while turning.
  Lane scenes (no intersection): a U-turn to the left (+60 deg/s, +180° over 60 scenes) from
  (2, y0) heading north through (0, y0 + 2) heading west to (-2, y0) heading south.
  - occasion_q1/q2: lane 11 (x ∈ [0, 4], northbound) governed by a no_u_turn sign, lane 12
    (x ∈ [-6, 0], southbound) beside it ungoverned; y0 = 0: the turn starts on 11, ends on 12.
  - occasion_*_outside: lane 11 (x ∈ [0, 4], y ≤ 0) governed, lane 12 (x ∈ [-6, 4], y ≥ 0) ahead
    of it ungoverned by any no-turn sign; y0 = 5: the rider has left lane 11 (its rear is at
    y = 4) before it begins to turn.
  - branch_2/branch_8: one wide lane 11 (x ∈ [-6, 4]) governed; the whole turn is on it.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_080
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_080

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The rider, with its yaw rate recorded. -/
def rider (cls : RoadUserClass) (p : Vec) (h : Vec) (ω : Q) : RoadUser :=
  Build.withKin (Build.user 1 [cls] p h (Units.metresPerSecond 5) (cm 100, cm 40, cm 80))
    fun k => { k with yawRate := some ω }

/-- A motion: position, heading, yaw rate (deg/s) at scene `k`. -/
abbrev Motion := Nat → Vec × Vec × Q

def dir (a b : Int) : Vec := (Units.ratio a 1, Units.ratio b 1)

/-- North at x = 2 from y = -12. -/
def straight : Motion := fun k =>
  ((m 2, Units.ratio (-48 + (k : Int)) 4), Build.north, Units.degrees 0)

/-- Right quarter turn in the intersection. -/
def rightTurn : Motion := fun k =>
  if k ≤ 60 then straight k
  else if k ≤ 120 then
    let i : Int := (k : Int) - 60
    ((Units.ratio (900 + i * i) 450, Units.ratio (1350 + 120 * i - i * i) 450), dir i (60 - i), Units.degrees (-30))
  else
    let j : Int := (k : Int) - 120
    ((Units.ratio (40 + j) 4, m 11), Build.east, Units.degrees 0)

/-- Left quarter turn in the intersection. -/
def leftTurn : Motion := fun k =>
  if k ≤ 60 then straight k
  else if k ≤ 120 then
    let i : Int := (k : Int) - 60
    ((Units.ratio (900 - i * i) 450, Units.ratio (1350 + 120 * i - i * i) 450), dir (-i) (60 - i), Units.degrees 30)
  else
    let j : Int := (k : Int) - 120
    ((Units.ratio (-24 - j) 4, m 11), Build.west, Units.degrees 0)

/-- A left U-turn begun at (2, y0) at scene k0, after riding north from (2, y0 - k0/4). -/
def uTurn (y0 : Int) (k0 : Nat) : Motion := fun k =>
  if k ≤ k0 then
    ((m 2, Units.ratio (4 * y0 + (k : Int) - (k0 : Int)) 4), Build.north, Units.degrees 0)
  else if k ≤ k0 + 30 then
    let i : Int := (k : Int) - (k0 : Int)
    ((Units.ratio (900 - i * i) 450, Units.ratio (450 * y0 + 60 * i - i * i) 450), dir (-i) (30 - i), Units.degrees 60)
  else if k ≤ k0 + 60 then
    let j : Int := (k : Int) - (k0 : Int) - 30
    ((Units.ratio (j * j - 60 * j) 450, Units.ratio (450 * y0 + 900 - j * j) 450), dir (j - 30) (-j), Units.degrees 60)
  else
    let j : Int := (k : Int) - (k0 : Int) - 60
    ((m (-2), Units.ratio (4 * y0 - j) 4), Build.south, Units.degrees 0)

def mkTrace (n : Nat) (cls : RoadUserClass) (motion : Motion) (structs : List Structure)
    (devs : List Device) (env : Env := {}) : Trace :=
  Build.trace n 0 (Units.milliseconds 50) fun k t =>
    let (p, h, ω) := motion k
    Build.scene t (some 1) [rider cls p h ω] structs devs (env := env)

-- The map pieces.
def laneC : Structure :=
  Build.lane 10 [(m 0, m (-30)), (m 4, m (-30)), (m 4, m 0), (m 0, m 0)] Build.north (enters := some 20)
def interX : Structure := Build.rect 20 .intersection (m (-10)) (m 0) (m 14) (m 20)
def junction : List Structure := [laneC, interX]

def sign (id : DeviceId) (c : SignCode) (governs : List RegionId) (cond : Conditions := {}) : Device :=
  { Build.sign id .regulatorySign governs with code := some c, conditions := some cond }

/-- Conditions that do not hold on the witnesses' Sunday noon: weekdays 07:00–09:00. -/
def rushHours : Conditions := { windows := [{ weekdays := [0, 1, 2, 3, 4], startMinute := 420, endMinute := 540 }] }
def sundayNoon : Env :=
  { civilTime := some { year := 2026, month := 12, day := 6, weekday := 6, minuteOfDay := 720 } }

def nTurn : Nat := 131
def nU : Nat := 111

/-- `forbid` (violated): A no_right_turn sign with no conditions governs lane c entering x; bicycle s enters x from c and turns right through more than half a right angle. -/
def forbidTrace : Trace :=
  mkTrace nTurn .bicycle rightTurn junction [sign 30 .noRightTurn [10]]

/-- `permit` (compliant): Same sign; s rides straight through x. -/
def permitTrace : Trace :=
  mkTrace nTurn .bicycle straight junction [sign 30 .noRightTurn [10]]

/-- `idle` (not_applicable): No no-turn sign governs c or x (a one_way sign governs c); s turns right through x. -/
def idleTrace : Trace :=
  mkTrace nTurn .bicycle rightTurn junction [sign 30 .oneWay [10]]

/-- `blind` (unknown): As forbid, but the yaw rate of s is not recorded since its entry, so its heading change is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): A motor vehicle, of none of the three aggregates, turns right from c under the no_right_turn sign. -/
def branch_1Trace : Trace :=
  mkTrace nTurn .motorVehicle rightTurn junction [sign 30 .noRightTurn [10]]

/-- Lane scenes: a governed lane 11 and an ungoverned lane 12 beside it. -/
def besideLanes : List Structure :=
  [ Build.lane 11 [(m 0, m (-30)), (m 4, m (-30)), (m 4, m 30), (m 0, m 30)] Build.north (entersNone := true)
  , Build.lane 12 [(m (-6), m (-30)), (m 0, m (-30)), (m 0, m 30), (m (-6), m 30)] Build.south (entersNone := true) ]

/-- Lane scenes: a governed lane 11 and an ungoverned lane 12 ahead of it. -/
def aheadLanes : List Structure :=
  [ Build.lane 11 [(m 0, m (-30)), (m 4, m (-30)), (m 4, m 0), (m 0, m 0)] Build.north (entersNone := true)
  , Build.lane 12 [(m (-6), m 0), (m 4, m 0), (m 4, m 30), (m (-6), m 30)] Build.north (entersNone := true) ]

/-- One wide lane 11. -/
def wideLane : List Structure :=
  [ Build.lane 11 [(m (-6), m (-30)), (m 4, m (-30)), (m 4, m 30), (m (-6), m 30)] Build.north (entersNone := true) ]

/-- `branch_2` (violated): A no_u_turn sign governs the lane an electric scooter s rides on; s turns to the opposite direction there. -/
def branch_2Trace : Trace :=
  mkTrace nU .electricScooter (uTurn 0 40) wideLane [sign 31 .noUTurn [11]]

/-- `occasion_q1` (violated): A no_u_turn sign whose conditions hold governs lane l; bicycle s begins a U-turn on l and completes it on an adjoining ungoverned region (no intersection): the governed region is occupied for part of the turn only. -/
def occasion_q1Trace : Trace :=
  mkTrace nU .bicycle (uTurn 0 40) besideLanes [sign 31 .noUTurn [11]]

/-- `occasion_q1_outside` (not_applicable): A no_u_turn sign governs lane l; bicycle s rides along l, leaves it onto an ungoverned region (no intersection) riding straight, and only then makes a U-turn there. -/
def occasion_q1_outsideTrace : Trace :=
  mkTrace nTurn .bicycle (uTurn 5 60) aheadLanes [sign 31 .noUTurn [11]]

/-- `occasion_q2` (violated): Lane l is governed by a sign of code no_u_turn and the adjoining lane by none; electric bicycle s turns to the opposite direction starting on l and ending on the adjoining lane. -/
def occasion_q2Trace : Trace :=
  mkTrace nU .electricBicycle (uTurn 0 40) besideLanes [sign 31 .noUTurn [11]]

/-- `occasion_q2_outside` (not_applicable): Electric bicycle s rides along lane l governed by a no_u_turn sign, then onto an adjoining lane governed by no no-turn sign (a one_way sign governs it; no intersection), and only there turns to the opposite direction. -/
def occasion_q2_outsideTrace : Trace :=
  mkTrace nTurn .electricBicycle (uTurn 5 60) aheadLanes [sign 31 .noUTurn [11], sign 32 .oneWay [12]]

/-- `purpose_device_instruction_on` (violated): A no_left_turn sign with no conditions governs lane c entering x; bicycle s enters x from c and turns left through more than half a right angle. -/
def purpose_device_instruction_onTrace : Trace :=
  mkTrace nTurn .bicycle leftTurn junction [sign 30 .noLeftTurn [10]]

/-- `purpose_device_instruction_off` (not_applicable): The same scene and the same left turn of s, with no no-turn sign in the scene. -/
def purpose_device_instruction_offTrace : Trace :=
  mkTrace nTurn .bicycle leftTurn junction []

/-- `branch_3` (violated): a no_right_turn sign governs intersection x itself (not lane c); bicycle s enters x from c and turns right. -/
def branch_3Trace : Trace :=
  mkTrace nTurn .bicycle rightTurn junction [sign 30 .noRightTurn [20]]

/-- `branch_4` (violated): no lane; a bicycle path, a directed approach segment entering x, is governed by a no_right_turn sign; bicycle s enters x from it and turns right. -/
def branch_4Trace : Trace :=
  mkTrace nTurn .bicycle rightTurn
    [ { Build.rect 14 .bicycleLaneOrPath (m 0) (m (-30)) (m 4) (m 0) with
          lane := some { direction := some Build.north, entersIntersection := some 20 } }
    , interX ]
    [sign 30 .noRightTurn [14]]

/-- `branch_5` (not_applicable): s enters x through ungoverned lane c, which lies on a roadway approach segment entering x that a no_right_turn sign governs: lanes first, the roadway is no approach carrier; s turns right. -/
def branch_5Trace : Trace :=
  mkTrace nTurn .bicycle rightTurn
    [ laneC
    , { Build.rect 13 .roadway (m 0) (m (-30)) (m 8) (m 0) with
          lane := some { entersIntersection := some 20 } }
    , interX ]
    [sign 30 .noRightTurn [13]]

/-- `branch_6` (violated): a no_u_turn sign governs lane c entering x; bicycle s enters x from c riding straight and makes a U-turn inside x, clear of c. -/
def branch_6Trace : Trace :=
  mkTrace 139 .bicycle (uTurn 5 68) junction [sign 30 .noUTurn [10]]

/-- `branch_7` (not_applicable): as forbid, but the sign's posted hours (weekdays 07:00–09:00) do not hold at the witness's Sunday noon. -/
def branch_7Trace : Trace :=
  mkTrace nTurn .bicycle rightTurn junction [sign 30 .noRightTurn [10] rushHours] sundayNoon

/-- `branch_8` (not_applicable): a no_u_turn sign governs the lane a bicycle U-turns on, but its posted hours do not hold. -/
def branch_8Trace : Trace :=
  mkTrace nU .bicycle (uTurn 0 40) wideLane [sign 31 .noUTurn [11] rushHours] sundayNoon

/-- `branch_9` (compliant): lane c, governed by a no_left_turn sign, lies on a roadway approach segment entering x that a no_right_turn sign governs; bicycle s enters x through c and turns right: it obeys the lane's sign, and the roadway is no approach carrier (lanes first). -/
def branch_9Trace : Trace :=
  mkTrace nTurn .bicycle rightTurn
    [ laneC
    , { Build.rect 13 .roadway (m 0) (m (-30)) (m 8) (m 0) with
          lane := some { entersIntersection := some 20 } }
    , interX ]
    [sign 30 .noRightTurn [13], sign 33 .noLeftTurn [10]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_080"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 50 * ((τ.length : Int) - 1))
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "occasion_q1" occasion_q1Trace .violated
  , witness "occasion_q1_outside" occasion_q1_outsideTrace .notApplicable
  , witness "occasion_q2" occasion_q2Trace .violated
  , witness "occasion_q2_outside" occasion_q2_outsideTrace .notApplicable
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .compliant ]

end TrafficSpecWitness.LVMC_11_40_080
