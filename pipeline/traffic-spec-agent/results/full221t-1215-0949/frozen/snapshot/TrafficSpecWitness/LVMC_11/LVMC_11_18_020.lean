/-
  Witnesses for LVMC_11_18_020.

  Geometry (metres, +x east, +y north). A two-way street runs north–south on highway region 10
  (x −10…10, y −60…40). The northbound lane 11 (x 0…4, y −50…0) enters intersection 20
  (x −10…10, y 4…24); a centre line 12 (x −0.1…0.1, y −50…0) divides the two directions. Crosswalk
  13 (x −8…8, y 0…4) marks lane 11's entrance. Zone sign 30, kind school_crossing, not an end sign,
  governs lane 11. Every region lies on way 10.

  s (track 1, a motor vehicle, half-length 2, half-width 1) drives north at x = 2: at y = −8
  (clear of the crosswalk), y = −1 (its front in the crosswalk: the entry) and y = 1, one second
  apart. Seen from s, the centre line's nearest boundary point lies 1.9 m to its left. A person
  (track 2, half-extent 0.3) stands in the crosswalk at y = 2: at x = 5 (3 m to s's right, its
  side), or at x = −1 or −4 (3 m and 6 m to s's left, beyond the centre line: the far side).

  Variants: idle has the sign govern nothing; branch_3 has no centre line and a one-way roadway 14
  (x −8…8, y −50…0) on the way, with the person on s's left; branch_4 has no lane, the approach
  carrier being a roadway segment 15 (x 0…4, y −50…0) recorded as entering 20; branches 5–9 put a
  person of each other class of c9 where forbid puts the pedestrian.

  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_18_020
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_18_020

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 10 .highway (m (-10)) (m (-60)) (m 10) (m 40)

def laneC : Structure :=
  { Build.lane 11 [(m 0, m (-50)), (m 4, m (-50)), (m 4, m 0), (m 0, m 0)] Build.north
      (enters := some 20) with ways := some [10] }

def centreLine : Structure :=
  { Build.rect 12 .centreLine (cm (-10)) (m (-50)) (cm 10) (m 0) with ways := some [10] }

def crosswalk (carrier : RegionId) : Structure :=
  { Build.rect 13 .crosswalk (m (-8)) (m 0) (m 8) (m 4) with
      entranceOf := [carrier], entranceObserved := true, ways := some [10], marked := some true }

def intersection : Structure :=
  { Build.rect 20 .intersection (m (-10)) (m 4) (m 10) (m 24) with ways := some [10] }

def oneWayRoadway : Structure :=
  { Build.rect 14 .oneWayRoadway (m (-8)) (m (-50)) (m 8) (m 0) with ways := some [10] }

def roadwaySegment : Structure :=
  { Build.rect 15 .roadway (m 0) (m (-50)) (m 4) (m 0) with
      ways := some [10], lane := some { direction := some Build.north, entersIntersection := some 20 } }

def twoWay : List Structure := [highway, laneC, centreLine, crosswalk 11, intersection]

def sign (gov : List RegionId) : Device := Build.zoneSign 30 gov .schoolCrossing false (some {})

def subject (y v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 2, m y) Build.north (Units.metresPerSecond v) (m 2, m 1, m 1)

def person (cls : List RoadUserClass) (x : Int) : RoadUser :=
  Build.user 2 cls (m x, m 2) Build.west (Units.metresPerSecond 1) (cm 30, cm 30, m 1)

/-- s's y position at each instant when it drives straight into the crosswalk. -/
def driveY : Nat → Int
  | 0 => -8
  | 1 => -1
  | _ => 1

def mkTrace (structs : List Structure) (devs : List Device) (sY sV : Nat → Int)
    (who : Nat → Option (List RoadUserClass × Int)) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (subject (sY k) (sV k) :: (match who k with | some (cls, x) => [person cls x] | none => []))
      structs devs (assumptions := [("asm.within_city_limits", true)])

def drive (structs : List Structure) (devs : List Device)
    (who : Nat → Option (List RoadUserClass × Int)) : Trace :=
  mkTrace structs devs driveY (fun _ => 5) who

/-- A pedestrian 3 m to s's right in the crosswalk throughout. -/
def pedNear (cls : List RoadUserClass) : Nat → Option (List RoadUserClass × Int) := fun _ => some (cls, 5)

/-- `forbid` (violated): Lane c enters x and is governed by a school_crossing zone sign; crosswalk k marks c's entrance; a pedestrian walks in k on s's side of the centre line; s drives into k. -/
def forbidTrace : Trace := drive twoWay [sign [11]] (pedNear [.pedestrian])

/-- `permit` (compliant): Same scene; s halts short of k until the pedestrian has crossed the centre line to the far half, then enters k. -/
def permitTrace : Trace :=
  mkTrace twoWay [sign [11]]
    (fun k => if k < 2 then -8 else -1)
    (fun k => if k < 2 then 0 else 5)
    (fun k => some ([.pedestrian], if k == 0 then 5 else if k == 1 then -1 else -4))

/-- `idle` (not_applicable): No zone sign governs c; s enters k with a pedestrian in it. -/
def idleTrace : Trace := drive twoWay [sign []] (pedNear [.pedestrian])

/-- `blind` (unknown): As forbid, but the regions the zone sign governs are not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): Same signed approach, no other road user in the scene; s drives into k. -/
def branch_1Trace : Trace := drive twoWay [sign [11]] (fun _ => none)

/-- `branch_2` (compliant): A pedestrian is in k only on the far side of the centre line; s drives into k. -/
def branch_2Trace : Trace := drive twoWay [sign [11]] (fun _ => some ([.pedestrian], -4))

/-- `branch_3` (violated): one-way roadway, no centre line; a pedestrian in k on s's left; s drives into k. -/
def branch_3Trace : Trace :=
  drive [highway, laneC, oneWayRoadway, crosswalk 11, intersection] [sign [11]]
    (fun _ => some ([.pedestrian], -5))

/-- `branch_4` (violated): the approach carrier is a roadway segment entering x (no lane); a pedestrian in k on s's side; s drives into k. -/
def branch_4Trace : Trace :=
  drive [highway, roadwaySegment, centreLine, crosswalk 15, intersection] [sign [15]]
    (pedNear [.pedestrian])

/-- `branch_5` (violated): as forbid, the person a child. -/
def branch_5Trace : Trace := drive twoWay [sign [11]] (pedNear [.child])

/-- `branch_6` (violated): as forbid, the person a pedestrian with a white cane or guide animal. -/
def branch_6Trace : Trace := drive twoWay [sign [11]] (pedNear [.pedestrianWithWhiteCaneOrGuideAnimal])

/-- `branch_7` (violated): as forbid, the person on a bicycle. -/
def branch_7Trace : Trace := drive twoWay [sign [11]] (pedNear [.bicycle])

/-- `branch_8` (violated): as forbid, the person on an electric bicycle. -/
def branch_8Trace : Trace := drive twoWay [sign [11]] (pedNear [.electricBicycle])

/-- `branch_9` (violated): as forbid, the person on an electric scooter. -/
def branch_9Trace : Trace := drive twoWay [sign [11]] (pedNear [.electricScooter])

/-- The crosswalk of lane 11 alone (x 0…4), beside crosswalk 16 (x −8…8) recorded for segment 15. -/
def laneCrosswalk : Structure :=
  { Build.rect 13 .crosswalk (m 0) (m 0) (m 4) (m 4) with
      entranceOf := [11], entranceObserved := true, ways := some [10], marked := some true }

def segmentCrosswalk : Structure :=
  { Build.rect 16 .crosswalk (m (-8)) (m 0) (m 8) (m 4) with
      entranceOf := [15], entranceObserved := true, ways := some [10], marked := some true }

/-- `branch_10` (not_applicable): s's lane 11 enters x unsigned; the roadway segment 15 beneath it,
    also recorded entering x, carries the sign and the crosswalk; the lane is the approach carrier,
    so the segment is none; a pedestrian on s's side in the crosswalk; s drives into it. -/
def branch_10Trace : Trace :=
  drive [highway, laneC, roadwaySegment, centreLine, crosswalk 15, intersection]
    [{ sign [15] with id := 31 }] (pedNear [.pedestrian])

/-- `branch_11` (compliant): lane 11 signed with its own crosswalk 13 (empty); segment 15 beneath it
    signed with crosswalk 16, where a pedestrian stands on s's side; s drives into both crosswalks:
    only lane 11 is an approach carrier, so only crosswalk 13 counts. -/
def branch_11Trace : Trace :=
  drive [highway, laneC, roadwaySegment, centreLine, laneCrosswalk, segmentCrosswalk, intersection]
    [sign [11], { sign [15] with id := 31 }] (pedNear [.pedestrian])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_18_020"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .notApplicable
  , witness "branch_11" branch_11Trace .compliant ]

end TrafficSpecWitness.LVMC_11_18_020
