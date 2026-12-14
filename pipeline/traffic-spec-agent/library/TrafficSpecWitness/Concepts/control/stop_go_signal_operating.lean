/-
  Witnesses for drv.control.stop_go_signal_operating.

  Geometry (metres, +x east, +y north). r is always region 100; its kind changes by witness.
  - Near junction: lane 101, the rectangle x ∈ [−50, 0], y ∈ [0, 4], direction east, recorded as
    entering the intersection x ∈ [0, 20], y ∈ [−10, 10] (region 100 in `holds`, 102 elsewhere).
    In the witnesses where r is a crosswalk, crosswalk 100 is x ∈ [−3, −1], y ∈ [0, 4], recorded
    as marking the entrance of lane 101 (its entrance list observed).
  - Far junction (fails only): lane 111, x ∈ [50, 100], y ∈ [0, 4], east, entering intersection
    112, x ∈ [100, 120], y ∈ [−10, 10]; crosswalk 110, x ∈ [97, 99], y ∈ [0, 4], marking lane 111.
  - Heads: traffic signal heads 200 (near) and 210 (far), pedestrian signal head 201; every head
    has its governed regions and its directed crosswalks recorded, except head 200 in `blind`,
    whose governed regions are not observed.
  One car, track 1, at rest at (−20, 2) on lane 101, heading east, half-extent 2 m × 1 m × 0.75 m,
  observed at three instants 1 s apart (0, 1000, 2000 ms); occupancy derived from the geometry.
  The concept has no parameter: the instance fills nothing.
  - holds: r the intersection; head 200, uncovered, not inoperative, shows circular_red, governs
    lane 101 (which enters r), directs no crosswalk.
  - fails: r crosswalk 100 marking lane 101; head 200 governs lane 101 and shows flashing_red;
    pedestrian head 201 directs crossing on r and is dark; head 210, uncovered, not inoperative,
    shows circular_green, governs lane 111 and directs crossing on crosswalk 110 only.
  - blind: r crosswalk 100 marking lane 101; head 200, uncovered, not inoperative, shows
    circular_green, directs no crosswalk, governed regions unobserved; `dev.governs` masked.
  Further compliant witnesses exercise the other branches:
  - holds_entrance: as blind, with head 200 recorded as governing lane 101;
  - holds_governs: r is lane 100 (the near lane, renumbered), governed by head 200 showing
    green_arrow(left);
  - holds_crossing: r crosswalk 100; head 200 shows circular_yellow, governs nothing recorded and
    directs crossing on r;
  - holds_pedestrian: r crosswalk 100; no traffic head; pedestrian head 201 shows walk and directs
    crossing on r.
-/
import TrafficSpec.Concepts.control.stop_go_signal_operating
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.control.stop_go_signal_operating

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: (no track formal)
-- Formals ↦ regions: r ↦ 100

/-- The instance every scenario speaks about: no literal formal, no parameter. -/
def inst : Concept.Instance :=
  { name := "drv.control.stop_go_signal_operating@w"
    concept := "drv.control.stop_go_signal_operating"
    literals := []
    nats := []
    params := []
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- The near lane (id `lid`), eastbound, entering intersection `ix`. -/
def nearLane (lid ix : RegionId) : Structure :=
  Build.lane lid [(m (-50), m 0), (m 0, m 0), (m 0, m 4), (m (-50), m 4)] Build.east
    (enters := some ix)

/-- The near intersection (id `ix`). -/
def nearInter (ix : RegionId) : Structure := Build.rect ix .intersection (m 0) (m (-10)) (m 20) (m 10)

/-- Crosswalk r = 100, marking the entrance of lane 101 (its list observed). -/
def crosswalkR : Structure :=
  { Build.rect 100 .crosswalk (m (-3)) (m 0) (m (-1)) (m 4) with
    entranceOf := [101]
    entranceObserved := true }

/-- The far junction: lane 111 entering intersection 112, crosswalk 110 marking lane 111. -/
def farLane : Structure :=
  Build.lane 111 [(m 50, m 0), (m 100, m 0), (m 100, m 4), (m 50, m 4)] Build.east
    (enters := some 112)
def farInter : Structure := Build.rect 112 .intersection (m 100) (m (-10)) (m 120) (m 10)
def farCrosswalk : Structure :=
  { Build.rect 110 .crosswalk (m 97) (m 0) (m 99) (m 4) with
    entranceOf := [111]
    entranceObserved := true }

/-- A traffic signal head, uncovered and not inoperative, its governed regions and directed
    crosswalks recorded. -/
def head (id : DeviceId) (governs : List RegionId) (shows : List SignalIndication)
    (crossing : List RegionId) : Device :=
  { Build.signal id governs shows with
    uncovered := some true
    inoperative := some false
    governsCrossing := some crossing }

/-- A pedestrian signal head in state `st`, directing crossing on `crossing`, governing no travel
    region. -/
def pedHead (id : DeviceId) (st : PedSignalState) (crossing : List RegionId) : Device :=
  { Build.device id .pedestrianSignal [] with
    pedState := some st
    governsCrossing := some crossing }

/-- The car at rest on the near lane. -/
def car : RoadUser :=
  Build.user 1 [.motorVehicle] (m (-20), m 2) Build.east (Units.metresPerSecond 0) (m 2, m 1, cm 75)

def sceneTrace (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car] structures devices

/-- `holds` (compliant): r is an intersection. A traffic signal head, uncovered and not inoperative, displays circular_red and governs a lane that enters r; it directs no crosswalk. -/
def holdsTrace : Trace :=
  sceneTrace [nearLane 101 100, nearInter 100]
    [head 200 [101] [.circularRed] []]

/-- `fails` (violated): r is a crosswalk recorded as marking the entrance of a lane into an intersection. The only traffic signal head governing that lane displays flashing_red, and the only pedestrian signal head directing crossing on r is dark. Elsewhere in the scene, associated only with other regions, a traffic signal head, uncovered and not inoperative, displays circular_green and governs another lane entering another intersection, whose entrance another crosswalk marks. What every head governs and directs, each carrier's entry and each entrance mark are observed, and no other head is associated with r. -/
def failsTrace : Trace :=
  sceneTrace [nearLane 101 102, nearInter 102, crosswalkR, farLane, farInter, farCrosswalk]
    [head 200 [101] [.flashingRed] [],
     pedHead 201 .dark [100],
     head 210 [111] [.circularGreen] [110]]

/-- `blind` (unknown): r is a crosswalk recorded as marking the entrance of a lane into an intersection. A traffic signal head, uncovered and not inoperative, displays circular_green and directs no crosswalk, but which regions it governs is not observed; no other head displaying a stop-and-go indication is in the scene. -/
def blindTrace : Trace :=
  sceneTrace [nearLane 101 102, nearInter 102, crosswalkR]
    [{ head 200 [] [.circularGreen] [] with governsObserved := false }]

/-- `holds_entrance` (compliant): as blind, with the head recorded as governing the lane whose
    entrance r marks. -/
def holdsEntranceTrace : Trace :=
  sceneTrace [nearLane 101 102, nearInter 102, crosswalkR]
    [head 200 [101] [.circularGreen] []]

/-- `holds_governs` (compliant): r is the near lane itself, governed by a head showing a green
    left arrow. -/
def holdsGovernsTrace : Trace :=
  sceneTrace [nearLane 100 102, nearInter 102]
    [head 200 [100] [.greenArrow .left] []]

/-- `holds_crossing` (compliant): r is a crosswalk; a traffic head showing circular_yellow governs
    no recorded region and directs crossing on r. -/
def holdsCrossingTrace : Trace :=
  sceneTrace [nearLane 101 102, nearInter 102, crosswalkR]
    [head 200 [] [.circularYellow] [100]]

/-- `holds_pedestrian` (compliant): r is a crosswalk; no traffic head; a pedestrian head showing
    walk directs crossing on r. -/
def holdsPedestrianTrace : Trace :=
  sceneTrace [nearLane 101 102, nearInter 102, crosswalkR]
    [pedHead 201 .walk [100]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := []
    regions := [("r", 100)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "holds_entrance" holdsEntranceTrace .compliant
  , witness "holds_governs" holdsGovernsTrace .compliant
  , witness "holds_crossing" holdsCrossingTrace .compliant
  , witness "holds_pedestrian" holdsPedestrianTrace .compliant ]

end TrafficSpecWitness.Concepts.control.stop_go_signal_operating
