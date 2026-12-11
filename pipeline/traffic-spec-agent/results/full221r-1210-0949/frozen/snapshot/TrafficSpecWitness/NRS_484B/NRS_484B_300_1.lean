/-
  Witnesses for NRS_484B_300_1.

  One static map serves every witness: a four-leg junction X (region 100, x ∈ [0, 20],
  y ∈ [-10, 10]) on an east-west highway 1 and a north-south highway 2.
    west leg:  eastbound approach lanes 10 (y ∈ [-5, 0], ordinal 1 of 2) and 11 (y ∈ [-10, -5],
               ordinal 2 of 2), both entering X; westbound exit lane 18; stop line 22
               (x ∈ [-6, -5]) and crosswalk 21 (x ∈ [-4, 0]) marking 10 and 11.
    east leg:  westbound approach lane 12 (enters X); eastbound exit lane 13.
    north leg: northbound exit lane 14 (x ∈ [10, 20]); southbound approach lane 15 (x ∈ [0, 10]);
               crosswalk 20 (y ∈ [10, 14]) marking 15.
    south leg: southbound exit lane 16 (x ∈ [0, 10]); northbound approach lane 17 (x ∈ [10, 20]);
               crosswalk 23 (y ∈ [-14, -10]) marking 17.
  Signal head 50 governs lanes 10, 11 and X; 52 governs lane 15 and directs crossing on
  crosswalk 20; 53 governs lane 17; lane control signal 60 hangs over lane 10 at (-5, -2.5).
  The subject s is track 1: a car (half extents 2 m × 1 m) or, in the disjoint `_target`
  witnesses, a pedestrian. Other road users are track 2.

  The rule-set operator ranges over the witness's own member rules (`setMembers`), small rules
  declaring the device-instruction purpose: yield to a road user on a collision course (W_yield),
  no entry to the junction from a lane under a red signal (W_redStop), at rest in a lane under a red
  X (W_redX), the arrow's path (W_leftPath, W_straightPath) and staying on the highway (W_onHighway).
  Their magnitudes (3 s, 2 m, 3 m/s², 15 m, -10 m, 2 s) are the witnesses' own and appear nowhere
  in the rule.

  Movement witnesses (arrows) sample every 50 ms, so a heading change integrated over the
  junction is sampled finely; the others every 0.5 s or 1 s. Every conflict a `broken` witness
  shows is an exact collision course (closest approach 0 m within 1 s) with s neither at rest nor
  braking; every `complied` witness has s braking at 8 m/s² or at rest whenever another road user
  is present.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_300_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_300_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def sp (n : Int) : Q := Units.metresPerSecond n
def spc (n : Int) : Q := Q.mk' n 100
def acc (n : Int) : Q := Units.metresPerSecondSq n
def dps (n : Int) : Q := Units.degrees n

-- Binders ↦ tracks: s ↦ 1

-- ---------------------------------------------------------------------------------------------
-- Headings
-- ---------------------------------------------------------------------------------------------
def east : Vec := Build.east
def west : Vec := Build.west
def north : Vec := Build.north
def south : Vec := Build.south
def hdg (a b : Int) (c : Nat) : Vec := (Units.ratio a c, Units.ratio b c)
/-- Left-turn headings (east → north) and right-turn headings (east → south). -/
def hL1 : Vec := hdg 24 7 25
def hL2 : Vec := hdg 4 3 5
def hL3 : Vec := hdg 3 4 5
def hL4 : Vec := hdg 7 24 25
def hR1 : Vec := hdg 24 (-7) 25
def hR2 : Vec := hdg 4 (-3) 5
def hR3 : Vec := hdg 3 (-4) 5
def hR4 : Vec := hdg 7 (-24) 25

-- ---------------------------------------------------------------------------------------------
-- The map
-- ---------------------------------------------------------------------------------------------
def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def world : List Structure :=
  [ Build.rect 1 .highway (m (-100)) (m (-10)) (m 120) (m 10)
  , Build.rect 2 .highway (m 0) (m (-100)) (m 20) (m 120)
  , { Build.rect 100 .intersection (m 0) (m (-10)) (m 20) (m 10) with ways := some [1, 2] }
  , { Build.lane 10 (box (m (-100)) (m (-5)) (m 0) (m 0)) east (right := some 11)
        (ordinal := some 1) (count := some 2) (enters := some 100) with ways := some [1] }
  , { Build.lane 11 (box (m (-100)) (m (-10)) (m 0) (m (-5))) east (left := some 10)
        (ordinal := some 2) (count := some 2) (enters := some 100) with ways := some [1] }
  , { Build.lane 12 (box (m 20) (m 0) (m 120) (m 10)) west
        (ordinal := some 1) (count := some 1) (enters := some 100) with ways := some [1] }
  , { Build.lane 13 (box (m 20) (m (-10)) (m 120) (m 0)) east
        (ordinal := some 1) (count := some 1) (entersNone := true) with ways := some [1] }
  , { Build.lane 14 (box (m 10) (m 10) (m 20) (m 120)) north
        (ordinal := some 1) (count := some 1) (entersNone := true) with ways := some [2] }
  , { Build.lane 15 (box (m 0) (m 10) (m 10) (m 120)) south
        (ordinal := some 1) (count := some 1) (enters := some 100) with ways := some [2] }
  , { Build.lane 16 (box (m 0) (m (-100)) (m 10) (m (-10))) south
        (ordinal := some 1) (count := some 1) (entersNone := true) with ways := some [2] }
  , { Build.lane 17 (box (m 10) (m (-100)) (m 20) (m (-10))) north
        (ordinal := some 1) (count := some 1) (enters := some 100) with ways := some [2] }
  , { Build.lane 18 (box (m (-100)) (m 0) (m 0) (m 10)) west
        (ordinal := some 1) (count := some 1) (entersNone := true) with ways := some [1] }
  , { Build.rect 20 .crosswalk (m 0) (m 10) (m 20) (m 14) with
        entranceOf := [15], entranceObserved := true, ways := some [2], marked := some true }
  , { Build.rect 21 .crosswalk (m (-4)) (m (-10)) (m 0) (m 10) with
        entranceOf := [10, 11], entranceObserved := true, ways := some [1], marked := some true }
  , { Build.rect 22 .stopLine (m (-6)) (m (-10)) (m (-5)) (m 0) with
        entranceOf := [10, 11], entranceObserved := true, markedBy := some .pavement }
  , { Build.rect 23 .crosswalk (m 0) (m (-14)) (m 20) (m (-10)) with
        entranceOf := [17], entranceObserved := true, ways := some [2], marked := some true }
  , { Build.rect 24 .drivewayOrAlleyEntrance (m (-10)) (m (-13)) (m (-6)) (m (-10)) with
        entranceKind := some .driveway, privateWay := some true } ]

-- ---------------------------------------------------------------------------------------------
-- Devices
-- ---------------------------------------------------------------------------------------------
/-- The west approach's signal head: lanes 10, 11 and the junction. -/
def sigW (shows : List SignalIndication) : Device := Build.signal 50 [10, 11, 100] shows
/-- The north approach's head, which also directs crossing on crosswalk 20. -/
def sigN (shows : List SignalIndication) : Device :=
  { Build.signal 52 [15] shows with governsCrossing := some [20] }
def sigS (shows : List SignalIndication) : Device := Build.signal 53 [17] shows
/-- A lane control signal over lane 10, at (-5, -2.5). -/
def lcs (st : LaneControlState) : Device :=
  { Build.device 60 .laneControlSignal [10] (some (m (-5), cm (-250))) with laneControl := some st }
/-- A pedestrian head showing walk over crosswalk 23. -/
def pedSigS : Device :=
  { Build.device 55 .pedestrianSignal [] with pedState := some .walk, governsCrossing := some [23] }
def police : Device :=
  { Build.device 70 .humanDirection [10, 100] (some (m 10, m 0)) with
      humanRole := some .policeOfficer, humanIndication := some .proceed }
def regSign : Device :=
  { Build.sign 80 .regulatorySign [10] with code := some .noUTurn, conditions := some {} }
def pedSigLane : Device :=
  { Build.device 81 .pedestrianSignal [10] with pedState := some .dontWalkSteady }

-- ---------------------------------------------------------------------------------------------
-- Road users
-- ---------------------------------------------------------------------------------------------
structure Pose where
  pos : Vec
  hd : Vec
  sp : Q
  acc : Q := Q.zero
  yaw : Q := Q.zero

def P (x y : Q) (hd : Vec) (s : Q) (a : Q := Q.zero) (yaw : Q := Q.zero) : Pose :=
  { pos := (x, y), hd := hd, sp := s, acc := a, yaw := yaw }

def car (track : TrackId) (p : Pose) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] p.pos p.hd p.sp (m 2, m 1, m 1)) fun k =>
    { k with accelLongitudinal := some p.acc, yawRate := some p.yaw }

def pedU (track : TrackId) (p : Pose) : RoadUser :=
  Build.user track [.pedestrian] p.pos p.hd p.sp (cm 30, cm 30, m 1)

def pick (xs : List Pose) (k : Nat) : Pose :=
  xs.getD k (xs.getLastD (P (m 0) (m 0) east (sp 0)))

def pickD (xs : List (List SignalIndication)) (k : Nat) : List SignalIndication :=
  xs.getD k (xs.getLastD [])

-- ---------------------------------------------------------------------------------------------
-- Member rules of the device-instruction purpose (the set `lawful` ranges over here)
-- ---------------------------------------------------------------------------------------------
def vs : Arg := .var "s"
def vo : Arg := .var "o"
def occ (x : Arg) (r : String) : Formula := .atom "rel_occupies" [x, .var r] []
def atRest : Formula := .cmp (.measure "kin_speed" [vs]) .le (.lit Q.zero .metrePerSecond)
def braking : Formula := .cmp (.measure "kin_accel_longitudinal" [vs]) .le (.lit (acc (-3)) .metrePerSecondSq)
def horizon : Term := .lit (Units.seconds 3) .second
def onCollision : Formula :=
  .and (.derived "prim_closest_approach_within" [vs, vo] [horizon])
       (.cmp (.quantity "prim_closest_approach_distance" [vs, vo] [horizon]) .lt (.lit (m 2) .metre))

def member (id : String) (app obl : Formula) : Rule :=
  { id := id, laws := [], binders := [{ name := "s", cls := .tt }],
    applicability := app, obligation := obl, purposes := [.deviceInstruction] }

/-- Yield: with every other road user, s is at rest, braking, or on no collision course. -/
def wYield : Rule :=
  member "W_yield" .tt
    (.forallUser "o" (.implies (.not (.same vo vs)) (.or atRest (.or braking (.not onCollision)))))

/-- A lane s occupies is governed by a signal head showing circular red: s does not enter the junction. -/
def wRedStop : Rule :=
  member "W_redStop"
    (.existsDevice (.lit "traffic_signal") "g"
      (.and (.atom "dev_traffic_signal_shows" [.var "g", .lit "circular_red"] [])
            (.existsRegion (.lit "lane") "l" (.and (.atom "dev_governs" [.var "g", .var "l"] []) (occ vs "l")))))
    (.not (.existsRegion (.lit "intersection") "x" (occ vs "x")))

/-- A lane s occupies is under a lane control signal showing red X: s is at rest. -/
def wRedX : Rule :=
  member "W_redX"
    (.existsDevice (.lit "lane_control_signal") "g"
      (.and (.atom "dev_lane_control_signal_state" [.var "g", .lit "red_x"] [])
            (.existsRegion (.lit "lane") "l" (.and (.atom "dev_governs" [.var "g", .var "l"] []) (occ vs "l")))))
    atRest

/-- Under the left arrow, s keeps to the turning path (never east of x = 15 m). -/
def wLeftPath : Rule :=
  member "W_leftPath" .tt (.cmp (.measure "kin_position" [vs, .lit "x"]) .le (.lit (m 15) .metre))

/-- Under the straight arrow, s keeps to the through path (never south of y = -10 m). -/
def wStraightPath : Rule :=
  member "W_straightPath" .tt (.cmp (.measure "kin_position" [vs, .lit "y"]) .ge (.lit (m (-10)) .metre))

/-- s has not left the highway in the last 2 s. -/
def wOnHighway : Rule :=
  member "W_onHighway" .tt
    (.not (.onceWithin .time (.lit (Units.seconds 2) .second) "s"
      (.not (.existsRegion (.lit "highway") "h" (occ vs "h")))))

-- ---------------------------------------------------------------------------------------------
-- Trace builders
-- ---------------------------------------------------------------------------------------------
def dtMove : Q := Units.milliseconds 50
def dtHalf : Q := Units.milliseconds 500
def dtOne : Q := Units.seconds 1

/-- s (a car) along `path`, others along their paths, devices per instant. -/
def mkTrace (dt : Q) (path : List Pose) (others : Nat → List RoadUser) (devs : Nat → List Device)
    (intents : List DeclaredIntent := []) (asms : List (AsmId × Bool) := []) : Trace :=
  Build.trace path.length 0 dt fun k t =>
    Build.scene t (some 1) (car 1 (pick path k) :: others k) world (devs k)
      (assumptions := asms) (intents := intents)

/-- s a pedestrian along `path`. -/
def mkPedTrace (path : List Pose) (devs : List Device) : Trace :=
  Build.trace path.length 0 dtHalf fun k t =>
    Build.scene t (some 1) [pedU 1 (pick path k)] world devs

def noOthers : Nat → List RoadUser := fun _ => []

-- Paths of s ------------------------------------------------------------------------------------
/-- Lane 10, left turn into lane 14 (50 ms): five 18° steps, 90° in all; enters X at k1, leaves at k7. -/
def leftTurn : List Pose :=
  [ P (m (-8)) (cm (-250)) east (sp 10)
  , P (m (-1)) (cm (-250)) east (sp 10)
  , P (m 4) (cm (-150)) hL1 (sp 10) (yaw := dps 360)
  , P (m 8) (cm 50) hL2 (sp 10) (yaw := dps 360)
  , P (m 11) (cm 350) hL3 (sp 10) (yaw := dps 360)
  , P (m 13) (m 7) hL4 (sp 10) (yaw := dps 360)
  , P (m 14) (m 11) north (sp 10) (yaw := dps 360)
  , P (m 14) (m 16) north (sp 10)
  , P (m 14) (m 22) north (sp 10) ]

/-- Lane `y`, straight through X (50 ms): enters at k1, leaves at k5. -/
def straight (y : Q) : List Pose :=
  [ P (m (-8)) y east (sp 10), P (m (-1)) y east (sp 10), P (m 5) y east (sp 10)
  , P (m 11) y east (sp 10), P (m 17) y east (sp 10), P (m 23) y east (sp 10), P (m 29) y east (sp 10) ]

/-- Lane 11, right turn into lane 16 (50 ms): five -18° steps; enters at k1, leaves at k7. -/
def rightTurn : List Pose :=
  [ P (m (-8)) (cm (-750)) east (sp 10)
  , P (m (-1)) (cm (-750)) east (sp 10)
  , P (m 2) (cm (-750)) hR1 (sp 10) (yaw := dps (-360))
  , P (m 4) (m (-8)) hR2 (sp 10) (yaw := dps (-360))
  , P (m 5) (m (-9)) hR3 (sp 10) (yaw := dps (-360))
  , P (cm 550) (m (-10)) hR4 (sp 10) (yaw := dps (-360))
  , P (m 6) (m (-11)) south (sp 10) (yaw := dps (-360))
  , P (m 6) (m (-16)) south (sp 10)
  , P (m 6) (m (-22)) south (sp 10) ]

/-- Movement under the west head showing `disp` throughout. -/
def moveTrace (path : List Pose) (disp : List SignalIndication) : Trace :=
  mkTrace dtMove path noOthers (fun _ => [sigW disp])

-- Left turn across an oncoming car in X (0.5 s) ---------------------------------------------------
def oncoming : List Pose :=
  [ P (cm 2050) (m 7) west (sp 6), P (m 19) (m 7) west (sp 6)
  , P (cm 1750) (m 7) west (sp 6), P (m 16) (m 7) west (sp 6) ]
/-- s does not slow; at k3 it heads (0.6, 0.8) at 10 m/s from (4, -1): it meets the car at (10, 7) in 1 s. -/
def carTurnBroken : List Pose :=
  [ P (m (-11)) (cm (-250)) east (sp 10), P (m (-6)) (cm (-250)) east (sp 10)
  , P (m (-1)) (cm (-250)) east (sp 10), P (m 4) (m (-1)) hL3 (sp 10) ]
/-- s brakes at 8 m/s² and halts at the junction's edge. -/
def carTurnComplied : List Pose :=
  [ P (m (-11)) (cm (-250)) east (sp 10) (acc (-8)), P (m (-7)) (cm (-250)) east (sp 6) (acc (-8))
  , P (m (-2)) (cm (-250)) east (sp 2) (acc (-8)), P (m (-1)) (cm (-250)) east (sp 0) ]
def carTurnTrace (path : List Pose) (disps : List (List SignalIndication)) : Trace :=
  mkTrace dtHalf path (fun k => [car 2 (pick oncoming k)]) (fun k => [sigW (pickD disps k)])

-- Left turn across a pedestrian on crosswalk 20 (0.5 s) ---------------------------------------------
def walkerN : List Pose :=
  [ P (cm 1875) (m 12) west (spc 150), P (m 18) (m 12) west (spc 150), P (cm 1725) (m 12) west (spc 150)
  , P (cm 1650) (m 12) west (spc 150), P (cm 1575) (m 12) west (spc 150) ]
/-- s does not slow; at k4 it heads north at 10 m/s from (15, 7): it meets the walker at (15, 12) in 0.5 s. -/
def pedTurnBroken : List Pose :=
  [ P (m (-11)) (cm (-250)) east (sp 10), P (m (-6)) (cm (-250)) east (sp 10)
  , P (m (-1)) (cm (-250)) east (sp 10), P (m 8) (m 1) hL3 (sp 10), P (m 15) (m 7) north (sp 10) ]
def pedTurnComplied : List Pose :=
  [ P (m (-11)) (cm (-250)) east (sp 10) (acc (-8)), P (m (-6)) (cm (-250)) east (sp 8) (acc (-8))
  , P (m (-1)) (cm (-250)) east (sp 6) (acc (-8)), P (m 6) (m 0) hL3 (sp 2) (acc (-8))
  , P (m 7) (m 1) hL3 (sp 0) ]
def pedTurnTrace (path : List Pose) (disps : List (List SignalIndication)) : Trace :=
  mkTrace dtHalf path (fun k => [pedU 2 (pick walkerN k)]) (fun k => [sigW (pickD disps k)])

-- Straight across a pedestrian in X (0.5 s) ---------------------------------------------------------
def walkerX : List Pose :=
  [ P (m 9) (cm (-550)) north (spc 150), P (m 9) (cm (-475)) north (spc 150)
  , P (m 9) (m (-4)) north (spc 150), P (m 9) (cm (-325)) north (spc 150) ]
def straightPedBroken : List Pose :=
  [ P (m (-11)) (cm (-250)) east (sp 10), P (m (-6)) (cm (-250)) east (sp 10)
  , P (m (-1)) (cm (-250)) east (sp 10), P (m 4) (cm (-250)) east (sp 10) ]
def straightPedComplied : List Pose :=
  [ P (m (-11)) (cm (-250)) east (sp 10) (acc (-8)), P (m (-6)) (cm (-250)) east (sp 7) (acc (-8))
  , P (m (-3)) (cm (-250)) east (sp 3) (acc (-8)), P (m (-2)) (cm (-250)) east (sp 0) ]
def straightPedTrace (path : List Pose) : Trace :=
  mkTrace dtHalf path (fun k => [pedU 2 (pick walkerX k)])
    (fun k => [sigW (pickD [[.circularRed], [.greenArrow .straight]] k)])

-- Lane control signals (0.5 s) --------------------------------------------------------------------
def lane10Run : List Pose :=
  [ P (m (-30)) (cm (-250)) east (sp 10), P (m (-25)) (cm (-250)) east (sp 10), P (m (-20)) (cm (-250)) east (sp 10) ]
def lane11Run : List Pose :=
  [ P (m (-30)) (cm (-750)) east (sp 10), P (m (-25)) (cm (-750)) east (sp 10), P (m (-20)) (cm (-750)) east (sp 10) ]

-- ---------------------------------------------------------------------------------------------
-- The planned scenes
-- ---------------------------------------------------------------------------------------------
/-- `forbid` (violated): s, a car, drives on in a lane over which a lane control signal displays red_x, breaking the device-instruction rule of that indication; no officer directs traffic. -/
def forbidTrace : Trace :=
  mkTrace dtHalf lane10Run noOthers (fun _ => [sigW [.circularGreen], lcs .redX])

/-- `permit` (compliant): s drives in a lane over which a lane control signal displays green_down_arrow and every device-instruction rule engaged for it is complied with. s passes under the gantry: at k0 the signal is ahead of it (the lane-use permission holds), from k1 behind it. -/
def permitTrace : Trace :=
  mkTrace dtHalf
    [ P (m (-12)) (cm (-250)) east (sp 10), P (m (-3)) (cm (-250)) east (sp 10), P (m 3) (cm (-250)) east (sp 10) ]
    noOthers (fun _ => [sigW [.circularGreen], lcs .greenDownArrow])

/-- `idle` (not_applicable): A police officer stands in the intersection directing traffic over the lane s occupies; s follows the officer's indication (proceed) through the head's red. -/
def idleTrace : Trace :=
  mkTrace dtHalf
    [ P (m (-12)) (cm (-250)) east (sp 10), P (m (-6)) (cm (-250)) east (sp 10)
    , P (m (-1)) (cm (-250)) east (sp 10), P (m 5) (cm (-250)) east (sp 10) ]
    noOthers (fun _ => [sigW [.circularRed], police])

/-- `blind` (unknown): As in forbid, but whether a person directing traffic governs the lane s occupies is not observed. -/
def blindTrace : Trace := forbidTrace

-- ---------------------------------------------------------------------------------------------
-- No-effect scenes
-- ---------------------------------------------------------------------------------------------
def red : List SignalIndication := [.circularRed]
def green : List SignalIndication := [.circularGreen]
def arrowL : List SignalIndication := [.greenArrow .left]
def fyaL : List SignalIndication := [.flashingYellowArrow .left]
def redArrowL : List SignalIndication := [.circularRed, .greenArrow .left]

/-- `no_effect_1_complied` (compliant): s turns left under a circular green and halts for an oncoming car in the intersection. -/
def no_effect_1_compliedTrace : Trace := carTurnTrace carTurnComplied [red, green]
/-- `no_effect_1_broken` (violated): s cuts across close in front of an oncoming car in the intersection without slowing. -/
def no_effect_1_brokenTrace : Trace := carTurnTrace carTurnBroken [red, green]

/-- s, a pedestrian, crosses crosswalk 20 westward. -/
def walkerS : List Pose :=
  [ P (m 15) (m 12) west (spc 150), P (cm 1425) (m 12) west (spc 150), P (cm 1350) (m 12) west (spc 150) ]
/-- s, a car, straight through X with no one near (0.5 s). -/
def throughRun : List Pose :=
  [ P (m (-11)) (cm (-250)) east (sp 10), P (m (-6)) (cm (-250)) east (sp 10), P (m (-1)) (cm (-250)) east (sp 10)
  , P (m 4) (cm (-250)) east (sp 10), P (m 9) (cm (-250)) east (sp 10) ]

/-- `no_effect_2_target` (not_applicable): s is a pedestrian crossing at a crosswalk facing a circular green. -/
def no_effect_2_targetTrace : Trace := mkPedTrace walkerS [sigN green]
/-- `no_effect_2_node` (compliant): s, a car, drives straight through under a circular green with no one near. -/
def no_effect_2_nodeTrace : Trace := mkTrace dtHalf throughRun noOthers (fun _ => [sigW green])

/-- `no_effect_3_complied` (compliant): s turns left under a circular green with a green arrow and halts for a pedestrian in the crosswalk of its exit leg. -/
def no_effect_3_compliedTrace : Trace := pedTurnTrace pedTurnComplied [red, [.circularGreen, .greenArrow .left]]
/-- `no_effect_3_broken` (violated): as above, passing close by the pedestrian without slowing. -/
def no_effect_3_brokenTrace : Trace := pedTurnTrace pedTurnBroken [red, [.circularGreen, .greenArrow .left]]

/-- `no_effect_4_complied` (compliant): s, in a left-turn lane under a green left arrow only, enters the intersection and turns left. -/
def no_effect_4_compliedTrace : Trace := moveTrace leftTurn arrowL
/-- `no_effect_4_broken` (violated): s drives straight through instead. -/
def no_effect_4_brokenTrace : Trace := moveTrace (straight (cm (-250))) arrowL

/-- `no_effect_5_complied` (compliant): s turns left under a green left arrow only and halts for a pedestrian in the crosswalk of its exit leg. -/
def no_effect_5_compliedTrace : Trace := pedTurnTrace pedTurnComplied [arrowL]
/-- `no_effect_5_broken` (violated): s passes close by that pedestrian without slowing. -/
def no_effect_5_brokenTrace : Trace := pedTurnTrace pedTurnBroken [arrowL]

/-- `no_effect_6_target` (not_applicable): s is a pedestrian at a crosswalk facing a green arrow only. -/
def no_effect_6_targetTrace : Trace := mkPedTrace walkerS [sigN arrowL]
/-- `no_effect_6_node` (compliant): s, a car, turns left under a green left arrow with no one near. -/
def no_effect_6_nodeTrace : Trace := moveTrace leftTurn arrowL

/-- `no_effect_7_complied` (compliant): s, under a green straight-through arrow only, drives straight through. -/
def no_effect_7_compliedTrace : Trace := moveTrace (straight (cm (-750))) [.greenArrow .straight]
/-- `no_effect_7_broken` (violated): s turns right instead. -/
def no_effect_7_brokenTrace : Trace := moveTrace rightTurn [.greenArrow .straight]

/-- `no_effect_8_complied` (compliant): s drives straight under a green straight-through arrow and halts for a pedestrian still in the intersection. -/
def no_effect_8_compliedTrace : Trace := straightPedTrace straightPedComplied
/-- `no_effect_8_broken` (violated): s passes close by that pedestrian without slowing. -/
def no_effect_8_brokenTrace : Trace := straightPedTrace straightPedBroken

/-- `no_effect_9_complied` (compliant): the head turns from steady yellow to red; s halts before the stop line. -/
def no_effect_9_compliedTrace : Trace :=
  mkTrace dtHalf
    [ P (m (-15)) (cm (-250)) east (sp 10) (acc (-8)), P (m (-11)) (cm (-250)) east (sp 5) (acc (-8))
    , P (m (-9)) (cm (-250)) east (sp 0), P (m (-9)) (cm (-250)) east (sp 0) ]
    noOthers (fun k => [sigW (pickD [[.circularYellow], red] k)])
/-- `no_effect_9_broken` (violated): s enters the intersection after the red is shown. -/
def no_effect_9_brokenTrace : Trace :=
  mkTrace dtHalf
    [ P (m (-15)) (cm (-250)) east (sp 10), P (m (-8)) (cm (-250)) east (sp 10)
    , P (m (-1)) (cm (-250)) east (sp 10), P (m 5) (cm (-250)) east (sp 10) ]
    noOthers (fun k => [sigW (pickD [[.circularYellow], red] k)])

/-- `no_effect_10_complied` (compliant): s turns left under a flashing yellow left arrow only, with no one near. -/
def no_effect_10_compliedTrace : Trace := moveTrace leftTurn fyaL
/-- `no_effect_10_broken` (violated): s drives straight through under it. -/
def no_effect_10_brokenTrace : Trace := moveTrace (straight (cm (-250))) fyaL

/-- `no_effect_11_complied` (compliant): s turns left under a flashing yellow left arrow and halts for a pedestrian in the crosswalk of its exit leg. -/
def no_effect_11_compliedTrace : Trace := pedTurnTrace pedTurnComplied [fyaL]
/-- `no_effect_11_broken` (violated): s passes close by that pedestrian without slowing. -/
def no_effect_11_brokenTrace : Trace := pedTurnTrace pedTurnBroken [fyaL]

/-- `no_effect_12_complied` (compliant): s turns left under a flashing yellow left arrow and halts for an oncoming car crossing the intersection. -/
def no_effect_12_compliedTrace : Trace := carTurnTrace carTurnComplied [fyaL]
/-- `no_effect_12_broken` (violated): s cuts close in front of the oncoming car without slowing. -/
def no_effect_12_brokenTrace : Trace := carTurnTrace carTurnBroken [fyaL]

/-- s halted 0.25 m short of stop line 22, at rest (1 s). -/
def halted : Pose := P (cm (-825)) (cm (-250)) east (sp 0)
def onLine : Pose := P (cm (-775)) (cm (-250)) east (sp 0)

/-- `no_effect_13_complied` (compliant): s halts 0.25 m before the stop line under circular_red only, rests on it, and moves off with the green. -/
def no_effect_13_compliedTrace : Trace :=
  mkTrace dtOne
    [ P (m (-20)) (cm (-250)) east (sp 8) (acc (-4)), halted, onLine, onLine, onLine
    , P (m (-2)) (cm (-250)) east (sp 5) ]
    noOthers (fun k => [sigW (pickD [red, red, red, red, green] k)])
/-- `no_effect_13_broken` (violated): s passes the stop line under circular_red only without halting and enters the intersection. -/
def no_effect_13_brokenTrace : Trace :=
  mkTrace dtOne
    [ P (m (-20)) (cm (-250)) east (sp 10), P (m (-13)) (cm (-250)) east (sp 10)
    , P (m (-6)) (cm (-250)) east (sp 10), P (m 1) (cm (-250)) east (sp 10) ]
    noOthers (fun _ => [sigW red])

/-- `no_effect_14_complied` (compliant): s, halted at the stop line under circular_red only, stays at rest until the green. -/
def no_effect_14_compliedTrace : Trace :=
  mkTrace dtOne
    [ halted, halted, halted, halted, P (m (-2)) (cm (-250)) east (sp 5), P (m 5) (cm (-250)) east (sp 10) ]
    noOthers (fun k => [sigW (pickD [red, red, red, green] k)])
/-- `no_effect_14_broken` (violated): s, halted at the stop line, drives straight on while the red is still shown. -/
def no_effect_14_brokenTrace : Trace :=
  mkTrace dtOne
    [ halted, halted, P (m (-5)) (cm (-250)) east (sp 4), P (m 1) (cm (-250)) east (sp 6) ]
    noOthers (fun _ => [sigW red])

/-- `no_effect_15_target` (not_applicable): s is a pedestrian at a crosswalk facing circular_red only. -/
def no_effect_15_targetTrace : Trace := mkPedTrace walkerS [sigN red]
/-- `no_effect_15_node` (compliant): s, a car, halts at the stop line under circular_red only and waits for the green. -/
def no_effect_15_nodeTrace : Trace := no_effect_14_compliedTrace

/-- Turn on red from lane 11 (0.5 s): halted 0.25 m short of the stop line, then right into lane 16. -/
def rightOnRed : List Pose :=
  [ P (cm (-825)) (cm (-750)) east (sp 0), P (cm (-825)) (cm (-750)) east (sp 0)
  , P (m (-5)) (cm (-750)) east (sp 3), P (m 1) (m (-8)) hR2 (sp 5)
  , P (m 5) (m (-11)) south (sp 5), P (m 5) (m (-17)) south (sp 5) ]
/-- A walker on crosswalk 23 under a walk indication; at k3 it is on a collision course with s at (5, -11) in 1 s. -/
def walkerSouth : List Pose :=
  [ P (cm 875) (m (-11)) west (spc 150), P (m 8) (m (-11)) west (spc 150), P (cm 725) (m (-11)) west (spc 150)
  , P (cm 650) (m (-11)) west (spc 150), P (cm 575) (m (-11)) west (spc 150), P (m 5) (m (-11)) west (spc 150) ]
def rightIntent : List DeclaredIntent := [{ vehicle := 1, target := 100, values := [("int.right_turn", true)] }]

/-- `no_effect_16_complied` (compliant): s halts in the rightmost lane under circular_red only, declares a right turn onto a two-way street and turns right with no one near. -/
def no_effect_16_compliedTrace : Trace :=
  mkTrace dtHalf rightOnRed noOthers (fun _ => [sigW red, pedSigS]) (intents := rightIntent)
/-- `no_effect_16_broken` (violated): as above, turning close in front of a pedestrian walking under a walk indication, without slowing. -/
def no_effect_16_brokenTrace : Trace :=
  mkTrace dtHalf rightOnRed (fun k => [pedU 2 (pick walkerSouth k)]) (fun _ => [sigW red, pedSigS])
    (intents := rightIntent)

def cityLimits : List (AsmId × Bool) := [("asm.within_city_limits", true)]

/-- The west approach's head governing its two lanes only (not the junction, which lies on the
    cross street's highway too): the cut-through witnesses. -/
def sigWLanes (shows : List SignalIndication) : Device := Build.signal 50 [10, 11] shows

/-- `no_effect_17_complied` (compliant): s, under circular_red only, waits at the stop line and crosses with the green, never leaving the highway. -/
def no_effect_17_compliedTrace : Trace :=
  mkTrace dtOne
    [ P (cm (-825)) (cm (-750)) east (sp 0), P (cm (-825)) (cm (-750)) east (sp 0)
    , P (m (-2)) (cm (-750)) east (sp 5), P (m 5) (cm (-750)) east (sp 10)
    , P (m 12) (cm (-750)) east (sp 10), P (m 25) (cm (-750)) east (sp 10) ]
    noOthers (fun k => if k < 2 then [sigWLanes red, sigN green, sigS green] else [sigWLanes green, sigN red, sigS red])
    (asms := cityLimits)
/-- `no_effect_17_broken` (violated): s, under circular_red only in lane 11, turns off through the
    filling station's driveway entrance 24, crosses its lot (on no highway region) and enters the
    cross street's lane 17 under its green, never entering the intersection (0.5 s). -/
def no_effect_17_brokenTrace : Trace :=
  mkTrace dtHalf
    [ P (m (-12)) (cm (-750)) east (sp 5), P (m (-9)) (cm (-750)) east (sp 5)
    , P (m (-8)) (m (-12)) south (sp 5), P (m (-6)) (m (-20)) east (sp 5)
    , P (m 14) (m (-20)) north (sp 5), P (m 14) (m (-15)) north (sp 5) ]
    noOthers (fun _ => [sigWLanes red, sigN green, sigS green])
    (asms := cityLimits)

/-- `no_effect_18_complied` (compliant): s, under circular red with a green left arrow, enters and turns left. -/
def no_effect_18_compliedTrace : Trace := moveTrace leftTurn redArrowL
/-- `no_effect_18_broken` (violated): s drives straight through under it. -/
def no_effect_18_brokenTrace : Trace := moveTrace (straight (cm (-250))) redArrowL

/-- `no_effect_19_complied` (compliant): s turns left under circular red with a green left arrow and halts for a pedestrian in the crosswalk of its exit leg. -/
def no_effect_19_compliedTrace : Trace := pedTurnTrace pedTurnComplied [redArrowL]
/-- `no_effect_19_broken` (violated): s passes close by that pedestrian without slowing. -/
def no_effect_19_brokenTrace : Trace := pedTurnTrace pedTurnBroken [redArrowL]

/-- `no_effect_20_target` (not_applicable): s is a pedestrian at a crosswalk facing circular red with a green arrow. -/
def no_effect_20_targetTrace : Trace := mkPedTrace walkerS [sigN redArrowL]
/-- `no_effect_20_node` (compliant): s, a car, turns left under circular red with a green left arrow with no one near. -/
def no_effect_20_nodeTrace : Trace := moveTrace leftTurn redArrowL

/-- `no_effect_21_complied` (compliant): s keeps to lane 11, out of lane 10 over which red_x is displayed. -/
def no_effect_21_compliedTrace : Trace :=
  mkTrace dtHalf lane11Run noOthers (fun _ => [sigW green, lcs .redX])
/-- `no_effect_21_broken` (violated): s drives on in lane 10 under the red_x. -/
def no_effect_21_brokenTrace : Trace := forbidTrace

-- ---------------------------------------------------------------------------------------------
-- Branch scenes
-- ---------------------------------------------------------------------------------------------
/-- `branch_1` (not_applicable): s drives in lane 10 with a green_down_arrow lane control signal ahead, closing without slowing on a car stopped in its lane; the lane-use case of NRS 484B.307(12)(a) holds, and this rule does not apply. -/
def branch_1Trace : Trace :=
  mkTrace dtHalf lane10Run (fun _ => [car 2 (P (m (-14)) (cm (-250)) east (sp 0))])
    (fun _ => [sigW green, lcs .greenDownArrow])
/-- `branch_2` (violated): the only official device over lane 10 is a regulatory sign; s drives on under a red_x. -/
def branch_2Trace : Trace := mkTrace dtHalf lane10Run noOthers (fun _ => [regSign, lcs .redX])
/-- `branch_3` (violated): the only official device over lane 10 is a pedestrian signal head; s drives on under a red_x. -/
def branch_3Trace : Trace := mkTrace dtHalf lane10Run noOthers (fun _ => [pedSigLane, lcs .redX])
/-- `branch_4` (not_applicable): no signal head, pedestrian head or regulatory sign governs the lane s occupies (only a lane control signal does). -/
def branch_4Trace : Trace := mkTrace dtHalf lane10Run noOthers (fun _ => [lcs .redX])

def witness (name : String) (τ : Trace) (expected : Verdict) (members : List Rule)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_300_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := members }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated [wRedX]
  , witness "permit" permitTrace .compliant [wRedX, wYield]
  , witness "idle" idleTrace .notApplicable [wRedStop]
  , witness "blind" blindTrace (.unknown []) [wRedX] ["dev.human_direction"]
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant [wYield]
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .violated [wYield]
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable [wYield]
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant [wYield]
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant [wYield]
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .violated [wYield]
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant [wLeftPath]
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .violated [wLeftPath]
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant [wYield]
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .violated [wYield]
  , witness "no_effect_6_target" no_effect_6_targetTrace .notApplicable [wYield]
  , witness "no_effect_6_node" no_effect_6_nodeTrace .compliant [wYield]
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant [wStraightPath]
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .violated [wStraightPath]
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant [wYield]
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .violated [wYield]
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant [wRedStop]
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .violated [wRedStop]
  , witness "no_effect_10_complied" no_effect_10_compliedTrace .compliant [wLeftPath]
  , witness "no_effect_10_broken" no_effect_10_brokenTrace .violated [wLeftPath]
  , witness "no_effect_11_complied" no_effect_11_compliedTrace .compliant [wYield]
  , witness "no_effect_11_broken" no_effect_11_brokenTrace .violated [wYield]
  , witness "no_effect_12_complied" no_effect_12_compliedTrace .compliant [wYield]
  , witness "no_effect_12_broken" no_effect_12_brokenTrace .violated [wYield]
  , witness "no_effect_13_complied" no_effect_13_compliedTrace .compliant [wRedStop]
  , witness "no_effect_13_broken" no_effect_13_brokenTrace .violated [wRedStop]
  , witness "no_effect_14_complied" no_effect_14_compliedTrace .compliant [wRedStop]
  , witness "no_effect_14_broken" no_effect_14_brokenTrace .violated [wRedStop]
  , witness "no_effect_15_target" no_effect_15_targetTrace .notApplicable [wRedStop]
  , witness "no_effect_15_node" no_effect_15_nodeTrace .compliant [wRedStop]
  , witness "no_effect_16_complied" no_effect_16_compliedTrace .compliant [wYield]
  , witness "no_effect_16_broken" no_effect_16_brokenTrace .violated [wYield]
  , witness "no_effect_17_complied" no_effect_17_compliedTrace .compliant [wOnHighway]
  , witness "no_effect_17_broken" no_effect_17_brokenTrace .violated [wOnHighway]
  , witness "no_effect_18_complied" no_effect_18_compliedTrace .compliant [wLeftPath]
  , witness "no_effect_18_broken" no_effect_18_brokenTrace .violated [wLeftPath]
  , witness "no_effect_19_complied" no_effect_19_compliedTrace .compliant [wYield]
  , witness "no_effect_19_broken" no_effect_19_brokenTrace .violated [wYield]
  , witness "no_effect_20_target" no_effect_20_targetTrace .notApplicable [wYield]
  , witness "no_effect_20_node" no_effect_20_nodeTrace .compliant [wYield]
  , witness "no_effect_21_complied" no_effect_21_compliedTrace .compliant [wRedX]
  , witness "no_effect_21_broken" no_effect_21_brokenTrace .violated [wRedX]
  , witness "branch_1" branch_1Trace .notApplicable [wYield]
  , witness "branch_2" branch_2Trace .violated [wRedX]
  , witness "branch_3" branch_3Trace .violated [wRedX]
  , witness "branch_4" branch_4Trace .notApplicable [wRedX] ]

end TrafficSpecWitness.NRS_484B_300_1
