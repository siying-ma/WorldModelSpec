/-
  Witnesses for NRS_484B_627_1b.

  Geometry (every figure the witness's own, none in the rule). A straight eastbound highway
  (region 100, x 0…600 m, y 0…11 m). Two-lane layout: left lane 11 (y 3.5…7 m, ordinal 1 of 2,
  right neighbour 12, broken white marking on its right) and right lane 12 (y 0…3.5 m, ordinal 2
  of 2, left neighbour 11, broken white marking on its left), both eastbound and on highway 100.
  The outer edge lines (solid yellow left of lane 11, solid white right of lane 12) are recorded
  too, so that in `blind`, with the adjacency masked, only the adjacency leaves the marking test
  undecided. A maximum speed limit sign 30 of 25 m/s governs the lanes. Cars are 5 m × 2 m.

  The subject (track 1) drives at 10 m/s, far below 25 − 4.5 = 20.5 m/s; the follower (track 2)
  drives at 10 m/s 12 m behind (centre to centre), a surface gap of 7 m against the 20 m that
  10 m/s × 2 s allows. Instants are 1 s apart.

  branch_1 adds a 12 m truck (track 3) at 6 m/s in the right lane, which the subject draws
  abreast of from t = 3 s to t = 7 s of an 11 s trace, so the pass manoeuvre window (10 s) covers
  every instant, the early ones only ahead and the late ones only behind.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_627_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_627_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- A rectangular strip along the highway between two ordinates. -/
def strip (y0 y1 : Q) : List Vec := [(m 0, y0), (m 600, y0), (m 600, y1), (m 0, y1)]

/-- A lane on highway 100, with its lane record adjusted. -/
def onHighway (st : Structure) (f : LaneInfo → LaneInfo := id) : Structure :=
  { st with ways := some [100], lane := st.lane.map f }

def highway : Structure := Build.rect 100 .highway (m 0) (m 0) (m 600) (m 11)

def laneL : Structure :=
  onHighway (Build.lane 11 (strip (cm 350) (m 7)) Build.east none (some 12) (some 1) (some 2))
    fun li => { li with markingLeft := some (.solid, .yellow), markingRight := some (.broken, .white) }

def laneR : Structure :=
  onHighway (Build.lane 12 (strip (m 0) (cm 350)) Build.east (some 11) none (some 2) (some 2))
    fun li => { li with markingLeft := some (.broken, .white), markingRight := some (.solid, .white) }

def twoLanes : List Structure := [highway, laneL, laneR]

def sign (governs : List RegionId) : Device :=
  Build.speedLimit 30 governs (mps 25) .maximum

def car (track : TrackId) (x y : Q) (v : Q) : RoadUser :=
  Build.user track [.motorVehicle] (x, y) Build.east v (cm 250, m 1, cm 75)

def truck (track : TrackId) (x y : Q) (v : Q) : RoadUser :=
  Build.user track [.truck] (x, y) Build.east v (m 6, cm 125, cm 150)

/-- The slow subject at ordinate `y` and its close follower at ordinate `yf`, at instant `k`. -/
def slowPair (k : Nat) (y yf : Q) : List RoadUser :=
  [ car 1 (m (100 + 10 * (k : Int))) y (mps 10)
  , car 2 (m (88 + 10 * (k : Int))) yf (mps 10) ]

/-- `forbid` (violated): A car travels in the left lane of a highway with two marked lanes in its direction (broken white marking between them), well below the posted maximum limit governing the lane; another car follows it closely in that lane; no vehicle is anywhere near to be passed. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (slowPair k (cm 525) (cm 525))
      twoLanes
      [sign [11, 12]]

/-- `permit` (compliant): The same slow car with the same close follower travels in the right lane (no right neighbour) of the two marked lanes. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (slowPair k (cm 175) (cm 175))
      twoLanes
      [sign [11, 12]]

/-- `idle` (not_applicable): The car travels in the left lane at the posted limit, with no road user following it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (100 + 25 * (k : Int))) (cm 525) (mps 25) ]
      twoLanes
      [sign [11, 12]]

/-- `blind` (unknown): As in forbid, but the source does not record the lane adjacency (neighbours, ordinal, count) of the lane the car occupies. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (slowPair k (cm 525) (cm 525))
      twoLanes
      [sign [11, 12]]

/-- `branch_1` (compliant): As in forbid, but the slow car is drawing past a still slower moving truck in the right lane. -/
def branch_1Trace : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (slowPair k (cm 525) (cm 525) ++ [truck 3 (m (120 + 6 * (k : Int))) (cm 175) (mps 6)])
      twoLanes
      [sign [11, 12]]

def laneSingle : Structure :=
  onHighway (Build.lane 13 (strip (m 0) (cm 350)) Build.east none none (some 1) (some 1))

/-- `branch_2` (not_applicable): As in forbid, but the highway has only one lane in the car's direction. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (slowPair k (cm 175) (cm 175))
      [highway, laneSingle]
      [sign [13]]

/-- `branch_3` (not_applicable): As in forbid, but a speed limit beacon governing the lanes is dark:
    the posted limit is not in effect, so slowness against it is not shown. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (slowPair k (cm 525) (cm 525))
      twoLanes
      [sign [11, 12], { Build.device 31 .speedLimitBeacon [11, 12] with flashing := some false }]

def laneA : Structure :=
  onHighway (Build.lane 21 (strip (m 7) (cm 1050)) Build.east none (some 22) (some 1) (some 3))
def laneM : Structure :=
  onHighway (Build.lane 22 (strip (cm 350) (m 7)) Build.east (some 21) (some 23) (some 2) (some 3))
    fun li => { li with markingLeft := some (.broken, .white), markingRight := some (.none, .white) }
def laneB : Structure :=
  onHighway (Build.lane 23 (strip (m 0) (cm 350)) Build.east (some 22) none (some 3) (some 3))

/-- `branch_4` (violated): Three lanes in the car's direction; the slow car with its close follower
    is in the middle lane, clearly marked only on its left side. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (slowPair k (cm 525) (cm 525))
      [highway, laneA, laneM, laneB]
      [sign [21, 22, 23]]

/-- `branch_5` (violated): As in forbid, but the slow car straddles the lane line, on the right lane
    and on the left lane at once; its follower is in the left lane. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (slowPair k (cm 350) (cm 525))
      twoLanes
      [sign [11, 12]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_627_1b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 2000))
  , witness "permit" permitTrace .compliant (window := some (0, 2000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 2000))
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"] (window := some (0, 2000))
  , witness "branch_1" branch_1Trace .compliant (window := some (0, 10000))
  , witness "branch_2" branch_2Trace .notApplicable (window := some (0, 2000))
  , witness "branch_3" branch_3Trace .notApplicable (window := some (0, 2000))
  , witness "branch_4" branch_4Trace .violated (window := some (0, 2000))
  , witness "branch_5" branch_5Trace .violated (window := some (0, 2000)) ]

end TrafficSpecWitness.NRS_484B_627_1b
