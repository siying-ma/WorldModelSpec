/-
  Witnesses for drv.road.priority_way_at.

  Geometry (metres, +x east, +y north), the same in every trace:
  - intersection x = 100: the rectangle x ∈ [−10, 10], y ∈ [−10, 10], lying on both ways;
  - main street h = 101 (highway): x ∈ [−60, 60], y ∈ [−10, 10];
  - side street 102 (highway): x ∈ [−10, 10], y ∈ [−60, 60];
  - main-street approaches (on 101), both recorded as entering 100:
    lane 201 eastbound, x ∈ [−60, −10], y ∈ [−4, 0]; lane 202 westbound, x ∈ [10, 60], y ∈ [0, 4];
  - side-street approaches (on 102), both recorded as entering 100:
    lane 203 northbound, x ∈ [0, 4], y ∈ [−60, −10]; lane 204 southbound, x ∈ [−4, 0], y ∈ [10, 60].
  No road user; three instants 1 s apart (0, 1000, 2000 ms). No parameter.
  - holds: stop signs 301 (governing 203) and 302 (governing 204); nothing governs 201 or 202.
  - fails: all-way stop: stop signs 301–304 govern 203, 204, 201, 202.
  - blind: one stop sign 301 by the side street, what it governs unobserved; `dev.governs` masked.
-/
import TrafficSpec.Concepts.road.priority_way_at
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.road.priority_way_at

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: (no track formal)
-- Formals ↦ regions: x ↦ 100, h ↦ 101

/-- The instance every scenario speaks about: no literal formal, no parameter. -/
def inst : Concept.Instance :=
  { name := "drv.road.priority_way_at@w"
    concept := "drv.road.priority_way_at"
    literals := []
    nats := []
    params := []
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Intersection x, on both ways. -/
def interX : Structure :=
  { Build.rect 100 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [101, 102] }

/-- The main street h and the side street. -/
def mainH : Structure := Build.rect 101 .highway (m (-60)) (m (-10)) (m 60) (m 10)
def sideS : Structure := Build.rect 102 .highway (m (-10)) (m (-60)) (m 10) (m 60)

/-- An approach lane entering x, lying on the way `w`. -/
def approachLane (id : RegionId) (x0 y0 x1 y1 : Q) (dir : Vec) (w : RegionId) : Structure :=
  { Build.lane id [(x0, y0), (x1, y0), (x1, y1), (x0, y1)] dir (enters := some 100) with
    ways := some [w] }

def lane201 : Structure := approachLane 201 (m (-60)) (m (-4)) (m (-10)) (m 0) Build.east 101
def lane202 : Structure := approachLane 202 (m 10) (m 0) (m 60) (m 4) Build.west 101
def lane203 : Structure := approachLane 203 (m 0) (m (-60)) (m 4) (m (-10)) Build.north 102
def lane204 : Structure := approachLane 204 (m (-4)) (m 10) (m 0) (m 60) Build.south 102

def structures : List Structure := [interX, mainH, sideS, lane201, lane202, lane203, lane204]

/-- `holds` (compliant): At a crossroads the main street h and a side street both have lanes entering the intersection; stop signs govern the side street's lanes into the intersection and no device governs the main street's lanes: the main street is the way with priority. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t none
      []
      structures
      [Build.sign 301 .stopSign [203], Build.sign 302 .stopSign [204]]

/-- `fails` (violated): An all-way stop: every lane entering the intersection, those of the main street h included, is governed by a stop sign, so no way has priority. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t none
      []
      structures
      [Build.sign 301 .stopSign [203], Build.sign 302 .stopSign [204],
       Build.sign 303 .stopSign [201], Build.sign 304 .stopSign [202]]

/-- `blind` (unknown): At the crossroads a stop sign stands by the side street, but what it governs is unobserved, so whether the main street's lanes or the side street's lanes are yield-controlled is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t none
      []
      structures
      [{ Build.device 301 .stopSign [] (some (m 6, m (-12))) with governsObserved := false }]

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
