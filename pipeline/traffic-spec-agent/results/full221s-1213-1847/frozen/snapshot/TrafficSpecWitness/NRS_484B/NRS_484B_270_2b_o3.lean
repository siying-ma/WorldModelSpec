/-
  Witnesses for NRS_484B_270_2b_o3.

  Geometry (the witness's own figures; none appears in the rule). +x east, +y north, one
  observation per second from t = 0.
  - Two-lane road: lane 10 eastbound, y ∈ [0, 4] m, ordinal 1 of 1 in its direction; lane 20
    westbound, y ∈ [4, 8] m, ordinal 1 of 1 in its direction. Both run x ∈ [-50, 150] m.
  - s (track 1): a motor vehicle heading east, 5 m × 2 m (half extents 2.5 m, 1 m).
  - b (track 2): a rider heading east at 5 m/s along y = 1.5 m, 2 m × 0.6 m (half 1 m, 0.3 m).
  With the reading's headway (2 s) the gap s must leave behind it re-entering is 5 × 2 = 10 m.

  forbid: s at 8 m/s from x = -6 along y = 6 (lane 20); at t = 1 s it is abreast of b
    (longitudinal overlap 0.5 m, passes alongside); at t = 2 s it swings to y = 4.5, its footprint
    entering lane 10 while b (x = 10) still lies abreast of it (overlap 2 m): violated.
  permit: s at 10 m/s from x = -5 along y = 6; abreast of b at t = 1 s; it re-enters lane 10
    (y = 4.5) only at t = 5 s, b wholly behind it with a surface gap ≈ 16.6 m (≥ 10 m): compliant.
    (The plan's narrative names a gap of 8 m; against the reading's 2 s headway at 5 m/s that is
    short of the 10 m bound, so the witness keeps the bound by a clear margin with ≈ 16.6 m.)
  idle: s follows b in lane 10 at b's speed, 15 m behind, never abreast: not applicable.
  blind: forbid with kin.speed masked: the passing and b's motion are undecided: unknown.
  branch_1: one wide lane 10 (y ∈ [0, 6], ordinal 1 of 1); b at y = 1; s at 10 m/s passes within
    the lane along y = 4, then at t = 3 s moves to y = 2, into b's path ahead (lateral offset 1 m
    ≤ 1.3 m) with b wholly behind it but only 6.5 m back (< 10 m): violated through the
    path-ahead limb, no lane entered.
  branch_2 / branch_3: forbid with an electric bicycle / an electric scooter as b: violated.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_2b_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_2b_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1 (b, the overtaken rider, is track 2)

def carExtent : Q × Q × Q := (cm 250, cm 100, cm 75)
def riderExtent : Q × Q × Q := (cm 100, cm 30, cm 50)

/-- The eastbound lane, the only lane of its direction. -/
def laneEast (top : Int) : Structure :=
  Build.lane 10 [(m (-50), m 0), (m 150, m 0), (m 150, m top), (m (-50), m top)] Build.east
    none none (some 1) (some 1)

/-- The westbound lane, the only lane of its direction. -/
def laneWest : Structure :=
  Build.lane 20 [(m (-50), m 4), (m 150, m 4), (m 150, m 8), (m (-50), m 8)] Build.west
    none none (some 1) (some 1)

def car (xcm ycm : Int) (v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm xcm, cm ycm) Build.east (Units.metresPerSecond v) carExtent

def rider (cls : RoadUserClass) (xcm ycm : Int) : RoadUser :=
  Build.user 2 [cls] (cm xcm, cm ycm) Build.east (Units.metresPerSecond 5) riderExtent

/-- The forbid pass, with the rider's class as a parameter. -/
def forbidWith (cls : RoadUserClass) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let sx : Int := -600 + 800 * k
    let sy : Int := if k < 2 then 600 else 450
    Build.scene t (some 1)
      [ car sx sy 8, rider cls (500 * k) 150 ]
      [ laneEast 4, laneWest ]
      [ ]

/-- `forbid` (violated): On a road with one lane per direction, s, a car, passes b, a bicycle riding at 5 m/s, through the opposing lane, then enters b's lane while its rear still overlaps b along its heading. -/
def forbidTrace : Trace := forbidWith .bicycle

/-- `permit` (compliant): The same pass; s enters b's lane only when b lies wholly behind it with a surface gap of 8 m. -/
def permitTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    let sx : Int := -500 + 1000 * k
    let sy : Int := if k < 5 then 600 else 450
    Build.scene t (some 1)
      [ car sx sy 10, rider .bicycle (500 * k) 150 ]
      [ laneEast 4, laneWest ]
      [ ]

/-- `idle` (not_applicable): s follows b in the lane and never passes alongside it. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (-1500 + 500 * k) 150 5, rider .bicycle (500 * k) 150 ]
      [ laneEast 4, laneWest ]
      [ ]

/-- `blind` (unknown): As forbid, but the speeds of s and b are not observed, so neither the passing nor the gap bound is decided. -/
def blindTrace : Trace := forbidWith .bicycle

/-- `branch_1` (violated): s passes b within one wide lane, then moves into b's path ahead with b
    wholly behind it but too close; no lane is entered. -/
def branch1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    let sx : Int := -500 + 1000 * k
    let sy : Int := if k < 3 then 400 else 200
    Build.scene t (some 1)
      [ car sx sy 10, rider .bicycle (500 * k) 100 ]
      [ laneEast 6 ]
      [ ]

/-- `branch_2` (violated): the forbid pass with an electric bicycle as b. -/
def branch2Trace : Trace := forbidWith .electricBicycle

/-- `branch_3` (violated): the forbid pass with an electric scooter as b. -/
def branch3Trace : Trace := forbidWith .electricScooter

def witness (name : String) (τ : Trace) (expected : Verdict) (lastMs : Nat)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_270_2b_o3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastMs)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 2000
  , witness "permit" permitTrace .compliant 5000
  , witness "idle" idleTrace .notApplicable 2000
  , witness "blind" blindTrace (.unknown []) 2000 ["kin.speed"]
  , witness "branch_1" branch1Trace .violated 3000
  , witness "branch_2" branch2Trace .violated 2000
  , witness "branch_3" branch3Trace .violated 2000 ]

end TrafficSpecWitness.NRS_484B_270_2b_o3
