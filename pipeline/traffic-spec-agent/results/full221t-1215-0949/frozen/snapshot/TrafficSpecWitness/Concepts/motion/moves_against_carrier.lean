/-
  Witnesses for drv.motion.moves_against_carrier.

  Geometry (the witness's own figures): a shoulder, region 100, the rectangle x 0…40 m,
  y 0…3 m, whose designated direction is east. A pedestrian, track 1 (half-extent 25 × 25 × 90 cm),
  walks along it at 1.5 m/s, its velocity following its heading, observed at t = 0, 1, 2 s:
  - holds: heading west (against the shoulder's direction), from x = 30 m, 1.5 m further west each
    second; the component along the direction is −1.5 m/s, its absolute value 1.5 ≥ 0.7 × 1.5.
  - fails: heading east (with the direction), from x = 10 m; the component is +1.5 m/s, not
    negative.
  - blind: the holds scene, with `st.lane_direction` masked by the manifest.
  Instance: speed_tolerance 0.1 m/s (a speed resolution), alignment_tolerance 0.7 (about 45.6°).
-/
import TrafficSpec.Concepts.motion.moves_against_carrier
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.moves_against_carrier

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: u ↦ 1
-- Formals ↦ regions: c ↦ 100 (the shoulder, in every trace)

def inst : Concept.Instance :=
  { name := "drv.motion.moves_against_carrier@w"
    concept := "drv.motion.moves_against_carrier"
    literals := []
    nats := []
    params := [("speed_tolerance", .lit (Units.centimetres 10) .metrePerSecond),
               ("alignment_tolerance", .lit (Units.ratio 7 10) .ratio)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- The shoulder, designated direction east. -/
def shoulder : Structure :=
  { Build.rect 100 .shoulder (m 0) (m 0) (m 40) (m 3) with
    lane := some { direction := some Build.east } }

def walkSpeed : Q := cm 150
def ext : Q × Q × Q := (cm 25, cm 25, cm 90)

/-- A pedestrian at x (cm) on the shoulder's centre line, walking with heading `h`. -/
def ped (xcm : Int) (h : Vec) : RoadUser :=
  Build.user 1 [.pedestrian] (cm xcm, cm 150) h walkSpeed ext

/-- `holds` (compliant): A pedestrian walks on a shoulder opposite to the shoulder's designated direction, at a walking speed. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (3000 - 150 * (k : Int)) Build.west ]
      [ shoulder ]
      [ ]

/-- `fails` (violated): The pedestrian walks on the shoulder in the shoulder's designated direction. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (1000 + 150 * (k : Int)) Build.east ]
      [ shoulder ]
      [ ]

/-- `blind` (unknown): The pedestrian walks, but the shoulder's designated direction is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (3000 - 150 * (k : Int)) Build.west ]
      [ shoulder ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("u", 1)]
    regions := [("c", 100)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"] ]

end TrafficSpecWitness.Concepts.motion.moves_against_carrier
