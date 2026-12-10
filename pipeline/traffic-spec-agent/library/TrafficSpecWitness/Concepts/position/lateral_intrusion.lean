/-
  Witnesses for drv.position.lateral_intrusion.

  Geometry (the witness's own figures): two eastbound lanes, each 3.5 m wide and 100 m long:
  region 101, the car's own lane, the rectangle x 0…100 m, y 0…3.5 m; region 100, the lane
  beside it on the left, x 0…100 m, y 3.5…7 m. A car, track 1 (half-extent 225 × 90 × 75 cm,
  so a full width of 1.8 m and 0.9 m from its reference point to its side), heads east at
  10 m/s, from x = 10 m, 10 m further each second, observed at t = 0, 1, 2 s:
  - holds: its reference point at y = 3 m; the nearest point of region 100's boundary is on
    y = 3.5 m, abeam, so the lateral offset is +0.5 m and the value 0.9 − 0.5 = 0.4 m.
  - fails: centred in lane 101, y = 1.75 m; the offset is +1.75 m, the value 0.9 − 1.75 = −0.85 m.
  - blind: the holds scene, with `kin.extent` masked by the manifest.
  Instance: no parameters; expected interval [1 cm, 1 m] (a positive reach no greater than the
  car's half-width).
-/
import TrafficSpec.Concepts.position.lateral_intrusion
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.position.lateral_intrusion

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: u ↦ 1
-- Formals ↦ regions: r ↦ 100 (the left lane, in every trace)

def inst : Concept.Instance :=
  { name := "drv.position.lateral_intrusion@w"
    concept := "drv.position.lateral_intrusion"
    literals := []
    nats := []
    params := []
    bounds := some (.lit (cm 1) .metre, .lit (m 1) .metre)
  }

def instances : List Concept.Instance := [inst]

/-- The car's own lane. -/
def ownLane : Structure := Build.rect 101 .lane (m 0) (m 0) (m 100) (cm 350)

/-- The lane beside it, on its left. -/
def leftLane : Structure := Build.rect 100 .lane (m 0) (cm 350) (m 100) (m 7)

def ext : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The car at step k, its reference point at y (cm). -/
def car (k : Nat) (ycm : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm (1000 + 1000 * (k : Int)), cm ycm) Build.east
    (Units.metresPerSecond 10) ext

/-- `holds` (compliant): A car's reference point lies nearer the boundary of the lane beside it than half the car's width: the car's side lies past the boundary and the value is positive. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k 300 ]
      [ ownLane, leftLane ]
      [ ]

/-- `fails` (violated): A car runs centred in its own lane, the lane beside it farther from its reference point than half its width: the value is negative. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k 175 ]
      [ ownLane, leftLane ]
      [ ]

/-- `blind` (unknown): The car's width is not observed, so the reach of its side cannot be computed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k 300 ]
      [ ownLane, leftLane ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("u", 1)]
    regions := [("r", 100)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.extent"] ]

end TrafficSpecWitness.Concepts.position.lateral_intrusion
