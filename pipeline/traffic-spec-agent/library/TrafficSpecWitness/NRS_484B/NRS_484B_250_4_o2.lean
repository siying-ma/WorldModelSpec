/-
  Witnesses for NRS_484B_250_4_o2.

  Geometry (metres, +x east, +y north), one observation per second.
  - Intersection `i` (10): the square x ∈ [-6, 6], y ∈ [-6, 6], on highways 30 and 31.
  - x's approach `c` (11): a northbound lane x ∈ [0, 4], y ∈ [-60, -6], entering `i`, on highway 30.
  - The crossing approach `cy` (12): an eastbound lane x ∈ [-60, -6], y ∈ [-4, 0], entering `i`,
    on highway 31.
  - Stop-line witnesses: a pavement stop line (20) marking `c` at y ∈ [-15, -14.6]; the near
    crosswalk (21) marking `c` at y ∈ [-10, -6]; a far crosswalk (22) at y ∈ [6, 10] marking none.
  - Crosswalk witness: no pavement line marks `c`; a sign-indicated stop line (23) marks `c` far back
    at y ∈ [-30.4, -30]; a pavement line (24) marks `cy`; the near crosswalk (21) marks `c`.
  - View witness: lines 23 and 24 as above, a crosswalk (25) marking `cy` only, and highways 30
    (x's own way), 31 (the intersecting way) and 32 (a way elsewhere); x's sight along them is 20,
    150 and 30 m.
  - x (track 1) and y (track 2): vehicles 4 m long, 2 m wide, x driving north at x = 2. x's rest
    at the stop line puts its front 0.5 m short of the line (centre y = -17.5); y's lane is y = -2.
  - Highways 30 (x's way, x ∈ [-6, 6]) and 31 (the crossing way, y ∈ [-6, 6]) are in every scene.
  - The signal head (device 1) governs `c` (or, in branch_7, `i` only); it is dark, uncovered
    and inoperative, except in `idle` where it shows circular green and is not inoperative.
  Against the reading (tolerance 3 m, clearance 4 m, horizon 3 s, view 100 m): a conflict is a
  closest approach of about 0.8 to 3 m within about 1 s; no conflict is 14 m or a closest approach
  beyond the horizon; a rest "at" a mark is 0.5 to 1 m from it, a rest not at it 4.1 m.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_4_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: x ↦ 1

def carExtent : Q × Q × Q := (m 2, m 1, m 1)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- x, northbound on its lane. -/
def xAt (px py : Q) (v : Q) : RoadUser := Build.user 1 [.motorVehicle] (px, py) Build.north v carExtent
/-- y, a vehicle with a heading. -/
def yAt (px py : Q) (h : Vec) (v : Q) : RoadUser := Build.user 2 [.motorVehicle] (px, py) h v carExtent

-- Regions
def iReg : Structure := { Build.rect 10 .intersection (m (-6)) (m (-6)) (m 6) (m 6) with ways := some [30, 31] }
def laneC : Structure :=
  { Build.lane 11 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m (-6)), (m 0, m (-6))] Build.north (enters := some 10)
    with ways := some [30] }
def laneCy : Structure :=
  { Build.lane 12 [(m (-60), m (-4)), (m (-6), m (-4)), (m (-6), m 0), (m (-60), m 0)] Build.east (enters := some 10)
    with ways := some [31] }
def stopLine : Structure :=
  { Build.rect 20 .stopLine (m 0) (cm (-1500)) (m 4) (cm (-1460))
    with markedBy := some .pavement, entranceOf := [11], entranceObserved := true }
def cwSouth : Structure :=
  { Build.rect 21 .crosswalk (m (-6)) (m (-10)) (m 6) (m (-6))
    with marked := some true, entranceOf := [11], entranceObserved := true }
def cwNorth : Structure :=
  { Build.rect 22 .crosswalk (m (-6)) (m 6) (m 6) (m 10)
    with marked := some true, entranceOf := [], entranceObserved := true }
def signLine : Structure :=
  { Build.rect 23 .stopLine (m 0) (cm (-3040)) (m 4) (m (-30))
    with markedBy := some .sign, entranceOf := [11], entranceObserved := true }
def lineCy : Structure :=
  { Build.rect 24 .stopLine (m (-15)) (m (-4)) (cm (-1460)) (m 0)
    with markedBy := some .pavement, entranceOf := [12], entranceObserved := true }
def cwWest : Structure :=
  { Build.rect 25 .crosswalk (m (-10)) (m (-6)) (m (-6)) (m 6)
    with marked := some true, entranceOf := [12], entranceObserved := true }
def way0 : Structure := Build.rect 30 .highway (m (-6)) (m (-60)) (m 6) (m 60)
def way1 : Structure := Build.rect 31 .highway (m (-60)) (m (-6)) (m 60) (m 6)
def way2 : Structure := Build.rect 32 .highway (m 40) (m (-60)) (m 52) (m 60)

def sLine : List Structure := [iReg, laneC, laneCy, stopLine, cwSouth, cwNorth, way0, way1]
def sCw : List Structure := [iReg, laneC, laneCy, signLine, lineCy, cwSouth, way0, way1]
def sView : List Structure := [iReg, laneC, laneCy, signLine, lineCy, cwWest, way0, way1, way2]

-- Devices
def deadHead (gov : List RegionId) : Device :=
  { Build.signal 1 gov [.dark] with uncovered := some true, inoperative := some true }
def greenHead : Device :=
  { Build.signal 1 [11] [.circularGreen] with uncovered := some true, inoperative := some false }

/-- x's usual run: rest at the stop line at 2 s, off at 3 s, into `i` at 4 s (rear still on `c`),
    within `i` at 5 s. -/
def xStd (k : Nat) : RoadUser :=
  match k with
  | 0 => xAt (m 2) (m (-27)) (mps 5)
  | 1 => xAt (m 2) (m (-22)) (mps 4)
  | 2 => xAt (m 2) (cm (-1750)) (mps 0)
  | 3 => xAt (m 2) (m (-12)) (mps 4)
  | 4 => xAt (m 2) (m (-7)) (mps 4)
  | _ => xAt (m 2) (m (-1)) (mps 5)

/-- y driving east on `cy` at 5 m/s, in `i` at (-3, -2) at 4 s. -/
def yCross (k : Nat) : RoadUser := yAt (m (5 * (k : Int) - 23)) (m (-2)) Build.east (mps 5)

/-- y coming to rest on `cy` at 1 s at (-12, -2), outside `i`, and staying there. -/
def yStoppedFirst (k : Nat) : RoadUser :=
  match k with
  | 0 => yAt (m (-16)) (m (-2)) Build.east (mps 4)
  | _ => yAt (m (-12)) (m (-2)) Build.east (mps 0)

/-- `forbid` (violated): Inoperative head governs x's lane c. y came to rest on a crossing approach c_y before x came to rest at its stop line; y is still at rest on c_y outside i when x moves off and enters i first. -/
def forbidTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [xStd k, yStoppedFirst k] sLine [deadHead [11]]

/-- `permit` (compliant): Same signal; x rests at its stop line, no other road user is in the scene, x enters and crosses i: no party, duty decided. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [xStd k] sLine [deadHead [11]]

/-- `idle` (not_applicable): The head governing c shows circular_green (dev.inoperative false); x enters i. -/
def idleTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [xStd k] sLine [greenHead]

/-- `blind` (unknown): x rests at the stop line and enters while a vehicle y in i is in predicted conflict with it, but dev.inoperative is not observed at t. -/
def blindTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [xStd k, yCross k] sLine [deadHead [11]]

/-- `branch_1` (violated): Inoperative signal; x rests at its line and enters while vehicle y occupies i with closest approach within p.conflict_horizon below p.conflict_clearance. x is wholly within i at its first observation there (it occupied c at the observation before). -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let x := match k with
      | 0 => xAt (m 2) (m (-27)) (mps 5)
      | 1 => xAt (m 2) (m (-22)) (mps 4)
      | 2 => xAt (m 2) (cm (-1750)) (mps 0)
      | _ => xAt (m 2) (cm (-350)) (mps 4)
    Build.scene t (some 1) [x, yAt (m (5 * (k : Int) - 19)) (m (-2)) Build.east (mps 5)] sLine [deadHead [11]]

/-- `branch_2` (not_applicable): As in forbid, but x's only rest is beyond its stop line, inside the crosswalk, more than p.stop_point_tolerance past the line: no 'such a stop', so the duty that follows it does not arise (the weaker fact, a rest anywhere, would change the verdict). -/
def branch_2Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    let x := match k with
      | 0 => xAt (m 2) (m (-27)) (mps 5)
      | 1 => xAt (m 2) (m (-20)) (mps 5)
      | 2 => xAt (m 2) (m (-13)) (mps 4)
      | 3 => xAt (m 2) (cm (-850)) (mps 0)
      | 4 => xAt (m 2) (m (-5)) (mps 3)
      | _ => xAt (m 2) (m 0) (mps 4)
    Build.scene t (some 1) [x, yStoppedFirst k] sLine [deadHead [11]]

/-- `branch_3` (violated): x rests properly, enters with no conflict, then moves within i while a pedestrian on the crosswalk ahead is in predicted conflict (closest approach within horizon below clearance). -/
def branch_3Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    let p := if k < 5 then Build.user 3 [.pedestrian] (cm 750, m 8) Build.west (mps 0) pedExtent
      else Build.user 3 [.pedestrian] (m 6, m 8) Build.west (cm 150) pedExtent
    Build.scene t (some 1) [xStd k, p] sLine [deadHead [11]]

/-- `branch_4` (violated): x rests at its line, creeps in and is at rest at its first observation in i while vehicle y, within i, closes on it (closest approach 3 m in 0.8 s): cautious (x at rest) but not yielding to a vehicle within the intersection. -/
def branch_4Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    let x := match k with
      | 0 => xAt (m 2) (m (-27)) (mps 5)
      | 1 => xAt (m 2) (m (-22)) (mps 4)
      | 2 => xAt (m 2) (cm (-1750)) (mps 0)
      | 3 => xAt (m 2) (m (-11)) (mps 2)
      | _ => xAt (m 2) (cm (-750)) (mps 0)
    Build.scene t (some 1) [x, yAt (m (26 - 5 * (k : Int))) (cm (-450)) Build.west (mps 5)] sLine [deadHead [11]]

/-- `branch_5` (violated): no pavement line marks c (only a sign-indicated one far back; a pavement line marks c_y); x rests 0.5 m before the near crosswalk, then enters i while vehicle y within i is in predicted conflict. -/
def branch_5Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    let x := match k with
      | 0 => xAt (m 2) (m (-22)) (mps 4)
      | 1 => xAt (m 2) (m (-16)) (mps 4)
      | 2 => xAt (m 2) (cm (-1250)) (mps 0)
      | 3 => xAt (m 2) (m (-9)) (mps 3)
      | _ => xAt (m 2) (m (-5)) (mps 4)
    Build.scene t (some 1) [x, yCross k] sCw [deadHead [11]]

/-- `branch_6` (violated): no pavement line and no crosswalk marks c (those present mark c_y); x rests 1 m short of i with 150 m of sight along the intersecting highway (20 m along its own, 30 m along an unrelated one), then enters i while vehicle y within i is in predicted conflict. -/
def branch_6Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let x := match k with
      | 0 => xAt (m 2) (m (-20)) (mps 4)
      | 1 => xAt (m 2) (m (-14)) (mps 3)
      | 2 => xAt (m 2) (m (-9)) (mps 0)
      | _ => xAt (m 2) (m (-5)) (mps 4)
    let xs := { x with sightAlongWay := some [(30, m 20), (31, m 150), (32, m 30)] }
    Build.scene t (some 1) [xs, yAt (m (5 * (k : Int) - 18)) (m (-2)) Build.east (mps 5)] sView [deadHead [11]]

/-- `branch_7` (violated): the inoperative head is recorded as governing the intersection itself, not c; x rests at its line and enters while vehicle y within i is in predicted conflict. -/
def branch_7Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [xStd k, yCross k] sLine [deadHead [10]]

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Int)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_250_4_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 5000
  , witness "permit" permitTrace .compliant 5000
  , witness "idle" idleTrace .notApplicable 5000
  , witness "blind" blindTrace (.unknown []) 4000 ["dev.inoperative"]
  , witness "branch_1" branch_1Trace .violated 3000
  , witness "branch_2" branch_2Trace .notApplicable 5000
  , witness "branch_3" branch_3Trace .violated 5000
  , witness "branch_4" branch_4Trace .violated 4000
  , witness "branch_5" branch_5Trace .violated 4000
  , witness "branch_6" branch_6Trace .violated 3000
  , witness "branch_7" branch_7Trace .violated 4000 ]

end TrafficSpecWitness.NRS_484B_250_4_o2
