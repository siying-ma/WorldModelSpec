/-
  Witnesses for NRS_484B_127_1.

  Geometry: one eastbound lane (region 10), a rectangle from x = 0 to x = 2000 m, y = 0 to 4 m,
  direction east. Cars are 4.5 m long and 1.8 m wide (half-extents 225 cm, 90 cm, 75 cm), on the
  lane's centre line y = 2 m. The follower (track 1) starts with its centre at x = 100 m; the leader
  (track 2) is ahead of it. Traces are three instants 0.1 s apart; each car advances by its own
  speed times 0.1 s. The surface condition is observed in every scene (wet / icy set explicitly).

  Gap figures (body to body, the centres being gap + 4.5 m apart), against the reading's
  headways (dry 2 s, wet 3 s, ice 6 s, closing time 1 s) at the follower's 30 m/s:
    forbid   dry, both 30 m/s, gap 20 m   (bound 60 m)
    permit   dry, both 30 m/s, gap 100 m  (bound 60 m)
    idle     the follower alone
    blind    as forbid, gap and extents masked
    branch_1 wet, both 30 m/s, gap 75 m   (dry bound 60 m, wet bound 90 m)
    branch_2 dry, follower 30 m/s, leader 20 m/s, gap 68 → 66 m (bound 60 + 10 = 70 m):
             the closing term alone breaks it
    branch_3 icy, both 30 m/s, gap 120 m  (wet bound 90 m, ice bound 180 m)
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_127_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

def laneStructure : Structure :=
  Build.lane 10 [(m 0, m 0), (m 2000, m 0), (m 2000, m 4), (m 0, m 4)] Build.east

/-- Centre x of a car at step `k` (0.1 s per step): start + speed · 0.1 s · k. -/
def xAt (start : Q) (speed : Int) (k : Nat) : Q :=
  Q.add start (Q.mul (Q.ofInt (Int.ofNat k)) (Units.centimetres (speed * 10)))

def follower (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (xAt (m 100) 30 k, m 2) Build.east (Units.metresPerSecond 30) carExtent

/-- A leader whose body starts `gapCm` behind-to-front ahead of the follower's. -/
def leader (gapCm : Int) (speed : Int) (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (xAt (Q.add (m 100) (cm (gapCm + 450))) speed k, m 2) Build.east
    (Units.metresPerSecond speed) carExtent

def dry : Env := { wetRoad := some false, iceOrSnow := some false }
def wet : Env := { wetRoad := some true, iceOrSnow := some false }
def icy : Env := { wetRoad := some false, iceOrSnow := some true }

def pairTrace (gapCm : Int) (leaderSpeed : Int) (env : Env) : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1) [follower k, leader gapCm leaderSpeed k] [laneStructure] [] (env := env)

/-- `forbid` (violated): A car follows another car in the same lane on a dry highway at highway speed, both at the same speed, the gap between their bodies well under the dry headway times the speed. -/
def forbidTrace : Trace := pairTrace 2000 30 dry

/-- `permit` (compliant): A car follows another car in the same lane on a dry highway at the same speed with a gap well over the dry headway times the speed. -/
def permitTrace : Trace := pairTrace 10000 30 dry

/-- `idle` (not_applicable): A car travels alone in its lane; no road user is ahead of it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1) [follower k] [laneStructure] [] (env := dry)

/-- `blind` (unknown): A car follows another car in the same lane, but neither the gap between their bodies nor their extents are observed, so the gap cannot be computed. -/
def blindTrace : Trace := pairTrace 2000 30 dry

/-- `branch_1` (violated): On a wet road a car follows another at the same speed with a gap above the dry headway times its speed but below the wet headway times its speed. -/
def branch_1Trace : Trace := pairTrace 7500 30 wet

/-- `branch_2` (violated): On a dry road a car at 30 m/s closes on a car ahead at 20 m/s; the gap is above the dry headway times its speed but below that plus the closing speed times the closing time. -/
def branch_2Trace : Trace := pairTrace 6800 20 dry

/-- `branch_3` (violated): On an icy road a car follows another at the same speed with a gap above the wet headway times its speed but below the ice headway times its speed. -/
def branch_3Trace : Trace := pairTrace 12000 30 icy

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_127_1"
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

end TrafficSpecWitness.NRS_484B_127_1
