/-
  Witnesses for LVMC_11_18_020.

  Geometry (the witness's own figures, none in the rule): a two-way street along y, +y north.
  Lane 10 northbound, x ∈ [0, 4], y ∈ [-60, 4], entering intersection 30 (x ∈ [-4, 4],
  y ∈ [5, 13]); lane 11 southbound, x ∈ [-4, 0], y ∈ [-60, 4], recorded as entering no
  intersection. Crosswalk 20 spans the street at x ∈ [-4, 4], y ∈ [0, 4], overlying the lanes'
  north ends; it is recorded as marking lane 10's entrance only. Zone sign 40, kind
  school_crossing, governs lane 10. The city-limits assumption holds in every scene.
  s (track 1) is a motor vehicle, half-length 2.5 m, half-width 1 m, at x = 2 heading north; it
  is clear of the crosswalk at y ≤ -4 (front at -1.5) and enters it at y = -2 (front at 0.5).
  p (track 2) is a pedestrian (half-extents 0.3 m) standing at (2, 2), over lane 10 inside the
  crosswalk, or at (-2, 2), over lane 11. Instants 1 s apart from t = 0.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_18_020
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_18_020

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asms : List (AsmId × Bool) := [("asm.within_city_limits", true)]

def laneN : Structure :=
  Build.lane 10 [(m 0, m (-60)), (m 4, m (-60)), (m 4, m 4), (m 0, m 4)] Build.north
    (enters := some 30)
def laneS : Structure :=
  Build.lane 11 [(m (-4), m (-60)), (m 0, m (-60)), (m 0, m 4), (m (-4), m 4)] Build.south
    (entersNone := true)
def junction : Structure := Build.rect 30 .intersection (m (-4)) (m 5) (m 4) (m 13)
def crosswalkOf (marks : List RegionId) : Structure :=
  { Build.rect 20 .crosswalk (m (-4)) (m 0) (m 4) (m 4) with
      entranceOf := marks, entranceObserved := true }

def laneStructures : List Structure := [laneN, laneS, crosswalkOf [10], junction]

def schoolXing (governs : List RegionId) : Device :=
  Build.zoneSign 40 governs .schoolCrossing false (some {})

def subjectAt (y v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 2, y) Build.north v (cm 250, m 1, cm 80)

def pedAt (x y : Q) : RoadUser :=
  Build.user 2 [.pedestrian] (x, y) Build.east Q.zero (cm 30, cm 30, cm 90)

/-- s approaching and entering at the third instant. -/
def approachY : Nat → Q
  | 0 => m (-12)
  | 1 => m (-6)
  | _ => m (-2)
def approachV : Nat → Q
  | 0 => Units.metresPerSecond 6
  | 1 => Units.metresPerSecond 5
  | _ => Units.metresPerSecond 4

def sceneWith (t : Timestamp) (users : List RoadUser) (structs : List Structure)
    (devs : List Device) : Scene :=
  Build.scene t (some 1) users structs devs (assumptions := asms)

/-- `forbid` (violated): A school_crossing zone sign governs lane c, crosswalk k marks c's entrance; a pedestrian p stands in k over c; s on c enters k. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [subjectAt (approachY k) (approachV k), pedAt (m 2) (m 2)]
      laneStructures [schoolXing [10]]

/-- `permit` (compliant): Same scene; s halts short of k until p has left k, then enters k. -/
def permitY : Nat → Q
  | 0 => m (-12)
  | 1 => m (-6)
  | 2 => m (-4)
  | 3 => m (-4)
  | _ => m (-2)
def permitV : Nat → Q
  | 0 => Units.metresPerSecond 6
  | 1 => Units.metresPerSecond 2
  | 2 => Q.zero
  | 3 => Q.zero
  | _ => Units.metresPerSecond 2
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    sceneWith t
      [subjectAt (permitY k) (permitV k), if k < 3 then pedAt (m 2) (m 2) else pedAt (m 7) (m 2)]
      laneStructures [schoolXing [10]]

/-- `idle` (not_applicable): No school_crossing zone sign governs c; s enters k while p is in it.
    (The sign governs only the southbound lane 11.) -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [subjectAt (approachY k) (approachV k), pedAt (m 2) (m 2)]
      laneStructures [schoolXing [11]]

/-- `blind` (unknown): As forbid, but what the zone sign governs is not observed, so whether the crosswalk is one where the sign is displayed for s is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): p is in k only over a lane of the opposite direction, which k does not mark as an entrance; s enters k. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [subjectAt (approachY k) (approachV k), pedAt (m (-2)) (m 2)]
      laneStructures [schoolXing [10]]

/-- `branch_2` (compliant): No other road user is in the scene; s enters k. The duty binds s alone and is met. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [subjectAt (approachY k) (approachV k)]
      laneStructures [schoolXing [10]]

/-- `branch_3` (violated): a street written without lane regions: roadway 12, a directed approach
    segment entering intersection 30, is the carrier; k marks its entrance and the sign governs it;
    p stands in k over it; s on it enters k. -/
def roadwayN : Structure :=
  { Build.rect 12 .roadway (m 0) (m (-60)) (m 4) (m 4) with
      lane := some { direction := some Build.north, entersIntersection := some 30 } }
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [subjectAt (approachY k) (approachV k), pedAt (m 2) (m 2)]
      [roadwayN, crosswalkOf [12], junction] [schoolXing [12]]

/-- `branch_4` (compliant): p is in k over lane 10 but walking north along it at 1.5 m/s, not
    crossing; s enters k. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t
      [subjectAt (approachY k) (approachV k),
       Build.user 2 [.pedestrian] (m 2, m 2) Build.north (cm 150) (cm 30, cm 30, cm 90)]
      laneStructures [schoolXing [10]]

/-- `branch_5` (compliant): the road user standing in k over lane 10 is a vehicle, not a person
    attempting to cross; s enters k. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t
      [subjectAt (approachY k) (approachV k),
       Build.user 2 [.motorVehicle] (m 2, m 2) Build.east Q.zero (cm 50, cm 30, cm 90)]
      laneStructures [schoolXing [10]]

/-- `branch_6` (not_applicable): lanes first. Roadway 12 underlies lane 10 and is recorded as a
    directed approach entering 30; k marks both; the School-Xing sign governs roadway 12 only.
    s occupies lane 10, an approach k marks, so the roadway is no approach carrier and the lane is
    unsigned: the rule does not apply although p stands in k and s enters it. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t [subjectAt (approachY k) (approachV k), pedAt (m 2) (m 2)]
      [laneN, laneS, roadwayN, crosswalkOf [10, 12], junction] [schoolXing [12]]

/-- `branch_7` (compliant): lanes first in the obligation. Two northbound lanes, 10 (x ∈ [0, 4])
    and 13 (x ∈ [4, 8]), both entering 30, over roadway 12 (x ∈ [0, 8], a directed approach
    entering 30). Crosswalk 21 (x ∈ [4, 8], y ∈ [0, 4]) marks lane 13; crosswalk 20
    (x ∈ [-4, 4], y ∈ [0, 4]) marks lane 10 and roadway 12. The sign governs lane 13 and
    roadway 12. s straddles lanes 10 and 13 (x = 4) and enters both crosswalks; p stands in 20 over
    lane 10. Through 20, s's approach is lane 10, unsigned (the roadway beneath is no approach
    carrier): no duty there; through 21, signed, no one is in it. -/
def laneN2 : Structure :=
  Build.lane 13 [(m 4, m (-60)), (m 8, m (-60)), (m 8, m 4), (m 4, m 4)] Build.north
    (enters := some 30)
def roadwayWide : Structure :=
  { Build.rect 12 .roadway (m 0) (m (-60)) (m 8) (m 4) with
      lane := some { direction := some Build.north, entersIntersection := some 30 } }
def crosswalkWest : Structure :=
  { Build.rect 20 .crosswalk (m (-4)) (m 0) (m 4) (m 4) with
      entranceOf := [10, 12], entranceObserved := true }
def crosswalkEast : Structure :=
  { Build.rect 21 .crosswalk (m 4) (m 0) (m 8) (m 4) with
      entranceOf := [13], entranceObserved := true }
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t
      [Build.user 1 [.motorVehicle] (m 4, approachY k) Build.north (approachV k) (cm 250, m 1, cm 80),
       pedAt (m 2) (m 2)]
      [laneN, laneN2, laneS, roadwayWide, crosswalkWest, crosswalkEast, junction]
      [schoolXing [13, 12]]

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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .compliant ]

end TrafficSpecWitness.LVMC_11_18_020
