/-
  Witnesses for drv.control.stop_go_signal_operating.

  Geometry (metres, +x east, +y north), the same at every instant of a three-instant trace
  (0, 1000, 2000 ms):
    - region 100: intersection r, the square (0,0)–(20,20);
    - region 1: a northbound lane x ∈ [8,12], y ∈ [-50,0], recorded to enter intersection 100;
    - road user 1: a car at rest at (10,-20) in lane 1, heading north (half-extents 2, 1, 1).
  `holds`: traffic signal head 10, uncovered and not inoperative, shows circular_red and governs
  lane 1; it directs no crosswalk (recorded).
  `fails`: head 10 shows flashing_red and governs lane 1. Elsewhere in the scene, associated only
  with another region: intersection 300, (100,0)–(120,20); lane 2, x ∈ [108,112], y ∈ [-50,-4],
  entering 300; crosswalk 200, (106,-4)–(114,0), recorded as marking lane 2's entrance; traffic
  signal head 11 (uncovered, operative, circular_green) governing lane 2 and directing crosswalk 200;
  pedestrian signal head 12 showing walk and directing crosswalk 200. Every head's governance and
  crossings are recorded, every carrier's entry and every entrance mark observed.
  `blind`: r ↦ 100 is here a crosswalk, (106,-4)–(114,0), recorded as marking the entrance of
  lane 1 (x ∈ [108,112], y ∈ [-50,-4], northbound) into intersection 300 ((100,0)–(120,20)); the
  car stands in lane 1 at (110,-20). Traffic head 10 shows circular_green, uncovered and operative,
  directs no crosswalk; which regions it governs is not observed (`dev.governs` masked).
  Pedestrian head 12 is dark and directs crossing on crosswalk 100.
  The concept has no parameters and no literal formals.
-/
import TrafficSpec.Concepts.control.stop_go_signal_operating
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.control.stop_go_signal_operating

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: (no track formal)
-- Formals ↦ regions: r ↦ 100, the intersection of every trace

def inst : Concept.Instance :=
  { name := "drv.control.stop_go_signal_operating@w"
    concept := "drv.control.stop_go_signal_operating"
    literals := []
    nats := []
    params := []
    bounds := none
  }

def instances : List Concept.Instance := [inst]

def car : RoadUser :=
  Build.user 1 [.motorVehicle] (m 10, m (-20)) Build.north (Units.metresPerSecond 0) (m 2, m 1, m 1)

def intersectionR : Structure := Build.rect 100 .intersection (m 0) (m 0) (m 20) (m 20)

def lane1 : Structure :=
  Build.lane 1 [(m 8, m (-50)), (m 12, m (-50)), (m 12, m 0), (m 8, m 0)] Build.north
    (enters := some 100)

/-- An installed traffic signal head, uncovered and not inoperative. -/
def head (id : DeviceId) (governs : List RegionId) (shows : List SignalIndication)
    (crossings : List RegionId := []) : Device :=
  { Build.signal id governs shows with
      uncovered := some true, inoperative := some false, governsCrossing := some crossings }

/-- `holds` (compliant): A traffic signal head, uncovered and not inoperative, displays circular_red and governs a lane that enters intersection r. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car]
      [intersectionR, lane1]
      [head 10 [1] [.circularRed]]

def intersection300 : Structure := Build.rect 300 .intersection (m 100) (m 0) (m 120) (m 20)

def lane2 : Structure :=
  Build.lane 2 [(m 108, m (-50)), (m 112, m (-50)), (m 112, m (-4)), (m 108, m (-4))] Build.north
    (enters := some 300)

def crosswalk200 : Structure :=
  { Build.rect 200 .crosswalk (m 106) (m (-4)) (m 114) (m 0) with
      entranceOf := [2], entranceObserved := true }

def pedHead12 : Device :=
  { Build.device 12 .pedestrianSignal [] with pedState := some .walk, governsCrossing := some [200] }

/-- `fails` (violated): The only head governing the lanes that enter intersection r displays flashing_red; what every head governs and directs is observed, and no other head is associated with r. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car]
      [intersectionR, lane1, intersection300, lane2, crosswalk200]
      [head 10 [1] [.flashingRed], head 11 [2] [.circularGreen] [200], pedHead12]

/-- `blind` (unknown): A head displaying circular_green is in the scene, but which regions it governs is not observed. -/
def laneB : Structure :=
  Build.lane 1 [(m 108, m (-50)), (m 112, m (-50)), (m 112, m (-4)), (m 108, m (-4))] Build.north
    (enters := some 300)

def crosswalkR : Structure :=
  { Build.rect 100 .crosswalk (m 106) (m (-4)) (m 114) (m 0) with
      entranceOf := [1], entranceObserved := true }

def carB : RoadUser :=
  Build.user 1 [.motorVehicle] (m 110, m (-20)) Build.north (Units.metresPerSecond 0) (m 2, m 1, m 1)

def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [carB]
      [crosswalkR, laneB, intersection300]
      [ { head 10 [] [.circularGreen] with governsObserved := false }
      , { Build.device 12 .pedestrianSignal [] with
            pedState := some .dark, governsCrossing := some [100] } ]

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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"] ]

end TrafficSpecWitness.Concepts.control.stop_go_signal_operating
