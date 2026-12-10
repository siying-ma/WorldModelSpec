/-
  Witnesses for LVMC_11_16_040.

  Geometry (metres, +x east, +y north): highway A runs east–west over y ∈ [-10, 10], highway B
  north–south over x ∈ [-10, 10]; their intersection X is the square [-10, 10]². The subject's
  approach is lane L1 (eastbound, y ∈ [-10, 0], x ≤ -10, entering X, on A); the crossing approach
  is lane L2 (southbound, x ∈ [-10, 0], y ≥ 10, entering X, on B). The subject (track 1) is a car
  of half-extent 2 × 1 m driving east along y = -5 at one observation per second; its path length
  is the distance it has driven since the first observation.

  Fast run: x = -60 + 10k m at 10 m/s (above 15 mph ≈ 6.7 m/s), k = 0 … 9: it enters X at k = 5
  and leaves it after k = 7. Slow run: x = -40 + 5k m at 5 m/s, k = 0 … 11, entering X at k = 6.
  The sight along B from the subject is 15 m (below 100 ft ≈ 30.5 m) before the entry and 60 m
  after it; the sight along A is 60 m. Sight distances: X and L2 200 m; L1 200 m, or 5 m in
  `branch_4`. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_16_040
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_16_040

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def pt (x y : Int) : Vec := (m x, m y)

-- Binders ↦ tracks: s ↦ 1

/-- Region ids. -/
def hA : RegionId := 1
def hB : RegionId := 2
def xI : RegionId := 3
def l1 : RegionId := 4
def l2 : RegionId := 5
def r1 : RegionId := 6
def lw : RegionId := 7

def highwayA : Structure := Build.rect hA .highway (m (-200)) (m (-10)) (m 200) (m 10)
def highwayB : Structure := Build.rect hB .highway (m (-10)) (m (-200)) (m 10) (m 200)

def junction : Structure :=
  { Build.rect xI .intersection (m (-10)) (m (-10)) (m 10) (m 10) with
    ways := some [hA, hB], sightDistance := some (m 200) }

/-- The subject's approach lane, with its sight distance. -/
def approachLane (sd : Int) : Structure :=
  { Build.lane l1 [pt (-200) (-10), pt (-10) (-10), pt (-10) 0, pt (-200) 0] Build.east
      (enters := some xI) with
    ways := some [hA], sightDistance := some (m sd) }

def crossingLane : Structure :=
  { Build.lane l2 [pt (-10) 10, pt 0 10, pt 0 200, pt (-10) 200] Build.south (enters := some xI) with
    ways := some [hB], sightDistance := some (m 200) }

/-- `branch_6`: an unmarked eastbound roadway segment recorded as a directed approach to X. -/
def approachRoadway : Structure :=
  { Build.rect r1 .roadway (m (-200)) (m (-10)) (m (-10)) (m 0) with
    lane := some { direction := some Build.east, entersIntersection := some xI },
    ways := some [hA], sightDistance := some (m 200) }

/-- `branch_6`: a westbound lane leaving X, recorded as entering no intersection. -/
def departureLane : Structure :=
  { Build.lane lw [pt (-200) 0, pt (-10) 0, pt (-10) 10, pt (-200) 10] Build.west
      (entersNone := true) with
    ways := some [hA], sightDistance := some (m 200) }

def world (sdApproach : Int) : List Structure :=
  [highwayA, highwayB, junction, approachLane sdApproach, crossingLane]

def worldRoadway : List Structure :=
  [highwayA, highwayB, junction, approachRoadway, departureLane, crossingLane]

/-- The subject at (x, y) heading east at v m/s, path p m, sight along A and B. -/
def subject (x y v p sa sb : Int) : RoadUser :=
  { Build.user 1 [.motorVehicle] (pt x y) Build.east (Units.metresPerSecond v) (m 2, m 1, m 1)
      (some (m p)) with
    sightAlongWay := some [(hA, m sa), (hB, m sb)] }

structure Motion where
  n : Nat
  x : Nat → Int
  v : Nat → Int
  p : Nat → Int

/-- 10 m/s, entering X at k = 5. -/
def fast : Motion :=
  { n := 10, x := fun k => -60 + 10 * (k : Int), v := fun _ => 10, p := fun k => 10 * (k : Int) }

/-- 5 m/s, entering X at k = 6. -/
def slow : Motion :=
  { n := 12, x := fun k => -40 + 5 * (k : Int), v := fun _ => 5, p := fun k => 5 * (k : Int) }

/-- 5 m/s up to its entry into X at k = 6, then 10 m/s inside X. -/
def speedUp : Motion :=
  { n := 10
    x := fun k => if k ≤ 6 then -40 + 5 * (k : Int) else -10 + 10 * ((k : Int) - 6)
    v := fun k => if k ≤ 6 then 5 else 10
    p := fun k => if k ≤ 6 then 5 * (k : Int) else 30 + 10 * ((k : Int) - 6) }

/-- Sight along B: 15 m before the entry observation, 60 m from it on. -/
def obstructedUntil (entry : Nat) (k : Nat) : Int := if k < entry then 15 else 60
def clear (_k : Nat) : Int := 60

def noDevices (_k : Nat) : List Device := []

def traceOf (mo : Motion) (y : Int) (structs : List Structure) (devs : Nat → List Device)
    (sb : Nat → Int) : Trace :=
  Build.trace mo.n 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subject (mo.x k) y (mo.v k) (mo.p k) 60 (sb k)] structs (devs k)

/-- `forbid` (violated): s approaches an intersection x with no device on any approach; during its last hundred feet of approach the sight along a crossing highway is below the literal distance because of a building corner; s traverses x faster than the literal limit. -/
def forbidTrace : Trace := traceOf fast (-5) (world 200) noDevices (obstructedUntil 5)

/-- `permit` (compliant): Same intersection and obstructed view; s traverses x below the literal limit. -/
def permitTrace : Trace := traceOf slow (-5) (world 200) noDevices (obstructedUntil 6)

/-- `idle` (not_applicable): Same intersection, but during the approach the sight along every way meeting at x is at least the literal distance and the sight distance at s exceeds its distance to x; s traverses x fast. -/
def idleTrace : Trace := traceOf fast (-5) (world 200) noDevices clear

/-- `blind` (unknown): As forbid, but the sight along the crossing highway is not observed during the approach and the sight distance is clear, so whether the view was obstructed is unknown. -/
def blindTrace : Trace := traceOf fast (-5) (world 200) noDevices (obstructedUntil 5)

/-- `branch_1` (not_applicable): As forbid, but a stop sign governs a carrier of the crossing way entering x: a traffic-controlled intersection. A second stop sign governs the subject's own
    approach (an all-way stop), so neither way has priority and only t8 removes the duty. -/
def branch_1Trace : Trace :=
  traceOf fast (-5) (world 200)
    (fun _ => [Build.sign 20 .stopSign [l2], Build.sign 24 .stopSign [l1]]) (obstructedUntil 5)

/-- The stop-and-go head of `branch_2`. -/
def stopGoHead : Device :=
  { Build.signal 21 [l1, l2] [.circularGreen] with uncovered := some true, inoperative := some false }

/-- `branch_2` (not_applicable): As forbid, but a traffic signal head governing the approaches of x shows the stop-and-go cycle. -/
def branch_2Trace : Trace :=
  traceOf fast (-5) (world 200) (fun _ => [stopGoHead]) (obstructedUntil 5)

/-- Flashing heads until the entry observation (red on the crossing approach, yellow on the
    subject's carrier `own`), dark from the next observation on. -/
def flashingThenDark (own : RegionId) (k : Nat) : List Device :=
  [ Build.signal 22 [own] (if k ≤ 5 then [.flashingYellow] else [.dark])
  , Build.signal 23 [l2] (if k ≤ 5 then [.flashingRed] else [.dark]) ]

/-- `branch_3` (not_applicable): as forbid, but s enters x on the through way: at its entry a
    flashing red head controls the crossing approach and a flashing yellow one its own lane; both
    go dark while s is still in x, so only the through-street exception, read at the entry,
    removes the duty there. -/
def branch_3Trace : Trace :=
  traceOf fast (-5) (world 200) (flashingThenDark l1) (obstructedUntil 5)

/-- `branch_4` (violated): the sight along both ways is clear, but the sight distance of the
    subject's approach lane (5 m) is below its distance to x during the approach; s traverses x
    fast. -/
def branch_4Trace : Trace := traceOf fast (-5) (world 5) noDevices clear

/-- `branch_5` (violated): as forbid's obstructed approach, but s enters x below the limit and
    exceeds it while still in x. -/
def branch_5Trace : Trace := traceOf speedUp (-5) (world 200) noDevices (obstructedUntil 6)

/-- `branch_6` (not_applicable): as `branch_3`, but s approaches on an unmarked roadway segment
    entering x, its body touching a westbound lane that enters no intersection: the roadway is its
    approach carrier, on the through way. -/
def branch_6Trace : Trace :=
  traceOf fast (-1) worldRoadway (flashingThenDark r1) (obstructedUntil 5)

def witness (name : String) (τ : Trace) (expected : Verdict) (lastT : Timestamp)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_16_040"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastT)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 9000
  , witness "permit" permitTrace .compliant 11000
  , witness "idle" idleTrace .notApplicable 9000
  , witness "blind" blindTrace (.unknown []) 9000 ["st.sight_along_way"]
  , witness "branch_1" branch_1Trace .notApplicable 9000
  , witness "branch_2" branch_2Trace .notApplicable 9000
  , witness "branch_3" branch_3Trace .notApplicable 9000
  , witness "branch_4" branch_4Trace .violated 9000
  , witness "branch_5" branch_5Trace .violated 9000
  , witness "branch_6" branch_6Trace .notApplicable 9000 ]

end TrafficSpecWitness.LVMC_11_16_040
