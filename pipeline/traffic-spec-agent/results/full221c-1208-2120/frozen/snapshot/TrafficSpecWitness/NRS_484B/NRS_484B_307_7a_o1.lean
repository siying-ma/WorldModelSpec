/-
  Witnesses for NRS_484B_307_7a_o1.

  Geometry (the witness's own figures, none in the rule):
  - lane 10: x in [0, 4], y in [-30, 0], northbound, its entrance end the intersection 100;
  - intersection 100: x in [-12, 12], y in [0, 12];
  - signal head 200 governs lane 10 (what it shows varies per witness).
  - car s (track 1): half-length 2 m, half-width 1 m, 20 m/s, longitudinal acceleration 0, scenes
    every 50 ms (the acquisition step). Going straight it is centred at x = 2, y = -4.5 + k (k the
    scene index): it enters the intersection at k = 3 (front at 0.5 m, rear still in lane 10) and
    leaves it at k = 19 (rear at 12.5 m), heading change 0. Turning left it follows the same path
    to k = 8, yaws at 360 deg/s over k = 9 … 13 (heading rotated through 90 degrees, a heading
    change of 72 to 90 degrees whatever the integration rule), then heads west at y = 7.14 and
    leaves at k = 26 (its east end at -12.64 m).
  - branch_2's oncoming car (track 2): centred at x = 1, y = 33 - 0.5 k, southbound at 10 m/s; at
    s's entry (k = 3) the centres close at 30 m/s from 33 m along y and 1 m across: closest
    approach 1 m after 1.1 s (clearance 2.5 m, horizon 3 s), while s keeps 20 m/s at zero
    acceleration.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_7a_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_7a_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def dt : Q := Units.milliseconds 50

def structs : List Structure :=
  [ Build.lane 10 [(m 0, m (-30)), (m 4, m (-30)), (m 4, m 0), (m 0, m 0)] Build.north
      (enters := some 100)
  , Build.rect 100 .intersection (m (-12)) (m 0) (m 12) (m 12) ]

def ext : Q × Q × Q := (m 2, m 1, cm 75)

def car (track : TrackId) (pos : Vec) (heading : Vec) (speed : Q) (yaw : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] pos heading speed ext)
    (fun kn => { kn with yawRate := some yaw, accelLongitudinal := some Q.zero })

/-- s driving straight north through the intersection. -/
def straightCar (k : Nat) : RoadUser :=
  car 1 (m 2, cm (100 * (k : Int) - 450)) Build.north (Units.metresPerSecond 20) Q.zero

/-- s turning left (north to west) in the intersection. -/
def turnCar (k : Nat) : RoadUser :=
  let v := Units.metresPerSecond 20
  let w := Units.degrees 360
  if k ≤ 8 then straightCar k
  else if k == 9 then car 1 (cm 172, cm 546) (Units.ratio (-7) 25, Units.ratio 24 25) v w
  else if k == 10 then car 1 (cm 112, cm 626) (Units.ratio (-3) 5, Units.ratio 4 5) v w
  else if k == 11 then car 1 (cm 32, cm 686) (Units.ratio (-4) 5, Units.ratio 3 5) v w
  else if k == 12 then car 1 (cm (-64), cm 714) (Units.ratio (-24) 25, Units.ratio 7 25) v w
  else if k == 13 then car 1 (cm (-164), cm 714) Build.west v w
  else car 1 (cm (1136 - 100 * (k : Int)), cm 714) Build.west v Q.zero

/-- The oncoming car of branch_2. -/
def oncoming (k : Nat) : RoadUser :=
  car 2 (m 1, cm (3300 - 50 * (k : Int))) Build.south (Units.metresPerSecond 10) Q.zero

def straightTrace (shows : List SignalIndication) : Trace :=
  Build.trace 22 0 dt fun k t =>
    Build.scene t (some 1) [straightCar k] structs [Build.signal 200 [10] shows]

def turnTrace (shows : List SignalIndication) (others : Nat → List RoadUser := fun _ => []) : Trace :=
  Build.trace 29 0 dt fun k t =>
    Build.scene t (some 1) (turnCar k :: others k) structs [Build.signal 200 [10] shows]

def straightWindow : Option (Timestamp × Timestamp) := some (0, 1050)
def turnWindow : Option (Timestamp × Timestamp) := some (0, 1400)

/-- `forbid` (violated): The head governing car s's left-turn lane shows a flashing yellow left arrow and no other state; s, alone in the scene, enters and drives straight through, leaving with a heading change near zero. -/
def forbidTrace : Trace := straightTrace [.flashingYellowArrow .left]

/-- `permit` (compliant): The same flashing yellow left arrow alone; s, alone in the scene, enters and turns left, leaving with a heading change of about ninety degrees. -/
def permitTrace : Trace := turnTrace [.flashingYellowArrow .left]

/-- `idle` (not_applicable): The head governing s's lane shows circular_green alone as s enters; s drives straight through. -/
def idleTrace : Trace := straightTrace [.circularGreen]

/-- `blind` (unknown): As forbid, but s's yaw rate is unobserved after the entry. -/
def blindTrace : Trace := straightTrace [.flashingYellowArrow .left]

/-- `branch_1` (compliant): The head governing s's lane shows a flashing yellow left arrow together with circular_green; s enters with no other road user near and drives straight through. -/
def branch_1Trace : Trace := straightTrace [.flashingYellowArrow .left, .circularGreen]

/-- `branch_2` (violated): Flashing yellow left arrow alone; s enters while an oncoming car closes on it within p.conflict_horizon to below p.conflict_clearance, and s is neither at rest nor decelerating; s then turns left. -/
def branch_2Trace : Trace := turnTrace [.flashingYellowArrow .left] fun k => [oncoming k]

/-- `branch_3` (violated): The head governing s's lane shows a flashing yellow left arrow together with circular_red; s enters with no other road user near and drives straight through. -/
def branch_3Trace : Trace := straightTrace [.flashingYellowArrow .left, .circularRed]

/-- `branch_4` (violated): a flashing yellow right arrow alone; s drives straight through. -/
def branch_4Trace : Trace := straightTrace [.flashingYellowArrow .right]

/-- `branch_5` (violated): a flashing yellow U-turn arrow alone; s turns left (about ninety degrees, no U-turn). -/
def branch_5Trace : Trace := turnTrace [.flashingYellowArrow .uTurn]

/-- `branch_6` (compliant): a flashing yellow left arrow with a green straight arrow; s drives straight through. -/
def branch_6Trace : Trace := straightTrace [.flashingYellowArrow .left, .greenArrow .straight]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_307_7a_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := straightWindow)
  , witness "permit" permitTrace .compliant (window := turnWindow)
  , witness "idle" idleTrace .notApplicable (window := straightWindow)
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"] (window := straightWindow)
  , witness "branch_1" branch_1Trace .compliant (window := straightWindow)
  , witness "branch_2" branch_2Trace .violated (window := turnWindow)
  , witness "branch_3" branch_3Trace .violated (window := straightWindow)
  , witness "branch_4" branch_4Trace .violated (window := straightWindow)
  , witness "branch_5" branch_5Trace .violated (window := turnWindow)
  , witness "branch_6" branch_6Trace .compliant (window := straightWindow) ]

end TrafficSpecWitness.NRS_484B_307_7a_o1
