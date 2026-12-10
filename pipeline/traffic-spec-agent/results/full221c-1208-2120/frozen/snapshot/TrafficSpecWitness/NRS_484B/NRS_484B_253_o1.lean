/-
  Witnesses for NRS_484B_253_o1.

  The map (static in every scene): an intersection X (region 10), the square x, y ∈ [−8, 8] m. The
  south arm carries the subject's northbound lane in two segments, cS0 (20, y ∈ [−120, −12], leads to
  cS, enters no intersection) and cS (21, y ∈ [−12, −8], enters X), both x ∈ [0, 4]. The north arm
  carries the opposite, southbound lane cN (22, x ∈ [−4, 0], y ∈ [8, 120], enters X). Every lane is
  the only one of its direction (ordinal 1 of 1), so no lane change is read.

  The bodies: s (track 1) and v (track 2), both motor vehicles, 4 m × 1.8 m. Scenes every 20 ms
  (k = 0, 1, …). s drives north at 10 m/s (0.2 m per scene) along x = 1 from y = −14.2: it comes
  onto cS at k = 1 and enters X at k = 21. v drives south at 15 m/s (0.3 m per scene) along x = −1
  (branch_3: 2 m east of s's line): head-on with s, 2 m apart laterally, so their centres close at
  25 m/s to a closest centre distance of 2 m, within 3 s whenever v is less than 75 m ahead; v
  outside X is far less than 75 m (15 m/s × 5 s) from X throughout.

  - forbid: no signal; v on cN from k = 0 (y = 50 m → 29 m): in conflict with s while s is in X.
  - permit: left indicator on from k = 0; s turns left in X (k = 22..46, yaw 180°/s) and drives
    west; no other road user.
  - idle: s drives straight through X; int.left_turn declared false.
  - blind: forbid with the lanes' designated directions masked.
  - branch_1: left indicator on from k = 0; s enters X at k = 21 with no other road user; v appears
    at k = 50 on cN at y = 30 m, in conflict with s at k = 50..70.
  - branch_2: branch_1 with no signal at all.
  - branch_3: branch_1, but s swerves left 90° (k = 22..46) and back right 90° (k = 47..71) inside X:
    its heading change since entry reaches 90°, a turn, when it had travelled about 4 m in the
    recording before entering X, so NRS_484B_413_2 is violated at that turn; v appears at k = 80.
  - branch_4: branch_1, but s is at rest at k = 30 and moves on; v appears at k = 30.
  - branch_5: branch_1 with the indicator off and an arm signal meaning left (compliant).
  - branch_6: forbid with the left indicator on from k = 0: v is an opposing hazard at every moment
    s is in X, so s never so yielded (violated).

  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_253_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n

-- Binders ↦ tracks: s ↦ 1

def regX : RegionId := 10

def mapStructures : List Structure :=
  [ Build.rect 10 .intersection (m (-8)) (m (-8)) (m 8) (m 8)
  , Build.lane 20 [(m 0, m (-120)), (m 4, m (-120)), (m 4, m (-12)), (m 0, m (-12))] Build.north
      (ordinal := some 1) (count := some 1) (leadsTo := some [21]) (entersNone := true)
  , Build.lane 21 [(m 0, m (-12)), (m 4, m (-12)), (m 4, m (-8)), (m 0, m (-8))] Build.north
      (ordinal := some 1) (count := some 1) (enters := some 10)
  , Build.lane 22 [(m (-4), m 8), (m 0, m 8), (m 0, m 120), (m (-4), m 120)] Build.south
      (ordinal := some 1) (count := some 1) (enters := some 10) ]

def halfBody : Q × Q × Q := (m 2, cm 90, cm 80)

/-- The subject with its yaw rate (deg/s) and its signals. -/
def sUser (pos h : Vec) (spd path yaw : Q) (ind : TurnIndicatorState) (hand : HandSignal) : RoadUser :=
  Build.withSignals
    (Build.withKin (Build.user 1 [.motorVehicle] pos h spd halfBody (some path))
      (fun kn => { kn with yawRate := some yaw }))
    (fun sg => { sg with turnIndicator := some ind, handSignal := some hand })

/-- The opposing vehicle at (x, y), southbound at 15 m/s. -/
def vUser (x y : Q) : RoadUser :=
  Build.withKin (Build.user 2 [.motorVehicle] (x, y) Build.south (Units.metresPerSecond 15) halfBody)
    (fun kn => { kn with yawRate := some Q.zero })

/-- v on line `x`, appearing at scene `k0` at y = `y0` m and moving 0.3 m per scene. -/
def vFrom (x : Q) (y0 : Int) (k0 k : Nat) : List RoadUser :=
  if k < k0 then [] else [vUser x (mm (y0 * 1000 - 300 * ((k : Int) - (k0 : Int))))]

/-- The path length of the subject after `k` scenes of 0.2 m (written 1 % long). -/
def pathAfter (k : Int) : Q := mm (k * 202)

/-- The subject driving straight north along x = 1 m, 0.2 m per scene. -/
def straightS (k : Nat) (ind : TurnIndicatorState) (hand : HandSignal) : RoadUser :=
  sUser (m 1, mm (-14200 + 200 * (k : Int))) Build.north (Units.metresPerSecond 10) (pathAfter k) Q.zero ind hand

/-- Unit headings turning left from north to west, j = 0 … 25: (−2u, 1 − u²)/(1 + u²), u = j/25. -/
def headingAt (j : Nat) : Vec :=
  let jj : Int := (j : Int)
  let den : Nat := 625 + j * j
  (Q.mk' (-(50 * jj)) den, Q.mk' (625 - jj * jj) den)

/-- A path of heading indices `idx k`, 0.2 m along the heading per scene. -/
def pathPos (idx : Nat → Nat) : Nat → Vec
  | 0 => (m 1, mm (-14200))
  | k + 1 =>
    let p := pathPos idx k
    let h := headingAt (idx (k + 1))
    (Q.add p.1 (Q.mul (mm 200) h.1), Q.add p.2 (Q.mul (mm 200) h.2))

/-- The left turn: north to k = 21, turning over k = 22..46, then west. -/
def leftIdx (k : Nat) : Nat := if k ≤ 21 then 0 else if k ≤ 46 then k - 21 else 25
def leftYaw (k : Nat) : Q := if 22 ≤ k ∧ k ≤ 46 then Units.degrees 180 else Q.zero

/-- The swerve: north to k = 21, left 90° over k = 22..46, right 90° over k = 47..71, then north. -/
def swerveIdx (k : Nat) : Nat :=
  if k ≤ 21 then 0 else if k ≤ 46 then k - 21 else if k ≤ 71 then 71 - k else 0
def swerveYaw (k : Nat) : Q :=
  if 22 ≤ k ∧ k ≤ 46 then Units.degrees 180 else if 47 ≤ k ∧ k ≤ 71 then Units.degrees (-180) else Q.zero

def turningS (idx : Nat → Nat) (yaw : Nat → Q) (k : Nat) (ind : TurnIndicatorState) : RoadUser :=
  sUser (pathPos idx k) (headingAt (idx k)) (Units.metresPerSecond 10) (pathAfter k) (yaw k) ind .noSignal

def scn (t : Timestamp) (users : List RoadUser) (intent : Bool) : Scene :=
  Build.scene t (some 1) users mapStructures []
    (intents := [{ vehicle := 1, target := regX, values := [("int.left_turn", intent)] }])

def dt : Q := Units.milliseconds 20

/-- `forbid` (violated): s is within intersection x, the source declares int.left_turn for s at x, s shows no left signal, and s moves into its turn while v approaches x from the opposite direction about twenty metres away at fifteen metres per second throughout; their centres approach within the conflict horizon below the conflict clearance. -/
def forbidTrace : Trace :=
  Build.trace 71 0 dt fun k t =>
    scn t (straightS k .off .noSignal :: vFrom (m (-1)) 50 0 k) true

/-- `permit` (compliant): s is within x with int.left_turn declared true, its left indicator on since it came onto its approach carrier, and makes its left turn; no other road user is in the scene. -/
def permitTrace : Trace :=
  Build.trace 71 0 dt fun k t =>
    scn t [turningS leftIdx leftYaw k .left] true

/-- `idle` (not_applicable): s is within x and the source declares int.left_turn false for s at x (it goes straight). -/
def idleTrace : Trace :=
  Build.trace 71 0 dt fun k t =>
    scn t [straightS k .off .noSignal] false

/-- `blind` (unknown): As in forbid, but the designated directions of the approach carriers are not recorded, so whether v approaches from the opposite direction is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s, its left indicator on since it came onto its approach carrier, enters x moving with int.left_turn declared and no other vehicle within x or approaching it; s keeps moving within x, its heading change since entry still below a turn so NRS_484B_413_2 is not engaged; afterwards v appears on the opposite approach close to x at speed and, at the judged observation, its centre and s's approach within the conflict horizon below the conflict clearance: s had so yielded and signalled, so its turn is compliant. -/
def branch_1Trace : Trace :=
  Build.trace 71 0 dt fun k t =>
    scn t (straightS k .left .noSignal :: vFrom (m (-1)) 30 50 k) true

/-- `branch_2` (violated): As branch_1, but s shows no left signal (indicator off, no arm signal) at any observation: the exception fails and the conflict with v at the judged observation violates the duty. -/
def branch_2Trace : Trace :=
  Build.trace 71 0 dt fun k t =>
    scn t (straightS k .off .noSignal :: vFrom (m (-1)) 30 50 k) true

/-- v's line in branch_3: 2 m east of the line s drives north on after its swerve. -/
def swerveVX : Q := Q.add (pathPos swerveIdx 71).1 (m 2)

/-- `branch_3` (violated): As branch_1, but s's heading change since its entry into x has reached a turn and its left signal was not held over the stretch NRS_484B_413_2 requires before the entry, so that rule is violated at an observation since the entry: the exception fails and the conflict with v violates the duty. -/
def branch_3Trace : Trace :=
  Build.trace 96 0 dt fun k t =>
    scn t (turningS swerveIdx swerveYaw k .left :: vFrom swerveVX 30 80 k) true

/-- The subject of branch_4: as straightS, but at rest at k = 30 and one scene behind afterwards. -/
def haltingS (k : Nat) : RoadUser :=
  let p : Int := if k ≤ 29 then (k : Int) else (k : Int) - 1
  let spd : Q := if k == 30 then Q.zero else Units.metresPerSecond 10
  sUser (m 1, mm (-14200 + 200 * p)) Build.north spd (pathAfter p) Q.zero .left .noSignal

/-- `branch_4` (violated): As branch_1, but s halts within x after entering (at rest at one observation) and then moves on while v is already approaching as an immediate hazard, in conflict with s at the judged observation: s has not been moving since a moment without an opposing hazard, so the exception fails. -/
def branch_4Trace : Trace :=
  Build.trace 71 0 dt fun k t =>
    scn t (haltingS k :: vFrom (m (-1)) 30 30 k) true

/-- `branch_5` (compliant): branch_1 with the turn indicator off and an arm signal meaning left
    shown from the start: the signal limb is met by the arm signal. -/
def branch_5Trace : Trace :=
  Build.trace 71 0 dt fun k t =>
    scn t (straightS k .off .left :: vFrom (m (-1)) 30 50 k) true

/-- `branch_6` (violated): forbid with the left indicator on from the start: v is an opposing hazard
    at every observation s is within x, so s never so yielded; the conflict violates the duty. -/
def branch_6Trace : Trace :=
  Build.trace 71 0 dt fun k t =>
    scn t (straightS k .left .noSignal :: vFrom (m (-1)) 50 0 k) true

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_253_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 20 * ((τ.length : Int) - 1))
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated ]

end TrafficSpecWitness.NRS_484B_253_o1
