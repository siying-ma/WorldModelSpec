/-
  Witnesses for LVMC_11_20_060_o1.

  Geometry (the witness's own figures; none appears in the rule):
  - roadway 10: x ∈ [-50, 50], y ∈ [0, 10];
  - sidewalk 20: x ∈ [-50, 50], y ∈ [10, 13], between the roadway and the property line;
  - entrance 30: x ∈ [-3, 3], y ∈ [8, 30], the apron where a driveway (private) or an alley meets
    the highway, across the sidewalk area and into the property.
  The car (track 1, motor vehicle) has half-length 2 m, half-width 1 m. Coming out of the entrance
  heading south, its front is at y − 2: it overlaps the sidewalk once y < 15. One scene per second;
  path length is cumulative. Every scene declares the district assumption true.
  - forbid: y = 26 … 16 at 2 m/s, then y = 14 (front 1 m onto the sidewalk) at 2 m/s: no halt in
    the last 5 m of path (path 12 at entry; 8, 10, 12 in the window, all moving).
  - permit: same, but at rest at y = 16 (front 1 m short of the sidewalk) for three scenes, then
    y = 14: the halt is 2 m of path before the entry.
  - idle: eastbound along the roadway at y = 4; never on the sidewalk.
  - blind: the forbid motion with kin.speed masked.
  - branch_1: at rest at y = 28 (12 m of path before the entry), then 2 m/s to y = 14 with no halt.
  - branch_2: the entrance is an alley (privacy unrecorded); the car drives east along the roadway,
    turns north into the alley apron, rests with its front at y = 9 (1 m short of the sidewalk),
    then moves to y = 9.5 (front 11.5, on the sidewalk) 2.5 m of path later.
  - branch_3: the forbid motion out of the alley entrance: violated through the alley kind alone.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_20_060_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_20_060_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- One observation of the car: x, y, heading, speed, cumulative path length. -/
abbrev Pose := Q × Q × Vec × Q × Q

def restPose : Pose := (Q.zero, Q.zero, Build.east, Q.zero, Q.zero)

def car (p : Pose) : RoadUser :=
  let (x, y, h, v, d) := p
  Build.user 1 [.motorVehicle] (x, y) h v (m 2, m 1, cm 75) (some d)

def roadway : Structure := Build.rect 10 .roadway (m (-50)) (m 0) (m 50) (m 10)
def sidewalk : Structure := Build.rect 20 .sidewalk (m (-50)) (m 10) (m 50) (m 13)
def drivewayEntrance : Structure :=
  { Build.rect 30 .drivewayOrAlleyEntrance (m (-3)) (m 8) (m 3) (m 30) with
    entranceKind := some .driveway, privateWay := some true }
def alleyEntrance : Structure :=
  { Build.rect 30 .drivewayOrAlleyEntrance (m (-3)) (m 8) (m 3) (m 30) with
    entranceKind := some .alley }

def run (entrance : Structure) (poses : List Pose) : Trace :=
  Build.trace poses.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car ((poses[k]?).getD restPose) ]
      [ roadway, sidewalk, entrance ]
      [ ]
      (assumptions := [("asm.in_business_or_residence_district", true)])

/-- Southbound out of the entrance at 2 m/s, no halt, onto the sidewalk at the last scene. -/
def outWithoutHalt : List Pose :=
  [ (m 0, m 26, Build.south, m 2, m 0)
  , (m 0, m 24, Build.south, m 2, m 2)
  , (m 0, m 22, Build.south, m 2, m 4)
  , (m 0, m 20, Build.south, m 2, m 6)
  , (m 0, m 18, Build.south, m 2, m 8)
  , (m 0, m 16, Build.south, m 2, m 10)
  , (m 0, m 14, Build.south, m 2, m 12) ]

/-- `forbid` (violated): In a declared residence district a car backs or drives out of a private driveway entrance and onto the sidewalk without coming to rest anywhere in the last stretch before the sidewalk. -/
def forbidTrace : Trace := run drivewayEntrance outWithoutHalt

/-- `permit` (compliant): Same driveway; the car comes to rest with its front just short of the sidewalk, then drives onto it. -/
def permitTrace : Trace :=
  run drivewayEntrance
    [ (m 0, m 26, Build.south, m 2, m 0)
    , (m 0, m 24, Build.south, m 2, m 2)
    , (m 0, m 22, Build.south, m 2, m 4)
    , (m 0, m 20, Build.south, m 2, m 6)
    , (m 0, m 18, Build.south, m 2, m 8)
    , (m 0, m 16, Build.south, m 0, m 10)
    , (m 0, m 16, Build.south, m 0, m 10)
    , (m 0, m 16, Build.south, m 0, m 10)
    , (m 0, m 14, Build.south, m 2, m 12) ]

/-- `idle` (not_applicable): The car travels along the roadway and enters no sidewalk region. -/
def idleTrace : Trace :=
  run drivewayEntrance
    [ (m (-30), m 4, Build.east, m 10, m 0)
    , (m (-20), m 4, Build.east, m 10, m 10)
    , (m (-10), m 4, Build.east, m 10, m 20)
    , (m 0, m 4, Build.east, m 10, m 30)
    , (m 10, m 4, Build.east, m 10, m 40)
    , (m 20, m 4, Build.east, m 10, m 50) ]

/-- `blind` (unknown): The car emerges from the driveway onto the sidewalk, but its speed is unrecorded over the last stretch before the sidewalk. -/
def blindTrace : Trace := run drivewayEntrance outWithoutHalt

/-- `branch_1` (violated): The car comes to rest deep inside the driveway, farther back than the stop-point tolerance, then rolls onto the sidewalk without halting again. -/
def branch_1Trace : Trace :=
  run drivewayEntrance
    [ (m 0, m 28, Build.south, m 0, m 0)
    , (m 0, m 28, Build.south, m 0, m 0)
    , (m 0, m 26, Build.south, m 2, m 2)
    , (m 0, m 24, Build.south, m 2, m 4)
    , (m 0, m 22, Build.south, m 2, m 6)
    , (m 0, m 20, Build.south, m 2, m 8)
    , (m 0, m 18, Build.south, m 2, m 10)
    , (m 0, m 16, Build.south, m 2, m 12)
    , (m 0, m 14, Build.south, m 2, m 14) ]

/-- `branch_2` (compliant): Turning from the roadway into an alley entrance, the car comes to rest short of the sidewalk area across the alley, then drives onto it. -/
def branch_2Trace : Trace :=
  run alleyEntrance
    [ (m (-12), m 4, Build.east, m 4, m 0)
    , (m (-8), m 4, Build.east, m 4, m 4)
    , (m (-4), m 4, Build.east, m 4, m 8)
    , (m 0, m 5, Build.north, m 2, cm 1250)
    , (m 0, m 7, Build.north, m 0, cm 1450)
    , (m 0, m 7, Build.north, m 0, cm 1450)
    , (m 0, cm 950, Build.north, m 2, m 17) ]

/-- `branch_3` (violated): The car emerges from an alley (privacy unrecorded) onto the sidewalk area across it at 2 m/s without coming to rest in the last stretch. -/
def branch_3Trace : Trace := run alleyEntrance outWithoutHalt

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "LVMC_11_20_060_o1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (window := some (0, 6000))
  , witness "permit" permitTrace .compliant (window := some (0, 8000))
  , witness "idle" idleTrace .notApplicable (window := some (0, 5000))
  , witness "blind" blindTrace (.unknown []) ["kin.speed"] (window := some (0, 6000))
  , witness "branch_1" branch_1Trace .violated (window := some (0, 8000))
  , witness "branch_2" branch_2Trace .compliant (window := some (0, 6000))
  , witness "branch_3" branch_3Trace .violated (window := some (0, 6000)) ]

end TrafficSpecWitness.LVMC_11_20_060_o1
