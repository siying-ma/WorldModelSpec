/-
  Witnesses for NRS_484B_253_o2.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - intersection x (region 10): the square [-10 m, 10 m] × [-10 m, 10 m];
  - lane c_t (region 21): x ∈ [-60, -10], y ∈ [-3.5, 0], direction east, entering x;
  - lane c_s (region 22): x ∈ [10, 80], y ∈ [0, 3.5], direction west, entering x;
    both lanes are the only lane of their direction (ordinal 1 of 1, no neighbours).
  - s (track 1) and t (track 2) are motor vehicles 4.5 m × 1.8 m (half-extents 2.25, 0.9, 0.75).
  Scenes every 50 ms (the acquisition standard's step), so the heading change since entry is
  defined from t's entry into x onwards. t turns with a yaw rate of 12 deg/s and its heading
  change stays below 45 deg throughout every recording, so NRS_484B_413_2 (judged at the rise of
  that change) is never engaged for t.

  forbid: t enters x at 100 ms, stands at rest (k = 3..9), then from k = 10 moves at 2 m/s heading
    (0.8, 0.6) with left indicator on. At k = 9 s is 36.8 m from x at 6 m/s (36.8 m ≥ 6 × 5 s): no
    hazard. s accelerates (4 m/s²) and enters x at k = 70 (3.5 s): t at (-7.27, 1.91), s at
    (12.1, 1.75) at 18.2 m/s; closest approach in 0.97 s at 1.3 m (< 2.5 m within 3 s): violated.
  permit: as forbid, but t moves at 8 m/s and leaves x at k = 67; s, at 30 m and 3 m/s at k = 9
    (17.75 m ≥ 15 m), accelerates gently and enters x at k = 73, after t has left.
  idle: t drives straight east through x (yaw 0, heading change 0) with its left indicator on;
    s enters x at k = 16.
  blind: forbid's trace with st.lane_direction unobserved.
  branch_1: t enters x at k = 1 already moving (4 m/s, heading (0.8, 0.6)) when s, 3.75 m from x
    at 16 m/s (< 80 m), is on a collision course with it (closest approach 0.03 m in 1.47 s): t has
    not so yielded; s enters x at k = 6 still in conflict: not applicable.
  branch_2: forbid with t signalling by hand (left) and its indicator off: violated.
  branch_3 (map B'): s has entered x through the roadway segment 25 (its body touching the leaving
    lane 26) and stands at rest in x at (-6.5, 0.9); t enters x from c_t at k = 40 moving towards it
    (closest approach 1.3 m in 1.54 s): s was within x and in conflict when t's movement began; t
    had not so yielded: not applicable.
  branch_4 (map B): forbid's manoeuvre with both approaches one-way roadway segments without lanes
    (s at y = 0.9, t at rest at y = -0.9, each body touching the leaving lane beside its segment):
    violated.
  branch_5: three turners from c_t; the one that yielded is no conflict for s, the two in conflict
    with s at its entry (k = 70) had not so yielded (t2) or make no left turn (t3): compliant.
  branch_6 (map B'): a vehicle u standing in x after entering through segment 25; t2 began its turn
    on a collision course with u (had not so yielded) and is in conflict with s at its entry
    (k = 43); t, which yielded, is not: compliant.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_253_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n

-- Binders ↦ tracks: s ↦ 1; the left-turning vehicle t is track 2.
def sTrack : TrackId := 1
def tTrack : TrackId := 2

def xId : RegionId := 10
def ctId : RegionId := 21
def csId : RegionId := 22

/-- Heading (0.8, 0.6), about 36.9 deg left of east, turned slightly further left at each scene
    `j` of the turn (so that a turning body never keeps its heading between two scenes). -/
def neAt (j : Int) : Vec := (Units.ratio (4000 - j) 5000, Units.ratio (3000 + j) 5000)

def body : Q × Q × Q := (mm 2250, mm 900, mm 750)

def structures : List Structure :=
  [ Build.rect xId .intersection (m (-10)) (m (-10)) (m 10) (m 10)
  , Build.lane ctId [(m (-60), mm (-3500)), (m (-10), mm (-3500)), (m (-10), m 0), (m (-60), m 0)] Build.east
      (ordinal := some 1) (count := some 1) (enters := some xId)
  , Build.lane csId [(m 10, m 0), (m 80, m 0), (m 80, mm 3500), (m 10, mm 3500)] Build.west
      (ordinal := some 1) (count := some 1) (enters := some xId) ]

/-- A motor vehicle with a yaw rate (deg/s). -/
def car (track : TrackId) (pos : Vec) (heading : Vec) (speed : Q) (yaw : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] pos heading speed body) fun k => { k with yawRate := some yaw }

/-- t with its signals: left indicator, or (hand) a left arm signal with the indicator off. -/
def signalling (u : RoadUser) (hand : Bool) : RoadUser :=
  Build.withSignals u fun g =>
    if hand then { g with turnIndicator := some .off, handSignal := some .left }
    else { g with turnIndicator := some .left, handSignal := some .noSignal }

def mk (t : Timestamp) (users : List RoadUser) : Scene :=
  Build.scene t (some sTrack) users structures []

def t2Track : TrackId := 3
def t3Track : TrackId := 4

/-- A one-way roadway written without lanes, recorded as a directed approach segment into x. -/
def segment (id : RegionId) (x0 y0 x1 y1 : Q) (dir : Vec) : Structure :=
  { Build.rect id .oneWayRoadway x0 y0 x1 y1 with
      lane := some { direction := some dir, entersIntersection := some xId } }

/-- A lane leaving x: recorded as entering no intersection. -/
def exitLane (id : RegionId) (x0 y0 x1 y1 : Q) (dir : Vec) : Structure :=
  Build.lane id [(x0, y0), (x1, y0), (x1, y1), (x0, y1)] dir (ordinal := some 1) (count := some 1) (entersNone := true)

/-- Map B: both approaches are one-way roadway segments without lanes (23 eastbound from the west,
    25 westbound from the east), each beside a lane leaving x (24 westbound, 26 eastbound), and a
    southbound approach lane 27 on the north arm. -/
def mapB : List Structure :=
  [ Build.rect xId .intersection (m (-10)) (m (-10)) (m 10) (m 10)
  , segment 23 (m (-60)) (mm (-3500)) (m (-10)) (m 0) Build.east
  , exitLane 24 (m (-60)) (m 0) (m (-10)) (mm 3500) Build.west
  , segment 25 (m 10) (m 0) (m 80) (mm 3500) Build.west
  , exitLane 26 (m 10) (mm (-3500)) (m 80) (m 0) Build.east
  , Build.lane 27 [(mm (-3500), m 10), (m 0, m 10), (m 0, m 60), (mm (-3500), m 60)] Build.south
      (ordinal := some 1) (count := some 1) (enters := some xId) ]

/-- Map B': lane c_t (21) from the west; from the east the roadway segment 25 beside the
    leaving lane 26. -/
def mapB' : List Structure :=
  [ Build.rect xId .intersection (m (-10)) (m (-10)) (m 10) (m 10)
  , Build.lane ctId [(m (-60), mm (-3500)), (m (-10), mm (-3500)), (m (-10), m 0), (m (-60), m 0)] Build.east
      (ordinal := some 1) (count := some 1) (enters := some xId)
  , segment 25 (m 10) (m 0) (m 80) (mm 3500) Build.west
  , exitLane 26 (m 10) (mm (-3500)) (m 80) (m 0) Build.east ]

def mkOn (map : List Structure) (t : Timestamp) (users : List RoadUser) : Scene :=
  Build.scene t (some sTrack) users map []

/-- t of forbid (speed 2 m/s once moving) and permit (8 m/s): enters x at k = 2, at rest k = 3..9,
    turning from k = 10. -/
def tHaltThenTurn (k : Nat) (fast : Bool) (hand : Bool) : RoadUser :=
  let u :=
    if k ≤ 1 then car tTrack (mm (-12450 + 100 * (k : Int)), mm (-1750)) Build.east (Units.metresPerSecond 2) (Units.degrees 0)
    else if k = 2 then car tTrack (mm (-12200), mm (-1750)) Build.east (Units.metresPerSecond 1) (Units.degrees 0)
    else if k ≤ 9 then car tTrack (mm (-12150), mm (-1750)) Build.east (Units.metresPerSecond 0) (Units.degrees 0)
    else
      let j : Int := (k : Int) - 9
      if fast then car tTrack (mm (-12150 + 320 * j), mm (-1750 + 240 * j)) (neAt j) (Units.metresPerSecond 8) (Units.degrees 12)
      else car tTrack (mm (-12150 + 80 * j), mm (-1750 + 60 * j)) (neAt j) (Units.metresPerSecond 2) (Units.degrees 12)
  signalling u hand

/-- s of forbid: 6 m/s until k = 9, then accelerating at 4 m/s²; enters x at k = 70. -/
def sForbid (k : Nat) : RoadUser :=
  let j : Int := (k : Int) - 9
  if j < 0 then car sTrack (mm (49005 - 300 * j), mm 1750) Build.west (Units.metresPerSecond 6) (Units.degrees 0)
  else car sTrack (mm (49005 - 300 * j - 5 * j * j), mm 1750) Build.west (Units.ratio (30 + j) 5) (Units.degrees 0)

/-- s of permit: 3 m/s until k = 9, then accelerating at 1.6 m/s²; enters x at k = 73. -/
def sPermit (k : Nat) : RoadUser :=
  let j : Int := (k : Int) - 9
  if j < 0 then car sTrack (mm (30000 - 150 * j), mm 1750) Build.west (Units.metresPerSecond 3) (Units.degrees 0)
  else car sTrack (mm (30000 - 150 * j - 2 * j * j), mm 1750) Build.west (Units.ratio (75 + 2 * j) 25) (Units.degrees 0)

def forbidOf (hand : Bool) : Trace :=
  Build.trace 72 0 (Units.milliseconds 50) fun k t =>
    mk t [sForbid k, tHaltThenTurn k false hand]

/-- `forbid` (violated): t entered x from lane c_t (direction east), halted in x with its left indicator on (NRS_484B_413_2 complied with), and began turning left when no vehicle from the west-bound approach was within x or within speed times p.yield_critical_gap of it. s then approaches on lane c_s (direction west, entering x) and enters x while t, still turning, approaches s within p.conflict_horizon to below p.conflict_clearance. -/
def forbidTrace : Trace := forbidOf false

/-- `permit` (compliant): Same, but s slows on c_s and enters x only after t has left x; no conflict at s's entry. -/
def permitTrace : Trace :=
  Build.trace 76 0 (Units.milliseconds 50) fun k t =>
    mk t [sPermit k, tHaltThenTurn k true false]

/-- `idle` (not_applicable): No vehicle is turning left in x when s enters it from c_s. -/
def idleTrace : Trace :=
  Build.trace 20 0 (Units.milliseconds 50) fun k t =>
    mk t [ car sTrack (mm (20000 - 500 * (k : Int)), mm 1750) Build.west (Units.metresPerSecond 10) (Units.degrees 0)
         , signalling (car tTrack (mm (-14100 + 250 * (k : Int)), mm (-1750)) Build.east (Units.metresPerSecond 5) (Units.degrees 0)) false ]

/-- `blind` (unknown): As forbid, but the designated directions of c_s and c_t are unobserved (st.lane_direction absent): whether s approaches from the opposite direction is unknown. -/
def blindTrace : Trace := forbidOf false

/-- `branch_1` (not_applicable): As forbid, but t began its turn when s was already within speed times p.yield_critical_gap of x and in conflict with it: t had not so yielded, and the duty toward t does not arise. -/
def branch_1Trace : Trace :=
  Build.trace 9 0 (Units.milliseconds 50) fun k t =>
    let tu :=
      if k = 0 then car tTrack (mm (-12400), mm (-1750)) Build.east (Units.metresPerSecond 4) (Units.degrees 0)
      else car tTrack (mm (-12200 + 160 * ((k : Int) - 1)), mm (-1750 + 120 * ((k : Int) - 1))) (neAt ((k : Int) - 1)) (Units.metresPerSecond 4) (Units.degrees 12)
    mk t [ car sTrack (mm (16800 - 800 * (k : Int)), mm 1750) Build.west (Units.metresPerSecond 16) (Units.degrees 0)
         , signalling tu false ]

/-- `branch_2` (violated): as forbid, but t signals its left turn by hand, its indicator off. -/
def branch_2Trace : Trace := forbidOf true

/-- `branch_3` (not_applicable): s, having entered x from c_s, stands at rest within x when t enters
    x moving towards it: a vehicle from the opposite direction was within x and in conflict when t's
    movement began, so t had not so yielded. -/
def branch_3Trace : Trace :=
  Build.trace 43 0 (Units.milliseconds 50) fun k t =>
    let su :=
      if k ≤ 38 then car sTrack (mm (13000 - 500 * (k : Int)), mm 900) Build.west (Units.metresPerSecond 10) (Units.degrees 0)
      else car sTrack (mm (-6500), mm 900) Build.west (Units.metresPerSecond 0) (Units.degrees 0)
    let tu :=
      if k ≤ 39 then car tTrack (mm (-12400 - 200 * (39 - (k : Int))), mm (-1750)) Build.east (Units.metresPerSecond 4) (Units.degrees 0)
      else car tTrack (mm (-12200 + 160 * ((k : Int) - 40)), mm (-1750 + 120 * ((k : Int) - 40))) (neAt ((k : Int) - 40)) (Units.metresPerSecond 4) (Units.degrees 12)
    mkOn mapB' t [su, signalling tu false]

/-- `branch_4` (violated): forbid's manoeuvre where both approaches are one-way roadway segments
    without lanes (map B): s and t each approach through the segment, their bodies touching the
    lane beside it that leaves x. -/
def branch_4Trace : Trace :=
  Build.trace 72 0 (Units.milliseconds 50) fun k t =>
    let j : Int := (k : Int) - 9
    let su :=
      if j < 0 then car sTrack (mm (49005 - 300 * j), mm 900) Build.west (Units.metresPerSecond 6) (Units.degrees 0)
      else car sTrack (mm (49005 - 300 * j - 5 * j * j), mm 900) Build.west (Units.ratio (30 + j) 5) (Units.degrees 0)
    let tu :=
      if k ≤ 1 then car tTrack (mm (-12450 + 100 * (k : Int)), mm (-900)) Build.east (Units.metresPerSecond 2) (Units.degrees 0)
      else if k = 2 then car tTrack (mm (-12200), mm (-900)) Build.east (Units.metresPerSecond 1) (Units.degrees 0)
      else if k ≤ 9 then car tTrack (mm (-12150), mm (-900)) Build.east (Units.metresPerSecond 0) (Units.degrees 0)
      else car tTrack (mm (-12150 + 80 * j), mm (-900 + 32 * j)) (neAt j) (Units.metresPerSecond 2) (Units.degrees 12)
    mkOn mapB t [su, signalling tu false]

/-- `branch_5` (compliant): three vehicles turn from c_t while s enters x at k = 70. t (track 2)
    waited at rest in x and began its turn clear of s; at s's entry it is no conflict for s. t2
    (track 3) entered x at k = 60 already turning while s, 8.45 m from x at 16.2 m/s, was on a
    collision course with it: it had not so yielded. t3 (track 4) waited at rest, then drives
    straight (yaw 0, heading change 0): it is making no left turn. t2 and t3 are both in conflict
    with s at s's entry; neither is a vehicle s owes the duty to. -/
def branch_5Trace : Trace :=
  Build.trace 72 0 (Units.milliseconds 50) fun k t =>
    let ki : Int := k
    let t1 :=
      if k ≤ 26 then car tTrack (mm (-12400 + 500 * ki), mm (-1750)) Build.east (Units.metresPerSecond 10) (Units.degrees 0)
      else if k ≤ 60 then car tTrack (mm 600, mm (-1750)) Build.east (Units.metresPerSecond 0) (Units.degrees 0)
      else car tTrack (mm (600 + 20 * (ki - 60)), mm (-1750 + 15 * (ki - 60))) (neAt (ki - 60)) (Units.ratio 1 2) (Units.degrees 12)
    let t2 :=
      if k ≤ 20 then car t2Track (mm (-26200 + 500 * ki), mm (-1750)) Build.east (Units.metresPerSecond 10) (Units.degrees 0)
      else if k ≤ 40 then car t2Track (mm (-16200), mm (-1750)) Build.east (Units.metresPerSecond 0) (Units.degrees 0)
      else if k ≤ 59 then car t2Track (mm (-16200 + 200 * (ki - 40)), mm (-1750)) Build.east (Units.metresPerSecond 4) (Units.degrees 0)
      else car t2Track (mm (-12200 + 160 * (ki - 60)), mm (-1750 + 120 * (ki - 60))) (neAt (ki - 60)) (Units.metresPerSecond 4) (Units.degrees 12)
    let t3 :=
      if k ≤ 28 then car t3Track (mm (-19000 + 500 * ki), mm (-1200)) Build.east (Units.metresPerSecond 10) (Units.degrees 0)
      else if k ≤ 60 then car t3Track (mm (-5000), mm (-1200)) Build.east (Units.metresPerSecond 0) (Units.degrees 0)
      else car t3Track (mm (-5000 + 60 * (ki - 60)), mm (-1200 + 80 * (ki - 60))) (Units.ratio 3 5, Units.ratio 4 5) (Units.metresPerSecond 2) (Units.degrees 0)
    mk t [sForbid k, signalling t1 false, signalling t2 false, signalling t3 false]

/-- `branch_6` (compliant): map B'. u (track 4) came from the east through the roadway segment
    25, entered x at k = 2 and stands at rest in x from k = 18. t (track 2) waits at rest in x and
    begins its turn at k = 31 clear of every oncoming vehicle; t2 (track 3) enters x from c_t at
    k = 30 already turning, on a collision course with the standing u: it had not so yielded. s
    waits at rest on 25 just short of x until k = 30 (no hazard to anyone), then pulls away at
    2.4 m/s² and enters x at k = 43, in conflict with t2 (1.5 m in 2.8 s) and not with t. -/
def branch_6Trace : Trace :=
  Build.trace 45 0 (Units.milliseconds 50) fun k t =>
    let ki : Int := k
    let su :=
      if k ≤ 30 then car sTrack (mm 12750, mm 2600) Build.west (Units.metresPerSecond 0) (Units.degrees 0)
      else car sTrack (mm (12750 - 3 * (ki - 30) * (ki - 30)), mm 2600) Build.west (Units.ratio (3 * (ki - 30)) 25) (Units.degrees 0)
    let u :=
      if k ≤ 18 then car t3Track (mm (13000 - 500 * ki), mm 900) Build.west (Units.metresPerSecond 10) (Units.degrees 0)
      else car t3Track (mm 4000, mm 900) Build.west (Units.metresPerSecond 0) (Units.degrees 0)
    let t1 :=
      if k ≤ 24 then car tTrack (mm (-12400 + 500 * ki), mm (-2500)) Build.east (Units.metresPerSecond 10) (Units.degrees 0)
      else if k ≤ 30 then car tTrack (mm (-400), mm (-2500)) Build.east (Units.metresPerSecond 0) (Units.degrees 0)
      else car tTrack (mm (-400 + 20 * (ki - 30)), mm (-2500 + 15 * (ki - 30))) (neAt (ki - 30)) (Units.ratio 1 2) (Units.degrees 12)
    let t2 :=
      if k ≤ 29 then car t2Track (mm (-12400 - 300 * (29 - ki)), mm (-1750)) Build.east (Units.metresPerSecond 6) (Units.degrees 0)
      else car t2Track (mm (-12200 + 288 * (ki - 30)), mm (-1750 + 84 * (ki - 30)))
        (Units.ratio (24000 - 2 * (ki - 30)) 25000, Units.ratio (7000 + 7 * (ki - 30)) 25000) (Units.metresPerSecond 6) (Units.degrees 12)
    mkOn mapB' t [su, u, signalling t1 false, signalling t2 false]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_253_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant ]

end TrafficSpecWitness.NRS_484B_253_o2
