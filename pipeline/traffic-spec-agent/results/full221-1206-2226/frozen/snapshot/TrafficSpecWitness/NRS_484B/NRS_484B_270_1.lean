/-
  Witnesses for NRS_484B_270_1.

  Geometry: an open carriageway along +x (no structures are needed: the rule reads only the two
  bodies' kinematics). s (track 1) is a car of half-extent 2.25 × 0.9 m driving east at 12 m/s on
  y = 0, at x = 12·k over three instants 1 s apart. The cyclist (track 2, a bicycle, half-extent
  0.9 × 0.3 m) rides east at 5 m/s ahead of it, at x = 15 + 5·k: the gap closes at 7 m/s, so the
  time of closest approach is 15/7, 8/7 and 1/7 s at the three instants, inside the 3 s horizon.
  - forbid: the cyclist at y = 1 m (closest centre distance 1 m, below the 2.5 m clearance); the
    cyclist brakes at 3 m/s² (beyond 1.5), s keeps its speed (acceleration 0).
  - permit: the cyclist at y = 5 m (closest distance 5 m, above the clearance); neither brakes.
  - idle: track 2 is another car ahead, no cycle in the scene.
  - blind: as forbid, kin.accel_longitudinal masked.
  - branch_1: as forbid, s also brakes at 3 m/s².
  The `lawful` operator ranges over one small member rule, engaged for every road user and complied
  with by all (its obligation `tt`): the cyclist rides lawfully.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)
def bikeExtent : Q × Q × Q := (cm 90, cm 30, cm 90)

def withAccel (u : RoadUser) (a : Q) : RoadUser :=
  Build.withKin u fun k => { k with accelLongitudinal := some a }

/-- s at instant k with longitudinal acceleration `a`. -/
def car (k : Nat) (a : Q) : RoadUser :=
  withAccel (Build.user 1 [.motorVehicle] (m (12 * k), m 0) Build.east (Units.metresPerSecond 12) carExtent) a

/-- The cyclist at instant k, lateral offset `y`, acceleration `a`. -/
def cyclist (k : Nat) (y : Q) (a : Q) : RoadUser :=
  withAccel (Build.user 2 [.bicycle] (m (15 + 5 * k), y) Build.east (Units.metresPerSecond 5) bikeExtent) a

def brake : Q := Units.metresPerSecondSq (-3)
def none0 : Q := Units.metresPerSecondSq 0

/-- `forbid` (violated): s, a car at 12 m/s, steers toward a cyclist riding lawfully at the right edge of the lane, so that their closest approach within the conflict horizon falls below the conflict clearance; the cyclist brakes at 3 m/s^2 while s keeps its speed. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k none0, cyclist k (m 1) brake ]
      [ ]
      [ ]

/-- `permit` (compliant): s passes the cyclist with a wide lateral spacing; their closest approach stays above the conflict clearance and neither brakes. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k none0, cyclist k (m 5) none0 ]
      [ ]
      [ ]

/-- `idle` (not_applicable): No bicycle, electric bicycle or electric scooter is in the scene while s drives. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k none0
      , withAccel (Build.user 2 [.motorVehicle] (m (30 + 12 * k), m 0) Build.east
          (Units.metresPerSecond 12) carExtent) none0 ]
      [ ]
      [ ]

/-- `blind` (unknown): As in forbid, but the longitudinal accelerations of the cyclist and of s are not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): As in forbid, but s brakes at 3 m/s^2 as the cyclist does: s shows an attempt to avoid the conflict. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k brake, cyclist k (m 1) brake ]
      [ ]
      [ ]

/-- The rule set `lawful .every` ranges over in these witnesses: one rule engaged for every road
    user and complied with by all. -/
def memberRule : Rule :=
  { id := "WITNESS_MEMBER_ANY_ROAD_USER"
    laws := []
    binders := [ { name := "x", cls := .tt } ]
    applicability := .tt
    obligation := .tt }

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_270_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberRule] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.accel_longitudinal"]
  , witness "branch_1" branch_1Trace .compliant ]

end TrafficSpecWitness.NRS_484B_270_1
