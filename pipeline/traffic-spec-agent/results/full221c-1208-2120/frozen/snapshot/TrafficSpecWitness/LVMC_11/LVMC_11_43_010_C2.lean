/-
  Witnesses for LVMC_11_43_010_C2.

  Geometry (the witness's own figures; none appears in the rule):
  - roundabout region 10: the rectangle x ∈ [0, 40], y ∈ [0, 20];
  - lane 11 (l1): x ∈ [0, 40], y ∈ [10, 14], direction east, ordinal 1 of 2 (leftmost), right
    neighbour 12; lane 12 (l2): x ∈ [0, 40], y ∈ [6, 10], direction east, ordinal 2 of 2
    (rightmost), left neighbour 11.
  - s (track 1), a motor vehicle, half-extents 2 × 1 × 1 m, heading east at x = −5 + 2k (k = 0 … 26),
    one scene every 50 ms (the run's step bound). Its footprint first overlaps the roundabout at
    k = 2 (x = −1) and last at k = 23 (x = 41); it leaves at k = 24 (x = 43).
    It runs at y = 12 (only l1) or y = 8 (only l2).
  - yaw rate −100 deg/s throughout (a right turn: about −110 deg from entry to exit, far beyond
    −45 deg) or 0 deg/s (straight through: 0 deg).
  - int.exit for s at the roundabout is declared true at k = 2 … 5 (just after the entry) and
    undeclared elsewhere; false at every scene in branch_1; true only at k = 0, 1 (before the entry)
    and false after in branch_2.
  Occupancy is derived from the polygons. Where the yaw rate is not zero, the heading alternates
  between east and a unit vector 5.7° right of it (a rational stand-in for the turn), so that the
  heading at consecutive scenes is never parallel; the footprint then spans at most ±1.19 m across
  and ±2.09 m along, which keeps it inside its single lane and leaves entry at k = 2 and exit at k = 24.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_43_010_C2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_43_010_C2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def roundabout : Structure := Build.rect 10 .roundabout (m 0) (m 0) (m 40) (m 20)

def lane1 : Structure :=
  Build.lane 11 [(m 0, m 10), (m 40, m 10), (m 40, m 14), (m 0, m 14)] Build.east
    (left := none) (right := some 12) (ordinal := some 1) (count := some 2)

def lane2 : Structure :=
  Build.lane 12 [(m 0, m 6), (m 40, m 6), (m 40, m 10), (m 0, m 10)] Build.east
    (left := some 11) (right := none) (ordinal := some 2) (count := some 2)

/-- A unit heading about 5.7° right of east (the 40-399-401 triple), so that a turning body's
    heading is not parallel at consecutive scenes. -/
def yawed : Vec := (Units.ratio 399 401, Units.ratio (-40) 401)

/-- The scene generator: s at lateral position `y`, yaw rate `yaw`, int.exit declared `intends`. -/
def episode (y : Q) (yaw : Q) (intends : Nat → Option Bool) : Trace :=
  Build.trace 27 0 (Units.milliseconds 50) fun k t =>
    let h : Vec := if yaw != Q.zero && k % 2 == 1 then yawed else Build.east
    let s := Build.withKin
      (Build.user 1 [.motorVehicle] (m (-5 + 2 * (k : Int)), y) h (Units.metresPerSecond 40)
        (m 2, m 1, m 1))
      (fun kin => { kin with yawRate := some yaw })
    Build.scene t (some 1)
      [ s ]
      [ roundabout, lane1, lane2 ]
      [ ]
      (intents := match intends k with
        | some b => [{ vehicle := 1, target := 10, values := [("int.exit", b)] }]
        | none => [])

/-- int.exit declared true for s at r on its first scenes on r (k = 2 … 5), undeclared elsewhere. -/
def onEntry (k : Nat) : Option Bool := if 2 ≤ k && k ≤ 5 then some true else none

/-- `forbid` (violated): s enters two-lane roundabout r, the source declaring int.exit for s at r; while on r it occupies lane l1 of ordinal 1 of 2; it leaves r with a net right heading change beyond the turn threshold. -/
def forbidTrace : Trace := episode (m 12) (Units.degrees (-100)) onEntry

/-- `permit` (compliant): Same, but s occupies only lane l2 of ordinal 2 of 2 while on r before leaving it with a net right heading change beyond the turn threshold. -/
def permitTrace : Trace := episode (m 8) (Units.degrees (-100)) onEntry

/-- `idle` (not_applicable): s enters r and leaves it with a net heading change near zero (straight through): no right turn. -/
def idleTrace : Trace := episode (m 12) (Units.degrees 0) onEntry

/-- `blind` (unknown): s enters r in lane l1 and leaves it; its yaw rate is missing since the entry, so the heading change and hence the turn cannot be decided. -/
def blindTrace : Trace := episode (m 12) (Units.degrees (-100)) onEntry

/-- `branch_1` (not_applicable): as `forbid`, but the source declares at every scene that s does not intend to exit r. -/
def branch1Trace : Trace := episode (m 12) (Units.degrees (-100)) (fun _ => some false)

/-- `branch_2` (not_applicable): as `forbid`, but int.exit is declared true only before s enters r
    (k = 0, 1) and false from the entry on: no declaration within the visit that ends at the exit. -/
def branch2Trace : Trace := episode (m 12) (Units.degrees (-100)) (fun k => some (k < 2))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_43_010_C2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 1300)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_43_010_C2
