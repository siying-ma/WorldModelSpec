/-
  Witnesses for NRS_484B_283_1a.

  Mid-block scene (`base`): highway h (100) east-west, x −200…200, y −10…10; eastbound lane 101
  (y −4…0) and westbound lane 102 (y 0…4), both on h; roadway 104 (y −4…4) on h; marked crosswalk
  103 (x 18…22, y −6…6) on h. s (track 1) is a car of half-length 2 m, half-width 1 m, centred on
  y = −2 in lane 101; p (track 2) a pedestrian of half-extent 0.3 m.
  - approach: s at 12 m/s eastbound from x = 2, one sample every 0.25 s (x = 2 … 17), no braking;
    p standing at (20, −2): closest approach about 1.5 s ahead at centre distance 0.
  - braking: s from x = 0.8 at 12 m/s braking at 4.8 m/s² to a halt at x = 15.8 (front 17.8, short
    of the crosswalk), samples every 0.5 s.
  - halted: s at rest at x = 15.9 (front 17.9); p walks north at 0.25 m/s at x = 18.4 within the
    crosswalk on lane 101: the centres approach to 2.5 m within the horizon (at rest is what
    complies), 21 samples every 0.5 s.
  Intersection scene: intersection 106 (x 20…32, y −6…6) of h and a north-south highway 140; the
  crosswalk 103 overlaps its west edge; approach lanes 141 (east), 143 (west), 145 (south), 146
  (north) enter it. Two-signal scene: intersections 110 (x 60…72) and 111 (x −72…−60) on h with
  green heads governing the approach segments 112 (eastbound) and 113 (westbound); the crosswalk
  103 between them has no head. Turning scene: north-south highway 100 crossed by east-west
  highway 121 at intersection 106 (x −6…6, y −6…6); s leaves eastbound lane 122, which leads into
  the southbound lane 123 of h, heading (0.6, −0.8) at 8 m/s; p stands in the crosswalk 125 (y −12…−8)
  on lane 123. One-way scene: one-way roadway 130 on h, no lanes.
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
/-- A speed in centimetres per second. -/
def cmps (n : Int) : Q := Units.micrometresPerSecond (n * 10000)
/-- An acceleration in centimetres per second squared. -/
def cmps2 (n : Int) : Q := Units.micrometresPerSecondSq (n * 10000)
def frac (a : Int) (b : Nat) : Q := Units.ratio a b

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

-- Binders ↦ tracks: s ↦ 1, p ↦ 2

-- ---------------------------------------------------------------------------------------------
-- Structures
-- ---------------------------------------------------------------------------------------------
def hwy : Structure := Build.rect 100 .highway (m (-200)) (m (-10)) (m 200) (m 10)
def laneE : Structure :=
  { Build.lane 101 (box (m (-200)) (m (-4)) (m 200) (m 0)) Build.east (leadsTo := some []) with ways := some [100] }
def laneW : Structure :=
  { Build.lane 102 (box (m (-200)) (m 0) (m 200) (m 4)) Build.west (leadsTo := some []) with ways := some [100] }
def crossMid : Structure :=
  { Build.rect 103 .crosswalk (m 18) (m (-6)) (m 22) (m 6) with
      marked := some true, ways := some [100], entranceObserved := true }
def road : Structure := { Build.rect 104 .roadway (m (-200)) (m (-4)) (m 200) (m 4) with ways := some [100] }
def base : List Structure := [hwy, laneE, laneW, crossMid, road]

/-- A pedestrian overpass at the crossing point. -/
def overpass : Structure :=
  { Build.rect 105 .pedestrianGradeSeparation (m 17) (m (-10)) (m 23) (m 10) with ways := some [100] }

-- Intersection scene.
def hwyV : Structure := Build.rect 140 .highway (m 10) (m (-200)) (m 42) (m 200)
def isect : Structure := { Build.rect 106 .intersection (m 20) (m (-6)) (m 32) (m 6) with ways := some [100, 140] }
def eIn : Structure :=
  { Build.lane 141 (box (m (-200)) (m (-4)) (m 20) (m 0)) Build.east (leadsTo := some []) (enters := some 106) with
      ways := some [100] }
def wOut : Structure :=
  { Build.lane 142 (box (m (-200)) (m 0) (m 20) (m 4)) Build.west (leadsTo := some []) (entersNone := true) with
      ways := some [100] }
def wIn : Structure :=
  { Build.lane 143 (box (m 32) (m 0) (m 200) (m 4)) Build.west (leadsTo := some []) (enters := some 106) with
      ways := some [100] }
def eOut : Structure :=
  { Build.lane 144 (box (m 32) (m (-4)) (m 200) (m 0)) Build.east (leadsTo := some []) (entersNone := true) with
      ways := some [100] }
def sIn : Structure :=
  { Build.lane 145 (box (m 20) (m 6) (m 26) (m 200)) Build.south (leadsTo := some []) (enters := some 106) with
      ways := some [140] }
def nIn : Structure :=
  { Build.lane 146 (box (m 26) (m (-200)) (m 32) (m (-6))) Build.north (leadsTo := some []) (enters := some 106) with
      ways := some [140] }
def crossX : Structure :=
  { Build.rect 103 .crosswalk (m 18) (m (-6)) (m 22) (m 6) with
      marked := some true, ways := some [100], entranceObserved := true, entranceOf := [141] }
/-- A marked diagonal crosswalk through the intersection. -/
def crossDiag : Structure :=
  { Build.rect 107 .crosswalk (m 21) (m (-5)) (m 31) (m 5) with
      marked := some true, ways := some [100], entranceObserved := true }
def isectScene : List Structure := [hwy, hwyV, isect, eIn, wOut, wIn, eOut, sIn, nIn, crossX, road]

-- Two-signal scene.
def x1 : Structure := { Build.rect 110 .intersection (m 60) (m (-6)) (m 72) (m 6) with ways := some [100] }
def x2 : Structure := { Build.rect 111 .intersection (m (-72)) (m (-6)) (m (-60)) (m 6) with ways := some [100] }
def eSeg : Structure :=
  { Build.lane 112 (box (m (-60)) (m (-4)) (m 60) (m 0)) Build.east (leadsTo := some []) (enters := some 110) with
      ways := some [100] }
def wSeg : Structure :=
  { Build.lane 113 (box (m (-60)) (m 0) (m 60) (m 4)) Build.west (leadsTo := some []) (enters := some 111) with
      ways := some [100] }
def twoSignalScene : List Structure := [hwy, x1, x2, eSeg, wSeg, crossMid, road]

-- Turning scene.
def hwyNS : Structure := Build.rect 100 .highway (m (-10)) (m (-200)) (m 10) (m 200)
def hwyEW : Structure := Build.rect 121 .highway (m (-200)) (m (-10)) (m 200) (m 10)
def isectT : Structure := { Build.rect 106 .intersection (m (-6)) (m (-6)) (m 6) (m 6) with ways := some [100, 121] }
def turnFrom : Structure :=
  { Build.lane 122 (box (m (-200)) (m (-4)) (m (-6)) (m 0)) Build.east (leadsTo := some [123]) (enters := some 106) with
      ways := some [121] }
def southOut : Structure :=
  { Build.lane 123 (box (m (-4)) (m (-200)) (m 0) (m (-6))) Build.south (leadsTo := some []) (entersNone := true) with
      ways := some [100] }
def northIn : Structure :=
  { Build.lane 124 (box (m 0) (m (-200)) (m 4) (m (-6))) Build.north (leadsTo := some []) (enters := some 106) with
      ways := some [100] }
def crossT : Structure :=
  { Build.rect 125 .crosswalk (m (-6)) (m (-12)) (m 6) (m (-8)) with
      marked := some true, ways := some [100], entranceObserved := true, entranceOf := [124] }
def turnScene : List Structure := [hwyNS, hwyEW, isectT, turnFrom, southOut, northIn, crossT]

-- One-way scene.
def oneWay : Structure :=
  { Build.rect 130 .oneWayRoadway (m (-200)) (m (-4)) (m 200) (m 4) with ways := some [100] }
def oneWayScene : List Structure := [hwy, oneWay, crossMid]

-- ---------------------------------------------------------------------------------------------
-- Devices
-- ---------------------------------------------------------------------------------------------
/-- A pedestrian head directing crossing on crosswalk `cw`, uncovered, operative, showing walk. -/
def walkHead (id : DeviceId) (cw : RegionId) : Device :=
  { Build.device id .pedestrianSignal [] with
      governsCrossing := some [cw], pedState := some .walk, uncovered := some true, inoperative := some false }
/-- A traffic signal head governing lane `l`, uncovered, operative, circular green; it directs no crosswalk. -/
def greenHead (id : DeviceId) (l : RegionId) : Device :=
  { Build.signal id [l] [.circularGreen] with
      governsCrossing := some [], uncovered := some true, inoperative := some false }
/-- A school crossing guard directing stop to lane 101. -/
def guard : Device :=
  { Build.device 210 .humanDirection [101] with humanRole := some .schoolCrossingGuard, humanIndication := some .stop }

-- ---------------------------------------------------------------------------------------------
-- Road users
-- ---------------------------------------------------------------------------------------------
def car (pos heading : Vec) (speed accel : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] pos heading speed (m 2, m 1, cm 75))
    fun k => { k with accelLongitudinal := some accel }
def walker (cls : List RoadUserClass) (pos heading : Vec) (speed : Q) : RoadUser :=
  Build.user 2 cls pos heading speed (cm 30, cm 30, cm 90)
def ped : List RoadUserClass := [.pedestrian]
def caned : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

/-- p standing in the crosswalk on lane 101. -/
def standing (cls : List RoadUserClass) (_k : Nat) : RoadUser := walker cls (m 20, m (-2)) Build.north (mps 0)

/-- s at 12 m/s, constant, x = 2 + 3k (0.25 s samples). -/
def approachCar (k : Nat) : RoadUser :=
  car (Q.add (m 2) (Q.mul (m 3) (Q.ofInt k)), m (-2)) Build.east (mps 12) (Units.metresPerSecondSq 0)

def brakeX : List Int := [80, 620, 1040, 1340, 1520, 1580, 1580]
def brakeV : List Int := [1200, 960, 720, 480, 240, 0, 0]
def brakeA : List Int := [-480, -480, -480, -480, -480, 0, 0]
/-- s braking at 4.8 m/s² from 12 m/s to a halt at x = 15.8 (0.5 s samples). -/
def brakingCar (k : Nat) : RoadUser :=
  car (cm (brakeX.getD k 1580), m (-2)) Build.east (cmps (brakeV.getD k 0)) (cmps2 (brakeA.getD k 0))

/-- s at rest at x = 15.9, front 17.9, short of the crosswalk. -/
def haltedCar : RoadUser := car (cm 1590, m (-2)) Build.east (mps 0) (Units.metresPerSecondSq 0)

/-- s at 12 m/s, constant, x = −106 + 6k (0.5 s samples). -/
def longDriveCar (k : Nat) : RoadUser :=
  car (Q.add (m (-106)) (Q.mul (m 6) (Q.ofInt k)), m (-2)) Build.east (mps 12) (Units.metresPerSecondSq 0)

def proceedX : List Int := [1200, 1200, 1300]
def proceedV : List Int := [0, 0, 400]
def proceedA : List Int := [0, 0, 800]
/-- s at rest at x = 12, then moving off at 4 m/s, accelerating (0.5 s samples). -/
def proceedCar (k : Nat) : RoadUser :=
  car (cm (proceedX.getD k 1300), m (-2)) Build.east (cmps (proceedV.getD k 400)) (cmps2 (proceedA.getD k 800))

-- ---------------------------------------------------------------------------------------------
-- Trace shapes
-- ---------------------------------------------------------------------------------------------
def approachTrace (p : Nat → RoadUser) (ss : List Structure) (ds : List Device := []) : Trace :=
  Build.trace 6 0 (Units.milliseconds 250) fun k t => Build.scene t (some 1) [approachCar k, p k] ss ds

def brakingTrace (p : Nat → RoadUser) (ss : List Structure) (ds : List Device := []) : Trace :=
  Build.trace 7 0 (Units.milliseconds 500) fun k t => Build.scene t (some 1) [brakingCar k, p k] ss ds

/-- s at rest; p walks north at 0.25 m/s at x = 18.4 within the crosswalk on lane 101. -/
def haltedTrace (cls : List RoadUserClass) (ds : List Device := []) : Trace :=
  Build.trace 21 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [haltedCar, walker cls (cm 1840, mm (-4200 + 125 * (k : Int))) Build.north (cmps 25)] base ds

-- ---------------------------------------------------------------------------------------------
-- Planned witnesses
-- ---------------------------------------------------------------------------------------------

/-- `forbid` (violated): Unsignalled marked crosswalk c across two-lane highway h; p walks within c on the lane of s's direction; s approaches in that lane at 12 m/s with constant speed, closest approach to p within the horizon at a centre distance below the clearance. -/
def forbidTrace : Trace := approachTrace (standing ped) base

/-- `permit` (compliant): As forbid, but s decelerates and halts short of c until p has left s's half. -/
def permitTrace : Trace := brakingTrace (standing ped) base

/-- `idle` (not_applicable): As forbid, but a pedestrian head directing crossing on c is uncovered, operative and shows walk, so a stop-and-go signal is in operation for c. -/
def idleTrace : Trace := approachTrace (standing ped) base [walkHead 200 103]

/-- `blind` (unknown): As forbid, but whether p's footprint overlaps c or a lane is not recorded. -/
def blindTrace : Trace := approachTrace (standing ped) base

/-- `branch_1` (violated): s turns right at an unsignalled intersection from a lane that leads into lane l2 of the cross highway h; p is within the crosswalk across h on the lane of l2's direction; s keeps its turning speed toward a closest approach below the clearance within the horizon. -/
def branch_1Trace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (Q.add (m (-9)) (Q.mul (cm 240) (Q.ofInt k)), Q.sub (m (-2)) (Q.mul (cm 320) (Q.ofInt k)))
            (frac 3 5, frac (-4) 5) (mps 8) (Units.metresPerSecondSq 0)
      , walker ped (m (-2), m (-10)) Build.north (mps 0) ]
      turnScene []

/-- `branch_2` (not_applicable): As forbid, but a pedestrian overpass is provided at the crossing point, p is on the roadway at that point and s approaches it in conflict: the case conflict_with_vehicle_on_highway of NRS_484B_287_1b holds for p. -/
def branch_2Trace : Trace := approachTrace (standing ped) (base ++ [overpass])

/-- `branch_3` (not_applicable): p stands within c on the far half (lanes opposed to s's direction) and s, travelling at 12 m/s, does not approach p within the horizon below the clearance. -/
def branch_3Trace : Trace :=
  approachTrace (fun _ => walker ped (m 20, m 2) Build.north (mps 0)) base

/-- `branch_4` (violated): p, within c on the far half (lane 102 only), walks south toward s's half at
    0.5 m/s; s keeps 12 m/s, closest approach below the clearance within the horizon: the opposite-half
    danger limb alone makes the rule apply. -/
def branch_4Trace : Trace :=
  approachTrace (fun k => walker ped (m 20, mm (1000 - 125 * (k : Int))) Build.south (cmps 50)) base

/-- `branch_5` (violated): one-way highway with no lanes recorded: p and s overlap the same one-way
    roadway (the whole highway is the half); s keeps 12 m/s toward p. -/
def branch_5Trace : Trace := approachTrace (standing ped) oneWayScene

/-- `branch_6` (compliant): s at rest short of the crosswalk while p walks within it on s's half,
    their centres approaching below the clearance within the horizon: being at rest yields. -/
def branch_6Trace : Trace := haltedTrace ped

/-- `branch_7` (violated): s turns right from lane 122 (leading into southbound lane 123 of h);
    p stands within crosswalk 125 on the northbound lane 124, the opposite half of h from the lane s
    turns onto; s keeps 8 m/s, heading (0.8, −0.6), toward a closest approach below the clearance. -/
def branch_7Trace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car (Q.add (m (-9)) (Q.mul (cm 320) (Q.ofInt k)), Q.sub (m (-2)) (Q.mul (cm 240) (Q.ofInt k)))
            (frac 4 5, frac (-3) 5) (mps 8) (Units.metresPerSecondSq 0)
      , walker ped (m 1, m (-10)) Build.north (mps 0) ]
      turnScene []

/-- `no_effect_1_target` (not_applicable): p crosses h mid-block outside every crosswalk in front of s on a road with no signal: NRS_484B_287_1a applies to p, this node does not (p is in no crosswalk). -/
def no_effect_1_targetTrace : Trace :=
  approachTrace (fun k => walker ped (m 40, mm (-3000 + 250 * (k : Int))) Build.north (mps 1)) base

/-- `no_effect_1_node` (compliant): p crosses within an unsignalled crosswalk on s's half while s approaches and halts before it: this node applies; NRS_484B_287_1a does not (p is within a crosswalk). -/
def no_effect_1_nodeTrace : Trace := brakingTrace (standing ped) base

/-- `no_effect_2_complied` (compliant): Between two adjacent intersections whose signals operate, p crosses within a marked mid-block crosswalk with no signal of its own, on s's half; s halts before it. -/
def no_effect_2_compliedTrace : Trace :=
  brakingTrace (standing ped) twoSignalScene [greenHead 201 112, greenHead 202 113]

/-- `no_effect_2_broken` (not_applicable): Between the same intersections p crosses outside the marked crosswalk in front of s, which brakes. -/
def no_effect_2_brokenTrace : Trace :=
  brakingTrace (fun k => walker ped (m 40, mm (-3000 + 500 * (k : Int))) Build.north (mps 1))
    twoSignalScene [greenHead 201 112, greenHead 202 113]

/-- `no_effect_3_complied` (compliant): At an unsignalled intersection p crosses along its crosswalk on s's half; s halts before it. -/
def no_effect_3_compliedTrace : Trace :=
  brakingTrace (fun k => walker ped (cm 2020, mm (-3000 + 125 * (k : Int))) Build.north (cmps 25)) isectScene

/-- p walking diagonally through the intersection's middle at 1 m/s, heading (20/29, 21/29). -/
def diagonalWalker (k : Nat) : RoadUser :=
  walker ped (Q.add (m 26) (Q.mul (Q.ofInt k) (frac 10 29)), Q.mul (Q.ofInt k) (frac 21 58))
    (frac 20 29, frac 21 29) (mps 1)

/-- `no_effect_3_broken` (not_applicable): At the same intersection p crosses diagonally through its middle, overlapping no crosswalk, while s approaches and brakes. -/
def no_effect_3_brokenTrace : Trace := brakingTrace diagonalWalker isectScene

/-- `no_effect_4_target` (not_applicable): At an intersection whose operating pedestrian heads authorize diagonal crossing, p crosses diagonally under walk while s waits: NRS_484B_287_1e applies to p, this node does not (signals in operation). -/
def no_effect_4_targetTrace : Trace :=
  Build.trace 7 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) [haltedCar, diagonalWalker k] (isectScene ++ [crossDiag]) [walkHead 203 107]

/-- `no_effect_4_node` (compliant): p crosses within an unsignalled crosswalk on s's half where no device authorizes a diagonal crossing; s halts: this node applies, NRS_484B_287_1e does not. -/
def no_effect_4_nodeTrace : Trace := haltedTrace ped

/-- `no_effect_5_complied` (compliant): p, carrying a white cane (ru.pedestrian_with_white_cane_or_guide_animal), crosses within an unsignalled crosswalk on s's half; s halts before the crosswalk. -/
def no_effect_5_compliedTrace : Trace := haltedTrace caned

/-- `no_effect_5_broken` (violated): As complied, but s drives on at constant speed toward a closest approach to p below the clearance within the horizon. -/
def no_effect_5_brokenTrace : Trace := approachTrace (standing caned) base

/-- `no_effect_6_complied` (compliant): p, carrying a white cane, is within an unsignalled crosswalk in s's path ahead on s's half; s comes to a full stop. -/
def no_effect_6_compliedTrace : Trace := haltedTrace caned

/-- `no_effect_6_broken` (violated): As complied, but s does not stop and keeps its speed toward a closest approach below the clearance within the horizon. -/
def no_effect_6_brokenTrace : Trace := approachTrace (standing caned) base

/-- `no_effect_7_complied` (compliant): p, carrying a white cane, crosses within an unsignalled crosswalk on s's half; s halts and waits until p is clear. -/
def no_effect_7_compliedTrace : Trace := haltedTrace caned

/-- `no_effect_7_broken` (violated): As complied, but after halting s proceeds at speed while p is still in front of it, toward a closest approach below the clearance within the horizon. -/
def no_effect_7_brokenTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) [proceedCar k, standing caned k] base []

/-- `no_effect_8_complied` (compliant): A school crossing guard governing s's lane directs stop while p crosses within the unsignalled crosswalk on s's half; s halts. -/
def no_effect_8_compliedTrace : Trace := haltedTrace ped [guard]

/-- `no_effect_8_broken` (violated): As complied, but s drives on without slowing toward a closest approach to p below the clearance within the horizon. -/
def no_effect_8_brokenTrace : Trace :=
  Build.trace 21 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) [longDriveCar k, standing ped k] base [guard]

/-- `no_effect_9_complied` (compliant): After halting at the guard's stop, s stays at rest while p crosses within the unsignalled crosswalk on s's half. -/
def no_effect_9_compliedTrace : Trace := haltedTrace ped [guard]

/-- `no_effect_9_broken` (violated): After halting at the guard's stop, s moves off at speed toward p, still on s's half, closest approach below the clearance within the horizon. -/
def no_effect_9_brokenTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) [proceedCar k, standing ped k] base [guard]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1), ("p", 2)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .compliant
  , witness "no_effect_2_complied" no_effect_2_compliedTrace .compliant
  , witness "no_effect_2_broken" no_effect_2_brokenTrace .notApplicable
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .notApplicable
  , witness "no_effect_4_target" no_effect_4_targetTrace .notApplicable
  , witness "no_effect_4_node" no_effect_4_nodeTrace .compliant
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .violated
  , witness "no_effect_6_complied" no_effect_6_compliedTrace .compliant
  , witness "no_effect_6_broken" no_effect_6_brokenTrace .violated
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .violated
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .violated
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .violated ]

end TrafficSpecWitness.NRS_484B_283_1a
