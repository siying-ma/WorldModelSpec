/-
  Witnesses for NRS_484B_297_1.

  Geometry (world frame, +x east, +y north). Highway h (region 1) spans x ∈ [-50, 50] m,
  y ∈ [-4, 6] m. Its roadway (2) covers y ∈ [-3.5, 3.5] and is written with two lanes: eastbound
  lane 3 at y ∈ [-3.5, 0] (direction east) and westbound lane 4 at y ∈ [0, 3.5] (direction west).
  The sidewalk (5) lies on h at y ∈ [3.5, 6]. Every part lies on h (`ways = [1]`).

  The pedestrian s (track 1) has a body 0.5 m × 0.5 m and walks at 1.4 m/s; observations every
  0.5 s, so it moves 0.7 m between them.

  - forbid: s walks east in lane 3 at y = -0.75 (body top at -0.5): the sidewalk is 4 m away,
    well inside the reach; its velocity lies on the lane's axis.
  - permit: s walks north across lane 3 at x = 0 (y from -2.4 to -1.0), at right angles to it.
  - idle: as forbid, but the highway is wider (y up to 24) and its only sidewalk lies at
    y ∈ [21, 23], 21.5 m from s's body, beyond the reach.
  - blind: forbid with kin.velocity masked.
  - branch_1: an impassable section (6) on h covers the sidewalk at x ∈ [10, 20]; s stands on the
    sidewalk beside it, steps off into lane 4 at 0.35 m from it and walks east along lane 4:
    NRS_484B_297_6_o1 (and o2) applies.
  - branch_2: h widened to y ∈ [-6, 6] with a shoulder (7) at y ∈ [-5.5, -3.5] carrying direction
    east; s walks east on the shoulder at y = -4.5, on no lane, 7.75 m from the sidewalk: the
    shoulder is the carrier where no lane is occupied (violated).
  - branch_3: the roadway is written without lanes and carries direction east; s walks east on it
    3.25 m from the sidewalk: the roadway is the carrier where no lane exists (violated).

  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_297_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_297_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def walkSpeed : Q := Units.micrometresPerSecond 1400000
def body : Q × Q × Q := (cm 25, cm 25, cm 90)
def step : Q := Units.milliseconds 500

def hwy : Structure := Build.rect 1 .highway (m (-50)) (m (-4)) (m 50) (m 6)
def hwyWide : Structure := Build.rect 1 .highway (m (-50)) (m (-4)) (m 50) (m 24)
def roadway : Structure :=
  { Build.rect 2 .roadway (m (-50)) (cm (-350)) (m 50) (cm 350) with ways := some [1] }
def laneEast : Structure :=
  { Build.lane 3 [(m (-50), cm (-350)), (m 50, cm (-350)), (m 50, m 0), (m (-50), m 0)] Build.east
    with ways := some [1] }
def laneWest : Structure :=
  { Build.lane 4 [(m (-50), m 0), (m 50, m 0), (m 50, cm 350), (m (-50), cm 350)] Build.west
    with ways := some [1] }
def sidewalk : Structure :=
  { Build.rect 5 .sidewalk (m (-50)) (cm 350) (m 50) (m 6) with ways := some [1] }
def sidewalkFar : Structure :=
  { Build.rect 5 .sidewalk (m (-50)) (m 21) (m 50) (m 23) with ways := some [1] }
def impassable : Structure :=
  { Build.rect 6 .impassableSection (m 10) (cm 350) (m 20) (m 6) with ways := some [1] }
/-- A roadway written without lanes, carrying its direction. -/
def roadwayNoLanes : Structure :=
  { Build.rect 2 .roadway (m (-50)) (cm (-350)) (m 50) (cm 350) with
    ways := some [1], lane := some { direction := some Build.east } }

/-- A wider highway taking in a shoulder south of the eastbound lane. -/
def hwyShoulder : Structure := Build.rect 1 .highway (m (-50)) (m (-6)) (m 50) (m 6)
/-- The shoulder (7) south of lane 3, carrying direction east. -/
def shoulder : Structure :=
  { Build.rect 7 .shoulder (m (-50)) (cm (-550)) (m 50) (cm (-350)) with
    ways := some [1], lane := some { direction := some Build.east } }

def ped (x y : Q) (h : Vec) : RoadUser := Build.user 1 [.pedestrian] (x, y) h walkSpeed body

def street : List Structure := [hwy, roadway, laneEast, laneWest, sidewalk]

/-- `forbid` (violated): pedestrian s walks at 1.4 m/s along a lane of highway h (velocity aligned with st.lane_direction), off any sidewalk, with a sidewalk on h 4 m from its body -/
def forbidTrace : Trace :=
  Build.trace 3 0 step fun k t =>
    Build.scene t (some 1)
      [ ped (cm (-70 + 70 * (k : Int))) (cm (-75)) Build.east ]
      street
      [ ]

/-- `permit` (compliant): as forbid, but s crosses the lane at right angles to its direction -/
def permitTrace : Trace :=
  Build.trace 3 0 step fun k t =>
    Build.scene t (some 1)
      [ ped (m 0) (cm (-240 + 70 * (k : Int))) Build.north ]
      street
      [ ]

/-- `idle` (not_applicable): s walks along a lane of highway h on which no sidewalk lies within p.sidewalk_reach -/
def idleTrace : Trace :=
  Build.trace 3 0 step fun k t =>
    Build.scene t (some 1)
      [ ped (cm (-70 + 70 * (k : Int))) (cm (-75)) Build.east ]
      [hwyWide, roadway, laneEast, laneWest, sidewalkFar]
      [ ]

/-- `blind` (unknown): as forbid, but s's kin.velocity is not observed -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): s left a sidewalk of h while within p.obstruction_reach of an impassable section on h and walks along the adjacent lane around it, so NRS_484B_297_6_o1 applies to s -/
def branch_1Trace : Trace :=
  Build.trace 5 0 step fun k t =>
    Build.scene t (some 1)
      [ if k == 0 then ped (cm 930) (cm 420) Build.east
        else ped (cm (930 + 70 * (k : Int))) (cm 290) Build.east ]
      (street ++ [impassable])
      [ ]

/-- `branch_2` (violated): s walks east along the shoulder beside the lanes of h, on no lane, with
    the sidewalk of h 7.75 m from its body: the shoulder is the carrier where no lane is occupied -/
def branch_2Trace : Trace :=
  Build.trace 3 0 step fun k t =>
    Build.scene t (some 1)
      [ ped (cm (-70 + 70 * (k : Int))) (cm (-450)) Build.east ]
      [hwyShoulder, roadway, laneEast, laneWest, sidewalk, shoulder]
      [ ]

/-- `branch_3` (violated): s walks along a roadway written without lanes, carrying its direction,
    with the sidewalk of its highway 3.25 m away: the roadway is the carrier where no lane exists -/
def branch_3Trace : Trace :=
  Build.trace 3 0 step fun k t =>
    Build.scene t (some 1)
      [ ped (cm (-70 + 70 * (k : Int))) (m 0) Build.east ]
      [hwy, roadwayNoLanes, sidewalk]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_297_1"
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
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.NRS_484B_297_1
