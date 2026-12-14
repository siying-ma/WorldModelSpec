/-
  Witnesses for NRS_484B_250_4_o2.

  Geometry (the witness's own figures; none of them appears in the rule). World frame +x east.
  - Lane c (region 10): x ∈ [-80, 0], y ∈ [0, 4], direction east, entering intersection x.
  - Intersection x (region 20): x ∈ [0, 20], y ∈ [-10, 14].
  - Stop line L (region 30): x ∈ [-12, -11.5] across c, marking c (observed list), on the pavement
    (or, in branch_8, a sign-indicated stopping place).
  - Crosswalk W (region 40, branch_1 only): x ∈ [-4, 0], y ∈ [-2, 6], marking c.
  - One-way roadway segment (region 60, branch_5 only): same outline as c, recorded as an approach
    segment entering x; no lane is written.
  - Signal head h (device 50) governing c (or x, branch_4), uncovered and dark (inoperative).
  - s (track 1): a motor vehicle, half-length 2.5 m, half-width 1 m, centred on y = 2, heading east;
    one observation per second. The front is 2.5 m ahead of the reference point, so at px = -16 it
    is 1.5 m short of L (inside the 5 m stopping zone), at px = -40 it is 34.5 m short (outside),
    at px = -3 the body is past L by 6 m, and at px = 0 the body overlaps both c and x (the entry).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_250_4_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_250_4_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneC : Structure :=
  Build.lane 10 [(m (-80), m 0), (m 0, m 0), (m 0, m 4), (m (-80), m 4)] Build.east (enters := some 20)

def isecX : Structure := Build.rect 20 .intersection (m 0) (m (-10)) (m 20) (m 14)

def stopLine (mk : StopLineMarking) (carrier : RegionId := 10) : Structure :=
  { Build.rect 30 .stopLine (m (-12)) (m 0) (cm (-1150)) (m 4) with
    markedBy := some mk, entranceOf := [carrier], entranceObserved := true }

def crosswalkW : Structure :=
  { Build.rect 40 .crosswalk (m (-4)) (m (-2)) (m 0) (m 6) with
    marked := some true, entranceOf := [10], entranceObserved := true }

def roadwaySeg : Structure :=
  { Build.rect 60 .oneWayRoadway (m (-80)) (m 0) (m 0) (m 4) with
    lane := some { direction := some Build.east, entersIntersection := some 20 } }

def darkHead (governs : List RegionId := [10]) : Device :=
  { Build.signal 50 governs [.dark] with uncovered := some true, inoperative := some true }

def greenHead : Device :=
  { Build.signal 50 [10] [.circularGreen] with uncovered := some true, inoperative := some false }

/-- A covered head: not uncovered; whether it is inoperative is not recorded. -/
def coveredHead : Device :=
  { Build.signal 50 [10] [.dark] with uncovered := some false, inoperative := none }

def car (px v : Q) (py : Q := m 2) : RoadUser :=
  Build.user 1 [.motorVehicle] (px, py) Build.east v (cm 250, m 1, cm 75)

/-- One observation per second; `pts` lists s's reference x and speed at each. -/
def run (pts : List (Q × Q)) (structs : List Structure) (devs : List Device) (py : Q := m 2) : Trace :=
  Build.trace pts.length 0 (Units.seconds 1) fun k t =>
    let p := pts.getD k (m 0, m 0)
    Build.scene t (some 1) [car p.1 p.2 py] structs devs

/-- A shoulder (region 70) beside c, y ∈ [-3, 0], recorded as an approach segment entering x. -/
def shoulderSeg : Structure :=
  { Build.rect 70 .shoulder (m (-80)) (m (-3)) (m 0) (m 0) with
    lane := some { direction := some Build.east, entersIntersection := some 20 } }

def mainStructs : List Structure := [laneC, isecX, stopLine .pavement]

/-- Drives from outside the zone through it and into x, never at rest. -/
def drivePts : List (Q × Q) := [(m (-40), m 10), (m (-16), m 10), (m (-3), m 10), (m 0, m 10)]

/-- `forbid` (violated): The head governing lane c into x is uncovered and dark; a pavement stop line marks c; s drives from upstream of the stop zone into x without being at rest at any observation. -/
def forbidTrace : Trace := run drivePts mainStructs [darkHead]

/-- `permit` (compliant): Same scene; s comes to rest within the stop-point tolerance short of the stop line, then enters x. -/
def permitTrace : Trace :=
  run [(m (-40), m 10), (m (-16), m 0), (m (-3), m 5), (m 0, m 5)] mainStructs [darkHead]

/-- `idle` (not_applicable): The head governing c shows circular_green (not inoperative) when s enters x. -/
def idleTrace : Trace := run drivePts mainStructs [greenHead]

/-- `blind` (unknown): As forbid, but whether the head is inoperative is not observed. -/
def blindTrace : Trace := run drivePts mainStructs [darkHead]

/-- `history_boundary` (violated): Under the dark head, s comes to rest well upstream of the stop line, outside its stopping zone (behind a queue that then clears), then drives through the zone and into x without halting again: that halt lies before the approach start and does not count. -/
def history_boundaryTrace : Trace :=
  run [(m (-45), m 0), (m (-45), m 0), (m (-30), m 8), (m (-16), m 8), (m (-3), m 8), (m 0, m 8)]
    mainStructs [darkHead]

/-- `branch_1` (compliant): no stop line; a crosswalk marks c; s halts 1.5 m short of it, clear of it, then enters x. -/
def branch1Trace : Trace :=
  run [(m (-40), m 10), (m (-8), m 0), (m 0, m 3)] [laneC, isecX, crosswalkW] [darkHead]

/-- `branch_2` (compliant): no stop line, no crosswalk; s halts 1.5 m short of x's edge, clear of x, then enters. -/
def branch2Trace : Trace :=
  run [(m (-40), m 10), (m (-20), m 8), (m (-4), m 0), (m 0, m 3)] [laneC, isecX] [darkHead]

/-- `branch_4` (violated): the dark head is recorded as governing x itself, not c; s drives in without halting. -/
def branch4Trace : Trace := run drivePts mainStructs [darkHead [20]]

/-- `branch_5` (violated): s approaches on a one-way roadway segment (no lane written) entering x, governed by the dark head and marked by the stop line; it drives in without halting. -/
def branch5Trace : Trace :=
  run drivePts [roadwaySeg, isecX, stopLine .pavement 60] [darkHead [60]]

/-- `branch_6` (violated): s halts at the line and enters x (compliant there), backs out onto c and re-enters without a new halt: the earlier halt lies before its previous entry. -/
def branch6Trace : Trace :=
  run [(m (-40), m 10), (m (-16), m 0), (m 0, m 3), (m (-6), m 2), (m 0, m 3)] mainStructs [darkHead]

/-- `branch_7` (not_applicable): the head governing c is covered; whether it is inoperative is not recorded. -/
def branch7Trace : Trace := run drivePts mainStructs [coveredHead]

/-- `branch_8` (violated): the only stopping place on c is indicated by a sign, not marked on the pavement; s halts there, far from x, and enters x without halting at its edge. -/
def branch8Trace : Trace :=
  run [(m (-40), m 10), (m (-16), m 0), (m (-8), m 6), (m 0, m 3)]
    [laneC, isecX, stopLine .sign] [darkHead]

/-- `branch_9` (violated): s halts just past the stop line (downstream of it, within 5 m), then enters x. -/
def branch9Trace : Trace :=
  run [(m (-40), m 10), (m (-8), m 0), (m 0, m 3)] mainStructs [darkHead]

/-- `branch_10` (compliant): s straddles lane c and the shoulder segment (centre y = 0.5), both
    entering x under the dark head; it halts at c's stop line and enters x. The shoulder is no
    approach carrier while s occupies a lane entering x, so no halt at x's edge is owed through it. -/
def branch10Trace : Trace :=
  run [(m (-40), m 10), (m (-16), m 0), (m (-3), m 5), (m 0, m 5)]
    [laneC, shoulderSeg, isecX, stopLine .pavement] [darkHead [10, 70]] (cm 50)

/-- `branch_11` (not_applicable): as branch_10, but the head governing lane c shows circular_green;
    only the shoulder segment is under a dark head (device 51), and it is no approach carrier
    while s occupies lane c entering x. -/
def branch11Trace : Trace :=
  run drivePts [laneC, shoulderSeg, isecX, stopLine .pavement]
    [greenHead, { darkHead [70] with id := 51 }] (cm 50)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_250_4_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, (τ.length - 1) * 1000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.inoperative"]
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "the approach start: the observation at which s, on c, was last outside the stop line's stopping zone upstream, before the recording began")
  , witness "branch_1" branch1Trace .compliant
  , witness "branch_2" branch2Trace .compliant
  , witness "branch_4" branch4Trace .violated
  , witness "branch_5" branch5Trace .violated
  , witness "branch_6" branch6Trace .violated
  , witness "branch_7" branch7Trace .notApplicable
  , witness "branch_8" branch8Trace .violated
  , witness "branch_9" branch9Trace .violated
  , witness "branch_10" branch10Trace .compliant
  , witness "branch_11" branch11Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_250_4_o2
