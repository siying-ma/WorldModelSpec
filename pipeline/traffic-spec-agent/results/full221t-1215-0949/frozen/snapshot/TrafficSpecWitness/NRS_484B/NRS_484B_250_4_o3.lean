/-
  Witnesses for NRS_484B_250_4_o3.

  Geometry (metres, +x east, +y north). The intersection x (region 100) is the square
  [-10, 10] × [-10, 10]. s's approach c (region 20) is a northbound lane x ∈ [0, 4], y ∈ [-60, -10],
  entering x; its pavement stop line (30) is the strip y ∈ [-12, -11.5] across it; a crosswalk (32)
  marking c lies at y ∈ [-14, -10] in the scenes that have one instead of the line. The cross
  approaches are an eastbound lane e (21, y ∈ [-4, 0], x ∈ [-60, -10], stop line 31 at
  x ∈ [-12, -11.5]) and a westbound lane w (22, y ∈ [0, 4], x ∈ [10, 60]), both entering x. One
  signal head (50) governs c (or x, in branch_8): uncovered and dark (inoperative), or showing
  circular green (idle).

  Bodies: every car has half-extents 2.5 × 1 × 0.75 m. Eleven observations, one second apart
  (0 … 10 s). In the main timeline s (track 1, centre x = 2) is at y = -24, -19, -15, -15, -14,
  -11, -6, 0, 6, 12, 18 with speeds 5, 4, 0, 0, 1, 3, 5, 6, 6, 6, 6 m/s: at rest at 2–3 s with its
  front 0.5 m short of the stop line (tolerance 5 m), rolling at 4 s, entering x at 5 s, in x to
  9 s. A crossing vehicle v (track 2) runs eastbound at y = -2, x = -30 + 6k, inside x at 3–7 s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_4_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A car at a position, heading and speed (m/s). -/
def car (id : TrackId) (p : Vec) (h : Vec) (v : Int) : RoadUser :=
  Build.user id [.motorVehicle] p h (Units.metresPerSecond v) (cm 250, m 1, cm 75)

/-- s northbound at easting `xCm` (cm), its northing and speed per observation. -/
def sAlong (xCm : Int) (ys vs : List Int) (k : Nat) : RoadUser :=
  car 1 (cm xCm, m (ys.getD k 0)) Build.north (vs.getD k 0)

def mainYs : List Int := [-24, -19, -15, -15, -14, -11, -6, 0, 6, 12, 18]
def mainVs : List Int := [5, 4, 0, 0, 1, 3, 5, 6, 6, 6, 6]

def sMain (k : Nat) : RoadUser := sAlong 200 mainYs mainVs k

/-- s with a longitudinal acceleration (m/s²) recorded at every observation. -/
def sMainAccel (a : Int) (k : Nat) : RoadUser :=
  Build.withKin (sMain k) fun kn => { kn with accelLongitudinal := some (Units.metresPerSecondSq a) }

/-- v crossing x eastbound, in x at 3–7 s. -/
def crosser (k : Nat) : RoadUser := car 2 (m (-30 + 6 * (k : Int)), m (-2)) Build.east 6

/-- v crossing x eastbound one observation later (in x at 4–8 s). -/
def crosserLate (k : Nat) : RoadUser := car 2 (m (-36 + 6 * (k : Int)), m (-2)) Build.east 6

/-- A car far out on lane e, moving slowly towards x. -/
def farCar (k : Nat) : RoadUser := car 2 (m (-55 + (k : Int)), m (-2)) Build.east 1

/-- v on a cross approach at northing `yCm`: at rest from 1 s at x = -15 (before s's halt at 2 s),
    creeping one metre at 5 s, at rest again after; never in x. -/
def waiter (yCm : Int) (k : Nat) : RoadUser :=
  let xs : List Int := [-20, -15, -15, -15, -15, -14, -14, -14, -14, -14, -14]
  let vs : List Int := [5, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0]
  car 2 (m (xs.getD k 0), cm yCm) Build.east (vs.getD k 0)

/-- u westbound on lane w at 6 m/s, x = 48 - 6k: its centre and s's close to below 1 m within
    the horizon at 6 s and 7 s. -/
def westCar (k : Nat) : RoadUser := car 3 (m (48 - 6 * (k : Int)), m 2) Build.west 6

def inter : Structure := Build.rect 100 .intersection (m (-10)) (m (-10)) (m 10) (m 10)

def laneCBoundary : List Vec := [(m 0, m (-60)), (m 4, m (-60)), (m 4, m (-10)), (m 0, m (-10))]
def laneC : Structure := Build.lane 20 laneCBoundary Build.north (enters := some 100)
/-- c recorded as a directed one-direction roadway segment, no lane regions written on it. -/
def roadC : Structure := { Build.lane 20 laneCBoundary Build.north (enters := some 100) with kind := .roadway }
/-- The southbound departing lane beside c, entering no intersection. -/
def laneS : Structure :=
  Build.lane 24 [(m (-4), m (-60)), (m 0, m (-60)), (m 0, m (-10)), (m (-4), m (-10))] Build.south (entersNone := true)

def laneEBoundary : List Vec := [(m (-60), m (-4)), (m (-10), m (-4)), (m (-10), m 0), (m (-60), m 0)]
def laneE : Structure := Build.lane 21 laneEBoundary Build.east (enters := some 100)
def laneW : Structure :=
  Build.lane 22 [(m 10, m 0), (m 60, m 0), (m 60, m 4), (m 10, m 4)] Build.west (enters := some 100)
/-- The west approach recorded as a roadway segment (branch_10), with a departing lane beside it. -/
def roadE : Structure := { Build.lane 25 laneEBoundary Build.east (enters := some 100) with kind := .roadway }
def laneWOut : Structure :=
  Build.lane 26 [(m (-60), m 0), (m (-10), m 0), (m (-10), m 4), (m (-60), m 4)] Build.west (entersNone := true)

def stopC : Structure :=
  { Build.rect 30 .stopLine (m 0) (m (-12)) (m 4) (cm (-1150)) with
    markedBy := some .pavement, entranceOf := [20], entranceObserved := true }
def stopE : Structure :=
  { Build.rect 31 .stopLine (m (-12)) (m (-4)) (cm (-1150)) (m 0) with
    markedBy := some .pavement, entranceOf := [21], entranceObserved := true }
def crossC : Structure :=
  { Build.rect 32 .crosswalk (m (-4)) (m (-14)) (m 4) (m (-10)) with
    marked := some true, entranceOf := [20], entranceObserved := true }

/-- A stopping place for c that a sign indicates (no pavement line), far upstream (branch_4). -/
def signLineC : Structure :=
  { Build.rect 33 .stopLine (m 0) (m (-30)) (m 4) (cm (-2950)) with
    markedBy := some .sign, entranceOf := [20], entranceObserved := true }
/-- A crosswalk marking lane e's entrance, not c's (branch_5). -/
def crossE : Structure :=
  { Build.rect 34 .crosswalk (m (-14)) (m (-4)) (m (-10)) (m 4) with
    marked := some true, entranceOf := [21], entranceObserved := true }

def baseStructures : List Structure := [inter, laneC, laneE, laneW, stopC, stopE]

def darkHead (gov : List RegionId) : Device :=
  { Build.signal 50 gov [.dark] with uncovered := some true, inoperative := some true }
def greenHead : Device :=
  { Build.signal 50 [20] [.circularGreen] with uncovered := some true, inoperative := some false }

def mk (users : Nat → List RoadUser) (structs : List Structure) (devs : List Device) : Trace :=
  Build.trace 11 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (users k) structs devs

/-- `forbid` (violated): The head governing c is uncovered and dark; s halts at the pavement stop line marking c, then enters x while a vehicle v that came from a cross approach is still in x. -/
def forbidTrace : Trace :=
  mk (fun k => [sMain k, crosser k]) baseStructures [darkHead [20]]

/-- `permit` (compliant): Same scene; s halts at the stop line and enters x when x is empty, no other vehicle waits at another approach and no road user comes into conflict. -/
def permitTrace : Trace :=
  mk (fun k => [sMain k, farCar k]) baseStructures [darkHead [20]]

/-- `idle` (not_applicable): The head governing c shows circular_green at s's entry. -/
def idleTrace : Trace :=
  mk (fun k => [sMain k, farCar k]) baseStructures [greenHead]

/-- `blind` (unknown): As forbid, but whether the head is inoperative is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): Vehicle v came to rest at the stop line of a cross approach before s came to rest at its own; v still waits; s enters x first. -/
def branch_1Trace : Trace :=
  mk (fun k => [sMain k, waiter (-200) k]) baseStructures [darkHead [20]]

/-- `branch_2` (not_applicable): As forbid, except that s halted well upstream of the stop line, outside the stopping zone, and then entered x: s did not make such a stop. -/
def branch_2Trace : Trace :=
  mk (fun k => [sAlong 200 [-40, -35, -30, -30, -24, -18, -11, -5, 1, 7, 13] [5, 5, 0, 0, 6, 6, 7, 6, 6, 6, 6] k,
                crosserLate k])
    baseStructures [darkHead [20]]

/-- `branch_3` (compliant): s halts at the stop line and enters and crosses x with no other road user in the scene. -/
def branch_3Trace : Trace :=
  mk (fun k => [sMain k]) baseStructures [darkHead [20]]

/-- `branch_4` (violated): c has no pavement stop line (only a sign-indicated stopping place far
    upstream; lane e's pavement line marks e only) but a crosswalk; s halts 1.5 m short of the
    crosswalk, then enters x while v is in x. -/
def branch_4Trace : Trace :=
  mk (fun k => [sAlong 200 [-27, -22, -18, -18, -17, -12, -6, 0, 6, 12, 18] [5, 4, 0, 0, 1, 5, 6, 6, 6, 6, 6] k,
                crosser k])
    [inter, laneC, laneE, laneW, crossC, stopE, signLineC] [darkHead [20]]

/-- `branch_5` (violated): c has neither stop line nor crosswalk (lane e's crosswalk marks e
    only); s halts 1.5 m short of x, then enters x while v is in x. -/
def branch_5Trace : Trace :=
  mk (fun k => [sAlong 200 [-24, -19, -14, -14, -13, -9, -4, 2, 8, 14, 20] [5, 5, 0, 0, 1, 4, 5, 6, 6, 6, 6] k,
                crosser k])
    [inter, laneC, laneE, laneW, crossE] [darkHead [20]]

/-- `branch_6` (violated): s halts at the stop line and enters an empty x, then keeps
    accelerating while u from the east closes on it (closest approach below 1 m within 2 s). -/
def branch_6Trace : Trace :=
  mk (fun k => [sMainAccel 1 k, westCar k]) baseStructures [darkHead [20]]

/-- `branch_7` (compliant): as branch_6, but s brakes at 3 m/s² through the conflict. -/
def branch_7Trace : Trace :=
  mk (fun k => [sMainAccel (-3) k, westCar k]) baseStructures [darkHead [20]]

/-- `branch_8` (violated): as forbid, but the dark head is recorded as governing x itself, not c. -/
def branch_8Trace : Trace :=
  mk (fun k => [sMain k, crosser k]) baseStructures [darkHead [100]]

/-- `branch_9` (violated): c is a roadway segment (no lane written on it) and s, at easting 0.5 m,
    also overlaps the departing southbound lane, which enters no intersection: c is s's approach;
    s halts at the stop line and enters x while v is in x. -/
def branch_9Trace : Trace :=
  mk (fun k => [sAlong 50 mainYs mainVs k, crosser k])
    [inter, roadC, laneS, laneE, laneW, stopC, stopE] [darkHead [20]]

/-- `branch_10` (violated): as branch_1, but v waits on a west roadway segment (no lane written on
    it), overlapping the departing westbound lane beside it; s enters x first. -/
def branch_10Trace : Trace :=
  mk (fun k => [sMain k, waiter (-50) k]) [inter, laneC, roadE, laneWOut, laneW, stopC] [darkHead [20]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_250_4_o3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 10000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.inoperative"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated ]

end TrafficSpecWitness.NRS_484B_250_4_o3
