/-
  Witnesses for LVMC_11_40_180_C_o2.

  Geometry (the witness's own figures, nowhere in the rule):
  - a sidewalk (region 10) from x = -50 to 100 m, y = 0 to 4 m; a roadway (region 11) beside it,
    y = -8 to 0 m;
  - the pedestrian (track 2) walks east along y = 3 m at 1 m/s, at x = 10 + k m at observation k
    (half-length and half-width 0.3 m);
  - the subject (track 1, bicycle / electric bicycle / electric scooter) rides east, half-length
    1 m, half-width 0.3 m, along y = 1 m (on the sidewalk) or y = -2 m (on the roadway, `idle`);
    its x at each observation is listed per witness;
  - observations one second apart (t = 0, 1000, … ms); both headings east, so the headings are
    aligned (cosine 1, well above the reading's 0.9).
  With x = 0, 4, 8, 12, 16, 20 the subject is wholly behind the pedestrian at k = 0, 1, 2 (gap of
  at least 0.7 m between the projections), alongside at k = 3 (projections share 0.3 m), and wholly
  ahead from k = 4 (gap of 0.7 m): the pass is at k = 4.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_180_C_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_180_C_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def sidewalk : Structure := Build.rect 10 .sidewalk (m (-50)) (m 0) (m 100) (m 4)
def roadway : Structure := Build.rect 11 .roadway (m (-50)) (m (-8)) (m 100) (m 0)

/-- The subject at `(x, y)`, heading east, with its horn and bell (siren) states. -/
def rider (cls : RoadUserClass) (x y : Q) (horn bell : Option Bool) : RoadUser :=
  Build.withSignals (Build.user 1 [cls] (x, y) Build.east (Units.metresPerSecond 4) (m 1, cm 30, cm 80))
    fun g => { g with horn := horn, siren := bell }

/-- The pedestrian at observation `k`. -/
def walker (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (m (10 + (k : Int)), m 3) Build.east (Units.metresPerSecond 1)
    (cm 30, cm 30, cm 90)

/-- A trace of `xs.length` observations: the subject at x = `xs[k]`, y = `y`; horn and bell per
    observation; the pedestrian present when `withPed`. -/
def passTrace (cls : RoadUserClass) (xs : List Int) (y : Int)
    (horn bell : Nat → Option Bool) (withPed : Bool := true) : Trace :=
  Build.trace xs.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      ([ rider cls (m (xs.getD k 0)) (m y) (horn k) (bell k) ] ++ (if withPed then [walker k] else []))
      [ sidewalk, roadway ]
      [ ]

def never : Nat → Option Bool := fun _ => some false
def onlyAt (j : Nat) : Nat → Option Bool := fun k => some (k == j)
def unobserved : Nat → Option Bool := fun _ => none

def approach : List Int := [0, 4, 8, 12, 16, 20]

/-- `forbid` (violated): A bicycle on the sidewalk comes up from wholly behind a pedestrian walking the same way and passes it without sounding a horn or bell. -/
def forbidTrace : Trace := passTrace .bicycle approach 1 never never

/-- `permit` (compliant): The bicycle rings its bell while still wholly behind the pedestrian (k = 1), then overtakes and passes it. -/
def permitTrace : Trace := passTrace .bicycle approach 1 never (onlyAt 1)

/-- `idle` (not_applicable): A bicycle rides on the roadway (y = -2 m) and passes a pedestrian walking on the adjacent sidewalk; its footprint overlaps no sidewalk. -/
def idleTrace : Trace := passTrace .bicycle approach (-2) never never

/-- `blind` (unknown): A bicycle on the sidewalk comes up behind a pedestrian and passes it, but whether its horn or bell sounded during the approach is not observed. -/
def blindTrace : Trace := passTrace .bicycle approach 1 unobserved unobserved

/-- `history_boundary` (violated): The recording begins with the bicycle already wholly behind the pedestrian on the sidewalk (x = 8 against 10); no signal is recorded before it overtakes and passes the pedestrian (alongside at k = 1, ahead at k = 2). -/
def history_boundaryTrace : Trace := passTrace .bicycle [8, 12, 16, 20] 1 never never

/-- `branch_1` (violated): The bicycle rings its bell only once it is alongside the pedestrian (k = 3), after leaving the stretch wholly behind it, and then completes the pass. -/
def branch_1Trace : Trace := passTrace .bicycle approach 1 never (onlyAt 3)

/-- `branch_2` (compliant): An electric scooter rides along a sidewalk with no pedestrian in the scene. -/
def branch_2Trace : Trace := passTrace .electricScooter [0, 4, 8] 1 never never (withPed := false)

/-- `branch_3` (compliant): An electric bicycle sounds its horn while wholly behind the pedestrian (k = 2), then passes it. -/
def branch_3Trace : Trace := passTrace .electricBicycle approach 1 (onlyAt 2) never

/-- `branch_4` (violated): The bicycle rings its bell before a first pass (k = 0) and passes (k = 4);
    it then stops (x = 16) while the pedestrian walks past it, falls wholly behind again (k = 8, 9),
    and passes a second time (k = 11) without a new signal: the earlier signal does not count. -/
def branch_4Trace : Trace :=
  passTrace .bicycle [0, 4, 8, 12, 16, 16, 16, 16, 16, 16, 20, 24] 1 never (onlyAt 0)

/-- The closed range of the trace's instants. -/
def span (τ : Trace) (n : Nat) : Option (Timestamp × Timestamp) :=
  let _ := τ
  some (0, (n - 1) * 1000)

def witness (name : String) (τ : Trace) (n : Nat) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_180_C_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := span τ n
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace 6 .violated
  , witness "permit" permitTrace 6 .compliant
  , witness "idle" idleTrace 6 .notApplicable
  , witness "blind" blindTrace 6 (.unknown []) ["sig.horn", "sig.siren"]
  , witness "history_boundary" history_boundaryTrace 4 .violated (boundary := "the start of the bicycle's approach from wholly behind the pedestrian, which lies before the recording")
  , witness "branch_1" branch_1Trace 6 .violated
  , witness "branch_2" branch_2Trace 3 .compliant
  , witness "branch_3" branch_3Trace 6 .compliant
  , witness "branch_4" branch_4Trace 12 .violated ]

end TrafficSpecWitness.LVMC_11_40_180_C_o2
