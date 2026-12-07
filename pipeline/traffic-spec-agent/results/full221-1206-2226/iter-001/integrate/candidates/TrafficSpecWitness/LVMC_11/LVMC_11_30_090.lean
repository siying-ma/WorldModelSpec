/-
  Witnesses for LVMC_11_30_090.

  Geometry (metres, +x east, +y north; every figure here is the witness's own):
    highway h (10): x ∈ [-60, 60], y ∈ [-20, 20]
    roadway r (20): x ∈ [-60, 60], y ∈ [-8, 8], on h
    lane l1 (21): y ∈ [-7, 0], direction east; lane l2 (22): y ∈ [0, 7], direction west; on h
    sidewalk w (30): y ∈ [8, 11], on h (absent in `idle`)
    pedestrian s (track 1): half-extent 0.3 × 0.3 × 0.9 m, 1 m/s, three instants 1 s apart.
  In `forbid` s walks east at y = 3.5 inside l2 (body y ∈ [3.2, 3.8]): 4.2 m from the sidewalk
  (reach 12 m), motion along the lane's axis (|cos| = 1 ≥ 0.87). In `permit` s walks north
  across l2 (cos = 0). Speed 1 m/s is far above the 0.1 m/s standstill tolerance.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_090
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_090

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

def highwayH : Structure := Build.rect 10 .highway (m (-60)) (m (-20)) (m 60) (m 20)
def highwayH2 : Structure := Build.rect 11 .highway (m (-60)) (m 100) (m 60) (m 140)

def roadwayR (way : Nat) : Structure :=
  { Build.rect 20 .roadway (m (-60)) (m (-8)) (m 60) (m 8) with ways := some [way] }

def laneL1 : Structure :=
  { Build.lane 21 [(m (-60), m (-7)), (m 60, m (-7)), (m 60, m 0), (m (-60), m 0)] Build.east
    with ways := some [10] }
def laneL2 : Structure :=
  { Build.lane 22 [(m (-60), m 0), (m 60, m 0), (m 60, m 7), (m (-60), m 7)] Build.west
    with ways := some [10] }

/-- The sidewalk beside the roadway, on way `way`, from y0 to y1. -/
def sidewalk (way : Nat) (y0 y1 : Int) : Structure :=
  { Build.rect 30 .sidewalk (m (-60)) (m y0) (m 60) (m y1) with ways := some [way] }

def baseStructures (sw : List Structure) : List Structure :=
  [highwayH, roadwayR 10, laneL1, laneL2] ++ sw

/-- A pedestrian walking east at height `y` (centimetres), 1 m/s. -/
def walkerEast (classes : List RoadUserClass) (k : Nat) (yCm : Int) : RoadUser :=
  Build.user 1 classes (m (-2 + (k : Int)), cm yCm) Build.east (Units.metresPerSecond 1) pedExtent

/-- `forbid` (violated): Way h has roadway r and a sidewalk beside it, well within the sidewalk reach of pedestrian s. s walks in a lane of r along the lane's axis. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ walkerEast [.pedestrian] k 350 ]
      (baseStructures [sidewalk 10 8 11])
      [ ]

/-- `permit` (compliant): As forbid, but s walks across the lane at right angles to it. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.pedestrian] (m 0, cm (350 + 100 * (k : Int))) Build.north
          (Units.metresPerSecond 1) pedExtent ]
      (baseStructures [sidewalk 10 8 11])
      [ ]

/-- `idle` (not_applicable): Pedestrian s walks along a lane of r; no sidewalk lies on h. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ walkerEast [.pedestrian] k 350 ]
      (baseStructures [])
      [ ]

/-- `blind` (unknown): As forbid, but the sidewalk's outline is not recorded: whether it lies within the reach of s cannot be decided. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ walkerEast [.pedestrian] k 350 ]
      (baseStructures [sidewalk 10 8 11])
      [ ]

/-- `branch_1` (not_applicable): as forbid, but the sidewalk of h lies 30 m from s, beyond the reach. -/
def branch1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ walkerEast [.pedestrian] k 350 ]
      (baseStructures [sidewalk 10 34 37])
      [ ]

/-- `branch_2` (not_applicable): as forbid, but the sidewalk beside r lies on another way h2. -/
def branch2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ walkerEast [.pedestrian] k 350 ]
      (baseStructures [highwayH2, sidewalk 11 8 11])
      [ ]

/-- `branch_3` (not_applicable): s walks east along the sidewalk, not upon the roadway. -/
def branch3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ walkerEast [.pedestrian] k 950 ]
      (baseStructures [sidewalk 10 8 11])
      [ ]

/-- `branch_4` (compliant): s walks east on the roadway's edge strip outside every lane. -/
def branch4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ walkerEast [.pedestrian] k 750 ]
      (baseStructures [sidewalk 10 8 11])
      [ ]

/-- `branch_5` (not_applicable): as forbid, but the road user is a bicycle, no pedestrian. -/
def branch5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ walkerEast [.bicycle] k 350 ]
      (baseStructures [sidewalk 10 8 11])
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_090"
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
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .compliant
  , witness "branch_5" branch5Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_090
