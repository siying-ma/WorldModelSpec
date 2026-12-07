/-
  Witnesses for drv.road.priority_way_at.

  Geometry (every figure the witness's own): a crossroads. Intersection 100, a square from (0, 0) to
  (20, 20) m, lying on both ways (no entry is recorded of it: an intersection is no approach). Main street: highway 101, a rectangle from (-50, 0) to (70, 20) m
  (east–west). Side street: highway 102, from (0, -50) to (20, 70) m (north–south). Four approach
  lanes, each recorded entering intersection 100 and lying on its own way:
    lane 201, main street eastbound, (-50, 0)–(0, 10) m, on 101;
    lane 202, main street westbound, (20, 10)–(70, 20) m, on 101;
    lane 203, side street northbound, (10, -50)–(20, 0) m, on 102;
    lane 204, side street southbound, (0, 20)–(10, 70) m, on 102.
  One passenger car (track 1) at (-20, 5) m on lane 201 heading east at 10 m/s, half-extents
  2.3 × 0.9 × 0.75 m. Three observations at 0, 1 and 2 s; the scene is the same at each.

  - holds: stop signs 1 and 2 govern the side-street lanes 203 and 204; no device governs a
    main-street lane: the main street 101 is the way with priority.
  - fails: an all-way stop: stop signs 1–4 govern lanes 203, 204, 201 and 202.
  - blind: a stop sign (device 1) stands at (22, -2) m by the side street; `dev.governs` is masked,
    so which regions it governs is unobserved.

  The instance has no literal formal and no parameter; x ↦ 100, h ↦ 101.
-/
import TrafficSpec.Concepts.road.priority_way_at
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.road.priority_way_at

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: (no track formal)
-- Formals ↦ regions: x ↦ 100, h ↦ 101

/-- The instance every scenario speaks about: no literal formal and no parameter. -/
def inst : Concept.Instance :=
  { name := "drv.road.priority_way_at@w"
    concept := "drv.road.priority_way_at"
    literals := []
    nats := []
    params := []
    bounds := none
  }

def instances : List Concept.Instance := [inst]

def car : RoadUser :=
  Build.user 1 [.motorVehicle] (m (-20), m 5) Build.east (Units.metresPerSecond 10) (cm 230, cm 90, cm 75)

def box (x0 y0 x1 y1 : Int) : List Vec :=
  [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def junction : Structure :=
  { Build.rect 100 .intersection (m 0) (m 0) (m 20) (m 20) with ways := some [101, 102] }

def mainStreet : Structure := Build.rect 101 .highway (m (-50)) (m 0) (m 70) (m 20)
def sideStreet : Structure := Build.rect 102 .highway (m 0) (m (-50)) (m 20) (m 70)

def mainEast : Structure :=
  { Build.lane 201 (box (-50) 0 0 10) Build.east (enters := some 100) with ways := some [101] }
def mainWest : Structure :=
  { Build.lane 202 (box 20 10 70 20) Build.west (enters := some 100) with ways := some [101] }
def sideNorth : Structure :=
  { Build.lane 203 (box 10 (-50) 20 0) Build.north (enters := some 100) with ways := some [102] }
def sideSouth : Structure :=
  { Build.lane 204 (box 0 20 10 70) Build.south (enters := some 100) with ways := some [102] }

def structures : List Structure :=
  [ junction, mainStreet, sideStreet, mainEast, mainWest, sideNorth, sideSouth ]

/-- `holds` (compliant): At a crossroads the side street's lanes into the intersection carry stop signs and the main street's lanes carry none: the main street is the way with priority. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car ]
      structures
      [ Build.sign 1 .stopSign [203]
      , Build.sign 2 .stopSign [204] ]

/-- `fails` (violated): An all-way stop: every approach carries a stop sign, so no way has priority. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car ]
      structures
      [ Build.sign 1 .stopSign [203]
      , Build.sign 2 .stopSign [204]
      , Build.sign 3 .stopSign [201]
      , Build.sign 4 .stopSign [202] ]

/-- `blind` (unknown): The side street's stop sign is present but what it governs is unobserved. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car ]
      structures
      [ { Build.device 1 .stopSign [] (some (m 22, m (-2))) with governsObserved := false } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := []
    regions := [("x", 100), ("h", 101)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["dev.governs"] ]

end TrafficSpecWitness.Concepts.road.priority_way_at
