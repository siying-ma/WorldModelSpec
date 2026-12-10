/-
  Witnesses for drv.interaction.passes_from_behind.

  Two passenger cars heading east (+x), one second apart, four observations (t = 0, 1, 2, 3 s).
  b (track 2) drives along y = 0 at 10 m/s, x = 0, 10, 20, 30 m. a (track 1) drives beside it along
  y = 4 m (the next lane to the left). Both bodies are 4 m long, 2 m wide (half-extents 2, 1, 1 m).
  The instance counts headings as aligned where the cosine of the angle between them is above 9/10.

  - holds: a at x = -10, 8, 22, 36 m. At t = 0 its body spans [-12, -8] against b's [-2, 2]: wholly
    behind (bearing -10 m, overlap -6 m). At t = 1 and t = 2 the spans share 2 m: beside. At t = 3
    it spans [34, 38] against b's [28, 32]: wholly ahead (bearing +6 m, overlap -2 m), for the first
    time. The window is t = 3 s: the event holds there.
  - fails: as holds but a at x = 32 m at t = 3: spans [30, 34] and [28, 32] share 2 m; still
    beside, so a is not wholly ahead and the event does not hold at t = 3.
  - blind: the holds trace with rel.bearing, kin.position and rel.longitudinal_overlap unobserved:
    neither wholly ahead nor wholly behind is decided, so the event is unknown at t = 3.
-/
import TrafficSpec.Concepts.interaction.passes_from_behind
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.Concepts.interaction.passes_from_behind

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Formals ↦ tracks: a ↦ 1, b ↦ 2
-- Formals ↦ regions: (no region formal)

/-- The instance every scenario speaks about: headings aligned above a cosine of 9/10. -/
def inst : Concept.Instance :=
  { name := "drv.interaction.passes_from_behind@w"
    concept := "drv.interaction.passes_from_behind"
    literals := []
    nats := []
    params := [("heading_tolerance", .lit (Units.ratio 9 10) .ratio)]
    bounds := none
  }

def instances : List Concept.Instance := [inst]

/-- The body half-extents of both cars: 2 m half-length, 1 m half-width, 1 m half-height. -/
def car : Q × Q × Q := (m 2, m 1, m 1)

/-- b's position along x at observation k. -/
def bX (k : Nat) : Q := m (10 * (Int.ofNat k))

/-- a's position along x at observation k in holds (and blind). -/
def aXHolds : Nat → Q
  | 0 => m (-10)
  | 1 => m 8
  | 2 => m 22
  | _ => m 36

/-- a's position along x at observation k in fails: still beside b at the last one. -/
def aXFails : Nat → Q
  | 0 => m (-10)
  | 1 => m 8
  | 2 => m 22
  | _ => m 32

def sceneWith (aX : Nat → Q) (k : Nat) (t : Timestamp) : Scene :=
  Build.scene t (some 1)
    [ Build.user 1 [.motorVehicle] (aX k, m 4) Build.east (Units.metresPerSecond 14) car
    , Build.user 2 [.motorVehicle] (bX k, m 0) Build.east (Units.metresPerSecond 10) car ]
    [ ]
    [ ]

/-- `holds` (compliant): a, in the lane beside b with aligned heading, is wholly behind b at an earlier observation, is beside it at the following ones, and here lies wholly ahead of b for the first time. -/
def holdsTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => sceneWith aXHolds k t

/-- `fails` (violated): a, wholly behind b earlier, is still beside b here: their projections on b's heading share length. -/
def failsTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => sceneWith aXFails k t

/-- `blind` (unknown): As holds, but neither the bearing of a from b, nor the overlap of their bodies, nor the positions from which Core would compute them are observed at the observation. -/
def blindTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t => sceneWith aXHolds k t

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) : Scenario :=
  { name := name
    rule := inst.name
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("a", 1), ("b", 2)]
    expected := expected
    window := some (3000, 3000) }

def scenarios : List Scenario :=
  [ witness "holds" holdsTrace .compliant
  , witness "fails" failsTrace .violated
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.position", "rel.longitudinal_overlap"] ]

end TrafficSpecWitness.Concepts.interaction.passes_from_behind
