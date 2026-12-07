/-
  Witnesses for drv.motion.turns_to_opposite_direction.

  One car, track 1, half-extent 2.5 m × 1 m × 0.75 m, observed at ten instants 1 s apart
  (0, 1000, …, 9000 ms); no structures, no devices (the concept reads no region). The instance sets
  window to 10 s and reversal_heading_min to 150 deg, so the band is [150, 210] deg. Every window
  of 10 s at these instants reaches back to the first observation (0 ms), and the 1 s spacing is
  within window/2, so the window is adequately sampled.
  The yaw rate of an observation stands for the interval before it; headings turn with it by 45 deg
  per second (east, north-east, north, north-west, west), so no two consecutive equal headings carry
  a non-zero yaw rate.
  - holds: the car drives east (0, 1, 2 s, yaw 0), slows and turns left at 45 deg/s at 3, 4, 5,
    6 s (heading NE, N, NW, W), then drives on west (7, 8, 9 s, yaw 0). The heading change over the
    window is 180 deg from 6 s on: in the band. Judged from 6000 to 9000 ms, where the turn has
    entered the band.
  - fails: the car drives east, then turns left at 45 deg/s at 3 and 4 s (NE, N) and drives on
    north: a right angle, the change never more than 90 deg < 150 deg. Judged over the whole trace.
  - blind: as holds, but the yaw rate at 4 s is missing in the scene and `kin.yaw_rate` is masked
    by the manifest, so the heading change over the window is unknown at 6000 … 9000 ms.
-/
import TrafficSpec.Concepts.motion.turns_to_opposite_direction
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.turns_to_opposite_direction

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: u ↦ 1
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: window 10 s, reversal_heading_min 150 deg. -/
def inst : Concept.Instance :=
  { name := "drv.motion.turns_to_opposite_direction@w"
    concept := "drv.motion.turns_to_opposite_direction"
    literals := []
    nats := []
    params := [("window", .lit (Units.seconds 10) .second),
               ("reversal_heading_min", .lit (Units.degrees 150) .degree)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Headings, as vectors (read normalised). -/
def northEast : Vec := (m 1, m 1)
def northWest : Vec := (m (-1), m 1)

/-- One observation of the car: position, heading, speed and yaw rate (deg/s, `none` missing). -/
structure Obs where
  pos : Vec
  heading : Vec
  speed : Q
  yaw : Option Q

def car (o : Obs) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] o.pos o.heading o.speed (cm 250, m 1, cm 75))
    fun k => { k with yawRate := o.yaw }

def yawTurn : Option Q := some (Units.degrees 45)
def yawNone : Option Q := some (Units.degrees 0)

/-- The U-turn: east, a left turn of 180 deg at 45 deg/s over 3 … 6 s, then west. -/
def uTurnObs : List Obs :=
  [ ⟨(m 0, m 0), Build.east, Units.metresPerSecond 10, yawNone⟩
  , ⟨(m 10, m 0), Build.east, Units.metresPerSecond 9, yawNone⟩
  , ⟨(m 18, m 0), Build.east, Units.metresPerSecond 5, yawNone⟩
  , ⟨(m 21, m 1), northEast, Units.metresPerSecond 3, yawTurn⟩
  , ⟨(m 22, m 4), Build.north, Units.metresPerSecond 3, yawTurn⟩
  , ⟨(m 21, m 7), northWest, Units.metresPerSecond 3, yawTurn⟩
  , ⟨(m 18, m 8), Build.west, Units.metresPerSecond 3, yawTurn⟩
  , ⟨(m 14, m 8), Build.west, Units.metresPerSecond 4, yawNone⟩
  , ⟨(m 8, m 8), Build.west, Units.metresPerSecond 6, yawNone⟩
  , ⟨(m 0, m 8), Build.west, Units.metresPerSecond 8, yawNone⟩ ]

/-- The right-angle turn: east, a left turn of 90 deg at 45 deg/s over 3 … 4 s, then north. -/
def rightAngleObs : List Obs :=
  [ ⟨(m 0, m 0), Build.east, Units.metresPerSecond 10, yawNone⟩
  , ⟨(m 10, m 0), Build.east, Units.metresPerSecond 9, yawNone⟩
  , ⟨(m 18, m 0), Build.east, Units.metresPerSecond 5, yawNone⟩
  , ⟨(m 21, m 1), northEast, Units.metresPerSecond 3, yawTurn⟩
  , ⟨(m 22, m 4), Build.north, Units.metresPerSecond 3, yawTurn⟩
  , ⟨(m 22, m 8), Build.north, Units.metresPerSecond 4, yawNone⟩
  , ⟨(m 22, m 14), Build.north, Units.metresPerSecond 6, yawNone⟩
  , ⟨(m 22, m 22), Build.north, Units.metresPerSecond 8, yawNone⟩
  , ⟨(m 22, m 31), Build.north, Units.metresPerSecond 9, yawNone⟩
  , ⟨(m 22, m 41), Build.north, Units.metresPerSecond 10, yawNone⟩ ]

/-- The U-turn with the yaw rate at 4 s missing. -/
def blindObs : List Obs :=
  uTurnObs.zipIdx.map fun (o, i) => if i == 4 then { o with yaw := none } else o

def traceOf (os : List Obs) : Trace :=
  Build.trace os.length 0 (Units.seconds 1) fun k t =>
    match os[k]? with
    | some o => Build.scene t (some 1) [car o] [] []
    | none => Build.scene t (some 1) [] [] []

/-- `holds` (compliant): u drives along, slows, and turns left until it heads the opposite way, the whole turn lying within the window; its heading change over the window enters the band at the end of the turn: the concept holds there. -/
def holdsTrace : Trace := traceOf uTurnObs

/-- `fails` (violated): u turns left through a right angle and drives on; its heading change over the window stays below reversal_heading_min: the concept is false. -/
def failsTrace : Trace := traceOf rightAngleObs

/-- `blind` (unknown): as holds, but the yaw rate of u is missing at an observation within the window, so the heading change over the window is unknown. -/
def blindTrace : Trace := traceOf blindObs

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("u", 1)]
    expected := expected
    window := window }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant [] (some (6000, 9000))
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"] (some (6000, 9000)) ]

end TrafficSpecWitness.Concepts.motion.turns_to_opposite_direction
