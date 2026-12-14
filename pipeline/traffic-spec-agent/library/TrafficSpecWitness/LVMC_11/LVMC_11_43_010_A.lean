/-
  Witnesses for LVMC_11_43_010_A.

  Geometry (the witness's own figures): a roundabout region `r` (id 10), the square
  x, y ∈ [-30 m, 30 m], with its reference point at the origin. The subject (track 1, a motor
  vehicle, half-extent 2 m × 1 m × 1 m) stands with its reference point at (20 m, 0): the
  roundabout's reference point lies 20 m due west of it. Speeds are 5 m/s, fifty times the halt
  speed tolerance. Three instants, 1 s apart, the same scene at each (the rule reads one
  observation at a time).
    forbid   — moves due south: cross product 20·(−5) < 0, clockwise.
    permit   — moves due north: cross product > 0, counterclockwise.
    idle     — on a lane (id 20, x ∈ [90, 110]) at (100 m, 0), outside the roundabout, which is
               still built so that the occupancy is decided false.
    blind    — as forbid, with kin.velocity masked.
    branch_1 — moves due west, straight at the reference point: no clockwise component.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_43_010_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_43_010_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The roundabout, with its reference point at its centre. -/
def roundabout : Structure :=
  { Build.rect 10 .roundabout (m (-30)) (m (-30)) (m 30) (m 30) with position := some (m 0, m 0) }

/-- A lane well east of the roundabout. -/
def outsideLane : Structure :=
  Build.rect 20 .lane (m 90) (m (-10)) (m 110) (m 10)

def subjectAt (pos : Vec) (heading : Vec) : RoadUser :=
  Build.user 1 [.motorVehicle] pos heading (Units.metresPerSecond 5) (m 2, m 1, m 1)

def onRoundabout (heading : Vec) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAt (m 20, m 0) heading ]
      [ roundabout ]
      [ ]

/-- `forbid` (violated): s, a vehicle, has its footprint on roundabout r; r's reference point lies due west of s; s moves due south well above the halt speed tolerance: its travel turns clockwise about the roundabout. -/
def forbidTrace : Trace := onRoundabout Build.south

/-- `permit` (compliant): Same place; s moves due north well above the halt speed tolerance: counterclockwise travel about the roundabout. -/
def permitTrace : Trace := onRoundabout Build.north

/-- `idle` (not_applicable): s travels on a lane outside every roundabout region: rel.occupies of s on any st.roundabout region is false. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ subjectAt (m 100, m 0) Build.south ]
      [ roundabout, outsideLane ]
      [ ]

/-- `blind` (unknown): s has its footprint on r; its velocity is not observed: the sense of its travel cannot be decided. -/
def blindTrace : Trace := onRoundabout Build.south

/-- `branch_1` (compliant): s has its footprint on r and moves straight toward r's reference point (entering the circulatory roadway): no clockwise component, compliant. -/
def branch_1Trace : Trace := onRoundabout Build.west

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_43_010_A"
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
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"]
  , witness "branch_1" branch_1Trace .compliant ]

end TrafficSpecWitness.LVMC_11_43_010_A
