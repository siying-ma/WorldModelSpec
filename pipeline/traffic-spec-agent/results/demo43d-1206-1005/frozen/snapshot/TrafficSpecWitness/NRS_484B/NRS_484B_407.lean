/-
  Witnesses for NRS_484B_407.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - Two-lane road along x from -100 m to 100 m: lane 10 (l1, eastbound) y ∈ [0, 4], lane 11 (l2,
    westbound) y ∈ [4, 8]. Each lane carries the place's sight distance (`sightDistance`).
  - x (track 1) is a motor vehicle, half-extents 2.5 m × 1 m × 0.75 m, observed every second.
  - The turn (forbid, idle, blind, branch_1, branch_2, branch_3): x yaws left at 20 deg/s from
    t = 0 to t = 8 s, its heading 0°, 20°, …, 160°, then 180° from t = 9 s, after which it drives
    west in l2 with no yaw. Its reference point stays low enough that its footprint touches only l1
    at 0° and 20° (never pointing against l2 before the turn), overlaps both lanes from 40° to 160°,
    and at 160° (t = 8 s) still overlaps l1, against whose direction it then points (cos 160° <
    −0.866). From t = 9 s it lies in l2 alone. drv.motion.turning_to_reverse holds at t = 0 … 7 s.
  - permit: the bend is written as lane segments: l1a (x < 0) eastbound and l1b (x > 0) pointing
    20° left of east, with l2a/l2b westbound beside them. x yaws 5 deg/s for 4 s (0° → 20°)
    following the segments, then drives on at 20° with no yaw, never touching l2.
  - branch_1: straight road (curvature 0) with a crest region x ∈ [53, 63] m, about 50 m ahead of
    x's body; sight distance 90 m.
  - branch_3: a one-way roadway (region 30, kind roadway, designated direction east, sight distance
    60 m) with no lanes mapped, on the curve; x makes the same turn: the sight distance is read on
    the roadway x occupies.
  - branch_4: the recording opens at 120° in the same turn; a side lane and a roadway ~25 m off,
    both designated 300°, are pointed against but never overlapped: still violated.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_407
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_407

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
/-- Decimetres, for hand-placed positions. -/
def dm (n : Int) : Q := Units.centimetres (n * 10)
/-- A unit-vector component written to three decimals. -/
def u3 (n : Int) : Q := Units.ratio n 1000

-- Binders ↦ tracks: x ↦ 1

def body : Q × Q × Q := (cm 250, cm 100, cm 75)

/-- Heading of the turn at observation k: 20° per second, 180° from k = 9. -/
def turnHeading (k : Nat) : Vec :=
  match k with
  | 0 => (u3 1000, u3 0)
  | 1 => (u3 940, u3 342)
  | 2 => (u3 766, u3 643)
  | 3 => (u3 500, u3 866)
  | 4 => (u3 174, u3 985)
  | 5 => (u3 (-174), u3 985)
  | 6 => (u3 (-500), u3 866)
  | 7 => (u3 (-766), u3 643)
  | 8 => (u3 (-940), u3 342)
  | _ => (u3 (-1000), u3 0)

/-- Reference point of the turn at observation k. -/
def turnPos (k : Nat) : Vec :=
  match k with
  | 0 => (dm 0, dm 20)
  | 1 => (dm 7, dm 20)
  | 2 => (dm 13, dm 24)
  | 3 => (dm 17, dm 30)
  | 4 => (dm 19, dm 36)
  | 5 => (dm 19, dm 42)
  | 6 => (dm 16, dm 47)
  | 7 => (dm 11, dm 50)
  | 8 => (dm 5, dm 52)
  | j => (dm (-2 - 10 * ((j : Int) - 9)), dm 60)

/-- x making the turn to the opposite direction, with the road's curvature at its position. -/
def turningUser (k : Nat) (curv : Option Q) : RoadUser :=
  let yaw := if k ≤ 8 then Units.degrees 20 else Units.degrees 0
  let spd := if k ≤ 8 then cm 70 else Units.metresPerSecond 1
  let u := Build.withKin (Build.user 1 [.motorVehicle] (turnPos k) (turnHeading k) spd body)
    (fun kn => { kn with yawRate := some yaw })
  { u with roadCurvature := curv }

/-- The two-lane road, each lane carrying the place's sight distance. -/
def twoLanes (sight : Option Q) : List Structure :=
  [ { Build.lane 10 [(m (-100), m 0), (m 100, m 0), (m 100, m 4), (m (-100), m 4)] Build.east
      with sightDistance := sight }
  , { Build.lane 11 [(m (-100), m 4), (m 100, m 4), (m 100, m 8), (m (-100), m 8)] Build.west
      with sightDistance := sight } ]

def curve : Option Q := some (Units.ratio 2 100)       -- 0.02 /m
def straight : Option Q := some Q.zero

def turnTrace (curv : Option Q) (structs : List Structure) : Trace :=
  Build.trace 12 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ turningUser k curv ] structs [ ]

/-- `forbid` (violated): Two-lane road: lane l1 (eastbound) and l2 (westbound); st.curvature at x 0.02 /m, st.sight_distance 60 m. x (ru.aggregate vehicle) in l1 yaws left at 20 deg/s for 9 s, its footprint overlapping l1 until its heading points against l1's st.lane_direction: drv.motion.turning_to_reverse holds during the turn. -/
def forbidTrace : Trace := turnTrace curve (twoLanes (some (m 60)))

/-- Heading of the permit run at observation k: 5° per second up to 20°. -/
def bendHeading (k : Nat) : Vec :=
  match k with
  | 0 => (u3 1000, u3 0)
  | 1 => (u3 996, u3 87)
  | 2 => (u3 985, u3 174)
  | 3 => (u3 966, u3 259)
  | _ => (u3 940, u3 342)

def bendUser (k : Nat) : RoadUser :=
  let yaw := if k ≤ 3 then Units.degrees 5 else Units.degrees 0
  let u := Build.withKin
    (Build.user 1 [.motorVehicle] (m (-2 + (k : Int)), m 2) (bendHeading k) (Units.metresPerSecond 1) body)
    (fun kn => { kn with yawRate := some yaw })
  { u with roadCurvature := curve }

def bendLanes : List Structure :=
  let sd := some (m 60)
  [ { Build.lane 10 [(m (-100), m 0), (m 0, m 0), (m 0, m 4), (m (-100), m 4)] Build.east
      with sightDistance := sd }
  , { Build.lane 12 [(m 0, m 0), (m 100, m 0), (m 100, m 4), (m 0, m 4)] (u3 940, u3 342)
      with sightDistance := sd }
  , { Build.lane 11 [(m (-100), m 4), (m 0, m 4), (m 0, m 8), (m (-100), m 8)] Build.west
      with sightDistance := sd }
  , { Build.lane 13 [(m 0, m 4), (m 100, m 4), (m 100, m 8), (m 0, m 8)] (u3 (-940), u3 (-342))
      with sightDistance := sd } ]

/-- `permit` (compliant): Same curve and sight distance; x follows l1 around the bend, yawing with the road, its heading along each segment of l1: it never points against a lane it overlaps. -/
def permitTrace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ bendUser k ] bendLanes [ ]

/-- `idle` (not_applicable): Straight road (st.curvature 0), no st.crest region, st.sight_distance 400 m; x makes the same turn to the opposite direction: the place is neither a curve nor near a crest with limited sight. -/
def idleTrace : Trace := turnTrace straight (twoLanes (some (m 400)))

/-- `blind` (unknown): As forbid, but st.sight_distance is not observed at x: whether the turn is made where x cannot be seen within 500 ft is unknown. -/
def blindTrace : Trace := turnTrace curve (twoLanes none)

/-- `branch_1` (violated): Straight road (st.curvature 0) with a st.crest region 50 m ahead of x's body, st.sight_distance 90 m; x turns to the opposite direction as in forbid. -/
def branch_1Trace : Trace :=
  turnTrace straight (twoLanes (some (m 90)) ++ [ Build.rect 20 .crest (m 53) (m 0) (m 63) (m 8) ])

/-- `branch_2` (not_applicable): Curve as in forbid but st.sight_distance 300 m (beyond 500 ft); x turns to the opposite direction. -/
def branch_2Trace : Trace := turnTrace curve (twoLanes (some (m 300)))

/-- `branch_3` (violated): a one-way roadway (designated east, sight distance 60 m, no lanes
    mapped) on the curve; x turns to the opposite direction: the sight distance is the roadway's. -/
def branch_3Trace : Trace :=
  turnTrace curve
    [ { Build.region 30 .roadway [(m (-100), m 0), (m 100, m 0), (m 100, m 8), (m (-100), m 8)]
        with lane := some { direction := some Build.east }, sightDistance := some (m 60) } ]

/-- `branch_4` (violated): the recording opens with x already at 120° in the same turn on the curve
    (sight 60 m); a side lane (14) and a roadway (31) some 25 m off, both designated 300°, are ones
    x's heading points against but its footprint never overlaps: the reversal is read against the
    carriers x is on, so the turn is still one to the opposite direction. -/
def branch_4Trace : Trace :=
  let far : List Structure :=
    [ Build.lane 14 [(m 0, m 30), (m 20, m 30), (m 20, m 34), (m 0, m 34)] (u3 500, u3 (-866))
    , { Build.region 31 .roadway [(m 0, m 40), (m 20, m 40), (m 20, m 48), (m 0, m 48)]
        with lane := some { direction := some (u3 500, u3 (-866)) } } ]
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ turningUser (k + 6) curve ] (twoLanes (some (m 60)) ++ far) [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_407"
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
  , witness "blind" blindTrace (.unknown []) ["st.sight_distance"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated ]

end TrafficSpecWitness.NRS_484B_407
