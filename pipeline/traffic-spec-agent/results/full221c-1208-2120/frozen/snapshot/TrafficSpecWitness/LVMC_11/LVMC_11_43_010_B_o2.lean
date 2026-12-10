/-
  Witnesses for LVMC_11_43_010_B_o2.

  Geometry (the witness's own figures): an approach lane `10` (x from −30 to 0, y from −2 to 2)
  leads east into a roundabout region `20` (x from 0 to 40, y from −20 to 20); a crosswalk `30`
  lies inside it (x from 8 to 12, y from −10 to 10). Three observations one second apart. The
  subject s (track 1, a motor vehicle, half-length 2.5 m) drives east at 5 m/s on y = 0, its
  reference point at x = −10, −5, 0: its footprint first overlaps the roundabout at the third
  observation (front at x = 2.5), the observation of entry.

  At the entry, under constant velocities:
  - forbid: pedestrian t (track 2) at (10, 5) walking south at 2.5 m/s: closest approach after 2 s
    at centre distance 0 (gap 5 s, clearance 2.5 m: well inside both).
  - branch_1: vehicle t at (20, 15) driving east at 10 m/s, faster than s: receding, no approach.
  - branch_2: vehicle t at (20, 10) driving west at 5 m/s: closest after 2 s at 10 m, above the
    clearance.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_43_010_B_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_43_010_B_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, cm 100, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

def structures : List Structure :=
  [ Build.rect 10 .lane (m (-30)) (m (-2)) (m 0) (m 2)
  , Build.rect 20 .roundabout (m 0) (m (-20)) (m 40) (m 20)
  , Build.rect 30 .crosswalk (m 8) (m (-10)) (m 12) (m 10) ]

/-- The subject entering: x = −10, −5, 0 at k = 0, 1, 2, east at 5 m/s. -/
def subjectEntering (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (5 * (Int.ofNat k) - 10), m 0) Build.east (Units.metresPerSecond 5) carExtent

/-- `forbid` (violated): s enters roundabout r while t, a pedestrian of the traffic on a crosswalk inside r, is on a course with s so that their centres come closest well within the critical gap at a centre distance below the conflict clearance. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectEntering k
      , Build.user 2 [.pedestrian] (m 10, Q.add (m 5) (Q.mul (cm 250) (Q.ofInt (2 - Int.ofNat k))))
          Build.south (cm 250) pedExtent ]
      structures
      [ ]

/-- `permit` (compliant): s enters roundabout r with no other road user in the scene: the gap is open and the duty is met by the subject alone. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectEntering k ]
      structures
      [ ]

/-- `idle` (not_applicable): s waits on its approach lane short of r: its footprint does not overlap r at the observation or at the one before. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-10), m 0) Build.east Q.zero carExtent ]
      structures
      [ ]

/-- `blind` (unknown): t is on a conflicting course; the occupancy of s on r is not observed, so whether s enters cannot be decided. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s enters r while t, a vehicle of the traffic approaching the next entry, is moving away from s: their centres do not approach within the critical gap. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectEntering k
      , Build.user 2 [.motorVehicle] (m (10 * (Int.ofNat k)), m 15) Build.east (Units.metresPerSecond 10) carExtent ]
      structures
      [ ]

/-- `branch_2` (compliant): s enters r while t, a vehicle of the traffic circulating towards it,
    approaches within the critical gap but passes at a centre distance well above the clearance. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subjectEntering k
      , Build.user 2 [.motorVehicle] (m (30 - 5 * (Int.ofNat k)), m 10) Build.west (Units.metresPerSecond 5) carExtent ]
      structures
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_43_010_B_o2"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant ]

end TrafficSpecWitness.LVMC_11_43_010_B_o2
