/-
  Witnesses for LVMC_11_30_040.

  Geometry (the witness's own figures; none appears in the rule):
  - Crosswalk 10: the rectangle x ∈ [0, 4] m, y ∈ [0, 10] m, reference point (2, 5).
  - Sidewalk 20 (idle only): x ∈ [6, 9], y ∈ [0, 10].
  - Pedestrian s (track 1) walks north (heading (0, 1)) at 1 m/s, y = 3, 4, 5 m at t = 0, 1, 2 s,
    half-extents 0.25 × 0.30 × 0.90 m. The left normal of its heading is (−1, 0), so it is on the
    right half where x ≥ 2: at x = 1 (forbid) the component is +1 m, at x = 3 (permit) −1 m.
  - Other pedestrian o (track 2) walks beside s at the same y. At x = 1.8 (branch_1) its gap to
    s is 0.2 m on s's right; at x = 3.0 (branch_3) 1.4 m on the right; at x = 0.2 (branch_4)
    0.2 m on s's left.
  - Obstruction 30 (a strip y ∈ [0, 10]): x ∈ [1.6, 1.9] (branch_2: right, 0.3 m from s's
    outline), x ∈ [2.6, 2.9] (branch_5: right, 1.3 m), x ∈ [0.1, 0.4] (branch_6: left, 0.3 m).
  - Crosswalk 11 (branch_8): x ∈ [10, 14], y ∈ [0, 10], reference point (12, 5), not occupied.
  Against the reading's passing clearance (1.0 m), 0.2 m and 0.3 m are within it, 1.3 m and
  1.4 m beyond it.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_040
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_040

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The crosswalk s crosses, with its reference point at its centre. -/
def crosswalk : Structure :=
  { Build.rect 10 .crosswalk (m 0) (m 0) (m 4) (m 10) with position := some (m 2, m 5) }

/-- A second crosswalk, away from s. -/
def farCrosswalk : Structure :=
  { Build.rect 11 .crosswalk (m 10) (m 0) (m 14) (m 10) with position := some (m 12, m 5) }

def sidewalk : Structure := Build.rect 20 .sidewalk (m 6) (m 0) (m 9) (m 10)

def obstruction (x0 x1 : Int) : Structure :=
  { Build.rect 30 .obstruction (cm x0) (m 0) (cm x1) (m 10) with obstructionKind := some .barrier }

/-- A road user walking north at `x` (cm), at y = 3 m + `step`·k cm. -/
def walker (track : TrackId) (cls : List RoadUserClass) (x : Int) (step : Int) (k : Nat)
    (speed : Q) (ext : Q × Q × Q := (cm 25, cm 30, cm 90)) : RoadUser :=
  Build.user track cls (cm x, cm (300 + step * (k : Int))) Build.north speed ext

/-- Three observations of s at `x` (cm), with others beside it and the given structures. -/
def walk (x : Int) (others : Nat → List RoadUser) (structs : List Structure)
    (cls : List RoadUserClass := [.pedestrian]) (moving : Bool := true)
    (ext : Q × Q × Q := (cm 25, cm 30, cm 90)) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let step : Int := if moving then 100 else 0
    let speed : Q := if moving then Units.metresPerSecond 1 else Q.zero
    Build.scene t (some 1)
      (walker 1 cls x step k speed ext :: others k)
      structs
      []

def none' : Nat → List RoadUser := fun _ => []

/-- `forbid` (violated): Pedestrian s walks across crosswalk c with its position to the left of the line through c's reference point along its heading; no other road user and no obstruction is in the scene. -/
def forbidTrace : Trace := walk 100 none' [crosswalk]

/-- `permit` (compliant): As forbid, but s walks to the right of that line. -/
def permitTrace : Trace := walk 300 none' [crosswalk]

/-- `idle` (not_applicable): Pedestrian s walks on a sidewalk and occupies no crosswalk. -/
def idleTrace : Trace := walk 750 none' [crosswalk, sidewalk]

/-- `blind` (unknown): As forbid, but s's heading is not observed, nor are the bearings and surface gaps that would be computed from it: the side of the line s is on cannot be decided. -/
def blindTrace : Trace := walk 100 none' [crosswalk]

/-- `branch_1` (compliant): As forbid, but another pedestrian walks on s's right at a surface gap below the passing clearance: the right half is not practicable. -/
def branch_1Trace : Trace :=
  walk 100 (fun k => [walker 2 [.pedestrian] 180 100 k (Units.metresPerSecond 1)]) [crosswalk]

/-- `branch_2` (compliant): As forbid, but an obstruction lies on s's right within the passing clearance. -/
def branch_2Trace : Trace := walk 100 none' [crosswalk, obstruction 160 190]

/-- `branch_3` (violated): As branch_1, but the other pedestrian on s's right is beyond the passing clearance. -/
def branch_3Trace : Trace :=
  walk 100 (fun k => [walker 2 [.pedestrian] 300 100 k (Units.metresPerSecond 1)]) [crosswalk]

/-- `branch_4` (violated): As branch_1, but the near pedestrian is on s's left. -/
def branch_4Trace : Trace :=
  walk 100 (fun k => [walker 2 [.pedestrian] 20 100 k (Units.metresPerSecond 1)]) [crosswalk]

/-- `branch_5` (violated): As branch_2, but the obstruction on s's right is beyond the passing clearance. -/
def branch_5Trace : Trace := walk 100 none' [crosswalk, obstruction 260 290]

/-- `branch_6` (violated): As branch_2, but the near obstruction is on s's left. -/
def branch_6Trace : Trace := walk 100 none' [crosswalk, obstruction 10 40]

/-- `branch_7` (not_applicable): As forbid, but s stands still on the left half: it does not move. -/
def branch_7Trace : Trace := walk 100 none' [crosswalk] (moving := false)

/-- `branch_8` (compliant): As permit, with a second crosswalk s does not occupy, on whose line s would be on the left. -/
def branch_8Trace : Trace := walk 300 none' [crosswalk, farCrosswalk]

/-- `branch_9` (not_applicable): As forbid, but the road user is a motor vehicle, not a pedestrian. -/
def branch_9Trace : Trace :=
  walk 100 none' [crosswalk] [.motorVehicle] (ext := (cm 220, cm 80, cm 75))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_040"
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
  , witness "blind" blindTrace (.unknown []) ["kin.heading", "rel.bearing", "rel.surface_gap"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_040
