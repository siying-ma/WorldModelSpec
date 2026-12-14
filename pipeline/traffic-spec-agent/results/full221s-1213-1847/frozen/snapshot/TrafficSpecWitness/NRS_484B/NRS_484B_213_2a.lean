/-
  Witnesses for NRS_484B_213_2a.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - A two-way road along x from −100 m to 500 m: lane 10 (eastbound, direction east) spans
    y ∈ [0, 4], lane 11 (westbound, direction west) spans y ∈ [4, 8]. Both lanes carry the sight
    distance of the scene: 100 m (short) or 500 m (long); in `blind` none is recorded.
  - The subject (track 1, a motor vehicle, half-extent 2 m × 1 m × 1 m) drives east at 20 m/s,
    at x = 0, 20, 40 m over three instants one second apart: in lane 11 (y = 6, against its
    direction) or in lane 10 (y = 2, with it). With the reading's passing sight time of 11 s the
    hazard distance is 220 m: 100 m is well below it, 500 m well above.
  - The crest (region 30) spans x ∈ [140, 160], y ∈ [0, 8], reference point (150, 4): at most
    ~138 m ahead of the subject's body, inside the 220 m bound, and ahead of its eastward motion.
  - The road's curvature at the subject is 0 (straight) except in `branch_2`, where it is
    0.01 /m, ten times the 0.001 /m resolution.
  - `branch_1` adds a one-way roadway (region 50) covering both lanes.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_213_2a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_213_2a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

/-- An axis-aligned rectangle as a polygon. -/
def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

/-- The two lanes, with the sight distance recorded for each (none where not recorded). -/
def lanes (sight : Option Q) : List Structure :=
  [ { Build.lane 10 (box (-100) 0 500 4) Build.east with sightDistance := sight }
  , { Build.lane 11 (box (-100) 4 500 8) Build.west with sightDistance := sight } ]

def crest : Structure :=
  { Build.rect 30 .crest (m 140) (m 0) (m 160) (m 8) with position := some (m 150, m 4) }

def oneWay : Structure := Build.rect 50 .oneWayRoadway (m (-100)) (m 0) (m 500) (m 8)

/-- The subject at instant k, at lateral offset y, with the road's curvature there. -/
def subject (k : Nat) (y : Int) (curv : Q) : RoadUser :=
  { Build.user 1 [.motorVehicle] (m (20 * (k : Int)), m y) Build.east (Units.metresPerSecond 20)
      (m 2, m 1, m 1) with roadCurvature := some curv }

-- Binders ↦ tracks: s ↦ 1

/-- `forbid` (violated): On a two-way road the subject climbs toward a crest a short way ahead, the sight distance at its place below its speed times the passing sight time, while it drives in the opposing lane against that lane's direction. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject k 6 Q.zero ]
      (lanes (some (m 100)) ++ [crest])
      [ ]

/-- `permit` (compliant): As forbid, but the subject keeps to a lane of its own direction. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject k 2 Q.zero ]
      (lanes (some (m 100)) ++ [crest])
      [ ]

/-- `idle` (not_applicable): The subject drives on a straight level road with no crest in the map and a long sight distance. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject k 2 Q.zero ]
      (lanes (some (m 500)))
      [ ]

/-- `blind` (unknown): As forbid, but the sight distance at the subject's place is not recorded. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject k 6 Q.zero ]
      (lanes none ++ [crest])
      [ ]

/-- `branch_1` (not_applicable): As forbid, but the subject is on a one-way roadway. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject k 6 Q.zero ]
      (lanes (some (m 100)) ++ [crest, oneWay])
      [ ]

/-- `branch_2` (violated): On a curve whose curvature is well above the resolution, the sight distance below the bound, the subject drives in the opposing lane; no crest is near. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject k 6 (Units.ratio 1 100) ]
      (lanes (some (m 100)))
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_213_2a"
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
  , witness "blind" blindTrace (.unknown []) ["st.sight_distance"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.NRS_484B_213_2a
