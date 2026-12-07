/-
  Witnesses for LVMC_11_30_030.

  Geometry (the witness's own figures; none appears in the rule). A straight roadway (region 100)
  spans x ∈ [-40, 60] m, y ∈ [-7, 7] m; eastbound lanes at y = 1.75 (near) and y = 5.25 (adjacent),
  the westbound lane at y = -1.75. A marked crosswalk (region 200) spans x ∈ [20, 24] across the
  whole roadway. Cars have half-extents 2.5 × 1.0 × 0.75 m.

  Tracks: 1 = s (subject), 2 = w (the vehicle that stops), 3 = p (the pedestrian).
  w stands at (16, 1.75) heading east, its front at x = 18.5: 1.5 m short of the crosswalk, well
  inside the 5 m stop-point tolerance. p walks north on the crosswalk at x = 22, 1 m/s, y = 0.5 + k.
  Four observations at 1 s spacing (t = 0, 1000, 2000, 3000 ms).

  forbid: s in the adjacent lane at x = 10k, 10 m/s: wholly behind w at k = 0, 1 (its front at 2.5,
  12.5 < w's rear at 13.5), abreast at k = 2, wholly ahead at k = 3 (its rear at 27.5 > 18.5):
  the pass falls at k = 3 with w at rest and p on the crosswalk.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_30_030
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_30_030

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, cm 100, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)
def bikeExtent : Q × Q × Q := (cm 90, cm 30, cm 90)

def structures : List Structure :=
  [ Build.rect 100 .roadway (m (-40)) (m (-7)) (m 60) (m 7)
  , { Build.rect 200 .crosswalk (m 20) (m (-7)) (m 24) (m 7) with marked := some true } ]

/-- The subject car, eastbound, at `x` (cm) on lane line `y` (cm). -/
def subjectEast (x y : Int) (v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm x, cm y) Build.east (Units.metresPerSecond v) carExtent

/-- The stopped car w, at rest 1.5 m short of the crosswalk. -/
def stoppedCar : RoadUser :=
  Build.user 2 [.motorVehicle] (m 16, cm 175) Build.east Q.zero carExtent

/-- The pedestrian on the crosswalk at observation k. -/
def pedestrian (k : Nat) : RoadUser :=
  Build.user 3 [.pedestrian] (m 22, cm (50 + 100 * (k : Int))) Build.north (Units.metresPerSecond 1) pedExtent

def mk (users : Nat → List RoadUser) : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (users k) structures []

/-- `forbid` (violated): Vehicle w is at rest with its front just short of marked crosswalk c; pedestrian p walks on c. Vehicle s, in the adjacent lane with aligned heading, is wholly behind w at an earlier observation, keeps moving, and draws wholly ahead of w while w is still at rest and p still on c. -/
def forbidTrace : Trace :=
  mk fun k => [subjectEast (1000 * (k : Int)) 525 10, stoppedCar, pedestrian k]

/-- `permit` (compliant): As forbid, but s comes up behind w in the same lane with aligned heading and halts behind it; it never draws ahead of w while p is on c. -/
def permitTrace : Trace :=
  mk fun k =>
    [ subjectEast ([0, 400, 600, 600].getD k 600) 175 ([4, 2, 0, 0].getD k 0)
    , stoppedCar, pedestrian k ]

/-- `idle` (not_applicable): Vehicle s drives along a roadway with a crosswalk; no other vehicle and no pedestrian is in the scene. The rule is decided for s alone. -/
def idleTrace : Trace :=
  mk fun k => [subjectEast (1000 * (k : Int)) 175 10]

/-- `blind` (unknown): As forbid, but neither the bearing of s from w, nor the overlap of their bodies, nor the positions from which Core would compute them are observed: whether s was ever behind w, and whether it drew ahead of w, cannot be decided. -/
def blindTrace : Trace := forbidTrace  -- the manifest masks the bearing, positions and overlap

/-- `branch_1` (not_applicable): As forbid, but no pedestrian occupies c: w is at rest at the crosswalk for no crossing that the scene shows. -/
def branch_1Trace : Trace :=
  mk fun k => [subjectEast (1000 * (k : Int)) 525 10, stoppedCar]

/-- `branch_2` (not_applicable): As forbid, with w at rest short of c and p on c, but s travels the opposite way in the opposing lane, heading west, and moves past w: its heading is not aligned with w's, so it is not a vehicle approaching w from the rear. -/
def branch_2Trace : Trace :=
  mk fun k =>
    [ Build.user 1 [.motorVehicle] (m (40 - 10 * (k : Int)), cm (-175)) Build.west (Units.metresPerSecond 10) carExtent
    , stoppedCar, pedestrian k ]

/-- `branch_3` (not_applicable): As forbid, but w is not at rest: it creeps east at 1 m/s
    (x = 12 + k) while s passes it; a moving vehicle is not one stopped at the crosswalk. -/
def branch_3Trace : Trace :=
  mk fun k =>
    [ subjectEast (1000 * (k : Int)) 525 10
    , Build.user 2 [.motorVehicle] (m (12 + (k : Int)), cm 175) Build.east (Units.metresPerSecond 1) carExtent
    , pedestrian k ]

/-- `branch_4` (not_applicable): As forbid, but w stands at x = 5, its front 12.5 m short of the
    crosswalk: it is not stopped at the crosswalk; s passes it. -/
def branch_4Trace : Trace :=
  mk fun k =>
    [ subjectEast (1000 * (k : Int) - 1500) 525 10
    , Build.user 2 [.motorVehicle] (m 5, cm 175) Build.east Q.zero carExtent
    , pedestrian k ]

/-- `branch_5` (not_applicable): As forbid, but s starts abreast of w and drives on ahead: it was
    never wholly behind w in the recording, so it is not approaching from the rear. -/
def branch_5Trace : Trace :=
  mk fun k => [subjectEast (1600 + 1000 * (k : Int)) 525 10, stoppedCar, pedestrian k]

/-- `branch_6` (not_applicable): As forbid, but the road user at rest short of the crosswalk is a
    bicycle, no vehicle of the aggregate; s passes it. -/
def branch_6Trace : Trace :=
  mk fun k =>
    [ subjectEast (1000 * (k : Int)) 525 10
    , Build.user 2 [.bicycle] (cm 1750, cm 175) Build.east Q.zero bikeExtent
    , pedestrian k ]

/-- `branch_7` (not_applicable): As forbid, but the road user on the crosswalk is a bicyclist
    riding across, no pedestrian. -/
def branch_7Trace : Trace :=
  mk fun k =>
    [ subjectEast (1000 * (k : Int)) 525 10, stoppedCar
    , Build.user 3 [.bicycle] (m 22, cm (50 + 100 * (k : Int))) Build.north (Units.metresPerSecond 1) bikeExtent ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_30_030"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 3000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.bearing", "kin.position", "rel.longitudinal_overlap"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_30_030
