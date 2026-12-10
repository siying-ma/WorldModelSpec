/-
  Witnesses for drv.motion.moves_along_carrier.

  Geometry (the witness's own figures): lane 100, the rectangle x ∈ [0, 100] m, y ∈ [-2, 2] m,
  designated direction east. Pedestrian 1, half-extent 0.25 × 0.25 × 0.9 m, walking at 1.5 m/s.
  Three observations, 1 s apart (t = 0, 1000, 2000 ms).
  - holds: the pedestrian walks west along the lane (against its direction), x = 50 − 1.5·k, y = 0:
    |v · d| = 1.5 ≥ 0.9 · 1.5 and 1.5 > 0.1.
  - fails: the pedestrian walks north across the lane, x = 50, y = −1.5 + 1.5·k: v · d = 0 < 1.35.
  - blind: as holds, with st.lane_direction masked by the manifest (and the trace masked alike).
  Instance: speed_tolerance = 0.1 m/s, alignment_tolerance = 0.9 (cosine of ≈ 25.8°).
-/
import TrafficSpec.Concepts.motion.moves_along_carrier
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.moves_along_carrier

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: u ↦ 1
-- Formals ↦ regions: c ↦ 100

/-- The instance every scenario speaks about. -/
def inst : Concept.Instance :=
  { name := "drv.motion.moves_along_carrier@w"
    concept := "drv.motion.moves_along_carrier"
    literals := []
    nats := []
    params := [("speed_tolerance", .lit (Units.micrometresPerSecond 100000) .metrePerSecond),
               ("alignment_tolerance", .lit (Units.ratio 9 10) .ratio)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Walking speed, 1.5 m/s. -/
def walk : Q := Units.micrometresPerSecond 1500000

/-- Distance walked after `k` seconds. -/
def walked (k : Nat) : Q := Q.mul (Q.ofInt (Int.ofNat k)) walk

def pedHalf : Q × Q × Q := (cm 25, cm 25, cm 90)

/-- Lane 100, designated direction east. -/
def lane100 : Structure :=
  Build.lane 100 [(m 0, m (-2)), (m 100, m (-2)), (m 100, m 2), (m 0, m 2)] Build.east

/-- `holds` (compliant): A pedestrian walks parallel to the lane's designated direction, against it, at a walking speed well above the speed tolerance. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.pedestrian] (Q.sub (m 50) (walked k), m 0) Build.west walk pedHalf ]
      [ lane100 ]
      [ ]

/-- `fails` (violated): The pedestrian walks across the lane at right angles to its direction. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.pedestrian] (m 50, Q.add (cm (-150)) (walked k)) Build.north walk pedHalf ]
      [ lane100 ]
      [ ]

/-- `blind` (unknown): The pedestrian walks, but the lane's designated direction is not observed. -/
def blindTrace : Trace :=
  Build.masked (Build.manifest ["st.lane_direction"]) holdsTrace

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

end TrafficSpecWitness.Concepts.motion.moves_along_carrier
