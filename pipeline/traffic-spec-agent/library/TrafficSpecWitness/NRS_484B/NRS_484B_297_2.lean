/-
  Witnesses for NRS_484B_297_2.

  Geometry (metres, +x east, +y north): highway h (region 10) spans x 0..100, y -40..10. On it:
  shoulder S (12) y -3..0, lane L (11) y 0..4, bicycle lane B (13) y 4..6, each with designated
  direction east. Sidewalk F (14) lies on h at y -38..-36, far (> 30 m) beyond p.sidewalk_reach
  (12 m) from any walking pedestrian; sidewalk W (15) lies on h at y 7..9, under 5 m from a
  pedestrian in L (idle only). The pedestrian (track 1, half extent 0.3 × 0.3 × 0.9 m) walks at
  1.5 m/s, well above p.halt_speed_tolerance (0.1 m/s), exactly along or across the axis
  (cosine 1 or 0 against p.pedestrian_along_way_tolerance 0.87). Three instants, 1 s apart.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_297_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_297_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 10 .highway (m 0) (m (-40)) (m 100) (m 10)

def laneL : Structure :=
  { Build.lane 11 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] Build.east with
      ways := some [10] }

def shoulderS : Structure :=
  { Build.rect 12 .shoulder (m 0) (m (-3)) (m 100) (m 0) with
      lane := some { direction := some Build.east }
      ways := some [10] }

def bikeB : Structure :=
  { Build.rect 13 .bicycleLaneOrPath (m 0) (m 4) (m 100) (m 6) with
      lane := some { direction := some Build.east }
      ways := some [10] }

def farSidewalk : Structure :=
  { Build.rect 14 .sidewalk (m 0) (m (-38)) (m 100) (m (-36)) with ways := some [10] }

def nearSidewalk : Structure :=
  { Build.rect 15 .sidewalk (m 0) (m 7) (m 100) (m 9) with ways := some [10] }

def structuresWith (sidewalk : Structure) : List Structure :=
  [highway, laneL, shoulderS, bikeB, sidewalk]

def speed : Q := cm 150

/-- The pedestrian at instant k, starting at (x0, y0) and walking in `heading` at 1.5 m/s. -/
def ped (k : Nat) (x0 y0 : Q) (heading : Vec) : RoadUser :=
  let d := Q.mul (Q.ofInt (Int.ofNat k)) speed
  Build.user 1 [.pedestrian] (Q.add x0 (Q.mul heading.1 d), Q.add y0 (Q.mul heading.2 d))
    heading speed (cm 30, cm 30, cm 90)

def walkTrace (x0 y0 : Q) (heading : Vec) (sidewalk : Structure) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ped k x0 y0 heading] (structuresWith sidewalk) []

/-- `forbid` (violated): s (ru.aggregate pedestrian) overlaps lane L lying on highway h and moves along L in L's lane_direction (with the traffic), its speed well above p.halt_speed_tolerance; no sidewalk lies on h within p.sidewalk_reach of s. -/
def forbidTrace : Trace := walkTrace (m 40) (m 2) Build.east farSidewalk

/-- `permit` (compliant): as in forbid, but s moves along L against L's lane_direction, facing the traffic L carries; no other road user is in the scene. -/
def permitTrace : Trace := walkTrace (m 60) (m 2) Build.west farSidewalk

/-- `idle` (not_applicable): s walks along lane L of highway h in L's lane_direction; sidewalk W lies on h a few metres from s's body, within p.sidewalk_reach. -/
def idleTrace : Trace := walkTrace (m 40) (m 2) Build.east nearSidewalk

/-- `blind` (unknown): as in forbid, but L's lane_direction is not observed, so whether s walks along L, and against it, is unknown. -/
def blindTrace : Trace := walkTrace (m 40) (m 2) Build.east farSidewalk

/-- `branch_1` (compliant): no sidewalk on highway h within p.sidewalk_reach; s overlaps shoulder S lying on h and moves along S against S's lane_direction. -/
def branch_1Trace : Trace := walkTrace (m 60) (cm (-150)) Build.west farSidewalk

/-- `branch_2` (not_applicable): no sidewalk on highway h within p.sidewalk_reach; s crosses lane L of h at right angles to L's lane_direction: s does not walk along the highway. -/
def branch_2Trace : Trace := walkTrace (m 50) (cm 50) Build.north farSidewalk

/-- `branch_3` (violated): no sidewalk on h within reach; s walks along bicycle lane B with B's direction. -/
def branch_3Trace : Trace := walkTrace (m 40) (m 5) Build.east farSidewalk

/-- `branch_4` (violated): no sidewalk on h within reach; s walks along shoulder S with S's direction. -/
def branch_4Trace : Trace := walkTrace (m 40) (cm (-150)) Build.east farSidewalk

/-- `branch_5` (compliant): no sidewalk on h within reach; s walks along bicycle lane B against B's direction. -/
def branch_5Trace : Trace := walkTrace (m 60) (m 5) Build.west farSidewalk

/-- A second way h2 (region 20, x 0..100, y 3..20) whose lane L2 (21, y 3.5..6.5, direction west)
    overlaps lane L of h; no sidewalk lies on h2. -/
def highway2 : Structure := Build.rect 20 .highway (m 0) (m 3) (m 100) (m 20)

def lane2 : Structure :=
  { Build.lane 21 [(m 0, cm 350), (m 100, cm 350), (m 100, cm 650), (m 0, cm 650)] Build.west with
      ways := some [20] }

/-- `branch_6` (compliant): s walks east at y 3.75 over both L (on h, direction east) and L2 (on h2,
    direction west); sidewalk W on h lies under 3 m from s, none on h2. The rule applies through h2,
    s faces L2's traffic; L, on h where a sidewalk is provided, raises no duty though s walks with it. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ped k (m 40) (cm 375) Build.east]
      [highway, laneL, nearSidewalk, highway2, lane2] []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_297_2"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant ]

end TrafficSpecWitness.NRS_484B_297_2
