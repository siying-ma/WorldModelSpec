/-
  Witnesses for NRS_484B_400_2a.

  Geometry (+x east, +y north, metres). Highway h1 (101) runs north–south, x ∈ [−8, 8], y ∈ [−50, 50];
  highway h2 (102) runs east–west, x ∈ [−50, 50], y ∈ [−4, 4]. They cross at intersection i (110),
  x ∈ [−8, 8], y ∈ [−4, 4], which lies on both. South of i, h1 carries two northbound lanes entering
  i — 121 (ordinal 1, x ∈ [0, 4], beside the centre line x = 0) and 122 (ordinal 2, x ∈ [4, 8]) —
  and two southbound lanes leaving it (123 x ∈ [−4, 0], 124 x ∈ [−8, −4]), recorded as entering no
  intersection. h2 carries an eastbound lane 131 (x ∈ [−50, −8], y ∈ [−4, −1]) and a westbound lane
  132 (x ∈ [8, 50], y ∈ [1, 4]), both entering i. In `branch_1` a median 140 (x ∈ [8, 50],
  y ∈ [−1, 1]) lies on h2. In `branch_2` h1 has one lane each way (SB 123 x ∈ [−6, −2], NB 121
  x ∈ [2, 6]) around a centre turn lane 125 (x ∈ [−2, 2]) entering i. In `branch_3` a third
  highway h3 (103, x ∈ [60, 120], y ∈ [60, 68]), meeting neither h1 nor i, is divided by a median 141.

  Vehicle x (track 1, a motor vehicle, half-extents 2.5 × 1 × 0.75 m) drives north at 7 m/s; it is
  observed at t = 0, 1, 2 s with its centre at y = −12 (wholly in its lane), y = −5 (body across the
  lane end y = −4 and i: the entry, rise of occupancy of i) and y = 2 (inside i). Its centre is at
  x = 6 (lane 122), x = 2 (lane 121) or x = 0 (centre turn lane 125). Occupancy is derived from the
  footprint. int.turn_left is declared for x at i in every scene (false in `idle`). The directions
  are axis-aligned, so their dot product is exactly −1, below −0.866 by a clear margin.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_400_2a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_400_2a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

def h1 : RegionId := 101
def h2 : RegionId := 102
def iX : RegionId := 110

/-- A rectangular box polygon from integer-metre corners. -/
def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

/-- A lane on a way, with its place among the lanes of its direction and the intersection it enters
    (`none`: recorded as entering none). -/
def laneOn (id : RegionId) (b : List Vec) (d : Vec) (left right : Option RegionId) (ord cnt : Nat)
    (enters : Option RegionId) (way : RegionId) : Structure :=
  { Build.lane id b d left right (some ord) (some cnt) none enters enters.isNone with ways := some [way] }

def highways : List Structure :=
  [ Build.rect h1 .highway (m (-8)) (m (-50)) (m 8) (m 50)
  , Build.rect h2 .highway (m (-50)) (m (-4)) (m 50) (m 4)
  , { Build.rect iX .intersection (m (-8)) (m (-4)) (m 8) (m 4) with ways := some [h1, h2] } ]

def crossLanes : List Structure :=
  [ laneOn 131 (box (-50) (-4) (-8) (-1)) Build.east none none 1 1 (some iX) h2
  , laneOn 132 (box 8 1 50 4) Build.west none none 1 1 (some iX) h2 ]

/-- h1 with two lanes each way. -/
def twoLaneH1 : List Structure :=
  [ laneOn 121 (box 0 (-50) 4 (-4)) Build.north none (some 122) 1 2 (some iX) h1
  , laneOn 122 (box 4 (-50) 8 (-4)) Build.north (some 121) none 2 2 (some iX) h1
  , laneOn 123 (box (-4) (-50) 0 (-4)) Build.south none (some 124) 1 2 none h1
  , laneOn 124 (box (-8) (-50) (-4) (-4)) Build.south (some 123) none 2 2 none h1 ]

/-- h1 with one lane each way around a centre turn lane entering i. -/
def ctlH1 : List Structure :=
  [ laneOn 121 (box 2 (-50) 6 (-4)) Build.north none none 1 1 (some iX) h1
  , laneOn 123 (box (-6) (-50) (-2) (-4)) Build.south none none 1 1 none h1
  , { id := 125, kind := .centreTurnLane, boundary := some (box (-2) (-50) 2 (-4))
      lane := some { entersIntersection := some iX }, ways := some [h1] } ]

def median : Structure := { Build.rect 140 .medianOrDivider (m 8) (m (-1)) (m 50) (m 1) with ways := some [h2] }

/-- A divided highway h3 (103) elsewhere, meeting neither h1 nor i, with its median 141. -/
def dividedElsewhere : List Structure :=
  [ Build.rect 103 .highway (m 60) (m 60) (m 120) (m 68)
  , { Build.rect 141 .medianOrDivider (m 60) (m 63) (m 120) (m 65) with ways := some [103] } ]

/-- The vehicle's centre y at the three instants. -/
def yAt (k : Nat) : Int := if k == 0 then -12 else if k == 1 then -5 else 2

/-- A trace of x driving north at lateral position `xc` into i, over the given structures. -/
def approach (xc : Int) (structures : List Structure) (turnLeft : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m xc, m (yAt k)) Build.north (Units.metresPerSecond 7) (cm 250, m 1, cm 75) ]
      structures
      []
      (intents := [{ vehicle := 1, target := iX, values := [("int.turn_left", turnLeft)] }])

/-- `forbid` (violated): Two undivided two-way highways cross at i; x's direction has two lanes; int.turn_left is declared for x at i; x enters i from the lane of ordinal 2 (the right lane). -/
def forbidTrace : Trace := approach 6 (highways ++ twoLaneH1 ++ crossLanes) true

/-- `permit` (compliant): Same; x enters i from the lane of ordinal 1, beside the centre line. -/
def permitTrace : Trace := approach 2 (highways ++ twoLaneH1 ++ crossLanes) true

/-- `idle` (not_applicable): Same roads; int.turn_left is declared false for x at i (the plan is straight through); x enters from the lane of ordinal 2. -/
def idleTrace : Trace := approach 6 (highways ++ twoLaneH1 ++ crossLanes) false

/-- `blind` (unknown): As in forbid, but st.lane_adjacency is not observed for x's lane. -/
def blindTrace : Trace := approach 6 (highways ++ twoLaneH1 ++ crossLanes) true

/-- `branch_1` (not_applicable): The crossing highway is divided by a median (st.median_or_divider on it): not both highways are two-directional. -/
def branch_1Trace : Trace := approach 6 (highways ++ twoLaneH1 ++ crossLanes ++ [median]) true

/-- `branch_2` (compliant): x approaches i from a centre turn lane entering i, int.turn_left declared. -/
def branch_2Trace : Trace := approach 0 (highways ++ ctlH1 ++ crossLanes) true

/-- `branch_3` (violated): as in forbid, with a divided highway elsewhere (its median on it) that
    does not meet i: only the highways meeting at i must be two-directional, and only a median on
    them makes one divided. -/
def branch_3Trace : Trace := approach 6 (highways ++ twoLaneH1 ++ crossLanes ++ dividedElsewhere) true

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_400_2a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_400_2a
