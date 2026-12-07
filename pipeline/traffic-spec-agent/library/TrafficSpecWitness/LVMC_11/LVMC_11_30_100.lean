/-
  Witnesses for LVMC_11_30_100.

  Geometry (x east, y north, metres): way h (region 10) is the rectangle x 0..100, y -10..10.
  A two-way roadway of two lanes on h: lane 11 (y -3.5..0) directed east, lane 12 (y 0..3.5)
  directed west. Shoulder 13 (y -6..-3.5) directed east beside lane 11, shoulder 14 (y 3.5..6)
  directed west beside lane 12. Every carrier lies on h.
  The pedestrian s (track 1, half-extent 0.3 × 0.3 × 0.9 m) walks at 1 m/s for 3 observations
  1 s apart:
  - forbid / blind / branch_1 / branch_2 / idle: in lane 11 at y -1.75, heading east (with the
    lane's direction), x 49 → 51.
  - permit: on shoulder 13 at y -4.75, heading west (against the shoulder's direction), x 51 → 49;
    its left is south, the side whose shoulder carries traffic toward it.
  - idle: a sidewalk 15 on h at y -8..-6, ~3.95 m from s's body (reach 12 m).
  - branch_1: an impassable section 16 at x 40..60, y 6..8, north of s (its left, heading east),
    lateral offset +7.75 m and ground distance ~7.45 m (reach 15 m).
  - branch_2: the trace declares the scene outside city limits.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_100
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_100

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def wayH : Structure := Build.rect 10 .highway (m 0) (m (-10)) (m 100) (m 10)

def carrier (id : RegionId) (kind : StructureKind) (y0 y1 : Q) (dir : Vec) : Structure :=
  { Build.rect id kind (m 0) y0 (m 100) y1 with
    lane := some { direction := some dir }
    ways := some [10] }

def lane11 : Structure := carrier 11 .lane (cm (-350)) (m 0) Build.east
def lane12 : Structure := carrier 12 .lane (m 0) (cm 350) Build.west
def shoulder13 : Structure := carrier 13 .shoulder (m (-6)) (cm (-350)) Build.east
def shoulder14 : Structure := carrier 14 .shoulder (cm 350) (m 6) Build.west

def sidewalk15 : Structure :=
  { Build.rect 15 .sidewalk (m 0) (m (-8)) (m 100) (m (-6)) with ways := some [10] }

def impassable16 : Structure := Build.rect 16 .impassableSection (m 40) (m 6) (m 60) (m 8)

def baseStructures : List Structure := [wayH, lane11, lane12, shoulder13, shoulder14]

def pedestrian (pos : Vec) (heading : Vec) : RoadUser :=
  Build.user 1 [.pedestrian] pos heading (Units.metresPerSecond 1) (cm 30, cm 30, cm 90)

/-- s in lane 11, walking east with the lane's direction. -/
def withTraffic (k : Nat) : RoadUser := pedestrian (m (49 + (k : Int)), cm (-175)) Build.east

def inCity : List (AsmId × Bool) := [("asm.within_city_limits", true)]

/-- `forbid` (violated): The trace declares the scene within city limits. No sidewalk lies on way h. Pedestrian s walks in a lane of h along its designated direction, with the traffic of that lane; no impassable section is in the scene. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [withTraffic k] baseStructures [] (assumptions := inCity)

/-- `permit` (compliant): As forbid, but s walks on the shoulder of the other side, against the shoulder's designated direction. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [pedestrian (m (51 - (k : Int)), cm (-475)) Build.west]
      baseStructures [] (assumptions := inCity)

/-- `idle` (not_applicable): As forbid, but a sidewalk lies on h well within the sidewalk reach of s. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [withTraffic k] (baseStructures ++ [sidewalk15]) []
      (assumptions := inCity)

/-- `blind` (unknown): As forbid, but the designated direction of the lane s occupies is not observed: whether s walks along it, and against it, cannot be decided. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [withTraffic k] baseStructures [] (assumptions := inCity)

/-- `branch_1` (compliant): As forbid, but an impassable section lies on s's left within the practicability reach: walking on the left side is not practicable. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [withTraffic k] (baseStructures ++ [impassable16]) []
      (assumptions := inCity)

/-- `branch_2` (not_applicable): As forbid, but the trace declares the scene outside any city's limits. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [withTraffic k] baseStructures []
      (assumptions := [("asm.within_city_limits", false)])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_100"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_100
