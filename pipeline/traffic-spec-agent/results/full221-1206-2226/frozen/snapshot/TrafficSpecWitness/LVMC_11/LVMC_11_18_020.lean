/-
  Witnesses for LVMC_11_18_020.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - a two-lane north–south road: lane 1 (northbound, x 0..4 m, direction north) and lane 2
    (southbound, x -4..0 m, direction south), both y -50..30 m;
  - crosswalk 3 across both lanes, y 0..5 m, recorded as marking lane 1's entrance (complete list);
  - zone sign 10, kind school_crossing, not an end sign, governing lane 1 (in `idle` it governs
    lane 2 only);
  - the subject, track 1, a motor vehicle (half extents 2.5 × 1 m) at x = 2 m heading north:
    y = -10 m (footprint -12.5..-7.5, outside the crosswalk), then -2 m (footprint -4.5..0.5,
    entering it), then -1 m (still in it); occupancy is derived from the footprints;
  - a pedestrian, track 2, standing in the crosswalk at (3.5, 2) over lane 1 (`forbid`, `blind`,
    `idle`) or at (-2, 2) over lane 2 (`permit`);
  - in `branch_2` a motor vehicle, track 2, at (2, 5) heading north, in the crosswalk over lane 1.
  Instants 0, 1, 2 s.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_18_020
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_18_020

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneN : Structure :=
  Build.lane 1 [(m 0, m (-50)), (m 4, m (-50)), (m 4, m 30), (m 0, m 30)] Build.north
def laneS : Structure :=
  Build.lane 2 [(m (-4), m (-50)), (m 0, m (-50)), (m 0, m 30), (m (-4), m 30)] Build.south
def crosswalk : Structure :=
  { Build.rect 3 .crosswalk (m (-4)) (m 0) (m 4) (m 5) with
      entranceOf := [1], entranceObserved := true, marked := some true }

def structures : List Structure := [laneN, laneS, crosswalk]

def schoolXing (governs : List RegionId) : Device :=
  Build.zoneSign 10 governs .schoolCrossing false (some {})

/-- The subject's position along the lane at instant k. -/
def subjectY (k : Nat) : Q :=
  match k with
  | 0 => m (-10)
  | 1 => m (-2)
  | _ => m (-1)

def subject (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 2, subjectY k) Build.north (Units.metresPerSecond 4)
    (cm 250, m 1, cm 80)

def pedestrianAt (x y : Q) : RoadUser :=
  Build.user 2 [.pedestrian] (x, y) Build.east (Units.metresPerSecond 1) (cm 30, cm 30, cm 90)

/-- `forbid` (violated): A car approaches on a lane governed by a School-Xing zone sign; the crosswalk marking that lane's entrance has a pedestrian walking in it over that lane; the car drives into the crosswalk while the pedestrian is there. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject k, pedestrianAt (cm 350) (m 2) ]
      structures
      [ schoolXing [1] ]

/-- `permit` (compliant): Same approach and sign; the only pedestrian in the crosswalk is over the opposite-direction lanes; the car drives into the crosswalk. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject k, pedestrianAt (m (-2)) (m 2) ]
      structures
      [ schoolXing [1] ]

/-- `idle` (not_applicable): The car approaches a crosswalk with a pedestrian on its side, but no School-Xing zone sign governs its lane (the only one governs the opposite lane). -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject k, pedestrianAt (cm 350) (m 2) ]
      structures
      [ schoolXing [2] ]

/-- `blind` (unknown): School-Xing approach; a pedestrian stands in the crosswalk and the car drives into it, but the source records no lane directions, so the pedestrian's side is undecided. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject k, pedestrianAt (cm 350) (m 2) ]
      structures
      [ schoolXing [1] ]

/-- `branch_1` (compliant): School-Xing approach with no other road user in the scene; the car drives into the crosswalk: decided for the subject alone. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject k ]
      structures
      [ schoolXing [1] ]

/-- `branch_2` (compliant): School-Xing approach; another car (a vehicle) occupies the crosswalk over the subject's lanes; the subject drives into the crosswalk: no person attempting to cross is there. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject k
      , Build.user 2 [.motorVehicle] (m 2, m 5) Build.north (Units.metresPerSecond 1)
          (cm 250, m 1, cm 80) ]
      structures
      [ schoolXing [1] ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_18_020"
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
  , witness "branch_2" branch_2Trace .compliant ]

end TrafficSpecWitness.LVMC_11_18_020
