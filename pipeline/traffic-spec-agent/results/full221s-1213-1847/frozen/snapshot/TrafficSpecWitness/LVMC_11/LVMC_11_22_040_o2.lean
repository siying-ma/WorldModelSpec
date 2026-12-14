/-
  Witnesses for LVMC_11_22_040_o2.

  Geometry (witness's own figures): a roadway rectangle x ∈ [-30, 30], y ∈ [0, 5] and a sidewalk
  rectangle beside it, x ∈ [-30, 30], y ∈ [5, 9]. The subject, track 1, is a motor vehicle
  heading east, half-extent 2 m × 1 m × 1 m. On the sidewalk it stands with its reference point
  at (0, 7) (footprint y ∈ [6, 8], wholly on the sidewalk); on the roadway at (0, 2) (footprint
  y ∈ [1, 3], clear of the sidewalk by 2 m). At rest its speed is 0 m/s (the tolerance is
  0.1 m/s); moving, 2 m/s (twenty times the tolerance). Three observations, 1 s apart; occupancy
  is derived from the polygons.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_22_040_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_22_040_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def roadway : Structure := Build.rect 10 .roadway (m (-30)) (m 0) (m 30) (m 5)
def sidewalk : Structure := Build.rect 11 .sidewalk (m (-30)) (m 5) (m 30) (m 9)
def structures : List Structure := [roadway, sidewalk]

def car (pos : Vec) (speed : Q) (doors : Option (List DoorSide)) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] pos Build.east speed (m 2, m 1, m 1))
    (fun g => { g with doorsOpen := doors })

def onSidewalk : Vec := (m 0, m 7)
def onRoadway : Vec := (m 0, m 2)

/-- The car moving east along the sidewalk at 2 m/s, from x = -2. -/
def movingPos (k : Nat) : Vec := (m (-2 + 2 * (k : Int)), m 7)

/-- `forbid` (violated): A car is halted with its footprint on the sidewalk and all doors closed. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car onSidewalk (Units.metresPerSecond 0) (some []) ]
      structures
      [ ]

/-- `permit` (compliant): A car halted on the sidewalk has its curb-side door open while a passenger alights. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car onSidewalk (Units.metresPerSecond 0) (some [.curb]) ]
      structures
      [ ]

/-- `idle` (not_applicable): A car halts at the curb on the roadway, its footprint on no sidewalk region. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car onRoadway (Units.metresPerSecond 0) (some []) ]
      structures
      [ ]

/-- `blind` (unknown): A car is at rest on the sidewalk, but the source records no door state. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car onSidewalk (Units.metresPerSecond 0) none ]
      structures
      [ ]

/-- `branch_1` (compliant): A car moves across the sidewalk: it is not standing, so this duty is complied with (the driving is LVMC_11_22_040_o1's). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (movingPos k) (Units.metresPerSecond 2) (some []) ]
      structures
      [ ]

/-- `purpose_standing_or_parking_halt` (violated): A car's footprint overlaps a sidewalk region; the car is at rest with every door closed. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car onSidewalk (Units.metresPerSecond 0) (some []) ]
      structures
      [ ]

/-- `purpose_standing_or_parking_move` (compliant): The same car on the same sidewalk region is moving at the observation. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (movingPos k) (Units.metresPerSecond 2) (some []) ]
      structures
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_22_040_o2"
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

end TrafficSpecWitness.LVMC_11_22_040_o2
