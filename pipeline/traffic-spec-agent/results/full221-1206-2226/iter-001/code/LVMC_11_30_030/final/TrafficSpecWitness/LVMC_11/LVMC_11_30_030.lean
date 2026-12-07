/-
  Witnesses for LVMC_11_30_030.

  Geometry (every figure is the witness's own): an eastbound roadway, x from -20 m to 60 m,
  y from 0 m to 7 m, two lanes (y 0–3.5 m and 3.5–7 m). A marked crosswalk c across it at
  x 20–24 m, y -3–10 m (it reaches onto the sidewalks either side).
  Vehicle w (track 2) stands at (17, 1.75) heading east, half-length 2.5 m: its front at 19.5 m,
  0.5 m short of c (well within the 5 m stop-point tolerance), speed 0.
  Pedestrian p (track 3) walks north on c at x = 22 m, 1 m/s, from y = -2.5 m.
  Subject s (track 1), half-length 2.5 m, heading east; four observations 1 s apart.
  forbid: s in the left lane (y 5.25) at x = 0, 10, 20, 30 at 10 m/s: wholly behind w at 0 s
  (front 2.5 < w's rear 14.5), alongside at 1 s and 2 s, wholly ahead at 3 s (rear 27.5 > 19.5).
  permit: s in w's lane (y 1.75) at x = 0, 6, 10, 10, halting 2 m behind w's rear.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_030
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_030

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

def roadway : Structure := Build.rect 10 .roadway (m (-20)) (m 0) (m 60) (m 7)
def crosswalk : Structure := { Build.rect 20 .crosswalk (m 20) (m (-3)) (m 24) (m 10) with marked := some true }

def structures : List Structure := [roadway, crosswalk]

/-- Vehicle w, at rest just short of the crosswalk. -/
def stoppedW : RoadUser :=
  Build.user 2 [.motorVehicle] (m 17, cm 175) Build.east (Units.metresPerSecond 0) carExtent

/-- Pedestrian p, walking north on the crosswalk. -/
def pedP (k : Nat) : RoadUser :=
  Build.user 3 [.pedestrian] (m 22, Q.add (cm (-250)) (m k)) Build.north
    (Units.metresPerSecond 1) pedExtent

/-- s in the left lane, passing at 10 m/s. -/
def passingS (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (10 * k), cm 525) Build.east (Units.metresPerSecond 10) carExtent

def permitX : Nat → Int
  | 0 => 0
  | 1 => 6
  | _ => 10

def permitSpeed : Nat → Int
  | 0 => 7
  | 1 => 5
  | _ => 0

/-- s in w's lane, coming up behind and halting. -/
def followingS (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (permitX k), cm 175) Build.east
    (Units.metresPerSecond (permitSpeed k)) carExtent

/-- `forbid` (violated): Vehicle w is at rest with its front just short of marked crosswalk c; pedestrian p walks on c. Vehicle s, in the adjacent lane with aligned heading, is wholly behind w at an earlier observation, keeps moving, and draws wholly ahead of w while w is still at rest and p still on c. -/
def forbidTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [passingS k, stoppedW, pedP k] structures []

/-- `permit` (compliant): As forbid, but s comes up behind w in the same lane and halts behind it; it never draws ahead of w while p is on c. -/
def permitTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [followingS k, stoppedW, pedP k] structures []

/-- `idle` (not_applicable): Vehicle s drives along a roadway with a crosswalk; no other vehicle and no pedestrian is in the scene. The rule is decided for s alone. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [passingS k] structures []

/-- `blind` (unknown): As forbid, but neither the bearing of s from w, nor the overlap of their bodies, nor the positions from which Core would compute them are observed: whether s drew ahead of w cannot be decided. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As forbid, but no pedestrian occupies c: w is at rest at the crosswalk for no crossing that the scene shows. -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [passingS k, stoppedW] structures []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_030"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 3000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.position", "rel.longitudinal_overlap"]
  , witness "branch_1" branch_1Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_030
