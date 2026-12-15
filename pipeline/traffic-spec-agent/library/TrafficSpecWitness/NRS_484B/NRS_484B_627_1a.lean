/-
  Witnesses for NRS_484B_627_1a.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
  - highway 40: x from -100 m to 400 m, covering the shoulder, the lanes and beyond.
  - roadway edge 30 (right edge for eastbound traffic): a strip y ∈ [-0.1, 0] m.
  - paved shoulder 20: y ∈ [-2.6, -0.1] m, on highway 40.
  - eastbound lane 11: y ∈ [0, w] m (w = 3.6 m, 5.4 m in branch_2), alone in its direction
    (ordinal 1, count 1); westbound lane 12: y ∈ [w, 2w] m, alone in its direction. In branch_1 an
    eastbound lane 13 lies between them (lane 11 ordinal 2 of 2, lane 13 ordinal 1 of 2).
  - speed limit sign 50: maximum 25 m/s, governing the lanes.
  - track 1, the subject: a truck 12 m long, 2 m wide, at 12 m/s eastbound, x = 12·k m at
    k = 0 … 20 s; its reference point 2.5 m north of the edge (forbid), 0.4 m (permit, from k = 3,
    its body over the shoulder), 1.2 m (branch_2).
  - track 2, the follower: a car 5 m long, 1.8 m wide, at 12 m/s, its front 15 m behind the truck's
    rear (gap 15 m against 12 m/s × 2 s = 24 m).
  Applicability needs the impeding condition over the 10 s window: the instants judged are
  10 s … 20 s (`window`).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_627_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_627_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
def xStart : Q := m (-100)
def xEnd : Q := m 400

/-- A lane on highway 40 with its direction, neighbours, ordinal, count and width. -/
def laneOn (id : RegionId) (y0 y1 : Q) (dir : Vec) (left right : Option RegionId) (ord cnt : Nat) : Structure :=
  let l := Build.lane id (box xStart y0 xEnd y1) dir left right (some ord) (some cnt)
  { l with ways := some [40], lane := l.lane.map fun i => { i with width := some (Q.sub y1 y0) } }

def highway : Structure := Build.rect 40 .highway xStart (cm (-300)) xEnd (m 15)
def roadEdge : Structure := { Build.rect 30 .roadEdge xStart (cm (-10)) xEnd (m 0) with ways := some [40] }
def shoulder : Structure :=
  { Build.rect 20 .shoulder xStart (cm (-260)) xEnd (cm (-10)) with paved := some true, ways := some [40] }

/-- One lane each way, each `w` wide, with or without the shoulder and the edge. -/
def twoLaneRoad (w : Q) (withShoulder withEdge : Bool) : List Structure :=
  [highway, laneOn 11 (m 0) w Build.east none none 1 1, laneOn 12 w (Q.add w w) Build.west none none 1 1]
  ++ (if withShoulder then [shoulder] else []) ++ (if withEdge then [roadEdge] else [])

/-- branch_1: two eastbound lanes (11 on the right, 13 on its left), one westbound lane 12. -/
def fourLaneRoad : List Structure :=
  [ highway
  , laneOn 11 (m 0) (cm 360) Build.east (some 13) none 2 2
  , laneOn 13 (cm 360) (cm 720) Build.east none (some 11) 1 2
  , laneOn 12 (cm 720) (cm 1080) Build.west none none 1 1
  , shoulder, roadEdge ]

def speedSign : Device := Build.speedLimit 50 [11, 12] (Units.metresPerSecond 25) .maximum
def speedSignFourLane : Device := Build.speedLimit 50 [11, 12, 13] (Units.metresPerSecond 25) .maximum

/-- The truck at instant `k`, its reference point `y` north of the edge. -/
def truck (k : Nat) (y : Q) : RoadUser :=
  Build.user 1 [.truck] (m (12 * (k : Int)), y) Build.east (Units.metresPerSecond 12) (m 6, m 1, m 2)

/-- The car following the truck: its front 15 m behind the truck's rear. -/
def car (k : Nat) (y : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm (1200 * (k : Int) - 2350), y) Build.east (Units.metresPerSecond 12)
    (cm 250, cm 90, cm 75)

def steps : Nat := 21

/-- `forbid` (violated): A truck at 12 m/s on a two-lane two-way highway with a 3.6 m lane and a paved shoulder on its right, posted maximum 25 m/s; a car follows it at 12 m/s, 15 m behind, for 20 s; the truck keeps its reference point 2.5 m from the right edge and off the shoulder. -/
def forbidTrace : Trace :=
  Build.trace steps 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ truck k (cm 250), car k (cm 180) ]
      (twoLaneRoad (cm 360) true true)
      [ speedSign ]

/-- `permit` (compliant): As in forbid, but after a few seconds the truck moves onto the paved shoulder on its right and stays there. -/
def permitTrace : Trace :=
  Build.trace steps 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ truck k (if k < 3 then cm 250 else cm 40), car k (cm 180) ]
      (twoLaneRoad (cm 360) true true)
      [ speedSign ]

/-- `idle` (not_applicable): The truck travels at 12 m/s on the same highway with no road user behind it. -/
def idleTrace : Trace :=
  Build.trace steps 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ truck k (cm 250) ]
      (twoLaneRoad (cm 360) true true)
      [ speedSign ]

/-- `blind` (unknown): As in forbid, but the gap between the follower and the truck is unobserved. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As in forbid, but the truck's direction has two lanes (lane count 2). -/
def branch_1Trace : Trace :=
  Build.trace steps 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ truck k (cm 250), car k (cm 180) ]
      fourLaneRoad
      [ speedSignFourLane ]

/-- `branch_2` (compliant): no shoulder, a 5.4 m lane (its width less the truck's leaves 3.4 m);
    the truck keeps its reference point 1.2 m from the right edge. -/
def branch_2Trace : Trace :=
  Build.trace steps 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ truck k (cm 120), car k (cm 150) ]
      (twoLaneRoad (cm 540) false true)
      [ speedSign ]

/-- `branch_3` (compliant): as permit, but the roadway edge is not mapped: only the shoulder shows
    the truck at the right side. -/
def branch_3Trace : Trace :=
  Build.trace steps 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ truck k (if k < 3 then cm 250 else cm 40), car k (cm 180) ]
      (twoLaneRoad (cm 360) true false)
      [ speedSign ]

/-- `branch_4` (violated): as forbid, with a flashing speed limit beacon governing the truck's lane
    and a dark one governing the opposite lane only: the limit is in effect for the truck. -/
def branch_4Trace : Trace :=
  Build.trace steps 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ truck k (cm 250), car k (cm 180) ]
      (twoLaneRoad (cm 360) true true)
      [ speedSign
      , { Build.device 61 .speedLimitBeacon [11] with flashing := some true }
      , { Build.device 62 .speedLimitBeacon [12] with flashing := some false } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_627_1a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (10000, 20000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated ]

end TrafficSpecWitness.NRS_484B_627_1a
