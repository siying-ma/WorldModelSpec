/-
  Witnesses for NRS_484B_457_1.

  Geometry (the witness's own figures, none in the rule): a highway h (10) spans
  x ∈ [-100, 100], y ∈ [-5, 12]. The curb lane l (11) spans x ∈ [-60, 10], y ∈ [0, 3.5], designated
  direction east, lying on h; its right side (south) is marked curb, its left side broken (in
  branch_1 the left side is curb and the right solid). A right road edge (12) is the strip
  y ∈ [-0.2, 0] along it, a left road edge (13) the strip y ∈ [3.5, 3.7], both lying on h.
  Car s (track 1) has half-length 2.25 m, half-width 0.9 m; at y = 2.4 its body is 1.5 m from the
  right edge (beyond 18 in = 0.4572 m), at y = 1.1 it is 0.2 m from it; in branch_1 at y = 2.3 it is
  0.3 m from the left edge. In branch_8 and branch_9 the lane enters an intersection (20) at
  x ∈ [10, 25], with a stop line (21) at x ∈ [9.5, 10] recorded as marking the lane's entrance;
  s stands at x = 6 (front at 8.25, 1.25 m short of the line). Three observations 1 s apart
  (0.5 s in branch_6).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_457_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_457_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hId : RegionId := 10
def laneId : RegionId := 11
def rightEdgeId : RegionId := 12
def leftEdgeId : RegionId := 13
def oneWayId : RegionId := 14
def spaceId : RegionId := 15
def xId : RegionId := 20
def stopLineId : RegionId := 21

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

def highway : Structure := Build.rect hId .highway (m (-100)) (m (-5)) (m 100) (m 12)

/-- The curb lane, its two markings given, optionally entering the intersection. -/
def curbLane (left right : MarkingType) (enters : Option RegionId := none) : Structure :=
  let st := Build.lane laneId [(m (-60), m 0), (m 10, m 0), (m 10, cm 350), (m (-60), cm 350)] Build.east
    (enters := enters)
  { st with
    ways := some [hId]
    lane := st.lane.map fun li =>
      { li with markingLeft := some (left, .white), markingRight := some (right, .white) } }

def rightEdge : Structure :=
  { Build.rect rightEdgeId .roadEdge (m (-60)) (cm (-20)) (m 10) (m 0) with ways := some [hId] }

def leftEdge : Structure :=
  { Build.rect leftEdgeId .roadEdge (m (-60)) (cm 350) (m 10) (cm 370) with ways := some [hId] }

/-- The ordinary curbed highway: right curb. -/
def base : List Structure := [highway, curbLane .broken .curb, rightEdge]

def car (x y : Q) (h : Vec) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, y) h speed carExtent

def rest (x y : Q) : RoadUser := car x y Build.east Q.zero

def still (users : List RoadUser) (structures : List Structure) (devices : List Device := [])
    (assumptions : List (AsmId × Bool) := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) users structures devices (assumptions := assumptions)

/-- `forbid` (violated): Car s stands at rest in the curb lane of a highway, the lane's right side marked curb, heading along the lane, its body 1.5 m from the right road edge; no other road user, officer or device; no angle-parking space. -/
def forbidTrace : Trace := still [rest (m 0) (cm 240)] base

/-- `permit` (compliant): Same lane, s at rest with heading along the lane and its body 0.2 m from the right road edge. -/
def permitTrace : Trace := still [rest (m 0) (cm 110)] base

/-- `idle` (not_applicable): Car s drives along the curb lane at 10 m/s. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car (m (-30 + 10 * (k : Int))) (cm 240) Build.east (Units.metresPerSecond 10)]
      base []

/-- `blind` (unknown): As forbid, but the lane markings of the highway are not observed, so whether there are curbs and which side is curbed is unknown. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): On a one-way roadway, asm.left_curb_parking_ordinance declared, s at rest with heading along the lane and its body 0.3 m from the left road edge, the lane's left side marked curb. -/
def branch_1Trace : Trace :=
  still [rest (m 0) (cm 230)]
    [ highway, curbLane .curb .solid, leftEdge
    , { Build.rect oneWayId .oneWayRoadway (m (-60)) (m 0) (m 10) (cm 350) with ways := some [hId] } ]
    [] [("asm.left_curb_parking_ordinance", true)]

/-- `branch_2` (compliant): Car s at rest in a parking space whose angle_marking is true on a curbed highway. -/
def branch_2Trace : Trace :=
  still [rest (m 0) (cm 240)]
    (base ++ [{ Build.rect spaceId .parkingSpace (m (-3)) (cm 50) (m 3) (m 5) with
                angleMarking := some true, ways := some [hId] }])

/-- `branch_3` (not_applicable): Car s at rest in the curb lane 2 m behind a stopped car in its path ahead (queue). -/
def branch_3Trace : Trace :=
  still [rest (m 0) (cm 240), Build.user 2 [.motorVehicle] (cm 650, cm 240) Build.east Q.zero carExtent] base

/-- `branch_4` (violated): Car s at rest at the right curb (0.2 m) but heading against the lane's direction. -/
def branch_4Trace : Trace := still [car (m 0) (cm 110) Build.west Q.zero] base

/-- `branch_5` (compliant): Car s at rest in a parking space without an angle marking that an angle_parking regulatory sign governs. -/
def branch_5Trace : Trace :=
  still [rest (m 0) (cm 240)]
    (base ++ [{ Build.rect spaceId .parkingSpace (m (-3)) (cm 50) (m 3) (m 5) with
                angleMarking := some false, ways := some [hId] }])
    [{ Build.sign 50 .regulatorySign [laneId] with
        code := some .angleParking, conditions := some {}, governsParkingSpace := some [spaceId] }]

/-- `branch_6` (not_applicable): Car s at rest in the curb lane, 1.5 m from the curb, while a car closes on it from behind in the lane at 10 m/s (a conflict within the horizon). -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ rest (m 0) (cm 240)
      , Build.user 2 [.motorVehicle] (m (-20 + 5 * (k : Int)), cm 240) Build.east
          (Units.metresPerSecond 10) carExtent ]
      base []

/-- `branch_7` (not_applicable): Car s at rest 1.5 m from the curb, held by a police officer's stop direction governing the lane. -/
def branch_7Trace : Trace :=
  still [rest (m 0) (cm 240)] base
    [{ Build.device 60 .humanDirection [laneId] with
        humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- The approach to an intersection: the lane enters it, a stop line marks the entrance. -/
def approach : List Structure :=
  [ highway, curbLane .broken .curb (enters := some xId), rightEdge
  , { Build.rect xId .intersection (m 10) (m (-5)) (m 25) (m 12) with ways := some [hId] }
  , { Build.rect stopLineId .stopLine (cm 950) (m 0) (m 10) (cm 350) with
      ways := some [hId], entranceOf := [laneId], entranceObserved := true, markedBy := some .pavement } ]

/-- `branch_8` (not_applicable): Car s at rest 1.5 m from the curb at the stop line of its lane, which a stop sign governs. -/
def branch_8Trace : Trace :=
  still [rest (m 6) (cm 240)] approach [Build.sign 70 .stopSign [laneId]]

/-- `branch_9` (not_applicable): As branch_8, the lane governed by a signal head showing circular red. -/
def branch_9Trace : Trace :=
  still [rest (m 6) (cm 240)] approach [Build.signal 80 [laneId] [.circularRed]]

/-- `branch_10` (not_applicable): Car s at rest 1.5 m from the curb in a lane governed by a railway signal whose lights flash, the gate up. -/
def branch_10Trace : Trace :=
  still [rest (m 0) (cm 240)] base
    [{ Build.device 90 .railwaySignalOrGate [laneId] with railLights := some .flashing, gate := some .up }]

/-- `branch_11` (not_applicable): As branch_10, the lights dark and the gate down. -/
def branch_11Trace : Trace :=
  still [rest (m 0) (cm 240)] base
    [{ Build.device 90 .railwaySignalOrGate [laneId] with railLights := some .dark, gate := some .down }]

/-- `purpose_standing_or_parking_halt` (violated): Car s comes to rest in the curb lane, heading along the lane, its body 1.5 m from the right road edge; no other road user, officer or device, no angle space. -/
def purpose_standing_or_parking_haltTrace : Trace := still [rest (m 0) (cm 240)] base

/-- `purpose_standing_or_parking_move` (not_applicable): Same situation, but s creeps along the curb lane at 1 m/s without coming to rest. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car (m (k : Int)) (cm 240) Build.east (Units.metresPerSecond 1)]
      base []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_457_1"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_marking"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable ]

end TrafficSpecWitness.NRS_484B_457_1
