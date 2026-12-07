/-
  Witnesses for LVMC_11_22_050.

  Geometry (every figure the witness's own; +x east, +y north, metres). The controlled-access
  region 10 is the rectangle x 0..200, y 0..20 (in `idle` it lies at y 0..20 while the car runs at
  y -35). Structures lying on it carry `ways := [10]`: shoulder 11 (y 0..3), through lane 21, the
  on-ramp 20 (x 0..60, y 4..8) and the off-ramp 23 (x 140..200, y 4..8, leading into street lane
  30, x 201..280, y 4..8, outside region 10). Frontage lane 31 (y -20..-8) and street lanes lie on
  no controlled-access region. The car (track 1, a motor vehicle) has half-length 2 m and
  half-width 1 m; three observations 1 s apart, its position given per observation.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_22_050
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_22_050

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def pick (k : Nat) (a b c : Q) : Q :=
  match k with
  | 0 => a
  | 1 => b
  | _ => c

def car (pos : Vec) (h : Vec) : RoadUser :=
  Build.user 1 [.motorVehicle] pos h (Units.metresPerSecond 15) (m 2, m 1, m 1)

def onWay (st : Structure) (ws : List RegionId) : Structure := { st with ways := some ws }

def ca : Structure := Build.rect 10 .controlledAccess (m 0) (m 0) (m 200) (m 20)
def shoulder : Structure := onWay (Build.rect 11 .shoulder (m 0) (m 0) (m 200) (m 3)) [10]
def frontage : Structure := onWay (Build.rect 31 .lane (m 0) (m (-20)) (m 200) (m (-8))) []
def onRamp : Structure := onWay (Build.rect 20 .rampLane (m 0) (m 4) (m 60) (m 8)) [10]
def offRamp : Structure :=
  onWay { Build.lane 23 [(m 140, m 4), (m 200, m 4), (m 200, m 8), (m 140, m 8)] Build.east
            (leadsTo := some [30]) with kind := .rampLane } [10]
def streetAfterExit : Structure := onWay (Build.rect 30 .lane (m 201) (m 4) (m 280) (m 8)) []

/-- `forbid` (violated): A car on a frontage road drives across the shoulder onto the controlled-access highway, entering its region on no ramp lane. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 120, pick k (m (-15)) (m 0) (m 11)) Build.north ]
      [ ca, shoulder, frontage, onRamp, offRamp, streetAfterExit
      , onWay (Build.rect 21 .lane (m 0) (m 9) (m 200) (m 13)) [10] ]
      [ ]

/-- `permit` (compliant): A car enters the controlled-access highway on its on-ramp: at the entry its footprint overlaps the ramp lane lying on that highway. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (pick k (m (-20)) (m 3) (m 20), m 6) Build.east ]
      [ ca, shoulder, onRamp
      , onWay (Build.rect 32 .lane (m (-60)) (m 4) (m (-1)) (m 8)) []
      , onWay (Build.rect 21 .lane (m 0) (m 9) (m 200) (m 13)) [10] ]
      [ ]

/-- `idle` (not_applicable): A car drives on a surface street and never enters or leaves a controlled-access region. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (pick k (m 20) (m 40) (m 60), m (-35)) Build.east ]
      [ ca, onWay (Build.rect 33 .lane (m (-200)) (m (-40)) (m 200) (m (-30))) [] ]
      [ ]

/-- `blind` (unknown): A car enters the controlled-access region over a lane whose kind is unrecorded, so whether it is a ramp lane is undecided. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (pick k (m (-20)) (m 3) (m 20), m 6) Build.east ]
      [ ca, shoulder
      , onWay (Build.rect 22 .lane (m 0) (m 4) (m 60) (m 8)) [10]
      , onWay (Build.rect 32 .lane (m (-60)) (m 4) (m (-1)) (m 8)) [] ]
      [ ]

/-- `branch_1` (compliant): A car leaves the controlled-access highway at the end of its off-ramp, its footprint on the street lane the ramp lane leads into. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (pick k (m 180) (m 206) (m 230), m 6) Build.east ]
      [ ca, shoulder, offRamp, streetAfterExit ]
      [ ]

/-- `branch_2` (violated): A car leaves the controlled-access highway across the shoulder onto a frontage road, on no ramp lane and no lane a ramp lane leads into. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m 60, pick k (m 11) (m 1) (m (-12))) Build.south ]
      [ ca, shoulder, frontage, offRamp, streetAfterExit
      , onWay (Build.rect 21 .lane (m 0) (m 9) (m 200) (m 13)) [10] ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_22_050"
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
  , witness "blind" blindTrace (.unknown []) ["st.ramp_lane"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated ]

end TrafficSpecWitness.LVMC_11_22_050
