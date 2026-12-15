/-
  Witnesses for LVMC_11_12_080_B.

  Geometry (the witness's own figures; none appears in the rule):
    - one eastbound roadway (region 10), x 0..600 m, y -4..4 m, carrying two eastbound lanes:
      lane 11 (y -4..0, the subject's) and lane 12 (y 0..4);
    - the subject, track 1: a truck (half extents 6 m × 1.25 m × 2 m) or, in branch_3, a car drawing a
      trailer tracked as one combination (7.5 m × 1 m × 1.5 m), centred on y = -2;
    - track 2: a car (2.25 m × 1 m × 0.75 m) ahead, in lane 11 (y = -2) or lane 12 (y = 2);
    - 15 observations at 1 s, t = 0 … 14 s; every witness judges the instants 12 … 14 s (`window`), so
      the 10 s opening window lies within the recording.
  Against the reading (p.overtaking_vehicle_length 6 m, p.overtaking_reentry_headway 2 s): at 20 m/s
  the bound is 46 m, the forbid gap 15 m and the permit gap 80 m; at 15 m/s (branch_3) the bound is
  36 m and the gap 10 m. p.space_opening_time is 10 s: the car of branch_2 enters the subject's lane
  at 10 s, 2 … 4 s before the judged instants.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_080_B
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_12_080_B

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def roadway : Structure := Build.rect 10 .roadway (m 0) (m (-4)) (m 600) (m 4)
def laneSubject : Structure :=
  Build.lane 11 [(m 0, m (-4)), (m 600, m (-4)), (m 600, m 0), (m 0, m 0)] Build.east
def laneOther : Structure :=
  Build.lane 12 [(m 0, m 0), (m 600, m 0), (m 600, m 4), (m 0, m 4)] Build.east
def structures : List Structure := [roadway, laneSubject, laneOther]

def truckHalf : Q × Q × Q := (m 6, cm 125, m 2)
def comboHalf : Q × Q × Q := (cm 750, m 1, cm 150)
def carHalf : Q × Q × Q := (cm 225, m 1, cm 75)

def truck (x v : Q) : RoadUser := Build.user 1 [.truck] (x, m (-2)) Build.east v truckHalf
def combo (x v : Q) : RoadUser := Build.user 1 [.vehicleCombination] (x, m (-2)) Build.east v comboHalf
def car (x y v : Q) : RoadUser := Build.user 2 [.motorVehicle] (x, y) Build.east v carHalf

/-- The subject truck at 20 m/s, a car in its lane at the same speed, `gapCm` between the bodies. -/
def followTrace (gapCm : Int) : Trace :=
  Build.trace 15 0 (Units.seconds 1) fun k t =>
    let x := m (10 + 20 * (k : Int))
    Build.scene t (some 1)
      [ truck x (mps 20), car (Q.add x (cm (600 + gapCm + 225))) (m (-2)) (mps 20) ]
      structures
      [ ]

/-- `forbid` (violated): A truck travels on a roadway behind a car it has followed for longer than the opening window, with a gap far below an overtaking vehicle's length plus its speed times the re-entry headway. -/
def forbidTrace : Trace := followTrace 1500

/-- `permit` (compliant): The same, the gap well above the bound. -/
def permitTrace : Trace := followTrace 8000

/-- `idle` (not_applicable): The truck stands at rest in a queue on the roadway. -/
def idleTrace : Trace :=
  Build.trace 15 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ truck (m 100) (mps 0), car (Q.add (m 100) (cm (600 + 300 + 225))) (m (-2)) (mps 0) ]
      structures
      [ ]

/-- `blind` (unknown): The forbid scene with neither the surface gap nor the bodies' extents reported, so the gap cannot be computed. -/
def blindTrace : Trace := followTrace 1500

/-- `branch_1` (compliant): The truck travels on a roadway with no road user ahead of it in its lane
    (a car runs ahead of it in the other lane). -/
def branch_1Trace : Trace :=
  Build.trace 15 0 (Units.seconds 1) fun k t =>
    let x := m (10 + 20 * (k : Int))
    Build.scene t (some 1)
      [ truck x (mps 20), car (Q.add x (cm (600 + 1500 + 225))) (m 2) (mps 20) ]
      structures
      [ ]

/-- `branch_2` (compliant): A car has just cut in ahead of the truck and the gap is short, but the truck has followed it for less than the opening window. -/
def branch_2Trace : Trace :=
  Build.trace 15 0 (Units.seconds 1) fun k t =>
    let x := m (10 + 20 * (k : Int))
    let y := if k < 10 then m 2 else m (-2)
    Build.scene t (some 1)
      [ truck x (mps 20), car (Q.add x (cm (600 + 1500 + 225))) y (mps 20) ]
      structures
      [ ]

/-- `branch_3` (violated): A car drawing a trailer, tracked as one combination, follows another car closely on a roadway for longer than the opening window. -/
def branch_3Trace : Trace :=
  Build.trace 15 0 (Units.seconds 1) fun k t =>
    let x := m (10 + 15 * (k : Int))
    Build.scene t (some 1)
      [ combo x (mps 15), car (Q.add x (cm (750 + 1000 + 225))) (m (-2)) (mps 15) ]
      structures
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_12_080_B"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (12000, 14000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.LVMC_11_12_080_B
