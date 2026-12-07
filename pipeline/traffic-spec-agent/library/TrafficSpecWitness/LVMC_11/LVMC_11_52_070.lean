/-
  Witnesses for LVMC_11_52_070.

  Geometry (world frame, +x east, +y north; figures are the witnesses' own):
  - lane 10: x ∈ [-20, 20], y ∈ [0, 3.5], travel east — the lane the stalls open onto;
  - lane 11: x ∈ [-20, 20], y ∈ [3.5, 7], travel west — the far lane, ≥ 4 m from any body here;
  - parking space 20: x ∈ [-4, 4], y ∈ [-8, 0], the angle stall (angle_marking true, or false and
    governed by sign 30 in `branch_1`);
  - parking space 21 (idle only): x ∈ [-5, 5], y ∈ [-2.5, 0], a parallel space, angle_marking false.
  - car 1 (motor vehicle): half-length 2.2 m, half-width 0.9 m, centre (0, -3); heading
    (0.6, -0.8) front-in (component +0.6 along lane 10's east) or (-0.6, 0.8) backed in (-0.6).
    Its rotated body spans y ∈ [-5.3, -0.7], x ∈ [-2.04, 2.04]: inside space 20, 0.7 m from lane 10
    (within the 1.5 m reach) and 4.2 m from lane 11 (beyond it).
  - At rest: speed 0, doors closed. Moving: 0.3 m/s along its heading (three times the 0.1 m/s
    standstill tolerance), advancing 0.3 m per second.
  Three instants, 1 s apart.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_070
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_070

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- Front-in heading: south-east, positive along east. -/
def frontIn : Vec := (Units.ratio 3 5, Units.ratio (-4) 5)
/-- Backed-in heading: north-west, negative along east. -/
def backedIn : Vec := (Units.ratio (-3) 5, Units.ratio 4 5)

def carExtent : Q × Q × Q := (cm 220, cm 90, cm 75)

/-- The car, doors closed, at a position with a heading and a speed. -/
def car (pos : Vec) (h : Vec) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] pos h speed carExtent)
    (fun g => { g with doorsOpen := some [] })

def laneEast : Structure :=
  Build.lane 10 [(m (-20), m 0), (m 20, m 0), (m 20, cm 350), (m (-20), cm 350)] Build.east
def laneWest : Structure :=
  Build.lane 11 [(m (-20), cm 350), (m 20, cm 350), (m 20, m 7), (m (-20), m 7)] Build.west

def angleSpace (marking : Bool) : Structure :=
  { Build.rect 20 .parkingSpace (m (-4)) (m (-8)) (m 4) (m 0) with angleMarking := some marking }

def parallelSpace : Structure :=
  { Build.rect 21 .parkingSpace (m (-5)) (cm (-250)) (m 5) (m 0) with angleMarking := some false }

def angleSign : Device :=
  { Build.sign 30 .regulatorySign [] with
      code := some .angleParking
      governsParkingSpace := some [20]
      conditions := some {} }

def atRest (h : Vec) (marking : Bool) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0, m (-3)) h Q.zero ]
      [ laneEast, laneWest, angleSpace marking ]
      devices

/-- `forbid` (violated): A car is at rest, doors closed, backed into a parking space whose angle_marking is true; the lane its rear faces runs in a direction against its heading. -/
def forbidTrace : Trace := atRest backedIn true []

/-- `permit` (compliant): The car is at rest front-in in the same space, its heading with a positive component along the adjacent lane's direction. -/
def permitTrace : Trace := atRest frontIn true []

/-- `idle` (not_applicable): The car is at rest in a parallel parking space with angle_marking false and governed by no angle_parking sign. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0, cm (-120)) Build.east Q.zero ]
      [ laneEast, laneWest, parallelSpace ]
      [ ]

/-- `blind` (unknown): The car is at rest in the angle-marked space; the adjacent lane's direction is not observed. -/
def blindTrace : Trace := atRest backedIn true []

/-- `branch_1` (violated): A car is at rest backed into a space with angle_marking false that an angle_parking regulatory sign governs. -/
def branch_1Trace : Trace := atRest backedIn false [angleSign]

/-- `purpose_standing_or_parking_halt` (violated): A car with doors closed backed into the angle-marked space is at rest. -/
def purpose_standing_or_parking_haltTrace : Trace := atRest backedIn true []

/-- `purpose_standing_or_parking_move` (compliant): The same car in the same place and heading is moving (pulling out of the stall, 0.3 m/s). -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (cm (-18 * (k : Int)), cm (-300 + 24 * (k : Int))) backedIn (cm 30) ]
      [ laneEast, laneWest, angleSpace true ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_070"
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
  , witness "branch_1" branch_1Trace .violated
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_070
