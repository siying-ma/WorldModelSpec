/-
  Witnesses for NRS_484B_307_8e.

  Geometry (metres, +x east, +y north), one observation per second:
  - main street H1 (highway 10): x ∈ [-3, 23], y ∈ [-100, 120]; cross street H2 (highway 11):
    x ∈ [-100, 120], y ∈ [-3, 23]; the intersection X (20) is x, y ∈ [0, 20], on both.
  - approach lane C (30): x ∈ [10, 20], y ∈ [-100, 0], northbound, enters X, on H1; head G1 (1)
    governs C.
  - cross-street lanes on H2: L2 (31) eastbound departure x ∈ [20, 120], y ∈ [0, 10], enters no
    intersection; L3 (32) westbound approach x ∈ [20, 120], y ∈ [10, 20], enters X, governed by
    head G3 (3).
  - the filling station on the south-east corner (no structure: off the highway), with a driveway
    entrance D1 (40) on H1 at x ∈ [20, 26], y ∈ [-35, -25] and D2 (41) on H2 at x ∈ [35, 45],
    y ∈ [-6, 0].
  - branch_4 replaces C by a northbound roadway approach segment R (33, x ∈ [10, 20],
    y ∈ [-100, 0], enters X) with a lane LZ (34) on it that ends at y = -38 and enters no
    intersection.
  - s (track 1) is a car, half-extents 2 m × 1 m × 1 m.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8e
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8e

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def hwy1 : Structure := Build.rect 10 .highway (m (-3)) (m (-100)) (m 23) (m 120)
def hwy2 : Structure := Build.rect 11 .highway (m (-100)) (m (-3)) (m 120) (m 23)
def isect : Structure := { Build.rect 20 .intersection (m 0) (m 0) (m 20) (m 20) with ways := some [10, 11] }
def laneC : Structure :=
  { Build.lane 30 (box 10 (-100) 20 0) Build.north (enters := some 20) with ways := some [10] }
def laneL2 : Structure :=
  { Build.lane 31 (box 20 0 120 10) Build.east (entersNone := true) with ways := some [11] }
def laneL3 : Structure :=
  { Build.lane 32 (box 20 10 120 20) Build.west (enters := some 20) with ways := some [11] }
def roadR : Structure :=
  { Build.rect 33 .roadway (m 10) (m (-100)) (m 20) (m 0) with
      lane := some { direction := some Build.north, entersIntersection := some 20 }
      ways := some [10] }
def laneZ : Structure :=
  { Build.lane 34 (box 10 (-100) 20 (-38)) Build.north (entersNone := true) with ways := some [10] }
def drive1 : Structure :=
  { Build.rect 40 .drivewayOrAlleyEntrance (m 20) (m (-35)) (m 26) (m (-25)) with
      entranceKind := some .driveway, privateWay := some true }
def drive2 : Structure :=
  { Build.rect 41 .drivewayOrAlleyEntrance (m 35) (m (-6)) (m 45) (m 0) with
      entranceKind := some .driveway, privateWay := some true }

def baseStructs : List Structure := [hwy1, hwy2, isect, laneC, laneL2, laneL3, drive1, drive2]
def roadStructs : List Structure := [hwy1, hwy2, isect, roadR, laneZ, laneL2, laneL3, drive1, drive2]

def red : List SignalIndication := [.circularRed]
def green : List SignalIndication := [.circularGreen]

/-- G1 on the approach (C, or R in branch_4), G3 on the cross street's approach L3. -/
def devs (g1 : List SignalIndication) (g3 : List SignalIndication := green) (g1Governs : RegionId := 30) :
    List Device :=
  [Build.signal 1 [g1Governs] g1, Build.signal 3 [32] g3]

def car (x y : Int) (h : Vec) (v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m y) h (Units.metresPerSecond v) (m 2, m 1, m 1)

abbrev Pose := Int × Int × Vec × Int

def mkTrace (path : List Pose) (structs : List Structure) (ds : Nat → List Device) : Trace :=
  Build.trace path.length 0 (Units.seconds 1) fun k t =>
    let (x, y, h, v) := path.getD k (0, 0, Build.north, 0)
    Build.scene t (some 1) [car x y h v] structs (ds k)
      (assumptions := [("asm.within_city_limits", true)])

/-- Up C, into D1, across the lot, out onto L2 off the lot (no highway region the observation before). -/
def forbidPath : List Pose :=
  [ (15, -60, Build.north, 15), (15, -45, Build.north, 10), (23, -30, Build.east, 5)
  , (40, -20, Build.north, 5), (40, -12, Build.north, 5), (44, 5, Build.east, 8), (56, 5, Build.east, 10) ]

/-- `forbid` (violated): s, a car in the rightmost lane under circular_red only, turns into a filling-station driveway before the intersection, crosses the lot off the highway and enters a lane of the cross street whose head displays circular_green, never overlapping the intersection. -/
def forbidTrace : Trace := mkTrace forbidPath baseStructs fun _ => devs red

/-- `permit` (compliant): s, under circular_red only, turns into the same driveway and parks in the lot, never entering the cross street. -/
def permitTrace : Trace :=
  mkTrace
    [ (15, -60, Build.north, 15), (15, -45, Build.north, 10), (23, -30, Build.east, 5)
    , (40, -20, Build.north, 5), (40, -12, Build.north, 0), (40, -12, Build.north, 0), (40, -12, Build.north, 0) ]
    baseStructs fun _ => devs red

/-- `idle` (not_applicable): The head governing the lane displays circular_green; s drives through the intersection. -/
def idleTrace : Trace :=
  mkTrace
    [ (15, -50, Build.north, 15), (15, -30, Build.north, 15), (15, -10, Build.north, 15)
    , (15, 10, Build.north, 15), (15, 30, Build.north, 15) ]
    baseStructs fun _ => devs green

/-- `blind` (unknown): As in forbid, but the state of the head governing the lane is not observed while s is on its approach. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): as forbid, but s leaves the lot over the driveway entrance D2 (on H2's
    margin) the observation before it enters L2. -/
def branch1Trace : Trace :=
  mkTrace
    [ (15, -60, Build.north, 15), (15, -45, Build.north, 10), (23, -30, Build.east, 5)
    , (40, -20, Build.north, 5), (40, -3, Build.north, 5), (44, 5, Build.east, 8), (56, 5, Build.east, 10) ]
    baseStructs fun _ => devs red

/-- `branch_2` (compliant): as forbid, but a head governing L2, the lane s enters, displays circular_red. -/
def branch2Trace : Trace :=
  mkTrace forbidPath baseStructs fun _ => devs red ++ [Build.signal 4 [31] red]

/-- `branch_3` (compliant): as forbid, but the head of the cross street's approach L3 displays circular_red. -/
def branch3Trace : Trace := mkTrace forbidPath baseStructs fun _ => devs red red

/-- `branch_4` (violated): as forbid, but s approaches on a roadway approach segment R (no lane of
    it entering X; the lane LZ it also occupies ends before X). -/
def branch4Trace : Trace := mkTrace forbidPath roadStructs fun _ => devs red green 33

/-- `branch_5` (not_applicable): as forbid, but G1 displays circular_red with a right green arrow:
    no steady red alone. -/
def branch5Trace : Trace :=
  mkTrace forbidPath baseStructs fun _ => devs [.circularRed, .greenArrow .right]

/-- `branch_6` (compliant): under red s pulls over the line into X, then reaches the cross street
    through the north-east lot: its footprint overlapped X, so it did not avoid the red. -/
def branch6Trace : Trace :=
  mkTrace
    [ (15, -30, Build.north, 10), (15, 0, Build.north, 5), (40, 40, Build.north, 5)
    , (40, 15, Build.west, 8), (28, 15, Build.west, 8) ]
    baseStructs fun _ => devs red

/-- `branch_7` (compliant): under red s turns into the lot; the signal turns green and s comes back
    out over D1 into C, its own street, not the intersecting one. -/
def branch7Trace : Trace :=
  mkTrace
    [ (15, -60, Build.north, 15), (15, -45, Build.north, 10), (23, -30, Build.east, 5)
    , (32, -30, Build.east, 3), (23, -30, Build.west, 3), (15, -22, Build.north, 5), (15, -10, Build.north, 8) ]
    baseStructs fun k => if k < 4 then devs red else devs green

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_8e"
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
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_3" branch3Trace .compliant
  , witness "branch_4" branch4Trace .violated
  , witness "branch_5" branch5Trace .notApplicable
  , witness "branch_6" branch6Trace .compliant
  , witness "branch_7" branch7Trace .compliant ]

end TrafficSpecWitness.NRS_484B_307_8e
