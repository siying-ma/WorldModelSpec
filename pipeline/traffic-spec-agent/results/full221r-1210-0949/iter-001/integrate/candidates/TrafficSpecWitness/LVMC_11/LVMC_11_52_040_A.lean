/-
  Witnesses for LVMC_11_52_040_A.

  Geometry (the witness's own figures, nowhere in the rule): a two-way street along +x.
    highway 1:   x 0..100, y -10..10 (sidewalks included)
    roadway 2:   x 0..100, y -7..7, on highway 1
    lane 3:      x 0..100, y -4..0, direction east (the right lane of eastbound traffic), on highway 1
    lane 4:      x 0..100, y 0..4, direction west, on highway 1
    the strips y -7..-4 and 4..7 are roadway with no lane (curb parking strips).
    parking space 5 (branch_1 only): x 45..55, y -7..-4, angle-marked, governed by an angle_parking
    sign 10.
  s (track 1) is a car, half-extent 2.5 m × 1 m × 0.75 m, doors closed. In lane 3 it stands at
  (50, -2) (body y -3..-1, 1 m from lane 4); in the curb strip at (50, -5.5) (body y -6.5..-4.5,
  0.5 m from lane 3, 4.5 m from lane 4). Three observations, 1 s apart.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_040_A
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_040_A

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)

/-- A car with its doors observed closed. -/
def car (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] pos heading speed carExtent)
    (fun g => { g with doorsOpen := some [] })

def highway : Structure := Build.rect 1 .highway (m 0) (m (-10)) (m 100) (m 10)
def roadway : Structure := { Build.rect 2 .roadway (m 0) (m (-7)) (m 100) (m 7) with ways := some [1] }
def laneEast : Structure :=
  { Build.rect 3 .lane (m 0) (m (-4)) (m 100) (m 0) with
      lane := some { direction := some Build.east }, ways := some [1] }
def laneWest : Structure :=
  { Build.rect 4 .lane (m 0) (m 0) (m 100) (m 4) with
      lane := some { direction := some Build.west }, ways := some [1] }

def street : List Structure := [highway, roadway, laneEast, laneWest]

def inLane : Vec := (m 50, m (-2))
def inStrip : Vec := (m 50, cm (-550))

def still (heading : Vec) (pos : Vec := inLane) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car pos heading Q.zero] street []

/-- `forbid` (violated): s, a car, is at rest with no door open in the right lane of a two-way street, its heading opposite to that lane's designated direction. -/
def forbidTrace : Trace := still Build.west

/-- `permit` (compliant): s is at rest with no door open in the right lane, its heading along that lane's designated direction. -/
def permitTrace : Trace := still Build.east

/-- `idle` (not_applicable): s moves along the lane at 10 m/s; it is not standing. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car (m (20 + 10 * (k : Int)), m (-2)) Build.east (Units.metresPerSecond 10)] street []

/-- `blind` (unknown): s is at rest with no door open in a lane whose direction is observed, but its heading is not observed. -/
def blindTrace : Trace := still Build.east

/-- `branch_1` (not_applicable): s stands at an angle in a parking space governed by an angle_parking sign, its front pointed along the travel lane's direction: LVMC_11_52_070 applies, which provides otherwise. -/
def parkingSpace : Structure :=
  { Build.rect 5 .parkingSpace (m 45) (m (-7)) (m 55) (m (-4)) with
      angleMarking := some true, ways := some [1] }

def angleSign : Device :=
  { Build.sign 10 .regulatorySign [] with
      code := some .angleParking, governsParkingSpace := some [5], conditions := some {} }

/-- Heading 53° left of east (3/5, 4/5): its front points forward along lane 3's direction, at an
    angle well outside the curb-parallel bound. -/
def angled : Vec := (Units.ratio 3 5, Units.ratio 4 5)

def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car inStrip angled Q.zero] (street ++ [parkingSpace]) [angleSign]

/-- `purpose_standing_or_parking_halt` (violated): s is at rest with no door open in the right lane, its heading opposite to the lane's direction. -/
def purpose_standing_or_parking_haltTrace : Trace := still Build.west

/-- `purpose_standing_or_parking_move` (not_applicable): The same scene, s rolling backwards along the lane at 2 m/s with the same heading: it is not standing. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [Build.withKin (car (m (50 + 2 * (k : Int)), m (-2)) Build.west (Units.metresPerSecond 2))
        (fun q => { q with velocity := some (Build.scale Build.east (m 2)) })]
      street []

/-- `branch_2` (compliant): s stands in the curb strip, in no lane, heading east, along lane 3, the
    nearest lane of the highway (lane 4, farther, runs west). -/
def branch_2Trace : Trace := still Build.east inStrip

/-- `branch_3` (violated): s stands in the curb strip, in no lane, heading west, against lane 3, the
    nearest lane of the highway. -/
def branch_3Trace : Trace := still Build.west inStrip

/-- `branch_4` (compliant): s stands in lane 3 heading east; the map does not record which way lane 3
    lies on, so no nearest lane of the highway can be told: the lane s occupies decides. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car inLane Build.east Q.zero]
      [highway, roadway, { laneEast with ways := none }, laneWest] []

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
  , witness "blind" blindTrace (.unknown []) ["kin.heading"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant ]

end TrafficSpecWitness.LVMC_11_52_040_A
