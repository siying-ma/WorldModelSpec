/-
  Witnesses for NRS_484B_450_1j.

  Geometry (world frame, +x east, +y north; every figure here is the witness's own):
  - highway 10: x −200 … 200 m, y −10 … 10 m;
  - centre line 11: x −200 … 200 m, y −0.1 … 0.1 m, lying on highway 10;
  - fire station driveway entrance 20: x 0 … 6 m, y −10 … −6 m (south side), lying on highway 10;
  - eastbound lane 12 (exception scenes only): y −3.5 … 0 m, from x −200 m to its end, entering
    intersection 30 where a scene records it;
  - intersection 30, stop line 31 and crosswalk 32 where a scene needs them.
  The subject (track 1) is a car of half-extents 2.25 × 0.9 × 0.75 m. At the south curb (y = −5 m)
  its body is 4 m (forbid), 5 m (purpose pair) or 15 m (branch_2) from the entrance; at the north
  curb (branch_1, y = 5 m, heading west) it is about 14.9 m from it, the centre line between them.
  Exception scenes put it at rest in lane 12 with its body 3.3–3.8 m from the entrance.
  20 ft = 6.096 m and 75 ft = 22.86 m are kept or broken by a clear margin.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1j
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1j

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

def car (track : TrackId) (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user track [.motorVehicle] pos heading speed carExtent

def highway : Structure := Build.rect 10 .highway (m (-200)) (m (-10)) (m 200) (m 10)
def centreLine : Structure :=
  { Build.rect 11 .centreLine (m (-200)) (cm (-10)) (m 200) (cm 10) with ways := some [10] }
def entrance : Structure :=
  { Build.rect 20 .fireStationEntrance (m 0) (m (-10)) (m 6) (m (-6)) with ways := some [10] }
def base : List Structure := [highway, centreLine, entrance]

/-- Eastbound lane 12 from x = −200 m to `xEnd`, entering `enters` where recorded. -/
def laneEast (xEnd : Q) (enters : Option RegionId := none) : Structure :=
  Build.lane 12 [(m (-200), cm (-350)), (xEnd, cm (-350)), (xEnd, m 0), (m (-200), m 0)] Build.east
    (enters := enters)

/-- s at rest in lane 12, body x 2.75 … 7.25 m: 3.35 m from the entrance. -/
def sInLane : RoadUser := car 1 (m 5, cm (-175)) Build.east (m 0)

/-- A scene of three still instants, 1 s apart. -/
def still (users : List RoadUser) (structures : List Structure) (devices : List Device) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t => Build.scene t (some 1) users structures devices

/-- `forbid` (violated): s, a car, is at rest at the curb with its body 4 m from a fire station's driveway entrance; no other road user, officer or device: the halt violates the duty. -/
def forbidTrace : Trace :=
  still [car 1 (cm (-625), m (-5)) Build.east (m 0)] base []

/-- `permit` (compliant): s drives past the fire station entrance at 8 m/s: it is not at rest. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-6 + 8 * (k : Int)), cm (-175)) Build.east (m 8) ]
      base
      []

/-- `idle` (not_applicable): s is at rest at the curb 100 m from the nearest fire station entrance. -/
def idleTrace : Trace :=
  still [car 1 (cm (-10625), m (-5)) Build.east (m 0)] base []

/-- `blind` (unknown): s is at rest near a fire station entrance whose outline the source does not record: the distance is unknown. -/
def blindTrace : Trace :=
  still [car 1 (cm (-625), m (-5)) Build.east (m 0)] base []

/-- `purpose_standing_or_parking_halt` (violated): s, a car, pulls to the curb and comes to rest with its body 5 m from a fire station's driveway entrance, nothing else in the scene: it remains at rest beside the entrance, which the rule forbids. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun _k t =>
    Build.scene t (some 1) [car 1 (cm (-725), m (-5)) Build.east (m 0)] base []

/-- `purpose_standing_or_parking_move` (compliant): at the same curb 5 m from the same entrance, s creeps along at 1 m/s, above p.halt_speed_tolerance: it does not remain at rest there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) [car 1 (cm (-775 + 50 * (k : Int)), m (-5)) Build.east (m 1)] base []

/-- `branch_1` (violated): s is at rest at the curb across the highway from a fire station entrance lying on that highway, the centre line between them, its body 15 m from the entrance: the opposite-side branch applies and the halt violates it. -/
def branch_1Trace : Trace :=
  still [car 1 (cm (-1325), m 5) Build.west (m 0)] base []

/-- `branch_2` (not_applicable): s is at rest at the curb on the same side of the highway as the fire station entrance, its body 15 m from it: beyond the 20 ft and not opposite the entrance. -/
def branch_2Trace : Trace :=
  still [car 1 (cm (-1725), m (-5)) Build.east (m 0)] base []

/-- `branch_3` (compliant): s waits in lane 12 near the entrance behind a halted car 2.5 m ahead in
    its path: it is held in place by traffic. -/
def branch_3Trace : Trace :=
  still [car 1 (m (-4), cm (-175)) Build.east (m 0), car 2 (m 3, cm (-175)) Build.east (m 0)]
    (base ++ [laneEast (m 200)]) []

/-- `branch_4` (compliant): s halts in lane 12 near the entrance while an oncoming car, 2 m to its
    left, closes on it at 8 m/s, its closest approach 1.75 s ahead and 2 m away. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-4), cm (-175)) Build.east (m 0)
      , car 2 (cm (1000 - 80 * (k : Int)), cm 25) Build.west (m 8) ]
      (base ++ [laneEast (m 200)]) []

/-- The flagger, officer or fire official standing in lane 12 directing `stop`. -/
def director (role : HumanRole) : Device :=
  { Build.device 100 .humanDirection [12] with humanRole := some role, humanIndication := some .stop }

/-- `branch_5` (compliant): a flagger directs s to stop in lane 12 near the entrance; a rule of the
    library (the witness's member) requires the halt. -/
def branch_5Trace : Trace :=
  still [sInLane] (base ++ [laneEast (m 200)]) [director .flagger]

/-- `branch_6` (compliant): a police officer directs s to stop in lane 12 near the entrance. -/
def branch_6Trace : Trace :=
  still [sInLane] (base ++ [laneEast (m 200)]) [director .policeOfficer]

/-- `branch_7` (violated): a fire official, no police officer, directs s to stop in lane 12 near the
    entrance: no exception reaches the halt. -/
def branch_7Trace : Trace :=
  still [sInLane] (base ++ [laneEast (m 200)]) [director .fireOfficial]

def intersectionAt (x0 : Q) : Structure := Build.rect 30 .intersection x0 (m (-10)) (m 35) (m 10)
def stopLine : Structure :=
  { Build.rect 31 .stopLine (m 9) (cm (-350)) (cm 950) (m 0) with
      entranceOf := [12], entranceObserved := true }
def crosswalk : Structure :=
  { Build.rect 32 .crosswalk (m 9) (m (-10)) (m 12) (m 10) with
      entranceOf := [12], entranceObserved := true }

/-- `branch_8` (compliant): a stop sign governs lane 12, which enters intersection 30 (from x 20 m);
    s halts 1.75 m short of the stop line marking the lane's entrance, 12.75 m from the
    intersection. -/
def branch_8Trace : Trace :=
  still [sInLane] (base ++ [laneEast (m 20) (some 30), intersectionAt (m 20), stopLine])
    [Build.sign 101 .stopSign [12]]

/-- `branch_9` (compliant): a signal head governing lane 12 shows circular red; s halts 1.75 m short
    of the crosswalk marking the lane's entrance, 12.75 m from the intersection. -/
def branch_9Trace : Trace :=
  still [sInLane] (base ++ [laneEast (m 20) (some 30), intersectionAt (m 20), crosswalk])
    [Build.signal 102 [12] [.circularRed]]

/-- `branch_10` (compliant): a stop sign governs lane 12, which enters intersection 30 (from x 10 m)
    with no stop line or crosswalk; s halts 2.75 m short of the intersection. -/
def branch_10Trace : Trace :=
  still [sInLane] (base ++ [laneEast (m 10) (some 30), intersectionAt (m 10)])
    [Build.sign 101 .stopSign [12]]

/-- `branch_11` (violated): as branch_10, but s halts with its front inside the intersection: no
    longer at the stop point, its halt near the entrance is not excused. -/
def branch_11Trace : Trace :=
  still [car 1 (m 10, cm (-175)) Build.east (m 0)]
    (base ++ [laneEast (m 10) (some 30), intersectionAt (m 10)])
    [Build.sign 101 .stopSign [12]]

/-- `branch_12` (compliant): a railway signal governing lane 12 flashes, its gate still up; s halts
    in the lane near the entrance. -/
def branch_12Trace : Trace :=
  still [sInLane] (base ++ [laneEast (m 200)])
    [{ Build.device 103 .railwaySignalOrGate [12] with railLights := some .flashing, gate := some .up }]

/-- `branch_13` (compliant): a railway gate governing lane 12 is down, its lights dark; s halts in
    the lane near the entrance. -/
def branch_13Trace : Trace :=
  still [sInLane] (base ++ [laneEast (m 200)])
    [{ Build.device 103 .railwaySignalOrGate [12] with railLights := some .dark, gate := some .down }]

/-- `branch_14` (compliant): no lane is recorded; s halts on roadway 14, a directed approach segment
    recorded as entering intersection 30 and governed by a stop sign, 1.75 m short of the stop line
    marking its entrance. -/
def branch_14Trace : Trace :=
  still [sInLane]
    (base ++
      [ { Build.rect 14 .roadway (m (-200)) (cm (-350)) (m 20) (m 0) with
            lane := some { direction := some Build.east, entersIntersection := some 30 } }
      , intersectionAt (m 20)
      , { stopLine with entranceOf := [14] } ])
    [Build.sign 101 .stopSign [14]]

/-- `branch_15` (violated): as branch_14, but s also occupies lane 13, which enters the same
    intersection and which no device governs: the lane is s's approach carrier, the roadway beneath
    it is not, and the stop sign on the roadway does not excuse the halt. -/
def branch_15Trace : Trace :=
  still [sInLane]
    (base ++
      [ { Build.rect 14 .roadway (m (-200)) (cm (-350)) (m 20) (m 0) with
            lane := some { direction := some Build.east, entersIntersection := some 30 } }
      , Build.lane 13 [(m (-200), cm (-350)), (m 20, cm (-350)), (m 20, m 0), (m (-200), m 0)]
          Build.east (enters := some 30)
      , intersectionAt (m 20)
      , { stopLine with entranceOf := [13, 14] } ])
    [Build.sign 101 .stopSign [14]]

/-- The library `requiredBy` ranges over in these witnesses: one small rule requiring a halt where a
    flagger directing `stop` governs a travel region the road user occupies. -/
def memberFlagger : Rule :=
  { id := "WITNESS_MEMBER_flagger_stop"
    laws := []
    binders := [ { name := "s", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.and (.atom "dev_human_direction_role" [.var "d", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
            (.existsRegion (.lit "travel_region") "r"
              (.and (.atom "dev_governs" [.var "d", .var "r"] [])
                    (.atom "rel_occupies" [.var "s", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop"
          kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "s"] [.param "p.halt_speed_tolerance"] } ] }

def members : List Rule := [memberFlagger]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1j"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := members }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .compliant
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .violated
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .compliant
  , witness "branch_14" branch_14Trace .compliant
  , witness "branch_15" branch_15Trace .violated ]

end TrafficSpecWitness.NRS_484B_450_1j
