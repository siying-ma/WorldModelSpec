/-
  Witnesses for NRS_484B_270_2b_o3.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - Two-lane road along x. Lane 10 eastbound, y ∈ [-3.5, 0] (in `branch_1` a wide lane,
    y ∈ [-6, 0]); lane 11 westbound, y ∈ [0, 3.5]; each the only lane in its direction (count 1).
  - s (track 1): a car, half-extent 2.25 × 0.9 m, heading east at 15 m/s (7.5 m per 0.5 s step).
  - b (track 2): a cyclist, half-extent 0.9 × 0.3 m, heading east at 6 m/s (3 m per step), at
    y = -2.5 (y = -5 in `branch_1`).
  - Instants every 0.5 s from t = 0. The car closes 4.5 m per step; the gap between the bodies
    along x is (x_s - x_b) - 3.15 m once the car is ahead.
  - Reading: the re-entry headway 2 s times the cyclist's 6 m/s is 12 m: a gap of 5 m (forbid) or
    4 m (branch_1) breaks it, 20 m (permit) keeps it.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_2b_o3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_2b_o3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def step : Q := Units.milliseconds 500

def carHalf : Q × Q × Q := (cm 225, cm 90, cm 75)
def bikeHalf : Q × Q × Q := (cm 90, cm 30, cm 80)

/-- The two lanes, the eastbound one reaching `yRight` (cm) on its right. -/
def lanes (yRight : Int) : List Structure :=
  [ Build.lane 10 [(m (-100), cm yRight), (m 300, cm yRight), (m 300, m 0), (m (-100), m 0)]
      Build.east (ordinal := some 1) (count := some 1)
  , Build.lane 11 [(m (-100), m 0), (m 300, m 0), (m 300, cm 350), (m (-100), cm 350)]
      Build.west (ordinal := some 1) (count := some 1) ]

/-- The car at step k: x = x0 + 7.5 k m, at lateral y (cm). -/
def car (x0 : Int) (k : Nat) (y : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm (x0 + 750 * (k : Int)), cm y) Build.east
    (Units.metresPerSecond 15) carHalf

/-- The cyclist at step k: x = 3 k m, at lateral y (cm). -/
def bike (k : Nat) (y : Int) : RoadUser :=
  Build.user 2 [.bicycle] (cm (300 * (k : Int)), cm y) Build.east
    (Units.metresPerSecond 6) bikeHalf

/-- `forbid` (violated): One lane in each direction; s, a car at 15 m/s, crosses into the opposing lane to overtake a cyclist riding at 6 m/s, draws wholly ahead and returns into the cyclist's lane when the gap between them is 5 m, below the cyclist's speed times the re-entry headway.
    Car x0 = -18.85 m: in lane 10 at k = 0, 1; in lane 11 for k = 2 … 5 (wholly behind at k = 3,
    overlapping at k = 4, wholly ahead at k = 5 with a 0.5 m gap: the pass); back in lane 10 at
    k = 6 with a 5 m gap. -/
def forbidTrace : Trace :=
  Build.trace 9 0 step fun k t =>
    Build.scene t (some 1)
      [ car (-1885) k (if k < 2 then -175 else if k ≤ 5 then 175 else -175)
      , bike k (-250) ]
      (lanes (-350))
      [ ]

/-- `permit` (compliant): Same overtaking; s returns into the cyclist's lane only when the gap is 20 m.
    Car x0 = -21.85 m: in lane 11 for k = 2 … 9 (wholly behind at k = 4, pass at k = 6 with a 2 m
    gap); back in lane 10 at k = 10 with a 20 m gap. -/
def permitTrace : Trace :=
  Build.trace 12 0 step fun k t =>
    Build.scene t (some 1)
      [ car (-2185) k (if k < 2 then -175 else if k ≤ 9 then 175 else -175)
      , bike k (-250) ]
      (lanes (-350))
      [ ]

/-- `idle` (not_applicable): s drives on the road and overtakes no bicycle, electric bicycle or electric scooter.
    s follows another car (track 2) 20 m ahead at the same speed in lane 10. -/
def idleTrace : Trace :=
  Build.trace 4 0 step fun k t =>
    Build.scene t (some 1)
      [ car (-2000) k (-175)
      , Build.user 2 [.motorVehicle] (cm (750 * (k : Int)), cm (-175)) Build.east
          (Units.metresPerSecond 15) carHalf ]
      (lanes (-350))
      [ ]

/-- `blind` (unknown): As in forbid, but the gap between the bodies is not observed, nor are the bodies' extents or their longitudinal overlap, so the gap cannot be computed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (violated): s overtakes the cyclist within the cyclist's own wide lane, never leaving it, and cuts in front of the cyclist, into its path ahead, at a gap of 4 m.
    Wide lane 10 (y ∈ [-6, 0]); cyclist at y = -5; car x0 = -15.35 m at y = -2 (wholly behind at
    k = 2, overlapping at k = 3, 4), then at k = 5 wholly ahead at y = -5 with a 4 m gap. -/
def branch_1Trace : Trace :=
  Build.trace 8 0 step fun k t =>
    Build.scene t (some 1)
      [ car (-1535) k (if k < 5 then -200 else -500)
      , bike k (-500) ]
      (lanes (-600))
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_270_2b_o3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 4000))
  , witness "permit" permitTrace .compliant (window := some (0, 5500))
  , witness "idle" idleTrace .notApplicable (window := some (0, 1500))
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent", "rel.longitudinal_overlap"]
      (window := some (0, 4000))
  , witness "branch_1" branch_1Trace .violated (window := some (0, 3500)) ]

end TrafficSpecWitness.NRS_484B_270_2b_o3
