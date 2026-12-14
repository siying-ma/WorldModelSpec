/-
  Witnesses for LVMC_11_43_010_B_o1.

  Geometry: the roundabout is region 100, the square x ∈ [0, 40] m, y ∈ [0, 40] m. Three
  instants one second apart (k = 0, 1, 2). Bodies are 4 m × 2 m (half extents 2, 1, 1 m), both
  motor vehicles. Occupancy is derived from the footprints.

  s (track 1) approaches from the south on x = 20 heading north at 5 m/s: centre y = −6 + 5k, so
  its footprint is outside the region at k = 0 (y ∈ [−8, −4]) and overlaps it at k = 1
  (y ∈ [−3, 1]): it enters at k = 1, the only applicable instant.

  v (track 2), circulating, at k = 1:
    forbid / blind: (30, 10) heading west at 5 m/s; relative position (10, 9), relative velocity
      (−5, −5): closest approach after 1.9 s (< 5 s) at 0.71 m (< 2.5 m).
    branch_1: (30, 10) heading east: relative velocity (5, −5), the centres separate.
    branch_2: (30, 30) heading west: closest after 3.9 s (< 5 s) at 13.4 m (> 2.5 m).
    branch_3: (40, 20) heading west, coming from (45, 20) outside the region: it enters at k = 1
      itself, so it is not already in the roundabout; its course is in conflict (closest after
      4.1 s at 0.71 m).
  idle: s stands at (20, −6), outside the region throughout.

  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_43_010_B_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_43_010_B_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

def i (k : Nat) : Int := Int.ofNat k

def body : Q × Q × Q := (m 2, m 1, m 1)
def speed : Q := Units.metresPerSecond 5

def roundabout : Structure := Build.rect 100 .roundabout (m 0) (m 0) (m 40) (m 40)

/-- s entering from the south: outside at k = 0, overlapping the region from k = 1. -/
def sEntering (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 20, m (-6 + 5 * i k)) Build.north speed body

/-- s standing on its approach, short of the region. -/
def sWaiting : RoadUser :=
  Build.user 1 [.motorVehicle] (m 20, m (-6)) Build.north Q.zero body

-- Binders ↦ tracks: s ↦ 1

/-- `forbid` (violated): s enters roundabout r; v, a vehicle already circulating in r, moves toward s's entry point so that their centres come closest well within the critical gap at a centre distance below the conflict clearance. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sEntering k
      , Build.user 2 [.motorVehicle] (m (35 - 5 * i k), m 10) Build.west speed body ]
      [ roundabout ]
      [ ]

/-- `permit` (compliant): s enters roundabout r with no other road user in the scene: no vehicle is already in the roundabout, the duty is met by the subject alone. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sEntering k ]
      [ roundabout ]
      [ ]

/-- `idle` (not_applicable): s waits on its approach lane short of r: its footprint does not overlap r at the observation or at the one before, so it does not enter. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sWaiting
      , Build.user 2 [.motorVehicle] (m (35 - 5 * i k), m 10) Build.west speed body ]
      [ roundabout ]
      [ ]

/-- `blind` (unknown): v circulates in r on a conflicting course; the occupancy of s on r at the observation is not observed, so whether s enters cannot be decided. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sEntering k
      , Build.user 2 [.motorVehicle] (m (35 - 5 * i k), m 10) Build.west speed body ]
      [ roundabout ]
      [ ]

/-- `branch_1` (compliant): s enters r while v, already in r, moves away from s's entry point: their centres do not approach within the critical gap. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sEntering k
      , Build.user 2 [.motorVehicle] (m (25 + 5 * i k), m 10) Build.east speed body ]
      [ roundabout ]
      [ ]

/-- `branch_2` (compliant): s enters r while v, already in r, approaches within the critical gap
    but its centre passes far wider than the conflict clearance. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sEntering k
      , Build.user 2 [.motorVehicle] (m (35 - 5 * i k), m 30) Build.west speed body ]
      [ roundabout ]
      [ ]

/-- `branch_3` (compliant): v is on a conflicting course but enters r at the same observation as
    s: it is not already in the roundabout, so s owes it no yield. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sEntering k
      , Build.user 2 [.motorVehicle] (m (45 - 5 * i k), m 20) Build.west speed body ]
      [ roundabout ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_43_010_B_o1"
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
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant ]

end TrafficSpecWitness.LVMC_11_43_010_B_o1
