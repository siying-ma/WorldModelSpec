/-
  Witnesses for NRS_484B_450_1h.

  The carriageway runs east–west inside highway 100 (x −100…100 m, y −10…10 m). Eastbound lane 101
  (y −8…−4, direction east), westbound lane 103 (y 0…4, direction west), centre line 104
  (y −0.1…0.1), south road edge 105 (y −8.2…−8, the curb on the eastbound side), north road edge 106
  (y 4…4.2). Safety zone 107 lies between the eastbound lane and the centre line, y −3…−2,
  x 0…20 on the plain map. Every one of these lies on the highway (`ways`).
  The subject (track 1) is a car of half-extent 2.25 × 0.9 × 0.75 m; standing in lane 101 at
  y −6 the zone lies 3 m to its left and the south curb 2 m to its right, the centre line 5.9 m
  to its left. Each trace is 3 scenes 1 s apart (2 for the conflict witness).
  Intersection maps: the eastbound carrier ends at x 40, intersection 110 at x 40…60; the zone is
  moved to x 12…30 (lane carrier) or x 20…36 (roadway carrier).
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_450_1h
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_450_1h

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
def onH (st : Structure) : Structure := { st with ways := some [100] }

def highway : Structure := Build.rect 100 .highway (m (-100)) (m (-10)) (m 100) (m 10)
def laneEast (xEnd : Q) (enters : Option RegionId) : Structure :=
  onH (Build.lane 101 (box (m (-100)) (m (-8)) xEnd (m (-4))) Build.east (enters := enters))
def laneWest (xEnd : Q) : Structure :=
  onH (Build.lane 103 (box (m (-100)) (m 0) xEnd (m 4)) Build.west)
def centreLine (xEnd : Q) : Structure := onH (Build.rect 104 .centreLine (m (-100)) (cm (-10)) xEnd (cm 10))
def edgeSouth (xEnd : Q) : Structure := onH (Build.rect 105 .roadEdge (m (-100)) (cm (-820)) xEnd (m (-8)))
def edgeNorth (xEnd : Q) : Structure := onH (Build.rect 106 .roadEdge (m (-100)) (m 4) xEnd (cm 420))
def zone (x0 x1 : Q) : Structure := onH (Build.rect 107 .safetyZone x0 (m (-3)) x1 (m (-2)))
def junction : Structure := onH (Build.rect 110 .intersection (m 40) (m (-10)) (m 60) (m 10))

/-- The plain map: no intersection, zone at x 0…20. -/
def plainMap : List Structure :=
  [highway, laneEast (m 100) none, laneWest (m 100), centreLine (m 100), edgeSouth (m 100),
   edgeNorth (m 100), zone (m 0) (m 20)]

/-- The lane map ending at intersection 110, zone at x 12…30. -/
def junctionMap (extra : List Structure) : List Structure :=
  [highway, laneEast (m 40) (some 110), laneWest (m 40), centreLine (m 40), edgeSouth (m 40),
   edgeNorth (m 40), zone (m 12) (m 30), junction] ++ extra

/-- The subject car. -/
def car (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] pos heading speed (cm 225, cm 90, cm 75)

def still : Q := Units.metresPerSecond 0

/-- The library a `requiredBy` reads in these witnesses: one rule requiring a halt where a flagger's
    stop direction governs a lane the road user occupies. -/
def memberFlaggerStop : Rule :=
  { id := "member_flagger_stop"
    laws := []
    binders := [ { name := "x", cls := .tt } ]
    applicability :=
      .existsDevice (.lit "human_direction") "f"
        (.and (.atom "dev_human_direction_role" [.var "f", .lit "flagger"] [])
          (.and (.atom "dev_human_direction_indication" [.var "f", .lit "stop"] [])
            (.existsRegion (.lit "lane") "r"
              (.and (.atom "rel_occupies" [.var "x", .var "r"] [])
                    (.atom "dev_governs" [.var "f", .var "r"] [])))))
    obligation := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"]
    cases :=
      [ { name := "flagger_stop", kind := .requires .halt
          shown := .derived "drv_motion_at_rest" [.var "x"] [.param "p.halt_speed_tolerance"] } ] }

def members : List Rule := [memberFlaggerStop]

/-- `forbid` (violated): s, a car, stands in the lane between a safety zone on its left and the right curb of the same half of the highway, abreast the zone; no other road user is in the scene and no device or officer directs it: the duty binds s alone and it is violated. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10, m (-6)) Build.east still] plainMap []

/-- `permit` (compliant): The same place with s moving through at 8 m/s. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car (m (2 + 8 * (k : Int)), m (-6)) Build.east (Units.metresPerSecond 8)] plainMap []

/-- `idle` (not_applicable): s stands 60 m beyond the end of the safety zone, far from the curb points opposite its ends. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (cm 8225, m (-6)) Build.east still] plainMap []

/-- `blind` (unknown): As in forbid, but the source records no boundary for the safety zone: whether s is abreast it is unknown. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    -- the scene is forbid's; the manifest masks st.region_geometry, so no boundary is read
    Build.scene t (some 1) [car (m 10, m (-6)) Build.east still] plainMap []

/-- `purpose_standing_or_parking_halt` (violated): The forbid situation: s comes to rest between the safety zone and the adjacent curb and stays there, no exception holding: it stands at the place, violated. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10, m (-6)) Build.east still] plainMap []

/-- `purpose_standing_or_parking_move` (compliant): The same situation with s creeping forward between the zone and the curb, faster than the halt tolerance: it neither stops, stands nor parks there. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car (Q.add (m 10) (cm (50 * (k : Int))), m (-6)) Build.east (cm 50)] plainMap []

/-- `branch_1` (violated): s stands 5 m beyond the end of the safety zone along its lane, 1 m from the adjacent curb: within 30 feet of the curb point opposite the zone's end. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (cm 2725, cm (-610)) Build.east still] plainMap []

/-- `branch_2` (not_applicable): s stands abreast the zone in the opposite-direction lane, the zone and its adjacent curb both on the far side of the centre line from s: s is not between them and not beyond an end. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10, m 2) Build.west still] plainMap []

/-- `branch_3` (compliant): As in forbid, with a police officer whose direction stop governs s's lane: halted in compliance with the officer's directions. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10, m (-6)) Build.east still] plainMap
      [{ Build.device 200 .humanDirection [101] (some (m 14, m (-9))) with
          humanRole := some .policeOfficer, humanIndication := some .stop }]

/-- `branch_4` (compliant): as in forbid, with a stopped car 2 m directly ahead of s in its lane: s is held in place by the traffic ahead. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [car (m 10, m (-6)) Build.east still,
       Build.user 2 [.motorVehicle] (cm 1650, m (-6)) Build.east still (cm 225, cm 90, cm 75)]
      plainMap []

/-- `branch_5` (compliant): as in forbid, with a pedestrian stepping off the safety zone across s's front, its centre coming within 2 m of s's within the conflict horizon: s halts to avoid the conflict. -/
def branch_5Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [car (m 10, m (-6)) Build.east still,
       Build.user 3 [.pedestrian] (m 12, Q.sub (m (-3)) (cm (150 * (k : Int)))) Build.south (cm 150)
         (cm 30, cm 30, cm 90)]
      plainMap []

/-- `branch_6` (compliant): as in forbid, with a flagger (no police officer) whose stop direction governs s's lane: a rule of the library requires the halt, in compliance with law. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10, m (-6)) Build.east still] plainMap
      [{ Build.device 201 .humanDirection [101] (some (m 14, m (-9))) with
          humanRole := some .flagger, humanIndication := some .stop }]

/-- `branch_7` (compliant): s stands abreast the zone 1 m behind a stop line recorded as marking its lane's entrance into an intersection, a stop sign governing the lane. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (cm 2675, m (-6)) Build.east still]
      (junctionMap
        [{ onH (Build.rect 111 .stopLine (m 30) (m (-8)) (cm 3050) (m (-4))) with
            entranceOf := [101], entranceObserved := true }])
      [Build.sign 210 .stopSign [101]]

/-- `branch_8` (compliant): s stands abreast the zone 1 m before a crosswalk recorded as marking its lane's entrance, a signal head showing circular red governing the lane; the intersection is 8 m away. -/
def branch_8Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (cm 2975, m (-6)) Build.east still]
      (junctionMap
        [{ onH (Build.rect 112 .crosswalk (m 33) (m (-8)) (m 36) (m (-4))) with
            entranceOf := [101], entranceObserved := true }])
      [Build.signal 211 [101] [.circularRed]]

/-- `branch_9` (compliant): the eastbound half is a roadway segment without lanes entering the intersection, a stop sign governing it; s stands abreast the zone 3 m short of the intersection. -/
def branch_9Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (cm 3475, m (-6)) Build.east still]
      [highway,
       onH { Build.rect 120 .roadway (m (-100)) (m (-8)) (m 40) (m (-4)) with
               lane := some { direction := some Build.east, entersIntersection := some 110 } },
       laneWest (m 40), centreLine (m 40), edgeSouth (m 40), edgeNorth (m 40), zone (m 20) (m 36),
       junction]
      [Build.sign 212 .stopSign [120]]

/-- `branch_10` (violated): s stands facing west in the eastbound lane between the zone (now on its right) and the south curb (on its left), abreast the zone. -/
def branch_10Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10, m (-6)) Build.west still] plainMap []

/-- `branch_11` (not_applicable): s stands facing east in the westbound lane abreast the zone: the zone lies on its right and the north curb on its left, the centre line between them. -/
def branch_11Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (m 10, m 2) Build.east still] plainMap []

/-- `branch_12` (compliant): s occupies an eastbound lane recorded as entering no intersection and the roadway segment beneath it, which enters the intersection under a stop sign; s stands abreast the zone 3 m short of the intersection: the roadway is the approach carrier. -/
def branch_12Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car (cm 3475, m (-6)) Build.east still]
      [highway,
       onH (Build.lane 101 (box (m (-100)) (m (-8)) (m 40) (m (-4))) Build.east (entersNone := true)),
       onH { Build.rect 120 .roadway (m (-100)) (m (-8)) (m 40) (m (-4)) with
               lane := some { direction := some Build.east, entersIntersection := some 110 } },
       laneWest (m 40), centreLine (m 40), edgeSouth (m 40), edgeNorth (m 40), zone (m 20) (m 36),
       junction]
      [Build.sign 213 .stopSign [120]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_450_1h"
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
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .notApplicable
  , witness "branch_12" branch_12Trace .compliant ]

end TrafficSpecWitness.NRS_484B_450_1h
