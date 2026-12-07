/-
  Witnesses for NRS_484B_270_7b.

  Geometry: no structures (the rule reads none). Both road users head east. The car (track 2,
  motor_vehicle) has half-extent 2.5 m × 1.0 m and is centred on y = 0, at x = 4·k at observation k
  (one observation per second). The cyclist (track 1, bicycle) has half-extent 1.0 m × 0.3 m; each
  trace lists, per observation, its offset along x from the car's centre and its y.
    - wholly behind: offset ≤ −4 (its front at ≤ −3, the car's rear at −2.5);
    - abreast: offset in (−3.5, 3.5) (projections share a length);
    - wholly ahead: offset ≥ 4 (its rear at ≥ 3, the car's front at 2.5).
  Lateral gap while abreast = |y| − 1.0 − 0.3: y = −1.6 → 0.3 m, y = −2.8 → 1.5 m, y = −1.7 → 0.4 m,
  against p.bicycle_passing_clearance = 1.0 m.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_7b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_7b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carHalf : Q × Q × Q := (cm 250, m 1, cm 75)
def bikeHalf : Q × Q × Q := (m 1, cm 30, cm 80)

/-- One scene: the car at x = 4·k, the cyclist at the given offset along x and the given y. -/
def passScene (t : Timestamp) (k : Nat) (rx y : Q) : Scene :=
  let cx : Q := Q.ofInt (4 * (k : Int))
  Build.scene t (some 1)
    [ Build.user 1 [.bicycle] (Q.add cx rx, y) Build.east (m 8) bikeHalf
    , Build.user 2 [.motorVehicle] (cx, Q.zero) Build.east (m 4) carHalf ]
    []
    []

/-- A trace from the cyclist's (offset, y) at each observation, one second apart. -/
def passTrace (pts : List (Q × Q)) : Trace :=
  Build.trace pts.length 0 (Units.seconds 1) fun k t =>
    let p := pts.getD k (Q.zero, Q.zero)
    passScene t k p.1 p.2

/-- `forbid` (violated): A cyclist comes up from behind a car and passes it on the right with a lateral gap of 0.3 m while abreast, then draws wholly ahead. -/
def forbidTrace : Trace :=
  passTrace [(m (-6), cm (-160)), (m (-2), cm (-160)), (m 2, cm (-160)), (m 6, cm (-160))]

/-- `permit` (compliant): A cyclist passes a car with a lateral gap of 1.5 m throughout the time they are abreast and no contact. -/
def permitTrace : Trace :=
  passTrace [(m (-6), cm (-280)), (m (-2), cm (-280)), (m 2, cm (-280)), (m 6, cm (-280))]

/-- `idle` (not_applicable): A cyclist follows a car and never draws ahead of it. -/
def idleTrace : Trace :=
  passTrace [(m (-4), Q.zero), (m (-4), Q.zero), (m (-4), Q.zero), (m (-4), Q.zero)]

/-- `blind` (unknown): A cyclist passes a car; while abreast the surface gap between them is not observed. -/
def blindTrace : Trace := permitTrace

/-- `branch_1` (violated): The lateral gap is 1.5 m for the first half of the time abreast and 0.4 m for the second half, then the cyclist draws ahead. -/
def branch_1Trace : Trace :=
  passTrace [(m (-5), cm (-280)), (m (-3), cm (-280)), (m (-1), cm (-280)),
             (m 1, cm (-170)), (m 3, cm (-170)), (m 5, cm (-170))]

/-- `branch_2` (compliant): Before the pass, while wholly behind the car, the cyclist rides 0.5 m behind it; from the last wholly-behind observation to drawing ahead, the lateral gap while abreast is 1.5 m and no contact occurs. -/
def branch_2Trace : Trace :=
  passTrace [(m (-4), Q.zero), (m (-4), Q.zero), (m (-4), cm (-280)),
             (m (-2), cm (-280)), (m 0, cm (-280)), (m 2, cm (-280)), (m 4, cm (-280))]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_270_7b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 3000))
  , witness "permit" permitTrace .compliant (window := some (0, 3000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 3000))
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent", "rel.contact", "rel.longitudinal_overlap"]
      (window := some (0, 3000))
  , witness "branch_1" branch_1Trace .violated (window := some (0, 5000))
  , witness "branch_2" branch_2Trace .compliant (window := some (0, 6000)) ]

end TrafficSpecWitness.NRS_484B_270_7b
