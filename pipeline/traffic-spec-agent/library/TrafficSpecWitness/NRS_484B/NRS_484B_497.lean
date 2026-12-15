/-
  Witnesses for NRS_484B_497.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - highway h (region 1): x ∈ [−3, 12] m, y ∈ [−50, 50] m.
  - one-way roadway w (region 2) on h: x ∈ [0, 9.3] m, designated direction north.
  - lanes on h, direction north: l1 (region 3) x ∈ [0, 4.65] m, ordinal 1 of 2, right neighbour l2;
    l2 (region 4) x ∈ [4.65, 9.3] m, ordinal 2 of 2, left neighbour l1.
  - road edges on h: region 5, x ∈ [−0.1, 0] m, reference point (0, 0) — on the left of north;
    region 6, x ∈ [9.3, 9.4] m, reference point (9.3, 0) — on the right.
  - s (track 1): a motor vehicle heading north, half-extents 2.5 × 1 × 0.75 m. On the left: centre
    (1.3, 0), body x ∈ [0.3, 2.3] — 0.3 m from the left edge, 7 m from the right one. On the right
    (`idle`): centre (8, 0), body x ∈ [7, 9] — 7 m from the left edge, 0.3 m from the right one.
  - three instants 1 s apart; the reading's halt tolerance (0.1 m/s) is met by speed 0 and broken
    by 5 m/s.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_497
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_497

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

def cmv (x y : Int) : Vec := (cm x, cm y)

-- Binders ↦ tracks: s ↦ 1

def hwy : Structure := Build.rect 1 .highway (cm (-300)) (cm (-5000)) (cm 1200) (cm 5000)

def roadway : Structure :=
  { Build.rect 2 .oneWayRoadway (cm 0) (cm (-5000)) (cm 930) (cm 5000) with
    lane := some { direction := some Build.north }, ways := some [1] }

def laneBox (x0 x1 : Int) : List Vec := [cmv x0 (-5000), cmv x1 (-5000), cmv x1 5000, cmv x0 5000]

def lane1 : Structure :=
  { Build.lane 3 (laneBox 0 465) Build.north none (some 4) (some 1) (some 2) with ways := some [1] }
def lane2 : Structure :=
  { Build.lane 4 (laneBox 465 930) Build.north (some 3) none (some 2) (some 2) with ways := some [1] }

def edgeLeft : Structure :=
  { Build.rect 5 .roadEdge (cm (-10)) (cm (-5000)) (cm 0) (cm 5000) with
    position := some (cmv 0 0), ways := some [1] }
def edgeRight : Structure :=
  { Build.rect 6 .roadEdge (cm 930) (cm (-5000)) (cm 940) (cm 5000) with
    position := some (cmv 930 0), ways := some [1] }

def baseStructures : List Structure := [hwy, roadway, lane1, lane2, edgeLeft, edgeRight]

def parkingSpace (d : ParkingDesignation) : Structure :=
  { Build.rect 7 .parkingSpace (cm 0) (cm (-400)) (cm 300) (cm 400) with
    designation := some d, ways := some [1] }

def regSign (code : SignCode) (governs : List RegionId) (conds : Conditions) : Device :=
  { Build.sign 1 .regulatorySign governs with code := some code, conditions := some conds }

/-- s, a vehicle heading north at lateral position `x` (cm), at `y`, with speed and open doors. -/
def egoCar (x : Int) (y speed : Q) (doors : List DoorSide) : RoadUser :=
  Build.withSignals
    (Build.user (1 : TrackId) [RoadUserClass.motorVehicle] (cm x, y) Build.north speed (cm 250, cm 100, cm 75))
    fun g => { g with doorsOpen := some doors }

/-- s at rest at lateral position `x`, among the structures and devices given. -/
def still (x : Int) (doors : List DoorSide) (sts : List TrafficSpec.Structure) (devs : List TrafficSpec.Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t
      (Option.some (1 : TrackId))
      [egoCar x (cm 0) (Units.metresPerSecond 0) doors]
      sts
      devs

/-- `forbid` (violated): s, a vehicle, is at rest with its doors closed, its footprint overlapping one-way roadway w lying on highway h whose two lanes are recorded neighbours, 0.3 m from the road edge on the left of w's direction and 7 m from the edge on its right; no parking_permitted sign governs the region and s overlaps no parking space; no other road user is in the scene. -/
def forbidTrace : Trace := still 130 [] baseStructures []

/-- `permit` (compliant): As forbid, but s is at rest with its curb door open, discharging a passenger. -/
def permitTrace : Trace := still 130 [.curb] baseStructures []

/-- `idle` (not_applicable): As forbid, but s is 0.3 m from the right edge and 7 m from the left one: it is on the right-hand side. -/
def idleTrace : Trace := still 800 [] baseStructures []

/-- `blind` (unknown): As forbid, but the designated direction of w is not observed, so which side is left cannot be decided. -/
def blindTrace : Trace := still 130 [] baseStructures []

/-- `purpose_standing_or_parking_halt` (violated): s, a vehicle, is at rest with its doors closed on laned one-way roadway w of highway h, 0.3 m from the left edge and 7 m from the right edge of w's direction; no parking_permitted sign and no parking space; no other road user is in the scene. -/
def purpose_standing_or_parking_haltTrace : Trace := still 130 [] baseStructures []

/-- `purpose_standing_or_parking_move` (compliant): As purpose_standing_or_parking_halt, but s drives along w at 5 m/s. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some (1 : TrackId))
      [egoCar 130 (m (5 * (Int.ofNat k))) (Units.metresPerSecond 5) []] baseStructures []

/-- `branch_1` (not_applicable): As forbid, but a parking_permitted regulatory sign with empty conditions governs the lane s overlaps. -/
def branch_1Trace : Trace := still 130 [] baseStructures [regSign .parkingPermitted [3] {}]

/-- `branch_2` (not_applicable): As forbid, but the single lane lying on h is recorded with no neighbour on either side: the roadway is not laned. -/
def branch_2Trace : Trace :=
  still 130 []
    [hwy, roadway,
     { Build.lane 3 (laneBox 0 930) Build.north none none (some 1) (some 1) with ways := some [1] },
     edgeLeft, edgeRight] []

/-- `branch_3` (not_applicable): As forbid, but s's footprint lies within a marked parking space of designation general. -/
def branch_3Trace : Trace := still 130 [] (baseStructures ++ [parkingSpace .general]) []

/-- `branch_4` (violated): As forbid, but only l1's right neighbour l2 is recorded; l2 records no neighbour, ordinal or count. -/
def branch_4Trace : Trace :=
  still 130 []
    [hwy, roadway, lane1,
     { Build.lane 4 (laneBox 465 930) Build.north none none none none with ways := some [1] },
     edgeLeft, edgeRight] []

/-- `branch_5` (violated): As forbid, but only l2's left neighbour l1 is recorded; l1 records its ordinal 1 and nothing else. -/
def branch_5Trace : Trace :=
  still 130 []
    [hwy, roadway,
     { Build.lane 3 (laneBox 0 465) Build.north none none (some 1) none with ways := some [1] },
     lane2, edgeLeft, edgeRight] []

/-- `branch_6` (violated): As forbid, but s's footprint lies within a parking space of designation disabled. -/
def branch_6Trace : Trace := still 130 [] (baseStructures ++ [parkingSpace .disabled]) []

/-- `branch_7` (violated): As forbid, but a parking_permitted sign governing l1 permits buses only; s is no bus. -/
def branch_7Trace : Trace :=
  still 130 [] baseStructures [regSign .parkingPermitted [3] { vehicleClass := some .bus }]

/-- `branch_8` (violated): As forbid, but a one_way regulatory sign with empty conditions governs w. -/
def branch_8Trace : Trace := still 130 [] baseStructures [regSign .oneWay [2] {}]

/-- `branch_9` (violated): As forbid, but a parking_permitted sign with empty conditions governs only l2, which s does not overlap. -/
def branch_9Trace : Trace := still 130 [] baseStructures [regSign .parkingPermitted [4] {}]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_497"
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
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated ]

end TrafficSpecWitness.NRS_484B_497
