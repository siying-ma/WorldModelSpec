/-
  Witnesses for NRS_484B_250_4_o1.

  Geometry (the witness's own figures, none in the rule): intersection x (region 1) is the square
  x ∈ [0, 16] m, y ∈ [-8, 8] m. The approach lane c (region 2) runs eastbound over x ∈ [-60, 0] m,
  y ∈ [0, 4] m, and enters x. A pavement stop line (region 3) marks c over x ∈ [-2.00, -1.70] m.
  Signal head 10 governs c. s (track 1) is a motor vehicle 5 m long and 2 m wide, centred on
  y = 2 m, heading east; one observation per second.

  forbid: s runs at 10 m/s from x = -30 m, crosses the stop line at k = 3 and enters x at k = 4
  (front at 4.5 m) without stopping; the head is uncovered, dark and inoperative.
  permit: s approaches from x = -30 m, is at rest with its front 10 cm short of the stop line at
  k = 2 and k = 3, then enters x at k = 4; no other road user is in the scene.
  idle: as forbid, the head shows circular_green and is not inoperative.
  blind: as forbid, dev.inoperative masked.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_4_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def xId : RegionId := 1
def laneId : RegionId := 2
def stopLineId : RegionId := 3
def roadwayId : RegionId := 4

def intersection : Structure := Build.rect xId .intersection (m 0) (m (-8)) (m 16) (m 8)

def laneC : Structure :=
  Build.lane laneId [(m (-60), m 0), (m 0, m 0), (m 0, m 4), (m (-60), m 4)] Build.east
    (enters := some xId)

/-- A one-way roadway segment recorded as a directed approach into x, over the same strip. -/
def roadwayC : Structure :=
  { Build.rect roadwayId .roadway (m (-60)) (m 0) (m 0) (m 4) with
    lane := some { direction := some Build.east, entersIntersection := some xId } }

def stopLine (marks : List RegionId) : Structure :=
  { Build.rect stopLineId .stopLine (cm (-200)) (m 0) (cm (-170)) (m 4) with
    markedBy := some .pavement, entranceOf := marks, entranceObserved := true }

def darkHead (governs : List RegionId) : Device :=
  { Build.signal 10 governs [.dark] with uncovered := some true, inoperative := some true }

def greenHead (governs : List RegionId) : Device :=
  { Build.signal 10 governs [.circularGreen] with uncovered := some true, inoperative := some false }

def car (xcm : Int) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm xcm, m 2) Build.east speed (cm 250, m 1, cm 80)

/-- Centre x (cm) and speed (m/s) of s at each observation. -/
def driveThrough : List (Int × Int) :=
  [(-3000, 10), (-2000, 10), (-1000, 10), (-400, 10), (200, 10), (1000, 10)]

/-- Front 10 cm short of the stop line, at rest at k = 2 and k = 3, then entry at k = 4. -/
def stopThenGo : List (Int × Int) :=
  [(-3000, 10), (-1500, 8), (-460, 0), (-460, 0), (100, 3), (600, 5)]

def build (motion : List (Int × Int)) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace motion.length 0 (Units.seconds 1) fun k t =>
    let (x, v) := motion.getD k (0, 0)
    Build.scene t (some 1) [car x (Units.metresPerSecond v)] structures devices

def baseStructures : List Structure := [intersection, laneC, stopLine [laneId]]

/-- `forbid` (violated): The signal head governing s's lane c into x is uncovered and dark (inoperative); s drives into x without being at rest at the stop line marking c: NRS_484B_250_4_o2 is violated. -/
def forbidTrace : Trace := build driveThrough baseStructures [darkHead [laneId]]

/-- `permit` (compliant): Same scene; s halts within the stop-point tolerance short of the stop line, and enters x when no other vehicle is in x or stopped before it. -/
def permitTrace : Trace := build stopThenGo baseStructures [darkHead [laneId]]

/-- `idle` (not_applicable): The head governing c shows circular_green and is not inoperative; s enters x. -/
def idleTrace : Trace := build driveThrough baseStructures [greenHead [laneId]]

/-- `blind` (unknown): As forbid, but whether the head is inoperative is not observed. -/
def blindTrace : Trace := build driveThrough baseStructures [darkHead [laneId]]

/-- `branch_1` (violated): as forbid, but the dark head is recorded as governing the
    intersection x itself, not the lane. -/
def branch1Trace : Trace := build driveThrough baseStructures [darkHead [xId]]

/-- `branch_2` (violated): as forbid, but the approach is a one-way roadway segment entering x
    (no lane recorded); the dark head governs it and the stop line marks it. -/
def branch2Trace : Trace :=
  build driveThrough [intersection, roadwayC, stopLine [roadwayId]] [darkHead [roadwayId]]

/-- `branch_3` (not_applicable): s occupies lane c entering x and a roadway segment beneath it that
    is also recorded as entering x; the dark head governs only the roadway. Lanes first: the roadway
    is no approach carrier, and c is governed by no inoperative head. -/
def branch3Trace : Trace :=
  build driveThrough [intersection, laneC, roadwayC, stopLine [laneId, roadwayId]] [darkHead [roadwayId]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_250_4_o1"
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
  , witness "blind" blindTrace (.unknown []) ["dev.inoperative"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .violated
  , witness "branch_3" branch3Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_250_4_o1
