/-
  Witnesses for NRS_484B_227_1_o3.

  Geometry (metres, +x east, +y north; every figure is the witness's own):
  - highway h (region 1): x ∈ [-100, 200], y ∈ [-20, 20] (y ∈ [-40, 20] for the wide-R1 scenes);
  - R1 (region 2): eastbound roadway, y ∈ [-12, -2] (y ∈ [-32, -2] when wide), on h;
  - R2 (region 3): westbound roadway, y ∈ [2, 12], on h;
  - medians on h, y ∈ [-2, 2]: M (region 4) with no opening; in `permit` M covers x ≤ 40, the
    opening M2 (region 5) x ∈ [40, 60], M3 (region 6) x ≥ 60; in `branch_2` M stops at the
    intersection I (region 7, x ∈ [50, 70]) and M3 resumes at x = 70;
  - x (track 1): a motor vehicle, half-extents 2 m × 1 m × 1 m, observed every second; its yaw rate
    is set per observation. Traces are padded 4 s after (last scene repeated) so the windows ahead
    lie within the recording; `window` names the observations spoken about.
  Run's values: yaw resolution 2 deg/s, turn cosine 0.707, reversal cosine 0.866, reversal window
  15 s, place window 3 s. Turn observations depart by 60° or more (cosine ≤ 0.5), the lane change by
  10° (cosine 0.985); yaw rates are 20–90 deg/s against 2.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_227_1_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

/-- A heading from thousandths. -/
def hd (a b : Int) : Vec := (Units.ratio a 1000, Units.ratio b 1000)

/-- x at a position with a heading and a yaw rate (deg/s). -/
def veh (p : Int × Int) (h : Vec) (yaw : Int) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (m p.1, m p.2) h (Units.metresPerSecond 5) (m 2, m 1, m 1))
    (fun k => { k with yawRate := some (Units.degrees yaw) })

def highway (y0 : Int) : Structure := Build.rect 1 .highway (m (-100)) (m y0) (m 200) (m 20)

def roadway (id : Nat) (x0 y0 x1 y1 : Int) (dir : Vec) : Structure :=
  { Build.rect id .roadway (m x0) (m y0) (m x1) (m y1) with
      lane := some { direction := some dir }, ways := some [1] }

def median (id : Nat) (x0 x1 : Int) (opening : Bool) : Structure :=
  { Build.rect id .medianOrDivider (m x0) (m (-2)) (m x1) (m 2) with
      opening := some opening, ways := some [1] }

def intersection (id : Nat) (x0 y0 x1 y1 : Int) : Structure :=
  { Build.rect id .intersection (m x0) (m y0) (m x1) (m y1) with ways := some [1] }

/-- The divided highway: R1 eastbound, R2 westbound, a closed median between. -/
def divided : List Structure :=
  [ highway (-20), roadway 2 (-100) (-12) 200 (-2) Build.east, roadway 3 (-100) 2 200 12 Build.west,
    median 4 (-100) 200 false ]

/-- The same with a wide R1. -/
def dividedWide : List Structure :=
  [ highway (-40), roadway 2 (-100) (-32) 200 (-2) Build.east, roadway 3 (-100) 2 200 12 Build.west,
    median 4 (-100) 200 false ]

/-- A trace of x's poses over the structures, one second apart, padded 4 s after. -/
def poses (ss : List Structure) (ps : List ((Int × Int) × Vec × Int)) : Trace :=
  Build.pad
    (Build.trace ps.length 0 (Units.seconds 1) fun k t =>
      let p := ps.getD k ((0, 0), Build.east, 0)
      Build.scene t (some 1) [veh p.1 p.2.1 p.2.2] ss [])
    (Units.seconds 0) (Units.seconds 4) (Units.seconds 1)

-- Binders ↦ tracks: x ↦ 1

/-- x's left turn on R1: yaw 20 deg/s, heading from east to north, footprint on R1 throughout.
    The yaw rate at a scene is the heading change over the second before it. -/
def leftTurnPoses : List ((Int × Int) × Vec × Int) :=
  [ ((30, -8), Build.east, 0), ((34, -8), Build.east, 0), ((38, -8), hd 940 342, 20),
    ((41, -8), hd 766 643, 20), ((43, -8), hd 500 866, 20), ((44, -8), hd 174 985, 20),
    ((44, -7), Build.north, 10), ((44, -6), Build.north, 0) ]

/-- `forbid` (violated): A highway h with an eastbound roadway R1 and a westbound roadway R2 separated by a median M (opening false), no intersection near. x on R1 yaws left at 20 deg/s until its heading points north across R1 while still overlapping R1: a left turn away from any opening or intersection, violated. -/
def forbidTrace : Trace := poses divided leftTurnPoses

/-- `permit` (compliant): Same highway with a median region M2 on h whose opening attribute is true. x on R1 makes a U-turn whose sweep passes through M2 and ends on R2 heading west; x overlaps M2 within the place window of every turning observation: compliant.
    At 2 s x has turned 60° left on R1 before reaching M2 (overlapped at 3 s and 4 s): the window
    ahead exempts it; at 3 s it overlaps R1 and M2 heading north. -/
def permitTrace : Trace :=
  poses
    [ highway (-20), roadway 2 (-100) (-12) 200 (-2) Build.east, roadway 3 (-100) 2 200 12 Build.west,
      median 4 (-100) 40 false, median 5 40 60 true, median 6 60 200 false ]
    [ ((30, -7), Build.east, 0), ((37, -7), Build.east, 0), ((44, -7), hd 500 866, 60),
      ((48, -3), Build.north, 30), ((48, 3), hd (-707) 707, 45), ((44, 7), Build.west, 45),
      ((39, 7), Build.west, 0), ((34, 7), Build.west, 0) ]

/-- `idle` (not_applicable): A two-way highway with one roadway and no median_or_divider on it; x makes a left turn into a driveway: not a divided highway, not applicable. -/
def idleTrace : Trace :=
  poses
    [ highway (-20), { Build.rect 2 .roadway (m (-100)) (m (-10)) (m 200) (m 10) with ways := some [1] } ]
    leftTurnPoses

/-- `blind` (unknown): Same heading history as forbid, but the source does not observe x's yaw rate: whether x is turning is unknown, so unknown. -/
def blindTrace : Trace := poses divided leftTurnPoses

/-- `branch_1` (violated): x makes a U-turn on a wide R1 away from any opening or intersection, ending pointing west against R1: turning_to_reverse holds during the sweep, violated.
    At 2 s x points 30° left of R1 (cosine 0.866, no left turn) and yaws: only the U-turn leaf
    decides. -/
def branch_1Trace : Trace :=
  poses dividedWide
    [ ((30, -20), Build.east, 0), ((34, -20), Build.east, 0), ((38, -19), hd 866 500, 30),
      ((39, -16), Build.north, 60), ((38, -13), hd (-707) 707, 45), ((35, -12), Build.west, 45),
      ((30, -11), Build.west, 0), ((25, -11), Build.west, 0) ]

/-- `branch_2` (compliant): x turns left from R1 at an intersection lying on h, overlapping the intersection within the place window of the turning observations: compliant.
    At 2 s x has turned 60° left on R1 just before the intersection (x < 50), which it overlaps at
    3 s: the window ahead exempts it. -/
def branch_2Trace : Trace :=
  poses
    [ highway (-20), roadway 2 (-100) (-12) 200 (-2) Build.east, roadway 3 (-100) 2 200 12 Build.west,
      median 4 (-100) 50 false, median 6 70 200 false, intersection 7 50 (-12) 70 12 ]
    [ ((40, -7), Build.east, 0), ((46, -7), Build.east, 0), ((48, -6), hd 500 866, 60),
      ((52, -1), Build.north, 30), ((53, 7), Build.north, 0), ((53, 14), Build.north, 0) ]

/-- `branch_3` (compliant): x changes lanes to the left on R1, its heading departing a few degrees only (cosine above p.turn_heading_cos): no left turn, compliant. -/
def branch_3Trace : Trace :=
  poses divided
    [ ((30, -9), Build.east, 0), ((35, -9), hd 996 87, 5), ((40, -8), hd 985 174, 5),
      ((45, -6), hd 996 87, -5), ((50, -5), Build.east, -5), ((55, -5), Build.east, 0) ]

/-- `branch_4` (compliant): x crosses an intersection on a wide R1 and, once past it, sweeps a
    U-turn on R1 within the place window after leaving the intersection: the window behind
    exempts the turning observations. -/
def branch_4Trace : Trace :=
  poses
    [ highway (-40), roadway 2 (-100) (-32) 200 (-2) Build.east, roadway 3 (-100) 2 200 12 Build.west,
      median 4 (-100) 50 false, median 6 70 200 false, intersection 7 50 (-32) 70 12 ]
    [ ((40, -25), Build.east, 0), ((52, -25), Build.east, 0), ((73, -25), hd 500 866, 60),
      ((75, -21), hd (-500) 866, 60), ((73, -18), Build.west, 60), ((73, -18), Build.west, 0) ]

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Nat)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_227_1_o3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 7000
  , witness "permit" permitTrace .compliant 7000
  , witness "idle" idleTrace .notApplicable 7000
  , witness "blind" blindTrace (.unknown []) 7000 ["kin.yaw_rate"]
  , witness "branch_1" branch_1Trace .violated 7000
  , witness "branch_2" branch_2Trace .compliant 5000
  , witness "branch_3" branch_3Trace .compliant 5000
  , witness "branch_4" branch_4Trace .compliant 5000 ]

end TrafficSpecWitness.NRS_484B_227_1_o3
