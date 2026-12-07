/-
  Witnesses for LVMC_11_40_180_C_o1.

  Geometry: a sidewalk `10` spans x ∈ [-10, 30] m, y ∈ [0, 5] m; a roadway `20` beside it spans
  x ∈ [-10, 30] m, y ∈ [-7, 0] m. Three instants, 1 s apart. The rider (track 1, half-extent
  0.9 × 0.3 × 0.6 m) rides east at 3 m/s at y = 1 m from x = 0; the pedestrian (track 2,
  half-extent 0.3 × 0.3 × 0.9 m) walks west at 1 m/s from x = 10 m. Closing at 4 m/s, the centres'
  closest approach lies 2.5 s, 1.5 s, 0.5 s ahead (inside the 3 s horizon) at a lateral offset of
  0.5 m (below the 1.5 m clearance); in `branch_3` the offset is 3 m (above it). In `permit` the
  rider stands still at x = 5 m and the pedestrian passes 1 m beside it. In `idle` the rider is on
  the roadway at y = -3 m. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_180_C_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_180_C_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def sidewalk : Structure := Build.rect 10 .sidewalk (m (-10)) (m 0) (m 30) (m 5)
def roadway : Structure := Build.rect 20 .roadway (m (-10)) (m (-7)) (m 30) (m 0)

def riderExtent : Q × Q × Q := (cm 90, cm 30, cm 60)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- A rider of `cls` riding east at 3 m/s along y = `y` (in cm). -/
def rider (cls : RoadUserClass) (y : Int) (k : Nat) : RoadUser :=
  Build.user 1 [cls] (m (3 * (k : Int)), cm y) Build.east (Units.metresPerSecond 3) riderExtent

/-- A pedestrian walking west at 1 m/s along y = `y` (in cm), from x = `x0` m. -/
def walker (x0 : Int) (y : Int) (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (m (x0 - (k : Int)), cm y) Build.west (Units.metresPerSecond 1) pedExtent

/-- Rider of `cls` on the sidewalk meeting a pedestrian whose path is `pedY` cm north. -/
def meeting (cls : RoadUserClass) (pedY : Int) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider cls 100 k, walker 10 pedY k ]
      [ sidewalk, roadway ]
      [ ]

/-- `forbid` (violated): A bicycle rides along a sidewalk toward a pedestrian walking the other way; their closest approach falls within the horizon and below the clearance, and the bicycle keeps moving. -/
def forbidTrace : Trace := meeting .bicycle 150

/-- `permit` (compliant): The bicycle comes to rest while the pedestrian walks past it. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.bicycle] (m 5, m 1) Build.east Q.zero riderExtent
      , walker 7 200 k ]
      [ sidewalk, roadway ]
      [ ]

/-- `idle` (not_applicable): A bicycle rides on the roadway past a pedestrian on the sidewalk; its footprint overlaps no sidewalk. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider .bicycle (-300) k, walker 10 100 k ]
      [ sidewalk, roadway ]
      [ ]

/-- `blind` (unknown): A pedestrian approaches a bicycle on the sidewalk within the conflict horizon, but the bicycle's speed is not observed. -/
def blindTrace : Trace := meeting .bicycle 150

/-- `branch_1` (compliant): An electric scooter rides along a sidewalk with no pedestrian in the scene. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider .electricScooter 100 k ]
      [ sidewalk, roadway ]
      [ ]

/-- `branch_2` (violated): an electric bicycle rides along the sidewalk into the same conflict as
    `forbid` and keeps moving. -/
def branch_2Trace : Trace := meeting .electricBicycle 150

/-- `branch_3` (compliant): a bicycle rides along the sidewalk past a pedestrian whose path is 3 m
    aside: the approach falls within the horizon, but the closest distance is above the clearance. -/
def branch_3Trace : Trace := meeting .bicycle 400

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_180_C_o1"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant ]

end TrafficSpecWitness.LVMC_11_40_180_C_o1
