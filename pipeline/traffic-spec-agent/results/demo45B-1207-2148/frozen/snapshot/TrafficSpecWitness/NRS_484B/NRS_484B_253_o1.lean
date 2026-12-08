/-
  Witnesses for NRS_484B_253_o1.

  Geometry (metres, +x east, +y north): an uncontrolled intersection i (region 10) is the square
  [-10, 10] × [-10, 10]. Lane c1 (11), x ∈ [0, 4], y ∈ [-60, -10], runs north and enters i: x's
  approach. Lane c2 (12), x ∈ [-4, 0], y ∈ [10, 80], runs south and enters i: the opposite approach.
  Lane c3 (13), x ∈ [-4, 0], y ∈ [-60, -10], runs south away from i and enters no intersection.
  Bodies are 4 m long and 1.6 m wide; x (track 1) drives at x = 1, y (track 2) at x = -1, so the
  centre lines are 2 m apart (below the 4 m clearance).

  Instants every second from 0. x crosses from c1 into i at the third observation and is wholly in
  i at the fourth, where it begins yawing left at 15 deg/s (well above the 2 deg/s resolution);
  before that its yaw rate is 0. The source declares int.turn_left for x at i in every scene.
  - forbid: y (5 m/s south) has come from c2 into i; at the onset x (1,-7) 3 m/s north and y (-1,3):
    closest approach after 1.25 s (< 3 s) at 2 m (< 4 m).
  - branch_1: y (10 m/s) still on c2 at (-1,20): its gap to i along c2 is 8 m, below 10 × 4.1 = 41 m;
    closest approach after about 2.1 s at 2 m.
  - branch_2: x enters at 10 m/s at x = 3; y creeps at 1 m/s on c2 at (-1,20): gap 8 m, above
    1 × 4.1 = 4.1 m, though the closest approach (about 2.5 s, 2.5 m) would conflict.
  At each onset x's heading is north turned 15° left, the turn its yaw rate made over the interval.
  - permit: x stops in i and waits while y (10 m/s) passes through i into c3; x turns at the fifth
    observation, y then on c3, entering no intersection.
  - idle: forbid's motion with x never yawing.
  - blind: forbid with st.lane_direction unobserved.
  - branch_3: forbid without y.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_253_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

def ext : Q × Q × Q := (m 2, cm 80, cm 75)

/-- A motor vehicle at a position, with heading, speed (m/s) and yaw rate (deg/s). -/
def car (track : TrackId) (px py : Int) (heading : Vec) (speed : Int) (yaw : Int) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] (m px, m py) heading (Units.metresPerSecond speed) ext)
    (fun k => { k with yawRate := some (Units.degrees yaw) })

/-- North turned 15° to the left (the yaw rate's turn over the one-second interval before the onset). -/
def northLeft15 : Vec := (Units.ratio (-258819) 1000000, Units.ratio 965926 1000000)

def iRegion : Structure := Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def c1 : Structure :=
  Build.lane 11 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m (-10)), (m 0, m (-10))] Build.north (enters := some 10)
def c2 : Structure :=
  Build.lane 12 [(m (-4), m 10), (m 0, m 10), (m 0, m 80), (m (-4), m 80)] Build.south (enters := some 10)
def c3 : Structure :=
  Build.lane 13 [(m (-4), m (-60)), (m 0, m (-60)), (m 0, m (-10)), (m (-4), m (-10))] Build.south (entersNone := true)

def structures : List Structure := [iRegion, c1, c2, c3]

def intentX : DeclaredIntent := { vehicle := 1, target := 10, values := [("int.turn_left", true)] }

def mkScene (t : Timestamp) (users : List RoadUser) : Scene :=
  Build.scene t (some 1) users structures [] (intents := [intentX])

/-- x approaching on c1 at 3 m/s, in i at the fourth observation; yawing there when `turns`. -/
def xSlow (k : Nat) (turns : Bool) : RoadUser :=
  match k with
  | 0 => car 1 1 (-16) Build.north 3 0
  | 1 => car 1 1 (-13) Build.north 3 0
  | 2 => car 1 1 (-10) Build.north 3 0
  | _ => if turns then car 1 1 (-7) northLeft15 3 15 else car 1 1 (-7) Build.north 3 0

/-- y entering i from c2 at 5 m/s. -/
def yInside (k : Nat) : RoadUser :=
  match k with
  | 0 => car 2 (-1) 18 Build.south 5 0
  | 1 => car 2 (-1) 13 Build.south 5 0
  | 2 => car 2 (-1) 8 Build.south 5 0
  | _ => car 2 (-1) 3 Build.south 5 0

/-- `forbid` (violated): x within an uncontrolled intersection i, declared to intend a left turn at i, begins yawing left while y, which entered i from the opposite approach lane, is within i and their predicted closest approach within p.conflict_horizon is below p.conflict_clearance. -/
def forbidTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => mkScene t [xSlow k true, yInside k]

/-- `permit` (compliant): x waits in i until y has passed through and away, then begins its left turn; no opposite vehicle is within i or near its entrance. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    let x := match k with
      | 0 => car 1 1 (-13) Build.north 6 0
      | 1 => car 1 1 (-7) Build.north 0 0
      | 2 => car 1 1 (-7) Build.north 0 0
      | 3 => car 1 1 (-7) Build.north 0 0
      | _ => car 1 1 (-7) northLeft15 2 15
    let y := match k with
      | 0 => car 2 (-1) 13 Build.south 10 0
      | 1 => car 2 (-1) 3 Build.south 10 0
      | 2 => car 2 (-1) (-7) Build.south 10 0
      | 3 => car 2 (-1) (-17) Build.south 10 0
      | _ => car 2 (-1) (-27) Build.south 10 0
    mkScene t [x, y]

/-- `idle` (not_applicable): x within i, declared to intend a left turn, holds its heading (no left yaw onset) while y passes: the turn does not begin. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => mkScene t [xSlow k false, yInside k]

/-- `blind` (unknown): As in forbid, but the approach lanes carry no recorded direction, so whether y approaches from the opposite direction cannot be decided while the conflict holds. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): x begins its left turn while y, on the opposite approach lane c2 and not yet in i, is closer to i along c2 than its speed times p.left_turn_critical_gap, and the predicted closest approach is below the clearance. -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let y := match k with
      | 0 => car 2 (-1) 50 Build.south 10 0
      | 1 => car 2 (-1) 40 Build.south 10 0
      | 2 => car 2 (-1) 30 Build.south 10 0
      | _ => car 2 (-1) 20 Build.south 10 0
    mkScene t [xSlow k true, y]

/-- `branch_2` (compliant): x begins its left turn while y on the opposite approach lane is farther from i along c2 than its speed times p.left_turn_critical_gap. -/
def branch_2Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let x := match k with
      | 0 => car 1 3 (-37) Build.north 10 0
      | 1 => car 1 3 (-27) Build.north 10 0
      | 2 => car 1 3 (-17) Build.north 10 0
      | _ => car 1 3 (-7) northLeft15 10 15
    let y := match k with
      | 0 => car 2 (-1) 23 Build.south 1 0
      | 1 => car 2 (-1) 22 Build.south 1 0
      | 2 => car 2 (-1) 21 Build.south 1 0
      | _ => car 2 (-1) 20 Build.south 1 0
    mkScene t [x, y]

/-- `branch_3` (compliant): x alone in the intersection begins its declared left turn: no other vehicle in the scene, a decided verdict. -/
def branch_3Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => mkScene t [xSlow k true]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (1000, 3000)) : Scenario :=
  { name := name
    rule := "NRS_484B_253_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant (window := some (1000, 4000))
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant ]

end TrafficSpecWitness.NRS_484B_253_o1
