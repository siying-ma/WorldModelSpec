/-
  Witnesses for LVMC_11_43_010_C1.

  Geometry (the witness's own figures): roundabout r (region 10) is the rectangle x ∈ [0, 40],
  y ∈ [0, 20]; its circulatory roadway carries two lanes, direction east: l1 (region 11, ordinal 1
  of 2, the leftmost, y ∈ [10, 20]) and l2 (region 12, ordinal 2 of 2, y ∈ [0, 10]). The subject,
  track 1, a motor vehicle of half-extent 2 m × 1 m, is sampled every 50 ms (24 scenes): outside r at
  k = 0 (x = −10), on r for k = 1 … 21 (x = 4 + 1.5 (k − 1)) along the centre of its lane, and past
  r's east side at k ≥ 22 (x = 46, 48): it enters r at k = 1 and leaves it at k = 22.
  Turning traces: the heading turns from east to north while on r, yaw rate 90 deg/s for the 20
  intervals k = 2 … 21, a net left change of 90 deg at the exit (threshold 45 deg). Straight traces:
  heading east, yaw rate 0 throughout. The source declares int.exit of track 1 at r in every scene.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_43_010_C1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_43_010_C1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def rId : RegionId := 10
def l1Id : RegionId := 11
def l2Id : RegionId := 12

def structures : List Structure :=
  [ Build.rect rId .roundabout (m 0) (m 0) (m 40) (m 20)
  , Build.lane l1Id [(m 0, m 10), (m 40, m 10), (m 40, m 20), (m 0, m 20)] Build.east
      (left := none) (right := some l2Id) (ordinal := some 1) (count := some 2)
  , Build.lane l2Id [(m 0, m 0), (m 40, m 0), (m 40, m 10), (m 0, m 10)] Build.east
      (left := some l1Id) (right := none) (ordinal := some 2) (count := some 2) ]

/-- The subject's x at scene k. -/
def xAt (k : Nat) : Q :=
  if k == 0 then m (-10)
  else if k ≤ 21 then Q.add (m 4) (Q.mul (cm 150) (Q.ofInt (Int.ofNat (k - 1))))
  else if k == 22 then m 46 else m 48

/-- Turning heading at scene k: east up to k = 1, then (20 − j, j) for j = k − 1, north from k = 21. -/
def turnHeading (k : Nat) : Vec :=
  if k ≤ 1 then Build.east
  else if k ≤ 21 then (Q.ofInt (20 - Int.ofNat (k - 1)), Q.ofInt (Int.ofNat (k - 1)))
  else Build.north

def turnYaw (k : Nat) : Q :=
  if 2 ≤ k && k ≤ 21 then Units.degrees 90 else Q.zero

def exitIntent (v : Bool) : DeclaredIntent :=
  { vehicle := 1, target := rId, values := [("int.exit", v)] }

/-- A trace of the subject in the lane centred at `y`, turning or straight; the source declares
    int.exit true at the scenes `declared` selects (every scene by default) and false at the others. -/
def mkTrace (y : Q) (turning : Bool) (declared : Nat → Bool := fun _ => true) : Trace :=
  Build.trace 24 0 (Units.milliseconds 50) fun k t =>
    let h := if turning then turnHeading k else Build.east
    let w := if turning then turnYaw k else Q.zero
    let u := Build.withKin (Build.user 1 [.motorVehicle] (xAt k, y) h (Units.metresPerSecond 30) (m 2, m 1, m 1))
      fun kin => { kin with yawRate := some w }
    Build.scene t (some 1) [u] structures [] (intents := [exitIntent (declared k)])

/-- `forbid` (violated): s enters two-lane roundabout r, the source declaring int.exit for s at r; while on r it occupies lane l2 of ordinal 2 of 2; it leaves r with a net left heading change beyond the turn threshold. -/
def forbidTrace : Trace := mkTrace (m 4) true

/-- `permit` (compliant): Same, but s occupies only lane l1 of ordinal 1 while on r before leaving it with a net left heading change beyond the turn threshold. -/
def permitTrace : Trace := mkTrace (m 15) true

/-- `idle` (not_applicable): s enters r and leaves it with a net heading change near zero (straight through): no left turn or U-turn. -/
def idleTrace : Trace := mkTrace (m 4) false

/-- `blind` (unknown): s enters r in lane l2 and leaves it; its yaw rate is missing since the entry, so the heading change and hence the turn cannot be decided. -/
def blindTrace : Trace := mkTrace (m 4) true

/-- `branch_1` (violated): as `forbid`, but int.exit is declared only at k = 5 … 10, while s is on r,
    and not at the exit: the intention held within the stretch from the entry engages the rule. -/
def branch1Trace : Trace := mkTrace (m 4) true (fun k => 5 ≤ k && k ≤ 10)

/-- `branch_2` (not_applicable): as `forbid`, but int.exit is declared only at k = 0, before s
    entered r: no intention is declared from the latest entry up to the exit. -/
def branch2Trace : Trace := mkTrace (m 4) true (fun k => k == 0)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_43_010_C1"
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
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_43_010_C1
