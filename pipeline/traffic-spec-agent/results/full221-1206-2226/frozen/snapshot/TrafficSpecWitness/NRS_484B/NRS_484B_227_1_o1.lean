/-
  Witnesses for NRS_484B_227_1_o1.

  Geometry (the witness's own figures, nowhere in the rule):
  - The divided highway 10 is the box x 0..200 m, y -12..12 m. On it (`ways := [10]`): the
    eastbound (right-hand for an eastbound vehicle) roadway 11 at y -10..-2, the median 13 at
    y -2..2, the westbound roadway 12 at y 2..10; lane 14 fills roadway 11 heading east, lane 15
    fills roadway 12 heading west. Roadways carry a direction (east / west) where the scene says so.
  - The undivided highway (idle) has one roadway 11 at y -8..8 with lane 14 (y -8..0, east) and
    lane 15 (y 0..8, west), and no median.
  - s (track 1) is a motor vehicle, half-extents 2.5 × 1 × 1 m, travelling at 20 m/s (5 m/s in the
    intersection branch) along x, three observations one second apart, its position following its
    velocity. 20 m/s is far above the 0.1 m/s speed tolerance, and its motion is exactly along or
    exactly against the lanes (cosine 1 against the 0.9 alignment tolerance).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_227_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- A structure lying on the highway 10. -/
def onHw (st : Structure) : Structure := { st with ways := some [10] }

/-- A roadway, directed where `dir` is given. -/
def roadway (id : RegionId) (y0 y1 : Q) (dir : Option Vec) : Structure :=
  onHw { Build.rect id .roadway (m 0) y0 (m 200) y1 with
         lane := dir.map fun d => { direction := some d } }

/-- The divided highway: roadways directed or not, the westbound lane ending at `laneNEnd`,
    the median's opening, and an intersection where `withIntersection`. -/
def dividedMap (roadwaysDirected : Bool) (laneNEnd : Int) (opening : Bool)
    (withIntersection : Bool) : List Structure :=
  [ Build.rect 10 .highway (m 0) (m (-12)) (m 200) (m 12)
  , roadway 11 (m (-10)) (m (-2)) (if roadwaysDirected then some Build.east else none)
  , roadway 12 (m 2) (m 10) (if roadwaysDirected then some Build.west else none)
  , onHw { Build.rect 13 .medianOrDivider (m 0) (m (-2)) (m 200) (m 2) with opening := some opening }
  , onHw (Build.lane 14 (box (m 0) (m (-10)) (m 200) (m (-2))) Build.east)
  , onHw (Build.lane 15 (box (m 0) (m 2) (m laneNEnd) (m 10)) Build.west) ]
  ++ (if withIntersection then [onHw (Build.rect 16 .intersection (m 100) (m (-12)) (m 130) (m 12))] else [])

/-- s, a motor vehicle at (x, y) heading east at `speed` m/s. -/
def sAt (x y : Q) (speed : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) Build.east (Units.metresPerSecond speed) (cm 250, m 1, m 1)

/-- `forbid` (violated): On a divided highway, s drives on the left-hand roadway, moving against the designated direction of the lane it occupies, away from any intersection or opening. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (m (50 + 20 * (k : Int))) (m 6) 20 ]
      (dividedMap false 200 false false)
      [ ]

/-- `permit` (compliant): s drives on the right-hand roadway of the divided highway, moving with its lanes' direction. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (m (50 + 20 * (k : Int))) (m (-6)) 20 ]
      (dividedMap true 200 false false)
      [ ]

/-- `idle` (not_applicable): s drives on an undivided two-way highway: no median or divider lies on it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (m (50 + 20 * (k : Int))) (m (-4)) 20 ]
      [ Build.rect 10 .highway (m 0) (m (-12)) (m 200) (m 12)
      , roadway 11 (m (-8)) (m 8) none
      , onHw (Build.lane 14 (box (m 0) (m (-8)) (m 200) (m 0)) Build.east)
      , onHw (Build.lane 15 (box (m 0) (m 0) (m 200) (m 8)) Build.west) ]
      [ ]

/-- `blind` (unknown): On the divided highway, s moves along a lane whose designated direction is not recorded. -/
def blindTrace : Trace := permitTrace

/-- `branch_1` (violated): s drives against the left-hand roadway's direction where no lane is
    mapped (the westbound lane ends at x 100): the roadway itself decides. -/
def branch1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (m (140 + 20 * (k : Int))) (m 6) 20 ]
      (dividedMap true 100 false false)
      [ ]

/-- `branch_2` (compliant): s, eastbound, straddles the median through its opening and the
    westbound lane: the opening exception meets the duty. -/
def branch2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (m (50 + 20 * (k : Int))) (cm 250) 20 ]
      (dividedMap true 200 true false)
      [ ]

/-- `branch_3` (compliant): s moves east on the westbound side inside the intersection: the
    intersection exception meets the duty. -/
def branch3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (m (105 + 5 * (k : Int))) (m 6) 5 ]
      (dividedMap true 200 false true)
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_227_1_o1"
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
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_3" branch3Trace .compliant ]

end TrafficSpecWitness.NRS_484B_227_1_o1
