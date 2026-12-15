/-
  Witnesses for LVMC_11_12_080_A.

  Geometry: one eastbound lane (region 10), x from -100 m to 1000 m, y from 0 to 4 m, direction east.
  s (track 1) and v (track 2) are motor vehicles 5 m long, 2 m wide (half-extents 2.5, 1, 0.75 m),
  centred on y = 2 m, heading east. s starts at x = 0; v starts with its rear bumper `gap0` metres
  ahead of s's front bumper (centre at gap0 + 5 m). Positions advance with the stated speeds, so the
  gap changes only where the speeds differ. Every figure here is the witness's own.

  Against the reading (dry 2 s, wet 3 s, ice 6 s, closing time 1 s), s at 20 m/s:
    forbid   dry, both 20 m/s, gap 15 m       (bound 40 m)
    permit   dry, both 20 m/s, gap 80 m       (bound 40 m)
    idle     dry, s alone in its lane
    blind    dry, both 20 m/s, gap 40 m, surface gap and extents masked
    branch_1 wet, both 20 m/s, gap 50 m       (dry bound 40 m, wet bound 60 m)
    branch_2 dry, s 20 m/s, v 10 m/s, gap 45 m → 43 m over 0.2 s (dry 40 m, with closing 50 m)
    branch_3 icy, both 20 m/s, gap 90 m       (wet bound 60 m, ice bound 120 m)
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_12_080_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_12_080_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The eastbound lane. -/
def laneL : Structure :=
  Build.lane 10 [(m (-100), m 0), (m 1000, m 0), (m 1000, m 4), (m (-100), m 4)] Build.east

def ext : Q × Q × Q := (cm 250, m 1, cm 75)

def dryEnv : Env := { wetRoad := some false, iceOrSnow := some false }
def wetEnv : Env := { wetRoad := some true, iceOrSnow := some false }
def iceEnv : Env := { wetRoad := some false, iceOrSnow := some true }

/-- s at x = speedS·t, v with its rear `gap0` ahead of s's front at t = 0, moving at speedV. -/
def followScene (env : Env) (gap0 speedS speedV dt : Q) (k : Nat) (t : Timestamp) : Scene :=
  let tt := Q.mul dt (Q.ofInt k)
  let xs := Q.mul speedS tt
  let xv := Q.add (Q.add gap0 (m 5)) (Q.mul speedV tt)
  Build.scene t (some 1)
    [ Build.user 1 [.motorVehicle] (xs, m 2) Build.east speedS ext
    , Build.user 2 [.motorVehicle] (xv, m 2) Build.east speedV ext ]
    [ laneL ]
    []
    (env := env)

def v20 : Q := Units.metresPerSecond 20
def v10 : Q := Units.metresPerSecond 10

/-- `forbid` (violated): On a dry street s follows v in one lane at a steady speed with a gap far below s's speed times the dry headway. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => followScene dryEnv (m 15) v20 v20 (Units.seconds 1) k t

/-- `permit` (compliant): The same, the gap well above the bound. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => followScene dryEnv (m 80) v20 v20 (Units.seconds 1) k t

/-- `idle` (not_applicable): s travels with no road user ahead of it in its lane. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (Q.mul v20 (Q.ofInt k), m 2) Build.east v20 ext ]
      [ laneL ]
      []
      (env := dryEnv)

/-- `blind` (unknown): s follows v at a gap near the bound; the source reports neither the surface gap nor the bodies' extents, so the gap cannot be computed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => followScene dryEnv (m 40) v20 v20 (Units.seconds 1) k t

/-- `branch_1` (violated): On a wet street s keeps a gap above the dry bound but below its speed times the wet headway. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => followScene wetEnv (m 50) v20 v20 (Units.seconds 1) k t

/-- `branch_2` (violated): On a dry street s closes fast on a slower v with a gap above the dry headway bound but below it plus the closing term. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    followScene dryEnv (m 45) v20 v10 (Units.milliseconds 100) k t

/-- `branch_3` (violated): On an icy street s keeps a gap above the wet bound but below its speed times the ice headway. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => followScene iceEnv (m 90) v20 v20 (Units.seconds 1) k t

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_12_080_A"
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
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated ]

end TrafficSpecWitness.LVMC_11_12_080_A
