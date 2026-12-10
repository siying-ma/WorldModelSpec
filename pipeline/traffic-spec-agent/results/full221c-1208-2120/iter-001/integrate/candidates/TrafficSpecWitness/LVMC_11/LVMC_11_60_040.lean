/-
  Witnesses for LVMC_11_60_040.

  Geometry (the witness's own figures, appearing nowhere in the rule): a highway region 1, the
  rectangle x ∈ [-100, 100] m, y ∈ [-10, 10] m; an eastbound lane 2, x ∈ [-100, 100] m,
  y ∈ [0, 4] m; a curb zone 3 recorded as a taxicab stand, x ∈ [20, 40] m, y ∈ [4, 6] m. The
  subject, track 1, a car-sized body (half-length 2.5 m, half-width 0.9 m), heads east. At rest it
  stands in the lane at (0, 2), clear of the stand by 17.5 m, or inside the stand at (30, 5). Its
  speed at rest is 0 m/s against the 0.1 m/s tolerance; moving, 6 m/s. Three observations at 1 s.
  Occupancy is derived from the polygons.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_040
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_040

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def body : Q × Q × Q := (cm 250, cm 90, cm 75)

def highway : Structure := Build.rect 1 .highway (m (-100)) (m (-10)) (m 100) (m 10)
def laneR : Structure := Build.rect 2 .lane (m (-100)) (m 0) (m 100) (m 4)
def stand : Structure :=
  { Build.rect 3 .curbZone (m 20) (m 4) (m 40) (m 6) with curbKind := some .taxicabStand }

def structures : List Structure := [highway, laneR, stand]

def city : List (AsmId × Bool) := [("asm.within_city_limits", true)]

/-- The subject with its classes, at a position, at a speed, with the doors given. -/
def subj (classes : List RoadUserClass) (pos : Vec) (speed : Q)
    (doors : Option (List DoorSide)) (path : Option Q := none) : RoadUser :=
  Build.withSignals (Build.user 1 classes pos Build.east speed body path)
    (fun g => { g with doorsOpen := doors })

def sceneWith (t : Timestamp) (u : RoadUser) : Scene :=
  Build.scene t (some 1) [u] structures [] (assumptions := city)

/-- `forbid` (violated): s, listed ru.taxicab, is at rest in a lane of a highway with every door closed, overlapping no curb zone; asm.within_city_limits declared. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (subj [.taxicab] (m 0, m 2) Q.zero (some []))

/-- `permit` (compliant): s, a taxicab, at rest with doors closed, its footprint overlapping a curb zone of kind taxicab_stand. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (subj [.taxicab] (m 30, m 5) Q.zero (some []))

/-- `idle` (not_applicable): s is a passenger car not listed ru.taxicab, standing in the same lane.
    The source lists no class for it, so no included or unresolved class of the taxicab aggregate
    holds and membership is decided false. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (subj [] (m 0, m 2) Q.zero (some []))

/-- `blind` (unknown): s, a taxicab, at rest in a lane outside every curb zone with its door state unobserved. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (subj [.taxicab] (m 0, m 2) Q.zero none)

/-- `branch_1` (compliant): s, a taxicab, at rest in a lane outside every curb zone with its curb door open: it is receiving or discharging passengers, not standing. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (subj [.taxicab] (m 0, m 2) Q.zero (some [.curb]))

/-- `purpose_standing_or_parking_halt` (violated): s, listed ru.taxicab, comes to rest in a lane of a highway with every door closed and remains there, overlapping no curb zone; asm.within_city_limits declared. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneWith t (subj [.taxicab] (m (-20), m 2) Q.zero (some []) (some Q.zero))

/-- `purpose_standing_or_parking_move` (compliant): The same taxicab in the same lane and situation keeps moving at 6 m/s with every door closed, never coming to rest. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneWith t (subj [.taxicab] (m (-20 + 6 * (k : Int)), m 2) (Units.metresPerSecond 6) (some [])
      (some (m (6 * (k : Int)))))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_60_040"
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
  , witness "blind" blindTrace (.unknown []) ["sig.door_open"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_60_040
