/-
  Witnesses for LVMC_11_16_060.

  Geometry (the witness's own figures, nowhere in the rule): a city street, highway region 10,
  x 0..300 m, y -2..10 m; two eastbound lanes on it, lane 11 (y 0..4, s's lane) and lane 12
  (y 4..8). s (track 1, a motor vehicle, half-extent 2 × 1 × 1 m) drives east along y = 2 from
  x = 20 m, its position advancing with its speed; three observations one second apart.
  Speeds: fast 20 m/s (≈ 44.7 mph), mid 15 m/s (≈ 33.6 mph), slow 8 m/s (≈ 17.9 mph); the literal
  is 25 mph ≈ 11.18 m/s. Signs: 101 on lane 11, 102 on lane 12; beacon 201 on lane 11.
  branch_2's lot is a parking space (region 20) at y -40..-20, off the highway.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_16_060
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_16_060

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def fast : Q := Units.metresPerSecond 20
def mid : Q := Units.metresPerSecond 15
def slow : Q := Units.metresPerSecond 8

/-- s at observation `k`, driving east at `v` along y = `y`. -/
def egoAt (v : Q) (k : Nat) (y : Q := m 2) : RoadUser :=
  Build.user 1 [.motorVehicle] (Q.add (m 20) (Q.mul v (Q.ofInt (Int.ofNat k))), y) Build.east v
    (m 2, m 1, m 1)

def street : List Structure :=
  [ Build.rect 10 .highway (m 0) (m (-2)) (m 300) (m 10)
  , Build.lane 11 [(m 0, m 0), (m 300, m 0), (m 300, m 4), (m 0, m 4)] Build.east
  , Build.lane 12 [(m 0, m 4), (m 300, m 4), (m 300, m 8), (m 0, m 8)] Build.east ]

def streetTrace (v : Q) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [egoAt v k] street devices

/-- `forbid` (violated): s drives on a city street no speed limit sign governs, well above the literal limit. -/
def forbidTrace : Trace := streetTrace fast []

/-- `permit` (compliant): The same street, s below the limit. -/
def permitTrace : Trace := streetTrace slow []

/-- `idle` (not_applicable): A maximum speed limit sign stating a higher limit governs s's lane. -/
def idleTrace : Trace :=
  streetTrace mid [Build.speedLimit 101 [11] (Units.mph 45) .maximum]

/-- `blind` (unknown): A speed limit sign stating a higher limit stands by the street but what it governs is unobserved; s is above twenty-five miles per hour. -/
def blindTrace : Trace :=
  streetTrace fast
    [{ Build.speedLimit 101 [] (Units.mph 45) .maximum with governsObserved := false }]

/-- `branch_1` (violated): A maximum sign stating exactly the literal limit governs s's lane; s is above it. -/
def branch_1Trace : Trace :=
  streetTrace fast [Build.speedLimit 101 [11] (Units.mph 25) .maximum]

/-- `branch_2` (not_applicable): s drives in a private lot that lies on no highway. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [egoAt fast k (m (-30))]
      (Build.rect 20 .parkingSpace (m 0) (m (-40)) (m 300) (m (-20)) :: street) []

/-- `branch_3` (violated): a 45 mph maximum sign with a beacon governs s's lane but the beacon is
    dark; a 35 mph sign governs only the other lane; s is above 25 mph. -/
def branch_3Trace : Trace :=
  streetTrace fast
    [ Build.speedLimit 101 [11] (Units.mph 45) .maximum
    , Build.speedLimit 102 [12] (Units.mph 35) .maximum
    , { Build.device 201 .speedLimitBeacon [11] with flashing := some false } ]

/-- `branch_4` (not_applicable): the same signs, the beacon on s's lane flashing; s between the
    literal and the posted limit. -/
def branch_4Trace : Trace :=
  streetTrace mid
    [ Build.speedLimit 101 [11] (Units.mph 45) .maximum
    , Build.speedLimit 102 [12] (Units.mph 35) .maximum
    , { Build.device 201 .speedLimitBeacon [11] with flashing := some true } ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_16_060"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_16_060
