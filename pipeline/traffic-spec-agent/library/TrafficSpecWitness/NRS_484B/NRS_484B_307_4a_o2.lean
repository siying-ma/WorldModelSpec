/-
  Witnesses for NRS_484B_307_4a_o2.

  Geometry (metres, +x east, +y north), every figure the witness's own:
  - intersection x (10): the square (0,0)–(20,20);
  - lane L1 (21): northbound approach (10,−30)–(20,0), entering x; in `branch_5`/`branch_6` a
    roadway segment R (25) on the same ground, recorded as an approach entering x;
  - lane L2 (22): westbound approach on the east leg (24,10)–(60,20), entering x;
  - crosswalk w (30): (20,0)–(24,20) across the east leg, marking L2's entrance (observed);
  - signal head g (40) governing L1 (or R); in `branch_6` a second head (41) on L1 showing red.
  Subject s (track 1): a motor vehicle, half-extents 1.4 × 0.9 m; at t=0 s it is at (15,−6) in the
  approach only, at t=1 s at (15,−1) straddling the approach and x (its entry), at t=2 s inside x.
  Pedestrian o (track 2): half-extents 0.3 m, in the crosswalk. Vehicle o (track 3) inside x.
  Instants 1 s apart from t = 0.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_4a_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_4a_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def intersectionX : Structure := Build.rect 10 .intersection (m 0) (m 0) (m 20) (m 20)
def laneL1 : Structure := Build.lane 21 (box 10 (-30) 20 0) Build.north (enters := some 10)
def laneL2 : Structure := Build.lane 22 (box 24 10 60 20) Build.west (enters := some 10)
def roadR : Structure :=
  { Build.rect 25 .roadway (m 10) (m (-30)) (m 20) (m 0) with
    lane := some { direction := some Build.north, entersIntersection := some 10 } }
def crosswalkW : Structure :=
  { Build.rect 30 .crosswalk (m 20) (m 0) (m 24) (m 20) with
    marked := some true, entranceOf := [22], entranceObserved := true }

/-- A short lane on R's ground ending 2 m before x, recorded as entering no intersection. -/
def laneL5 : Structure := Build.lane 26 (box 10 (-30) 20 (-2)) Build.north (entersNone := true)

def laneWorld : List Structure := [intersectionX, laneL1, laneL2, crosswalkW]
def roadWorld : List Structure := [intersectionX, roadR, laneL5, laneL2, crosswalkW]

/-- Subject s at a position, heading, speed (m/s) and longitudinal acceleration (m/s²). -/
def sAt (px py : Q) (h : Vec) (v : Int) (a : Int) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (px, py) h (Units.metresPerSecond v) (cm 140, cm 90, cm 80))
    (fun k => { k with accelLongitudinal := some (Units.metresPerSecondSq a) })

/-- Pedestrian o heading north at a speed. -/
def pedAt (px py : Q) (v : Int) : RoadUser :=
  Build.user 2 [.pedestrian] (px, py) Build.north (Units.metresPerSecond v) (cm 30, cm 30, cm 90)

/-- Vehicle o at rest, heading north. -/
def carAt (px py : Q) : RoadUser :=
  Build.user 3 [.motorVehicle] (px, py) Build.north (Units.metresPerSecond 0) (cm 140, cm 90, cm 80)

/-- s comes up L1 at 5 m/s, enters x at t=1 s and is turning right inside x at t=2 s; `aLast` is its
    acceleration at t=2 s. -/
def sRight (aLast : Int) (k : Nat) : RoadUser :=
  match k with
  | 0 => sAt (m 15) (m (-6)) Build.north 5 0
  | 1 => sAt (m 15) (m (-1)) Build.north 5 0
  | _ => sAt (m 17) (m 5) Build.east 5 aLast

/-- s comes up L1 at `v` m/s, enters x at t=1 s and is turning left inside x at t=2 s. -/
def sLeft (v : Int) (k : Nat) : RoadUser :=
  match k with
  | 0 => sAt (m 15) (m (-6)) Build.north v 0
  | 1 => sAt (m 15) (m (-1)) Build.north v 0
  | _ => sAt (m 13) (m 10) Build.west v 0

/-- A pedestrian standing in the crosswalk on s's right-turn path. -/
def pedStanding : RoadUser := pedAt (m 22) (m 5) 0

/-- `forbid` (violated): head g governing s's approach lane displays green_arrow(right) alone; s turns right within x at 5 m/s with kin.accel_longitudinal 0 toward pedestrian o in a crosswalk marking an entrance into x, approaching it within p.pedestrian_crossing_conflict_horizon to below p.pedestrian_crossing_conflict_clearance -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sRight 0 k, pedStanding] laneWorld [Build.signal 40 [21] [.greenArrow .right]]

/-- `permit` (compliant): as forbid, but s halts within x until o leaves the crosswalk -/
def permitS (k : Nat) : RoadUser :=
  match k with
  | 0 => sAt (m 15) (m (-6)) Build.north 5 (-3)
  | 1 => sAt (m 15) (m (-1)) Build.north 3 (-3)
  | _ => sAt (cm 1850) (m 5) Build.east 0 0
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [permitS k, pedAt (cm 2050) (m ((k : Int) + 1)) 1] laneWorld
      [Build.signal 40 [21] [.greenArrow .right]]

/-- `idle` (not_applicable): g governing s's approach lane displays circular_red and s waits before x -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAt (m 15) (m (-3)) Build.north 0 0, pedStanding] laneWorld
      [Build.signal 40 [21] [.circularRed]]

/-- `blind` (unknown): as forbid, but s's kin.accel_longitudinal is not observed -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): g displays green_arrow(left) alone and s turns left through x with no other road user in the scene -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sLeft 5 k] laneWorld [Build.signal 40 [21] [.greenArrow .left]]

/-- `branch_2` (violated): g displays green_arrow(left) alone; vehicle o is within x; s at 6 m/s without deceleration approaches o within p.conflict_horizon to below p.conflict_clearance -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sLeft 6 k, carAt (m 8) (m 10)] laneWorld
      [Build.signal 40 [21] [.greenArrow .left]]

/-- `branch_3` (compliant): as forbid, but s decelerates at 3 m/s² inside x (conflict response). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sRight (-3) k, pedStanding] laneWorld [Build.signal 40 [21] [.greenArrow .right]]

/-- `branch_4` (compliant): as branch_2, but vehicle o stands in x 4 m off s's path, so the closest
    approach stays above p.conflict_clearance. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sLeft 6 k, carAt (m 8) (m 14)] laneWorld
      [Build.signal 40 [21] [.greenArrow .left]]

/-- `branch_5` (violated): as forbid, but s approaches through a roadway segment R recorded as entering
    x, which g governs; the only lane s occupies (L5) enters no intersection. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sRight 0 k, pedStanding] roadWorld [Build.signal 40 [25] [.greenArrow .right]]

/-- `branch_6` (not_applicable): s occupies lane L1 entering x, governed by a head showing red, and a
    roadway R beneath it recorded as entering x and governed by g with green_arrow(right): R is no
    approach carrier where s occupies a lane entering x. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sRight 0 k, pedStanding] [intersectionX, laneL1, roadR, laneL2, crosswalkW]
      [Build.signal 40 [25] [.greenArrow .right], Build.signal 41 [21] [.circularRed]]

/-- `branch_7` (not_applicable): as forbid, but g shows circular_green beside green_arrow(right): the
    arrow is not alone. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [sRight 0 k, pedStanding] laneWorld
      [Build.signal 40 [21] [.greenArrow .right, .circularGreen]]

/-- `branch_8` (violated): one instant; s on roadway approach R (and on L5, entering no
    intersection) under g's green_arrow(right) alone, at 5 m/s without deceleration toward vehicle o
    standing in x 10 m ahead. -/
def branch_8Trace : Trace :=
  Build.trace 1 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [sAt (m 15) (m (-6)) Build.north 5 0, carAt (m 15) (m 4)] roadWorld
      [Build.signal 40 [25] [.greenArrow .right]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (lastMs : Nat := 2000) : Scenario :=
  { name := name
    rule := "NRS_484B_307_4a_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastMs)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant (lastMs := 3000)
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.accel_longitudinal"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .violated (lastMs := 0) ]

end TrafficSpecWitness.NRS_484B_307_4a_o2
