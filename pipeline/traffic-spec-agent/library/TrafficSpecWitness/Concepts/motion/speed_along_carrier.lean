/-
  Witnesses for drv.motion.speed_along_carrier.

  Geometry (the witness's own figures): lane 100, a 100 m by 4 m rectangle centred on the origin
  (x from -50 m to 50 m, y from -2 m to 2 m), its designated direction east. Road user 1, a
  motor vehicle 4 m long and 2 m wide, at y = 0 and moving at 10 m/s, observed at 0, 1 and 2 s.
  - holds: 1 heads and moves east from x = -10 m; velocity (10, 0), the value 10 m/s.
  - fails: 1 heads and moves west from x = 10 m; velocity (-10, 0), the value -10 m/s.
  - blind: the holds scenes, with st.lane_direction masked by the manifest.
  The instance's expected interval is [0 m/s, 100 m/s]: "at or above zero", capped far above any
  speed a witness uses.
-/
import TrafficSpec.Concepts.motion.speed_along_carrier
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.speed_along_carrier

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: x ↦ 1
-- Formals ↦ regions: r ↦ 100

/-- The instance every scenario speaks about: no literal formals and no parameters; the value is
    expected at or above zero (capped at 100 m/s). -/
def inst : Concept.Instance :=
  { name := "drv.motion.speed_along_carrier@w"
    concept := "drv.motion.speed_along_carrier"
    literals := []
    nats := []
    params := []
    bounds := some (.lit (Units.metresPerSecond 0) .metrePerSecond,
                    .lit (Units.metresPerSecond 100) .metrePerSecond)
  }

def instances : List Concept.Instance := [inst]

/-- Lane 100: x from -50 m to 50 m, y from -2 m to 2 m, designated direction east. -/
def lane100 : Structure :=
  Build.lane 100 [(m (-50), m (-2)), (m 50, m (-2)), (m 50, m 2), (m (-50), m 2)] Build.east

def speed : Q := Units.metresPerSecond 10

/-- Road user 1 heading `h` at 10 m/s, at `x0 + 10·k` along `h`'s sense. -/
def mover (k : Nat) (x0 : Int) (h : Vec) (sense : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (x0 + sense * 10 * (Int.ofNat k)), m 0) h speed (m 2, m 1, m 1)

/-- `holds` (compliant): r's direction points east and x moves east: the value is positive, within bounds at or above zero. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ mover k (-10) Build.east 1 ]
      [ lane100 ]
      [ ]

/-- `fails` (violated): r's direction points east and x moves west: the value is negative, outside bounds at or above zero. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ mover k 10 Build.west (-1) ]
      [ lane100 ]
      [ ]

/-- `blind` (unknown): r's st.lane_direction is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ mover k (-10) Build.east 1 ]
      [ lane100 ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    regions := [("r", 100)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"] ]

end TrafficSpecWitness.Concepts.motion.speed_along_carrier
