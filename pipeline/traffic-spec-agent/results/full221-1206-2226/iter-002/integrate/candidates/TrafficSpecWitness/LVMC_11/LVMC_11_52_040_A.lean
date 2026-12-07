/-
  Witnesses for LVMC_11_52_040_A.

  Geometry (the witness's own figures, none in the rule): a two-lane roadway (region 10) spans
  x ∈ [-50, 50] m, y ∈ [0, 7] m; its right (south) curb is y = 0. Lane 11 (y ∈ [0, 3.5]) carries
  direction east, lane 12 (y ∈ [3.5, 7]) direction west. The roadway record carries direction east,
  the direction of lawful movement on the half the car stands on, so that every carrier the car
  occupies has an observed direction. The car (track 1, a motor vehicle, half-extents
  2.3 × 0.9 × 0.75 m) stands at (0, 1.5): footprint y ∈ [0.6, 2.4], in lane 11 and the roadway only.
  Heading west gives a component −1 along lane 11 (far below the 0.98 tolerance), east gives 1.
  At rest is speed 0 (tolerance 0.1 m/s); moving is 5 or 10 m/s. Doors closed: `doorsOpen = some []`.
  The off-street lot is parking space 30 at y ∈ [30, 40] m. The angle space (branch_1) is parking
  space 20 at x ∈ [-3, 3], y ∈ [0, 5], angle_marking true; the car stands in it at (0, 3), heading
  (0.6, 0.8), a component 0.6 along lane 11. Three instants, 1 s apart.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_040_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_040_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)

/-- The car, doors closed. -/
def car (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] pos heading speed carExtent)
    (fun g => { g with doorsOpen := some [] })

def roadway : Structure :=
  { Build.rect 10 .roadway (m (-50)) (m 0) (m 50) (m 7) with
    lane := some { direction := some Build.east } }

def rightLane : Structure :=
  Build.lane 11 [(m (-50), m 0), (m 50, m 0), (m 50, cm 350), (m (-50), cm 350)] Build.east
    (left := some 12)

def leftLane : Structure :=
  Build.lane 12 [(m (-50), cm 350), (m 50, cm 350), (m 50, m 7), (m (-50), m 7)] Build.west
    (left := some 11)

def street : List Structure := [roadway, rightLane, leftLane]

def curbPos : Vec := (m 0, cm 150)

/-- `forbid` (violated): A car is at rest with doors closed at the right curb of a two-way roadway, overlapping the right lane, heading opposite to that lane's direction. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car curbPos Build.west Q.zero ]
      street
      [ ]

/-- `permit` (compliant): The car is at rest in the same place heading along the lane's direction. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car curbPos Build.east Q.zero ]
      street
      [ ]

/-- `idle` (not_applicable): The car is at rest in an off-street parking lot overlapping no roadway. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0, m 35) Build.west Q.zero ]
      (street ++
        [ { Build.rect 30 .parkingSpace (m (-10)) (m 30) (m 10) (m 40) with
            angleMarking := some false, designation := some .general } ])
      [ ]

/-- `blind` (unknown): The car is at rest in the roadway; the direction of the lane it occupies is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car curbPos Build.east Q.zero ]
      street
      [ ]

/-- `branch_1` (not_applicable): The car is at rest at an angle in a parking space whose angle_marking is true, so LVMC_11_52_070 applies. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0, m 3) (Units.ratio 3 5, Units.ratio 4 5) Q.zero ]
      (street ++
        [ { Build.rect 20 .parkingSpace (m (-3)) (m 0) (m 3) (m 5) with
            angleMarking := some true } ])
      [ ]

/-- `branch_2` (compliant): The car drives along the lane against its direction without halting. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (20 - 10 * (k : Int)), cm 150) Build.west (Units.metresPerSecond 10) ]
      street
      [ ]

/-- `purpose_standing_or_parking_halt` (violated): A car with doors closed in the right lane of a roadway, heading against the lane's direction, is at rest. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car curbPos Build.west Q.zero ]
      street
      [ ]

/-- `purpose_standing_or_parking_move` (compliant): The same car in the same place and heading is moving. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (5 - 5 * (k : Int)), cm 150) Build.west (Units.metresPerSecond 5) ]
      street
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_040_A"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_040_A
