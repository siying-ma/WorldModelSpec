/-
  Witnesses for LVMC_11_40_180_C_o2.

  Geometry (the witness's own figures, nowhere in the rule): a sidewalk 80 m long and 4 m wide,
  x ∈ [-20, 60], y ∈ [0, 4]. The rider `s` (track 1, a bicycle, half-length 1 m, half-width 30 cm)
  rides east at y = 1 m at 3 m/s; the pedestrian `p` (track 2, half-length and half-width 30 cm)
  walks east at y = 3 m at 1 m/s. Observations every 1 s.
  In the full approach (8 observations, s from x = 0, p from x = 10): s lies wholly behind p at
  k = 0 … 4 (s's front at 3k + 1 short of p's rear at 9.7 + k), abreast at k = 5 (both at x = 15),
  and p lies wholly behind s from k = 6 (p's front at 16.3 short of s's rear at 17): the draws-ahead
  event is at k = 6 (t = 6000 ms). The bell (or horn), where it sounds, sounds at k = 3, two seconds
  before s comes abreast, while s is still wholly behind p.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_180_C_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_180_C_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def sidewalk : Structure := Build.rect 10 .sidewalk (m (-20)) (m 0) (m 60) (m 4)

/-- The rider at observation `k`, starting at `x0`, with its horn and bell states. -/
def rider (x0 : Int) (k : Nat) (horn bell : Bool) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.bicycle] (m (x0 + 3 * (k : Int)), m 1) Build.east (Units.metresPerSecond 3)
      (m 1, cm 30, m 1))
    fun g => { g with horn := some horn, siren := some bell }

/-- The pedestrian at observation `k`, starting at `x0`. -/
def walker (x0 : Int) (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (m (x0 + (k : Int)), m 3) Build.east (Units.metresPerSecond 1)
    (cm 30, cm 30, m 1)

/-- The full approach: s from x = 0, p from x = 10; `horn`/`bell` say which sounds at k = 3. -/
def approach (horn bell : Bool) : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider 0 k (horn && k == 3) (bell && k == 3), walker 10 k ]
      [ sidewalk ]
      [ ]

/-- `forbid` (violated): s rides on a sidewalk behind a pedestrian walking the same way, comes up beside it and draws ahead of it without sounding a horn or bell. -/
def forbidTrace : Trace := approach false false

/-- `permit` (compliant): as forbid, s rings its bell 2 s before coming abreast, while still wholly behind the pedestrian. -/
def permitTrace : Trace := approach false true

/-- `idle` (not_applicable): s rides on the sidewalk alone; no pedestrian is in the scene. -/
def idleTrace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider 0 k false false ]
      [ sidewalk ]
      [ ]

/-- `blind` (unknown): as forbid, the bell and horn states of s are not observed during the approach. -/
def blindTrace : Trace := approach false false

/-- `history_boundary` (violated): the recording begins with s already wholly behind the pedestrian; s rang its bell before the recording began and no signal is recorded; s draws ahead of the pedestrian on the sidewalk.
    The recording starts at the full approach's k = 3: s at x = 9, p at x = 13 (s wholly behind p at
    k = 0, 1), abreast at k = 2, the event at k = 3 (t = 3000 ms). -/
def history_boundaryTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider 9 k false false, walker 13 k ]
      [ sidewalk ]
      [ ]

/-- `branch_1` (compliant): as forbid, s sounds its horn (not a bell) at k = 3, while still wholly
    behind the pedestrian. -/
def branch_1Trace : Trace := approach true false

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (0, 7000)) : Scenario :=
  { name := name
    rule := "LVMC_11_40_180_C_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["sig.horn", "sig.siren"]
  , witness "history_boundary" history_boundaryTrace .violated (boundary := "the observations before the recording at which s lay wholly behind the pedestrian") (window := some (0, 4000))
  , witness "branch_1" branch_1Trace .compliant ]

end TrafficSpecWitness.LVMC_11_40_180_C_o2
