/-
  Witnesses for NRS_484B_213_2c.

  The carriageway: a two-lane road along x, from x = -1000 m to x = 3000 m. Lane 10 (y 0..4 m) is
  designated eastbound, lane 11 (y 4..8 m) westbound. The bridge (region 30, elevated structure)
  covers x 40..140 m, y 0..8 m, reference point (90, 4). The subject (track 1, a motor vehicle,
  half-extent 2.5 × 1 × 0.75 m) drives east at 20 m/s, observed at 0, 1 and 2 s.

  - forbid: subject in lane 11 (y = 6) at x = 20, 40, 60: against lane 11's direction, its front
    17.5 m short of the bridge then on it (all under 100 ft = 30.48 m), heading toward the bridge's
    reference point; sight distance 100 m on both lanes, below 20 m/s × 11 s = 220 m.
  - permit: as forbid, the subject in lane 10 (y = 2), its own direction.
  - idle: as forbid, but the bridge lies at x 2000..2100 m, far beyond 100 ft.
  - blind: as forbid, `st.sight_distance` masked.
  - branch_1: as forbid, but the sight distance of lane 11 (the subject's) is 500 m (above 220 m);
    lane 10, which the subject does not occupy, keeps 100 m.
  - branch_2: as forbid, with a one-way roadway (region 40) covering the road.
  - branch_3: subject in lane 11 past the bridge at x = 160, 180, 200 m, moving east, away from the
    bridge's reference point: its rear 17.5 m beyond the bridge at 0 s, yet not approaching.

  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_213_2c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_213_2c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- Eastbound lane 10, y 0..4 m, with a sight distance. -/
def laneEast (sight : Q) : Structure :=
  { Build.lane 10 [(m (-1000), m 0), (m 3000, m 0), (m 3000, m 4), (m (-1000), m 4)] Build.east
    with sightDistance := some sight }

/-- Westbound lane 11, y 4..8 m, with a sight distance. -/
def laneWest (sight : Q) : Structure :=
  { Build.lane 11 [(m (-1000), m 4), (m 3000, m 4), (m 3000, m 8), (m (-1000), m 8)] Build.west
    with sightDistance := some sight }

/-- A bridge over the road from x0 to x1, reference point at its centre. -/
def bridge (x0 x1 : Int) : Structure :=
  { Build.rect 30 .elevatedStructure (m x0) (m 0) (m x1) (m 8)
    with position := some (m ((x0 + x1) / 2), m 4) }

/-- A one-way roadway covering the road. -/
def oneWay : Structure :=
  Build.rect 40 .oneWayRoadway (m (-1000)) (m 0) (m 3000) (m 8)

/-- The subject at (x, y) driving east at 20 m/s. -/
def subject (x y : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m x, m y) Build.east (Units.metresPerSecond 20) (cm 250, cm 100, cm 75)

/-- The scenes: subject starting at x0 in lane centre y, moving east 20 m per second. -/
def mkTrace (x0 y : Int) (structures : List Structure) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subject (x0 + 20 * (k : Int)) y ]
      structures
      [ ]

/-- `forbid` (violated): The subject, in the opposing lane and moving against its direction, heads toward a bridge a short way ahead within one hundred feet, the sight distance at its place below its speed times the passing sight time. -/
def forbidTrace : Trace :=
  mkTrace 20 6 [laneEast (m 100), laneWest (m 100), bridge 40 140]

/-- `permit` (compliant): As forbid, but the subject keeps to a lane of its own direction. -/
def permitTrace : Trace :=
  mkTrace 20 2 [laneEast (m 100), laneWest (m 100), bridge 40 140]

/-- `idle` (not_applicable): The subject drives in the opposing lane far from any bridge, viaduct or tunnel. -/
def idleTrace : Trace :=
  mkTrace 20 6 [laneEast (m 100), laneWest (m 100), bridge 2000 2100]

/-- `blind` (unknown): As forbid, but the sight distance at the subject's place is not recorded. -/
def blindTrace : Trace :=
  mkTrace 20 6 [laneEast (m 100), laneWest (m 100), bridge 40 140]

/-- `branch_1` (not_applicable): As forbid, but the sight distance at the subject's place is long, so the view is not obstructed. -/
def branch_1Trace : Trace :=
  mkTrace 20 6 [laneEast (m 100), laneWest (m 500), bridge 40 140]

/-- `branch_2` (not_applicable): As forbid, but the subject is on a one-way roadway. -/
def branch_2Trace : Trace :=
  mkTrace 20 6 [laneEast (m 100), laneWest (m 100), bridge 40 140, oneWay]

/-- `branch_3` (not_applicable): As forbid, but the subject has passed the bridge and moves away
    from it, still within one hundred feet of it at first: it is not approaching. -/
def branch_3Trace : Trace :=
  mkTrace 160 6 [laneEast (m 100), laneWest (m 100), bridge 40 140]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_213_2c"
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
  , witness "blind" blindTrace (.unknown []) ["st.sight_distance"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_213_2c
