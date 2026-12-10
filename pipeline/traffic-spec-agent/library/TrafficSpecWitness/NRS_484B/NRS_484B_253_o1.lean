/-
  Witnesses for NRS_484B_253_o1.

  Geometry (metres, +x east, +y north): intersection x (region 10) is the square [-10,10]².
  Lane c1 (11) runs from x = -60 to -10 on y ∈ [-4,0], direction east, entering x; lane c2 (12)
  runs from x = 10 to 60 on y ∈ [0,4], direction west, entering x (c1 · c2 = -1, opposed);
  lane c3 (13) runs from y = 10 to 60 on x ∈ [-4,0], direction south, entering x (c1 · c3 = 0).
  Every body has half-extents 2 × 1 × 1. Instants are 1 s apart from t = 0. Occupancy is stated
  per scene and agrees with the footprints. s is track 1, the other vehicle o track 2.

  forbid: s enters x from c1 at k1 and turns north at (-8,-1), 3 m/s, no deceleration, at k2; o
  enters x from c2 at k1 and is at (1,2) westbound at 8 m/s at k2: centres meet in 1 s (closest
  approach 0 m, against a 2.5 m clearance and a 3 s horizon) → violated at k2. At k1 the closest
  approach is 4 m: no conflict.
  permit: s stops in x at (-7,0) at k2 and k3 (speed 0) while o passes (closest approach 2 m at
  k2), then turns at k4 when o has left every region.
  idle: forbid with int.left_turn at x declared false.
  blind: forbid with kin.speed and kin.accel_longitudinal masked.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_253_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_253_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def xId : RegionId := 10
def c1Id : RegionId := 11
def c2Id : RegionId := 12
def c3Id : RegionId := 13

def xRegion : Structure := Build.rect xId .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def c1Lane : Structure :=
  Build.lane c1Id [(m (-60), m (-4)), (m (-10), m (-4)), (m (-10), m 0), (m (-60), m 0)] Build.east
    (enters := some xId)
def c2Lane : Structure :=
  Build.lane c2Id [(m 10, m 0), (m 60, m 0), (m 60, m 4), (m 10, m 4)] Build.west
    (enters := some xId)
def c3Lane : Structure :=
  Build.lane c3Id [(m (-4), m 10), (m 0, m 10), (m 0, m 60), (m (-4), m 60)] Build.south
    (enters := some xId)

def laneStructures : List Structure := [xRegion, c1Lane, c2Lane, c3Lane]

/-- The same approaches written as directed roadway segments, with no lane regions. -/
def roadwayStructures : List Structure :=
  [xRegion, { c1Lane with kind := .roadway }, { c2Lane with kind := .roadway }]

/-- A vehicle at integer metres, heading `h`, speed `v` m/s, longitudinal acceleration `a` m/s². -/
def veh (track : TrackId) (cls : List RoadUserClass) (x y : Int) (h : Vec) (v : Int) (a : Int := 0) :
    RoadUser :=
  Build.withKin (Build.user track cls (m x, m y) h (Units.metresPerSecond v) (m 2, m 1, m 1))
    fun k => { k with accelLongitudinal := some (Units.metresPerSecondSq a) }

def sv (x y : Int) (h : Vec) (v : Int) (a : Int := 0) : RoadUser := veh 1 [.motorVehicle] x y h v a
def ov (x y : Int) (h : Vec) (v : Int) (a : Int := 0) : RoadUser := veh 2 [.motorVehicle] x y h v a

abbrev Frame := List RoadUser × List (TrackId × RegionId)

def leftTurnIntent (b : Bool) : List DeclaredIntent :=
  [{ vehicle := 1, target := xId, values := [("int.left_turn", b)] }]

def traceOf (fs : List Frame) (intent : Bool := true) (structs : List Structure := laneStructures) :
    Trace :=
  Build.trace fs.length 0 (Units.seconds 1) fun k t =>
    let f := fs.getD k ([], [])
    Build.scene t (some 1) f.1 structs [] (occupies := some f.2) (intents := leftTurnIntent intent)

/-- The forbid frames, o built by `o2` (so a branch may change its class). -/
def forbidFrames (o2 : Int → Int → Vec → Int → RoadUser := fun x y h v => ov x y h v) : List Frame :=
  [ ([sv (-14) (-2) Build.east 3, o2 17 2 Build.west 8], [(1, c1Id), (2, c2Id)])
  , ([sv (-11) (-2) Build.east 3, o2 9 2 Build.west 8], [(1, c1Id), (1, xId), (2, c2Id), (2, xId)])
  , ([sv (-8) (-1) Build.north 3, o2 1 2 Build.west 8], [(1, xId), (2, xId)]) ]

/-- `forbid` (violated): s entered x from lane c1 (direction east) and occupies x with int.left_turn at x true; vehicle o on lane c2 entering x with direction west (opposed) is within x; s keeps turning at constant speed (no deceleration) while o approaches s within p.conflict_horizon to below p.conflict_clearance. -/
def forbidTrace : Trace := traceOf (forbidFrames)

/-- `permit` (compliant): Same, but s stays at rest in x until o has passed; s then turns with no protected vehicle in conflict. -/
def permitTrace : Trace :=
  traceOf
    [ ([sv (-14) (-2) Build.east 3, ov 17 2 Build.west 8], [(1, c1Id), (2, c2Id)])
    , ([sv (-11) (-2) Build.east 3 (-3), ov 9 2 Build.west 8], [(1, c1Id), (1, xId), (2, c2Id), (2, xId)])
    , ([sv (-7) 0 Build.east 0, ov 1 2 Build.west 8], [(1, xId), (2, xId)])
    , ([sv (-7) 0 Build.east 0, ov (-7) 2 Build.west 8], [(1, xId), (2, xId)])
    , ([sv (-7) 1 Build.north 3, ov (-15) 2 Build.west 8], [(1, xId)]) ]

/-- `idle` (not_applicable): s occupies x with int.left_turn at x declared false (passing straight through). -/
def idleTrace : Trace := traceOf (forbidFrames) (intent := false)

/-- `blind` (unknown): As forbid, but s's speed and longitudinal acceleration are unobserved: whether s held or slowed is unknown. -/
def blindTrace : Trace := traceOf (forbidFrames)

/-- `branch_1` (compliant): as forbid, but at k2 s slows at 3 m/s² (above the response deceleration). -/
def branch1Trace : Trace :=
  traceOf
    [ ([sv (-14) (-2) Build.east 3, ov 17 2 Build.west 8], [(1, c1Id), (2, c2Id)])
    , ([sv (-11) (-2) Build.east 3, ov 9 2 Build.west 8], [(1, c1Id), (1, xId), (2, c2Id), (2, xId)])
    , ([sv (-8) (-1) Build.north 3 (-3), ov 1 2 Build.west 8], [(1, xId), (2, xId)]) ]

/-- `branch_2` (violated): o is still on c2 outside x at k2, 1 m from x at 21 m/s (an immediate
    hazard), and the centres meet in 1 s; s keeps turning. -/
def branch2Trace : Trace :=
  traceOf
    [ ([sv (-14) (-2) Build.east 3, ov 55 2 Build.west 21], [(1, c1Id), (2, c2Id)])
    , ([sv (-11) (-2) Build.east 3, ov 34 2 Build.west 21], [(1, c1Id), (1, xId), (2, c2Id)])
    , ([sv (-8) (-1) Build.north 3, ov 13 2 Build.west 21], [(1, xId), (2, c2Id)]) ]

/-- `branch_3` (violated): o, having entered x from c2, stands within x (speed 0, no hazard by the
    gap reading) in s's path; s drives toward it without slowing. -/
def branch3Trace : Trace :=
  traceOf
    [ ([sv (-14) (-2) Build.east 3, ov 17 2 Build.west 8], [(1, c1Id), (2, c2Id)])
    , ([sv (-11) (-2) Build.east 3, ov 9 2 Build.west 8], [(1, c1Id), (1, xId), (2, c2Id), (2, xId)])
    , ([sv (-7) (-2) Build.east 3, ov 1 2 Build.west 8], [(1, xId), (2, xId)])
    , ([sv (-6) (-1) Build.north 3, ov (-6) 3 Build.west 0], [(1, xId), (2, xId)]) ]

/-- `branch_4` (violated): forbid on directed roadway approach segments with no lane regions. -/
def branch4Trace : Trace := traceOf (forbidFrames) (structs := roadwayStructures)

/-- `branch_5` (compliant): o comes from the north on c3 (perpendicular to c1, not opposite) and
    conflicts with s, which does not slow: not a vehicle the duty protects. -/
def branch5Trace : Trace :=
  traceOf
    [ ([sv (-14) (-2) Build.east 3, ov (-2) 34 Build.south 12], [(1, c1Id), (2, c3Id)])
    , ([sv (-11) (-2) Build.east 3, ov (-2) 22 Build.south 12], [(1, c1Id), (1, xId), (2, c3Id)])
    , ([sv (-7) (-2) Build.east 5, ov (-2) 10 Build.south 12], [(1, xId), (2, c3Id), (2, xId)]) ]

/-- `branch_6` (compliant): forbid with o a bicycle: not a vehicle of the admitted aggregate. -/
def branch6Trace : Trace :=
  traceOf (forbidFrames (fun x y h v => veh 2 [.bicycle] x y h v))

/-- `branch_7` (compliant): o passes s with 4 m between the centres at closest approach (above the
    clearance); s does not slow. -/
def branch7Trace : Trace :=
  traceOf
    [ ([sv (-14) (-2) Build.east 3, ov 17 2 Build.west 8], [(1, c1Id), (2, c2Id)])
    , ([sv (-11) (-2) Build.east 3, ov 9 2 Build.west 8], [(1, c1Id), (1, xId), (2, c2Id), (2, xId)])
    , ([sv (-7) (-2) Build.east 3, ov 1 2 Build.west 8], [(1, xId), (2, xId)]) ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_253_o1"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed", "kin.accel_longitudinal"]
  , witness "branch_1" branch1Trace .compliant
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .violated
  , witness "branch_4" branch4Trace .violated
  , witness "branch_5" branch5Trace .compliant
  , witness "branch_6" branch6Trace .compliant
  , witness "branch_7" branch7Trace .compliant ]

end TrafficSpecWitness.NRS_484B_253_o1
