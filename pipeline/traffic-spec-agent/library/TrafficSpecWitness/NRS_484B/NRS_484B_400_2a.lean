/-
  Witnesses for NRS_484B_400_2a.

  Geometry (the witness's own figures; none appears in the rule). +x east, +y north.
  - Intersection x (region 10): the square [-10, 10] × [-10, 10], lying on both highways.
  - Highway 20 runs east–west over [-100, 100] × [-15, 15]; highway 21 north–south over
    [-15, 15] × [-100, 100]. Both two-way and undivided unless a branch adds a structure.
  - On highway 20, west of x, two eastbound lanes entering x: 31 over y ∈ [-5, 0] (ordinal 1, beside
    the centreline y = 0, right neighbour 32) and 32 over y ∈ [-10, -5] (ordinal 2, left neighbour
    31). East of x, two westbound lanes entering x: 41 over y ∈ [0, 5] (ordinal 1) and 42 over
    y ∈ [5, 10] (ordinal 2).
  - s (track 1), a motor vehicle 4 m long and 2 m wide, heads east at 8 m/s; its centre is at
    x = -18, -10, -2 at t = 0, 1, 2 s. At t = 0 its body ([-20, -16]) lies on its lane only; at
    t = 1 s ([-12, -8]) it overlaps both its lane and x: it enters x there; at t = 2 s it lies in x.
    Its lateral centre is y = -7.5 (lane 32, ordinal 2) or y = -2.5 (lane 31, ordinal 1); its body
    stays 1.5 m clear of the lane edges.
  - Every scene declares s's intention at x: a left turn (true), or not a left turn (idle).
  - branch_1 adds a one-way roadway (60) on highway 21 north of x; branch_2 a median (50) on
    highway 20 west of x, along the centreline.
  - branch_3 / branch_4 (s in lane 31) add a second intersection 11 over [-10, 10] × [-4, -1],
    lying on highway 22 only ([-100, 10] × [-4, 3]), with its approach lanes 33 (y ∈ [-4, -1],
    ordinal 2) and 34 (y ∈ [-1, 2], ordinal 1); s's body (y ∈ [-3.5, -1.5]) overlaps lane 33 beside
    lane 31 and enters 11 together with x at t = 1 s. Highway 22 carries a median (51, branch_3) or
    a one-way roadway (61, branch_4) over [-100, -10] × [2, 3], so 11 is not selected: these test
    the obligation's restatement of the two-directional condition.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_400_2a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_400_2a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def onWays (st : Structure) (ws : List RegionId) : Structure := { st with ways := some ws }

/-- The intersection, the two highways and the four lanes of highway 20. -/
def structuresBase : List Structure :=
  [ onWays (Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10)) [20, 21]
  , Build.rect 20 .highway (m (-100)) (m (-15)) (m 100) (m 15)
  , Build.rect 21 .highway (m (-15)) (m (-100)) (m 15) (m 100)
  , onWays (Build.lane 31 (box (m (-100)) (m (-5)) (m (-10)) (m 0)) Build.east
      (right := some 32) (ordinal := some 1) (count := some 2) (enters := some 10)) [20]
  , onWays (Build.lane 32 (box (m (-100)) (m (-10)) (m (-10)) (m (-5))) Build.east
      (left := some 31) (ordinal := some 2) (count := some 2) (enters := some 10)) [20]
  , onWays (Build.lane 41 (box (m 10) (m 0) (m 100) (m 5)) Build.west
      (right := some 42) (ordinal := some 1) (count := some 2) (enters := some 10)) [20]
  , onWays (Build.lane 42 (box (m 10) (m 5) (m 100) (m 10)) Build.west
      (left := some 41) (ordinal := some 2) (count := some 2) (enters := some 10)) [20] ]

/-- A one-way roadway on highway 21, north of x. -/
def oneWayRoadway : Structure :=
  onWays (Build.rect 60 .oneWayRoadway (m (-10)) (m 10) (m 10) (m 100)) [21]

/-- A median on highway 20, west of x, along the centreline. -/
def median : Structure :=
  onWays (Build.rect 50 .medianOrDivider (m (-100)) (m 0) (m (-10)) (m 1)) [20]

/-- s's centre along x at each observation. -/
def posX (k : Nat) : Q :=
  match k with
  | 0 => m (-18)
  | 1 => m (-10)
  | _ => m (-2)

def laneOrdinal2Y : Q := cm (-750)
def laneOrdinal1Y : Q := cm (-250)

def subjectAt (k : Nat) (y : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (posX k, y) Build.east (Units.metresPerSecond 8) (m 2, m 1, m 1)

def intentAt (left : Bool) : DeclaredIntent :=
  { vehicle := 1, target := 10, values := [("int.left_turn", left)] }

def mkTrace (y : Q) (left : Bool) (extra : List Structure) (moreIntents : List DeclaredIntent := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subjectAt k y] (structuresBase ++ extra) []
      (intents := intentAt left :: moreIntents)

/-- A second intersection (11) overlapping x, on highway 22 only, entered by s at the same
    observation through lane 33 (ordinal 2, left neighbour 34), which s's body overlaps beside
    lane 31. -/
def secondApproach : List Structure :=
  [ onWays (Build.rect 11 .intersection (m (-10)) (m (-4)) (m 10) (m (-1))) [22]
  , Build.rect 22 .highway (m (-100)) (m (-4)) (m 10) (m 3)
  , onWays (Build.lane 33 (box (m (-100)) (m (-4)) (m (-10)) (m (-1))) Build.east
      (left := some 34) (ordinal := some 2) (count := some 2) (enters := some 11)) [22]
  , onWays (Build.lane 34 (box (m (-100)) (m (-1)) (m (-10)) (m 2)) Build.east
      (right := some 33) (ordinal := some 1) (count := some 2) (enters := some 11)) [22] ]

/-- A median on highway 22. -/
def median22 : Structure :=
  onWays (Build.rect 51 .medianOrDivider (m (-100)) (m 2) (m (-10)) (m 3)) [22]

/-- A one-way roadway on highway 22. -/
def oneWay22 : Structure :=
  onWays (Build.rect 61 .oneWayRoadway (m (-100)) (m 2) (m (-10)) (m 3)) [22]

def intentSecond : DeclaredIntent :=
  { vehicle := 1, target := 11, values := [("int.left_turn", true)] }

/-- `forbid` (violated): Both highways at x are two-way and undivided with two lanes per direction; s, declared to intend a left turn at x, enters x from the right lane (ordinal 2). -/
def forbidTrace : Trace := mkTrace laneOrdinal2Y true []

/-- `permit` (compliant): As forbid, but s enters x from the lane of ordinal 1 beside the centreline. -/
def permitTrace : Trace := mkTrace laneOrdinal1Y true []

/-- `idle` (not_applicable): s enters x declared to turn right: no left-turn intention at x. -/
def idleTrace : Trace := mkTrace laneOrdinal2Y false []

/-- `blind` (unknown): As forbid, but the ordinal of s's approach lane is unobserved. -/
def blindTrace : Trace := mkTrace laneOrdinal2Y true []

/-- `branch_1` (not_applicable): The intersecting highway is a one-way roadway: not both highways are two-directional. -/
def branch_1Trace : Trace := mkTrace laneOrdinal2Y true [oneWayRoadway]

/-- `branch_2` (not_applicable): s's highway is divided by a median at x. -/
def branch_2Trace : Trace := mkTrace laneOrdinal2Y true [median]

/-- `branch_3` (compliant): s enters x from lane 31 (ordinal 1) intending a left turn, and at the
    same observation enters a second intersection 11, also declared a left-turn target, through lane
    33 (ordinal 2); 11 lies only on highway 22, which a median divides: 11 is not selected, so its
    approach owes nothing, and the approach to x complies. -/
def branch_3Trace : Trace := mkTrace laneOrdinal1Y true (secondApproach ++ [median22]) [intentSecond]

/-- `branch_4` (compliant): as branch_3, but highway 22 is not two-directional because a one-way
    roadway lies on it instead of a median. -/
def branch_4Trace : Trace := mkTrace laneOrdinal1Y true (secondApproach ++ [oneWay22]) [intentSecond]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_400_2a"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant ]

end TrafficSpecWitness.NRS_484B_400_2a
