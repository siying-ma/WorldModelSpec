/-
  Witnesses for LVMC_11_52_130_A9.

  Geometry (every figure is the witness's own and appears nowhere in the rule). An east–west street:
  the highway region 10 spans x ∈ [-100, 100], y ∈ [-10, 10] (sidewalks included); lane 11 (south,
  eastbound) y ∈ [-6, 0], lane 12 (north, westbound) y ∈ [0, 6]; the centre line 13 is the strip
  y ∈ [-0.1, 0.1]. The fire station's driveway entrance 14 is x ∈ [-5, 5], y ∈ [6, 10] on the north
  side; the centre line and the entrance lie on the highway. Subject track 1 is a motor vehicle
  4.8 m × 1.8 m (half-extents 2.4, 0.9, 0.75).

  Distances against the reading: twenty feet is 6.096 m, seventy-five feet 22.86 m.
  - at the curb near the entrance, s at (9, 4) heading west: body 1.94 m from the entrance;
  - same side, s at (25, 4): 17.6 m from it (beyond 20 ft, within 75 ft), the centre line on s's
    left and the entrance on its right: not the opposite side;
  - across the street, s at (0, -4) heading east: 9.1 m from the entrance (beyond 20 ft, within
    75 ft), the centre line 3.9 m and the entrance 10 m to its left: the opposite side.
  Device witnesses put s at (-3, 4) heading west (1.1 m from the entrance) with the mark 2.6 m ahead
  of its front (stop-point tolerance 5 m) and the intersection 8.6 m ahead where it should not
  decide; the railway crossing lies 19.6 m ahead (crossing reach 30 m).

  The `requiredBy` exception reads a small member rule (`memberHalt`): a fire official's direction
  to stop governing a travel region the vehicle occupies requires a halt. It holds only in
  `branch_3`; in every other witness it is decidedly false.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_130_A9
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_130_A9

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The member rule the `requiredBy .halt` exception ranges over in these witnesses. -/
def memberAtRest : Formula := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]

def memberFireOfficialStop : Formula :=
  .existsDevice (.lit "human_direction") "d"
    (.and (.atom "dev_human_direction_role" [.var "d", .lit "fire_official"] [])
      (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
        (.existsRegion (.lit "travel_region") "r"
          (.and (.atom "dev_governs" [.var "d", .var "r"] [])
            (.atom "rel_occupies" [.var "s", .var "r"] [])))))

def memberHalt : Rule :=
  { id := "W_LVMC_11_52_130_A9_FIRE_OFFICIAL_HALT"
    laws := []
    binders := [ { name := "s", cls := .atom "ru_aggregate" [.var "s", .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability := memberFireOfficialStop
    obligation := memberAtRest
    cases := [ { name := "fire_official_halt", kind := .requires .halt, shown := memberAtRest } ] }

/-- An axis-aligned polygon from two corners, in metres. -/
def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def highway : Structure := Build.rect 10 .highway (m (-100)) (m (-10)) (m 100) (m 10)
def laneS (enters : Option RegionId := none) : Structure :=
  Build.lane 11 (box (-100) (-6) 100 0) Build.east (enters := enters)
def laneN (enters : Option RegionId := none) (entersNone : Bool := false) : Structure :=
  Build.lane 12 (box (-100) 0 100 6) Build.west (enters := enters) (entersNone := entersNone)
def centreLine : Structure :=
  { Build.rect 13 .centreLine (m (-100)) (cm (-10)) (m 100) (cm 10) with ways := some [10] }
def entrance : Structure :=
  { Build.rect 14 .fireStationEntrance (m (-5)) (m 6) (m 5) (m 10) with ways := some [10] }

/-- The street with plain lanes. -/
def street : List Structure := [highway, laneS, laneN, centreLine, entrance]

/-- The street whose north lane enters intersection 20. -/
def streetToJunction : List Structure := [highway, laneS, laneN (enters := some 20), centreLine, entrance]

def intersectionFar : Structure := Build.rect 20 .intersection (m (-40)) (m (-10)) (m (-14)) (m 10)
def intersectionNear : Structure := Build.rect 20 .intersection (m (-40)) (m (-10)) (m (-8)) (m 10)
def stopLine : Structure :=
  { Build.rect 21 .stopLine (m (-9)) (m 0) (m (-8)) (m 6) with
      entranceOf := [12], entranceObserved := true, markedBy := some .pavement, ways := some [10] }
def crosswalk : Structure :=
  { Build.rect 22 .crosswalk (m (-11)) (m (-6)) (m (-8)) (m 6) with
      entranceOf := [12], entranceObserved := true, marked := some true, ways := some [10] }
def railCrossing : Structure :=
  { Build.rect 23 .railwayCrossing (m (-30)) (m (-10)) (m (-25)) (m 10) with
      crossingKind := some .railroad, ways := some [10] }

def half : Q × Q × Q := (cm 240, cm 90, cm 75)

/-- s at rest at (x, y) with heading h. -/
def sAt (x y : Int) (h : Vec) : RoadUser := Build.user 1 [.motorVehicle] (m x, m y) h Q.zero half

def sceneOf (t : Timestamp) (users : List RoadUser) (structures : List Structure)
    (devices : List Device := []) : Scene :=
  Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s comes to rest at the curb with its body well within twenty feet of a fire station entrance, with no other road user and no device or officer directing a halt. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt 9 4 Build.west] street

/-- `permit` (compliant): Same place; s drives past the entrance without halting. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [Build.user 1 [.motorVehicle] (m (30 - 10 * Int.ofNat k), m 4) Build.west (Units.metresPerSecond 10) half]
      street

/-- `idle` (not_applicable): s is at rest on the same side of the street as the entrance, beyond twenty feet but within seventy-five feet of it: not on the opposite side. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt 25 4 Build.west] street

/-- `blind` (unknown): s is at rest across the street from the entrance; the entrance's boundary is not recorded, so no distance to it can be read. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt 0 (-4) Build.east] street

/-- `branch_1` (violated): s is at rest on the far side of the street's centre line from the entrance, its body beyond twenty feet but within seventy-five feet of it. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt 0 (-4) Build.east] street

/-- `branch_2` (compliant): s is at rest within twenty feet of the entrance behind a vehicle standing in its path ahead within the queue standstill gap: exception (a). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t
      [sAt 12 4 Build.west, Build.user 2 [.motorVehicle] (m 5, m 4) Build.west Q.zero half]
      street

/-- `branch_3` (compliant): s at rest at the curb within twenty feet, halted by a fire official's
    direction to stop governing its lane, which the member rule requires: exception (b). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt 9 4 Build.west] street
      [{ Build.device 33 .humanDirection [12] with
          humanRole := some .fireOfficial, humanIndication := some .stop }]

/-- `branch_4` (compliant): the same, the direction to stop given by a police officer: exception (c). -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt 9 4 Build.west] street
      [{ Build.device 33 .humanDirection [12] with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_5` (compliant): s halts 2.6 m short of the stop line marking its lane's entrance, a stop
    sign governing the lane; the intersection is 8.6 m ahead: exception (d), stop line. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt (-3) 4 Build.west] (streetToJunction ++ [intersectionFar, stopLine])
      [Build.sign 30 .stopSign [12]]

/-- `branch_6` (compliant): s halts 2.6 m short of the crosswalk marking its lane's entrance, a
    signal head governing the lane showing circular red: exception (d), signal and crosswalk. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt (-3) 4 Build.west] (streetToJunction ++ [intersectionFar, crosswalk])
      [Build.signal 31 [12] [.circularRed]]

/-- `branch_7` (compliant): s halts 2.6 m short of the intersection its lane enters, no line or
    crosswalk recorded, a stop sign governing the lane: exception (d), intersection. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt (-3) 4 Build.west] (streetToJunction ++ [intersectionNear])
      [Build.sign 30 .stopSign [12]]

/-- `branch_8` (compliant): the stop sign governs a roadway segment 15 recorded as entering the
    intersection; the lane s occupies enters none, the lane entering it s does not occupy: the
    roadway is s's approach carrier, and s halts 2.6 m short of the intersection. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt (-3) 4 Build.west]
      [ highway, laneS (enters := some 20), laneN (entersNone := true), centreLine, entrance
      , { Build.rect 15 .roadway (m (-100)) (m 0) (m 100) (m 6) with
            lane := some { entersIntersection := some 20 } }
      , intersectionNear ]
      [Build.sign 30 .stopSign [15]]

/-- `branch_9` (compliant): a railway signal governing s's lane flashes its lights (gate up); s
    halts 19.6 m short of the crossing: exception (d), railway lights. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt (-3) 4 Build.west] (street ++ [railCrossing])
      [{ Build.device 32 .railwaySignalOrGate [12] with railLights := some .flashing, gate := some .up }]

/-- `branch_10` (compliant): the railway gate governing s's lane is down (lights dark): exception
    (d), railway gate. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt (-3) 4 Build.west] (street ++ [railCrossing])
      [{ Build.device 32 .railwaySignalOrGate [12] with railLights := some .dark, gate := some .down }]

/-- `branch_11` (compliant): s at rest at the curb; a vehicle closes on it from behind at 12 m/s,
    its centre reaching s's within 2 s: exception (a), approaching conflict. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    sceneOf t
      [ sAt 9 4 Build.west
      , Build.user 2 [.motorVehicle] (m (33 - 6 * Int.ofNat k), m 4) Build.west (Units.metresPerSecond 12) half ]
      street

/-- `purpose_standing_or_parking_halt` (violated): With no other road user and no device or officer directing a halt, s comes to rest at the curb with its body within twenty feet of a fire station entrance and stands there. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [sAt 9 4 Build.west] street

/-- `purpose_standing_or_parking_move` (compliant): The same situation, but s creeps past the entrance at a walking pace without coming to rest, then drives on. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [Build.user 1 [.motorVehicle] (m (11 - Int.ofNat k), m 4) Build.west (Units.metresPerSecond 1) half]
      street

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_130_A9"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberHalt] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant ]

end TrafficSpecWitness.LVMC_11_52_130_A9
