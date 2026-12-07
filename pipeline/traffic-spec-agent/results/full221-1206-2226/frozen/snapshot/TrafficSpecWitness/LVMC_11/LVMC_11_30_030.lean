/-
  Witnesses for LVMC_11_30_030.

  Geometry (the witness's own figures, none of them in the rule): a two-lane eastbound roadway,
  x ∈ [-20, 60], y ∈ [0, 8]; lane 1 is y ∈ [0, 4] (centre y = 2), lane 2 y ∈ [4, 8] (centre
  y = 6). Crosswalk c spans x ∈ [20, 24] across both lanes. Vehicle w (track 2), half-extent
  2 m × 1 m, stands at (16, 2) heading east, speed 0: its front at x = 18, 2 m short of c (within
  the 5 m stop-point tolerance by 3 m). Pedestrian p (track 3) stands on c at (22, 2). Subject s
  (track 1), half-extent 2 m × 1 m. Observations at 0, 1, 2 s.
    forbid: s in lane 2 heading east at 12 m/s, x = 4, 16, 28: wholly behind w (gap 8 m), abreast,
      wholly ahead (gap 8 m): it passes w at 2 s while w is at rest and p on c.
    permit: s in lane 1 heading east, x = 2, 8, 10, speeds 6, 3, 0: it halts 2 m behind w.
    idle: s alone on the roadway with the crosswalk.
    blind: forbid with st.region_geometry absent.
    branch_1: forbid without the pedestrian.
    branch_2: s heading west in lane 2, x = 40, 24, 8: it moves past w, headings opposed.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_030
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_030

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (m 2, m 1, m 1)
def pedExtent : Q × Q × Q := (cm 30, cm 30, m 1)

def roadway : Structure := Build.rect 100 .roadway (m (-20)) (m 0) (m 60) (m 8)
def crosswalk : Structure := Build.rect 200 .crosswalk (m 20) (m 0) (m 24) (m 8)
def structures : List Structure := [roadway, crosswalk]

/-- The stopped vehicle w, front 2 m short of the crosswalk. -/
def stopped : RoadUser := Build.user 2 [.motorVehicle] (m 16, m 2) Build.east (Units.metresPerSecond 0) carExtent
/-- The pedestrian on the crosswalk. -/
def pedestrian : RoadUser := Build.user 3 [.pedestrian] (m 22, m 2) Build.north (Units.metresPerSecond 0) pedExtent

def pick (k : Nat) (xs : List Int) : Int := xs.getD k 0

/-- s in lane 2, heading east at 12 m/s, from wholly behind w to wholly ahead of it. -/
def passingS (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (pick k [4, 16, 28]), m 6) Build.east (Units.metresPerSecond 12) carExtent

/-- `forbid` (violated): Vehicle w is at rest with its front just short of marked crosswalk c; pedestrian p walks on c. Vehicle s, in the adjacent lane with aligned heading, is wholly behind w at an earlier observation, keeps moving, and draws wholly ahead of w while w is still at rest and p still on c. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ passingS k, stopped, pedestrian ]
      structures
      [ ]

/-- `permit` (compliant): As forbid, but s comes up behind w in the same lane with aligned heading and halts behind it; it never draws ahead of w while p is on c. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (pick k [2, 8, 10]), m 2) Build.east
          (Units.metresPerSecond (pick k [6, 3, 0])) carExtent
      , stopped, pedestrian ]
      structures
      [ ]

/-- `idle` (not_applicable): Vehicle s drives along a roadway with a crosswalk; no other vehicle and no pedestrian is in the scene. The rule is decided for s alone. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ passingS k ]
      structures
      [ ]

/-- `blind` (unknown): As forbid, but the crosswalk's boundary is not recorded (st.region_geometry unobserved): the ground distance between w's body and c is unknown, so whether w is stopped at the crosswalk, and so whether the pass of s is forbidden, cannot be decided. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As forbid, but no pedestrian occupies c: w is at rest at the crosswalk for no crossing that the scene shows. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ passingS k, stopped ]
      structures
      [ ]

/-- `branch_2` (not_applicable): As forbid, with w at rest short of c and p on c, but s travels the opposite way in the opposing lane, heading west, and moves past w: its heading is not aligned with w's, so it is not a vehicle approaching w from the rear. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (pick k [40, 24, 8]), m 6) Build.west (Units.metresPerSecond 16) carExtent
      , stopped, pedestrian ]
      structures
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_030"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 2000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_030
