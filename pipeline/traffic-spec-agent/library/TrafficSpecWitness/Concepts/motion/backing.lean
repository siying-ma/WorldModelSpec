/-
  Witnesses for drv.motion.backing.

  One road user, track 1 (a motor vehicle, half-extent 2 m × 1 m × 1 m, at (0, 0) m), observed
  three times 1 s apart (t = 0, 1000, 2000 ms), the same at each observation. No structure, no
  device. The instance gives speed_tolerance 0.13 m/s (130 000 µm/s).
  - holds: x points north (0, 1) and its velocity is (0, −1.4) m/s: moving south, backward along
    its body's direction, at walking pace (1.4 m/s), well above the 0.13 m/s tolerance. The heading
    is axis-aligned, so it is read exactly as the unit vector: d = −1.4, h2 = 1, d² = 1.96 >
    0.0169. True at every observation.
  - fails: x points along (5/13, 12/13), a unit direction that is not axis-aligned; scaled by its
    larger component it is (5/12, 1), of length 13/12 = 1.08333… m, not a whole number of
    micrometres, so the heading is read as that unit vector times a factor f > 1. Its velocity is
    (−0.05, −0.12) m/s = −0.13 · (5/13, 12/13): straight backward along its body's direction at
    exactly the tolerance, so the component is −0.13 m/s = −speed_tolerance. Then d = −0.13·f and
    d² = 0.0169·f² = tolerance² · h2: not greater, so x is not backing (a plain d < −tolerance
    would read true here, as f > 1). False at every observation.
  - blind: the holds scene with kin.velocity masked by the manifest: every term reading the
    velocity is unknown, so the body is.
-/
import TrafficSpec.Concepts.motion.backing
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.motion.backing

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def umps (n : Int) : Q := Units.micrometresPerSecond n

-- Formals ↦ tracks: x ↦ 1
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: speed_tolerance 0.13 m/s. -/
def inst : Concept.Instance :=
  { name := "drv.motion.backing@w"
    concept := "drv.motion.backing"
    literals := []
    nats := []
    params := [("speed_tolerance", .lit (umps 130000) .metrePerSecond)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- Track 1 at the origin with heading `h` and velocity `v` (speed field `sp`). -/
def mover (h : Vec) (v : Vec) (sp : Q) : RoadUser :=
  Build.withKin
    (Build.user 1 [.motorVehicle] (m 0, m 0) h sp (m 2, m 1, m 1))
    (fun k => { k with velocity := some v })

/-- x points north and moves south at 1.4 m/s. -/
def backingNorth : RoadUser :=
  mover Build.north (umps 0, umps (-1400000)) (umps 1400000)

/-- x points along (5/13, 12/13) and moves at (−0.05, −0.12) m/s: backward at exactly 0.13 m/s. -/
def atTolerance : RoadUser :=
  mover (Units.ratio 5 13, Units.ratio 12 13) (umps (-50000), umps (-120000)) (umps 130000)

/-- `holds` (compliant): x points north and moves south at walking pace, well above the tolerance. -/
def holdsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ backingNorth ]
      [ ]
      [ ]

/-- `fails` (violated): x points in a direction that is not axis-aligned, so its heading is read scaled by a factor above 1. It moves straight backward along that direction at a speed exactly equal to the tolerance, so the component along its body's direction equals the negative of the tolerance and x is not backing. -/
def failsTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ atTolerance ]
      [ ]
      [ ]

/-- `blind` (unknown): x's kin.velocity is not observed (masked by the manifest). -/
def blindTrace : Trace := holdsTrace

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"] ]

end TrafficSpecWitness.Concepts.motion.backing
