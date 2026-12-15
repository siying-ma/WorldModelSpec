/-
  Witnesses for LVMC_11_20_060_o3.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - roadway 10: x ∈ [-150, 150], y ∈ [0, 10] (east–west).
  - entrance 20: x ∈ [-3, 3], y ∈ [-8, 0], meeting the roadway at its south edge y = 0; a
    private driveway (kind driveway, private true), or in `branch_2` a public alley.
  - subject car 1 (half-length 2 m, half-width 1 m), heading north at 2 m/s out of the entrance:
    centre y = -3.5, -1.5, 0.5 m at t = 0, 1, 2 s. At t = 0 its footprint (y ∈ [-5.5, -1.5]) lies in
    the entrance only; at t = 1 (y ∈ [-3.5, 0.5]) it enters the roadway while still on the
    entrance; at t = 2 (y ∈ [-1.5, 2.5]) it overlaps both.
  - other car 2 (half-length 2.5 m, half-width 1 m) on the roadway at y = 5 heading west at
    10 m/s. With the reading's 5 s critical gap it is dangerous nearer than 50 m:
    `forbid` x = 30, 20, 10 m (body gap ≈ 18 m and ≈ 8 m at t = 1, 2: violated);
    `permit` x = 90, 80, 70 m (body gap ≈ 77 m and ≈ 67 m: compliant).
  - `idle`: the subject drives east along the roadway at y = 5; the entrance lies 50 m ahead of
    the trace's last position and is never occupied.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_20_060_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_20_060_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def asmDistrict : List (AsmId × Bool) := [("asm.in_business_or_residence_district", true)]

def roadway : Structure := Build.rect 10 .roadway (m (-150)) (m 0) (m 150) (m 10)

def driveway : Structure :=
  { Build.rect 20 .drivewayOrAlleyEntrance (m (-3)) (m (-8)) (m 3) (m 0) with
    entranceKind := some .driveway, privateWay := some true }

def publicAlley : Structure :=
  { Build.rect 20 .drivewayOrAlleyEntrance (m (-3)) (m (-8)) (m 3) (m 0) with
    entranceKind := some .alley, privateWay := some false }

/-- The subject emerging northward from the entrance at observation `k`. -/
def emerging (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 0, cm (-350 + 200 * (k : Int))) Build.north
    (Units.metresPerSecond 2) (m 2, m 1, m 1)

/-- The other car on the roadway, heading west at 10 m/s, from `x0` metres at observation 0. -/
def approaching (x0 : Int) (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (x0 - 10 * (k : Int)), m 5) Build.west
    (Units.metresPerSecond 10) (cm 250, m 1, m 1)

def entryTrace (entrance : Structure) (others : Nat → List RoadUser) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (emerging k :: others k) [roadway, entrance] []
      (assumptions := asmDistrict)

/-- `forbid` (violated): In a declared business district a car emerges from a driveway entrance onto the roadway while a car on that roadway approaches it and is nearer than its own speed times the critical gap. -/
def forbidTrace : Trace := entryTrace driveway fun k => [approaching 30 k]

/-- `permit` (compliant): Same entry; the only approaching car on the roadway is farther than its speed times the critical gap. -/
def permitTrace : Trace := entryTrace driveway fun k => [approaching 90 k]

/-- `idle` (not_applicable): The car travels along the roadway, never entering it from a driveway, alley or building entrance. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-20 + 10 * (k : Int)), m 5) Build.east
          (Units.metresPerSecond 10) (m 2, m 1, m 1) ]
      [ roadway
      , { Build.rect 20 .drivewayOrAlleyEntrance (m 50) (m (-8)) (m 56) (m 0) with
          entranceKind := some .driveway, privateWay := some true } ]
      []
      (assumptions := asmDistrict)

/-- `blind` (unknown): The car enters the roadway from the driveway while another car approaches nearby, but the approaching car's speed is unrecorded. -/
def blindTrace : Trace := entryTrace driveway fun k => [approaching 30 k]

/-- `branch_1` (compliant): The car enters the roadway from the driveway with no other road user in the scene: decided for the subject alone. -/
def branch_1Trace : Trace := entryTrace driveway fun _ => []

/-- `branch_2` (violated): the forbid entry, but from a public alley entrance (kind alley,
    private false): the kind limb of t1 alone selects the entrance. -/
def branch_2Trace : Trace := entryTrace publicAlley fun k => [approaching 30 k]

/-- `branch_3` (compliant), judged at t = 2: the roadway is two abutting roadway regions,
    10 (x ≥ 0) and 11 (x ≤ 0). The subject enters both from the driveway at t = 1, then turns
    east so that at t = 2 its footprint (x ∈ [0.5, 4.5], y ∈ [-0.5, 1.5]) overlaps region 10 and
    the entrance but no longer region 11. A car heading east at 10 m/s on region 11 only
    (centre x = -10 m at t = 2) closes on it within the critical gap: it is not on the roadway
    region the subject stays across, so the subject is compliant. -/
def roadwayEast : Structure := Build.rect 10 .roadway (m 0) (m 0) (m 150) (m 10)
def roadwayWest : Structure := Build.rect 11 .roadway (m (-150)) (m 0) (m 0) (m 10)

def turningEast (k : Nat) : RoadUser :=
  if k < 2 then emerging k
  else Build.user 1 [.motorVehicle] (cm 250, cm 50) Build.east
    (Units.metresPerSecond 2) (m 2, m 1, m 1)

def fromWest (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (m (-30 + 10 * (k : Int)), m 5) Build.east
    (Units.metresPerSecond 10) (cm 250, m 1, m 1)

def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [turningEast k, fromWest k] [roadwayEast, roadwayWest, driveway] []
      (assumptions := asmDistrict)

/-- `branch_4` (not_applicable), judged at t = 2: the subject enters the roadway from the
    driveway at t = 1 and at t = 2 has pulled back wholly onto the entrance (centre y = -3.5 m),
    while a car on the roadway approaches within the critical gap: it is no longer upon entering
    the roadway. -/
def backingOut (k : Nat) : RoadUser :=
  if k < 2 then emerging k
  else Build.user 1 [.motorVehicle] (m 0, cm (-350)) Build.north
    (Units.metresPerSecond 2) (m 2, m 1, m 1)

def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [backingOut k, approaching 30 k] [roadway, driveway] []
      (assumptions := asmDistrict)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := some (0, 2000)) : Scenario :=
  { name := name
    rule := "LVMC_11_20_060_o3"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant (window := some (2000, 2000))
  , witness "branch_4" branch_4Trace .notApplicable (window := some (2000, 2000)) ]

end TrafficSpecWitness.LVMC_11_20_060_o3
