/-
  Witnesses for LVMC_11_60_040.

  Geometry (the witness's own figures, nowhere in the rule): a city street, the highway region 10
  spanning x ∈ [0, 200] m, y ∈ [-10, 10] m; an eastbound lane 11 spanning y ∈ [0, 4] m; a
  taxicab_stand curb zone 12 at x ∈ [100, 130] m, y ∈ [4, 7] m, beside the lane. The taxicab
  (track 1, half-extents 2.4 × 0.9 × 0.75 m) is either on the lane at (30, 2), clear of the stand,
  or in the stand at (115, 5.5). Every scene declares `asm.within_city_limits` true. Three
  observations one second apart. "At rest" is speed 0 (well under the tolerance 0.1 m/s); moving
  is 2 m/s or 5 m/s (well over it).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_60_040
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_60_040

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The street: highway, lane, taxicab stand. -/
def street : List Structure :=
  [ Build.rect 10 .highway (m 0) (m (-10)) (m 200) (m 10)
  , Build.rect 11 .lane (m 0) (m 0) (m 200) (m 4)
  , { Build.rect 12 .curbZone (m 100) (m 4) (m 130) (m 7) with curbKind := some .taxicabStand } ]

/-- The taxicab at a position, with a speed, and the doors open (`none`: unobserved). -/
def cab (pos : Vec) (speed : Q) (doors : Option (List DoorSide)) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.taxicab, .motorVehicle] pos Build.east speed (cm 240, cm 90, cm 75))
    (fun g => { g with doorsOpen := doors })

def cityScene (t : Timestamp) (u : RoadUser) : Scene :=
  Build.scene t (some 1) [u] street [] (assumptions := [("asm.within_city_limits", true)])

/-- `forbid` (violated): Within a city, a taxicab is at rest with every door closed on a lane of a highway, its footprint on no taxicab_stand curb zone. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    cityScene t (cab (m 30, m 2) Q.zero (some []))

/-- `permit` (compliant): Within a city, a taxicab halts on a lane beside the curb, outside any taxicab stand, with its curb-side door open while a passenger alights, then drives on. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    if k < 2 then cityScene t (cab (m 30, m 2) Q.zero (some [.curb]))
    else cityScene t (cab (m 35, m 2) (Units.metresPerSecond 5) (some []))

/-- `idle` (not_applicable): Within a city, a taxicab stands with its doors closed in a taxicab_stand curb zone. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    cityScene t (cab (m 115, cm 550) Q.zero (some []))

/-- `blind` (unknown): Within a city, a taxicab is at rest on a lane outside any taxicab stand; the source does not observe its doors. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    cityScene t (cab (m 30, m 2) Q.zero none)

/-- `branch_1` (compliant): Within a city, a taxicab drives along a lane outside any taxicab stand. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    cityScene t (cab (m (30 + 5 * (k : Int)), m 2) (Units.metresPerSecond 5) (some []))

/-- `purpose_standing_or_parking_halt` (violated): Within a city, a taxicab on a lane outside any taxicab stand, at rest with its doors closed. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    cityScene t (cab (m 30, m 2) Q.zero (some []))

/-- `purpose_standing_or_parking_move` (compliant): The same taxicab at the same place, moving at 2 m/s with its doors closed. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    cityScene t (cab (m (30 + 2 * (k : Int)), m 2) (Units.metresPerSecond 2) (some []))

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
