/-
  Witnesses for drv.position.halted_short_of_entrance_mark.

  Geometry (metres, +x east, +y north), the same in every trace:
  - lane c = 100: the rectangle x ∈ [−50, 0], y ∈ [0, 4], direction east, recorded as entering
    intersection 101;
  - intersection x = 101: the rectangle x ∈ [0, 20], y ∈ [−10, 10];
  - stop line 102: the rectangle x ∈ [−2, −1.5], y ∈ [0, 4];
  - crosswalk 103 (holds only): the rectangle x ∈ [−1, 0], y ∈ [0, 4], recorded as marking c.
  One car, track 1, heading east, speed 0, half-extent 2 m × 1 m × 0.75 m, observed at three
  instants 1 s apart (0, 1000, 2000 ms); occupancy is derived from the footprints. The instance
  sets speed_tolerance to 0.1 m/s and stop_point_tolerance to 1 m.
  - holds: car at (−4.5, 2), footprint x ∈ [−6.5, −2.5], on c, off x; the stop line, recorded as
    marking c, lies 2.5 m ahead along c and 0.5 m from the body; the crosswalk lies 1.5 m away.
  - fails: car at (−20, 2), the stop line (marking c, the only mark) 16 m from its body.
  - blind: as holds, without the crosswalk, and with the stop line's entrances not observed;
    `st.entrance_of` is masked by the manifest.
  Two further compliant witnesses exercise the other two stopping places (the record's three
  narratives decide only through the stop line):
  - holds_crosswalk: no stop line; car at (−3.5, 2), body 0.5 m short of crosswalk 103 (marking c).
  - holds_edge: westbound lane 106 (x ∈ [20, 70], y ∈ [−4, 0]) with its stop line 104
    (x ∈ [21.5, 22]) and crosswalk 105 (x ∈ [20, 21]), both recorded as marking 106 only, so no
    mark is recorded for c; car at (−2.5, 2), body 0.5 m short of the edge of x.
-/
import TrafficSpec.Concepts.position.halted_short_of_entrance_mark
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.position.halted_short_of_entrance_mark

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: u ↦ 1
-- Formals ↦ regions: c ↦ 100, x ↦ 101

/-- The instance every scenario speaks about: speed_tolerance 0.1 m/s, stop_point_tolerance 1 m. -/
def inst : Concept.Instance :=
  { name := "drv.position.halted_short_of_entrance_mark@w"
    concept := "drv.position.halted_short_of_entrance_mark"
    literals := []
    nats := []
    params := [("speed_tolerance", .lit (Units.micrometresPerSecond 100000) .metrePerSecond),
               ("stop_point_tolerance", .lit (Units.metres 1) .metre)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Lane c, eastbound, entering intersection 101. -/
def laneC : Structure :=
  Build.lane 100 [(m (-50), m 0), (m 0, m 0), (m 0, m 4), (m (-50), m 4)] Build.east
    (enters := some 101)

/-- Intersection x. -/
def interX : Structure := Build.rect 101 .intersection (m 0) (m (-10)) (m 20) (m 10)

/-- The stop line, its entrance list observed (marking c) or not. -/
def stopLine (observed : Bool) : Structure :=
  { Build.rect 102 .stopLine (m (-2)) (m 0) (cm (-150)) (m 4) with
    entranceOf := if observed then [100] else []
    entranceObserved := observed }

/-- The crosswalk marking c, beyond the stop line. -/
def crosswalk : Structure :=
  { Build.rect 103 .crosswalk (m (-1)) (m 0) (m 0) (m 4) with
    entranceOf := [100]
    entranceObserved := true }

/-- The car at rest, its reference point at (`x`, 2). -/
def car (x : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 2) Build.east (Units.metresPerSecond 0) (m 2, m 1, cm 75)

/-- `holds` (compliant): A car occupies an approach lane c entering intersection x; a stop line recorded as marking c's entrance lies ahead of it along c; its body is within stop_point_tolerance of the line, it does not overlap x, and its speed is within speed_tolerance. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car (cm (-450))]
      [laneC, interX, stopLine true, crosswalk]
      []

/-- `fails` (violated): The same car stands at rest on c several car lengths short of the stop line, its body farther from the line than stop_point_tolerance, with no other mark recorded for c. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car (m (-20))]
      [laneC, interX, stopLine true]
      []

/-- `blind` (unknown): The car stands at rest just short of a stop line, but which carriers the stop line marks is not observed, and no crosswalk is recorded for c. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car (cm (-450))]
      [laneC, interX, stopLine false]
      []

/-- The westbound approach on the far side of x, with its own marks (stop line 104, crosswalk
    105), neither of which marks c. -/
def laneW : Structure :=
  Build.lane 106 [(m 20, m (-4)), (m 70, m (-4)), (m 70, m 0), (m 20, m 0)] Build.west
    (enters := some 101)
def otherStopLine : Structure :=
  { Build.rect 104 .stopLine (cm 2150) (m (-4)) (m 22) (m 0) with
    entranceOf := [106]
    entranceObserved := true }
def otherCrosswalk : Structure :=
  { Build.rect 105 .crosswalk (m 20) (m (-4)) (m 21) (m 0) with
    entranceOf := [106]
    entranceObserved := true }

/-- `holds_crosswalk` (compliant): no stop line marks c; the crosswalk recorded as marking c lies
    ahead along c, 0.5 m from the body of the car at rest at (−3.5, 2), which does not overlap it. -/
def holdsCrosswalkTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car (cm (-350))]
      [laneC, interX, crosswalk]
      []

/-- `holds_edge` (compliant): the source records that no stop line and no crosswalk marks c (the
    only marks, 104 and 105, mark the westbound approach 106); the car at rest at (−2.5, 2) has its
    body 0.5 m short of the edge of x, which lies ahead along c. -/
def holdsEdgeTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car (cm (-250))]
      [laneC, interX, laneW, otherStopLine, otherCrosswalk]
      []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("u", 1)]
    regions := [("c", 100), ("x", 101)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["st.entrance_of"]
  , witness "holds_crosswalk" holdsCrosswalkTrace .compliant
  , witness "holds_edge" holdsEdgeTrace .compliant ]

end TrafficSpecWitness.Concepts.position.halted_short_of_entrance_mark
