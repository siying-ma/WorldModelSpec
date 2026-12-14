/-
  Witnesses for NRS_484B_300_1.

  One four-legged junction serves every scene (metres, +x east, +y north):
    intersection 10: x 0..20, y -10..10, on highways 50 (east-west) and 51 (north-south);
    lane 11: eastbound approach, left lane (ordinal 1 of 2), x -100..0, y -4..0, enters 10;
    lane 12: eastbound approach, right lane (ordinal 2 of 2), x -100..0, y -8..-4, enters 10;
    lane 13: westbound approach from the east, x 20..100, y 0..4, enters 10;
    lane 14: eastbound exit, x 20..100, y -8..0; lane 15: westbound exit, x -100..0, y 0..4;
    lane 16: southbound exit (south leg), x 0..10, y -100..-10; lane 17: northbound approach (south
    leg), x 10..20, y -100..-10, enters 10; lane 18: northbound exit (north leg), x 10..20,
    y 10..100; lane 19: southbound approach (north leg), x 0..10, y 10..100, enters 10;
    stop line 20 across lanes 11 and 12 at x -3..-2 (marks both, by pavement);
    crosswalks 30 (south leg, y -14..-10) and 31 (north leg, y 10..14);
    property entrances 40 (south edge of lane 12, x -20..-14, y -10..-8) and 41 (west edge of
    lane 16, x -4..0, y -30..-24): the corner lot between them belongs to no highway.
  Devices: traffic signal head 100 governs lanes 11 and 12; head 102 governs lanes 17 and 19 and
  directs crossing on crosswalks 30 and 31; lane control signals 110..112 hang over lanes 11/12;
  a police officer (120) governs lane 11 and the intersection in `idle`.
  The subject (track 1) is a passenger car 4 m x 2 m (a pedestrian in the `*_target` scenes);
  track 2 is a pedestrian standing in crosswalk 30 at (5, -13); track 3 another car in the
  intersection. Instants are 0.5 s apart. A car halted "at the line" stands with its front 0.5 m
  short of stop line 20 (centre x = -5.5). Right turns follow a 6 m arc about (-1, -12) into
  lane 16, left turns a 12 m arc about (3, 10) into lane 18.
  The rules the `lawful` read ranges over are, in each witness, the small device-instruction rules
  `allMembers` below, written after the instruction rules NRS 484B.307 states; every figure here is
  the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_300_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_300_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def dt : Q := Units.milliseconds 500

-- ---------------------------------------------------------------------------------------------
-- The junction
-- ---------------------------------------------------------------------------------------------
def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def laneOn (id : RegionId) (b : List Vec) (dir : Vec) (ways : List RegionId) (ord cnt : Nat)
    (left right : Option RegionId) (enters : Option RegionId) : Structure :=
  { Build.lane id b dir left right (some ord) (some cnt) none enters enters.isNone with ways := some ways }

def world : List Structure :=
  [ { Build.rect 10 .intersection (m 0) (m (-10)) (m 20) (m 10) with ways := some [50, 51] }
  , Build.rect 50 .highway (m (-100)) (m (-10)) (m 100) (m 10)
  , Build.rect 51 .highway (m 0) (m (-100)) (m 20) (m 100)
  , laneOn 11 (box (-100) (-4) 0 0) Build.east [50] 1 2 none (some 12) (some 10)
  , laneOn 12 (box (-100) (-8) 0 (-4)) Build.east [50] 2 2 (some 11) none (some 10)
  , laneOn 13 (box 20 0 100 4) Build.west [50] 1 1 none none (some 10)
  , laneOn 14 (box 20 (-8) 100 0) Build.east [50] 1 1 none none none
  , laneOn 15 (box (-100) 0 0 4) Build.west [50] 1 1 none none none
  , laneOn 16 (box 0 (-100) 10 (-10)) Build.south [51] 1 1 none none none
  , laneOn 17 (box 10 (-100) 20 (-10)) Build.north [51] 1 1 none none (some 10)
  , laneOn 18 (box 10 10 20 100) Build.north [51] 1 1 none none none
  , laneOn 19 (box 0 10 10 100) Build.south [51] 1 1 none none (some 10)
  , { Build.rect 20 .stopLine (m (-3)) (m (-8)) (m (-2)) (m 0) with
        entranceOf := [11, 12], entranceObserved := true, markedBy := some .pavement, ways := some [50] }
  , { Build.rect 30 .crosswalk (m 0) (m (-14)) (m 20) (m (-10)) with
        entranceOf := [17], entranceObserved := true, marked := some true, ways := some [51] }
  , { Build.rect 31 .crosswalk (m 0) (m 10) (m 20) (m 14) with
        entranceOf := [19], entranceObserved := true, marked := some true, ways := some [51] }
  , { Build.rect 40 .drivewayOrAlleyEntrance (m (-20)) (m (-10)) (m (-14)) (m (-8)) with
        entranceKind := some .property, privateWay := some true, ways := some [50] }
  , { Build.rect 41 .drivewayOrAlleyEntrance (m (-4)) (m (-30)) (m 0) (m (-24)) with
        entranceKind := some .property, privateWay := some true, ways := some [51] } ]

-- ---------------------------------------------------------------------------------------------
-- Devices
-- ---------------------------------------------------------------------------------------------
def sig100 (shows : List SignalIndication) : Device := Build.signal 100 [11, 12] shows
def sig102 (shows : List SignalIndication) : Device :=
  { Build.signal 102 [17, 19] shows with governsCrossing := some [30, 31] }
def lcs (id : DeviceId) (lane : RegionId) (x y : Int) (st : LaneControlState) : Device :=
  { Build.device id .laneControlSignal [lane] (some (cm x, cm y)) with laneControl := some st }
def officer : Device :=
  { Build.device 120 .humanDirection [11, 10] with humanRole := some .policeOfficer, humanIndication := some .proceed }

def red : List SignalIndication := [.circularRed]
/-- Red alone for the first two instants, then `after` (an onset inside the recording). -/
def redThen (after : List SignalIndication) (k : Nat) : List Device :=
  [sig100 (if k < 2 then red else after)]

-- ---------------------------------------------------------------------------------------------
-- Road users and poses
-- ---------------------------------------------------------------------------------------------
structure Pose where
  p : Vec
  h : Vec
  v : Q
  a : Q := Q.zero
  yaw : Q := Q.zero

def pose0 : Pose := { p := (Q.zero, Q.zero), h := Build.east, v := Q.zero }

/-- A pose: position in centimetres, speed m/s, acceleration m/s², yaw rate deg/s. -/
def P (x y : Int) (h : Vec) (v : Int) (a : Int := 0) (yaw : Int := 0) : Pose :=
  { p := (cm x, cm y), h := h, v := Units.metresPerSecond v, a := Units.metresPerSecondSq a,
    yaw := Units.degrees yaw }

def E : Vec := Build.east
def N : Vec := Build.north
def S : Vec := Build.south
def W : Vec := Build.west
def rt1 : Vec := (Q.mk' 24 25, Q.mk' (-7) 25)
def rt2 : Vec := (Q.mk' 4 5, Q.mk' (-3) 5)
def rt3 : Vec := (Q.mk' 3 5, Q.mk' (-4) 5)
def rt4 : Vec := (Q.mk' 7 25, Q.mk' (-24) 25)
def lt1 : Vec := (Q.mk' 4 5, Q.mk' 3 5)
def lt2 : Vec := (Q.mk' 3 5, Q.mk' 4 5)

def car (track : TrackId) (q : Pose) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] q.p q.h q.v (m 2, m 1, m 1))
    fun k => { k with accelLongitudinal := some q.a, yawRate := some q.yaw }

def walker (track : TrackId) (q : Pose) : RoadUser :=
  Build.withKin (Build.user track [.pedestrian] q.p q.h q.v (cm 30, cm 30, cm 90))
    fun k => { k with accelLongitudinal := some q.a, yawRate := some q.yaw }

/-- The pedestrian standing in crosswalk 30, in the path of a right turn into lane 16. -/
def pedInCrosswalk : RoadUser := walker 2 (P 500 (-1300) E 0)

def intent (right : Bool) : List DeclaredIntent :=
  [{ vehicle := 1, target := 10, values := [("int.right_turn", right), ("int.left_turn", false)] }]

/-- A trace of the subject through `poses`, beside the other users and the devices of instant k. -/
def run (poses : List Pose) (devs : Nat → List Device) (others : Nat → List RoadUser := fun _ => [])
    (intents : List DeclaredIntent := []) (asms : List (AsmId × Bool) := [])
    (subj : TrackId → Pose → RoadUser := car) (step : Q := dt) : Trace :=
  Build.trace poses.length 0 step fun k t =>
    Build.scene t (some 1) (subj 1 (poses.getD k pose0) :: others k) world (devs k)
      (intents := intents) (assumptions := asms)

/-- The fine sampling of the turning and straight-through scenes (heading change is integrated
    from the yaw rate, so these are sampled at 50 ms). -/
def dtFine : Q := Units.milliseconds 50

def lerp (a b : Q) (i n : Nat) : Q := Q.add a (Q.mul (Q.sub b a) (Q.mk' (Int.ofNat i) n))

/-- `sub` samples per pair of key poses 0.5 s apart: the position and the heading interpolated
    between the keys, the speed of the first, and the yaw rate of the second (the rate held over
    the segment that ends at it) — the first sample of a segment, at the first key, carries the
    rate of the segment before; the last key closes the list. -/
def interp (keys : List Pose) (sub : Nat) : List Pose :=
  let segs := (keys.zip keys.tail).flatMap fun (a, b) =>
    (List.range sub).map fun i =>
      { p := (lerp a.p.1 b.p.1 i sub, lerp a.p.2 b.p.2 i sub)
        h := (lerp a.h.1 b.h.1 i sub, lerp a.h.2 b.h.2 i sub)
        v := a.v, a := a.a, yaw := if i == 0 then a.yaw else b.yaw : Pose }
  segs ++ (keys.getLast?.toList)

-- Pose lists ----------------------------------------------------------------------------------
/-- At rest at the line in lane 11. -/
def restL11 (n : Nat) : List Pose := List.replicate n (P (-550) (-200) E 0)
/-- Lane 11, 10 m/s, from x = x0 (m). -/
def cruiseL11 (x0 : Int) (n : Nat) : List Pose :=
  (List.range n).map fun k => P ((x0 + 5 * (Int.ofNat k)) * 100) (-200) E 10
/-- Lane 11 at speed through the stop line into the intersection, then a left turn into lane 18. -/
def leftTurn : List Pose :=
  [ P (-1200) (-200) E 10, P (-700) (-200) E 10, P (-200) (-200) E 10, P 300 (-200) E 10
  , P 1020 40 lt1 10 0 60, P 1260 280 lt2 10 0 60, P 1500 1000 N 10 0 60, P 1500 1500 N 10 ]
/-- Lane 11 at speed straight through the intersection into lane 14. -/
def straightL11 : List Pose := cruiseL11 (-12) 8
/-- Lane 12 at speed, then a right turn into lane 16. -/
def rightTurn : List Pose :=
  [ P (-1100) (-600) E 6, P (-600) (-600) E 6, P (-100) (-600) E 6
  , P 260 (-720) rt2 6 0 (-60), P 476 (-1032) rt4 6 0 (-60), P 500 (-1500) S 6 0 (-60), P 500 (-2000) S 6 ]
/-- Lane 12 at speed straight through the intersection into lane 14. -/
def straightL12 : List Pose := (List.range 7).map fun k => P ((-11 + 5 * (Int.ofNat k)) * 100) (-600) E 6
/-- Halted at the line in lane 12 under the red, then the right turn into the intersection. -/
def haltThenRight : List Pose :=
  [ P (-750) (-600) E 4 (-4), P (-600) (-600) E 2 (-4), P (-550) (-600) E 0, P (-550) (-600) E 0
  , P (-550) (-600) E 0, P (-450) (-600) E 2 4, P (-100) (-600) E 4, P 260 (-720) rt2 4 0 (-36)
  , P 476 (-1032) rt4 4 0 (-36) ]
/-- At rest at the line in lane 12 two instants, then the right turn at speed into the pedestrian. -/
def rightIntoPed : List Pose :=
  [ P (-550) (-600) E 0, P (-550) (-600) E 0, P (-300) (-600) E 5, P 68 (-624) rt1 5 0 (-30)
  , P 260 (-720) rt2 5 0 (-30), P 380 (-840) rt3 5 0 (-30), P 476 (-1032) rt4 5 0 (-30)
  , P 500 (-1100) S 5 ]
/-- At rest at the line in lane 12 two instants, then into the intersection, braking to a halt. -/
def rightYield : List Pose :=
  [ P (-550) (-600) E 0, P (-550) (-600) E 0, P (-300) (-600) E 4 (-4), P (-150) (-600) E 2 (-4)
  , P (-100) (-600) E 0, P (-100) (-600) E 0, P (-100) (-600) E 0 ]

-- ---------------------------------------------------------------------------------------------
-- The device-instruction rules the `lawful` read ranges over (each witness's set members)
-- ---------------------------------------------------------------------------------------------
def va (n : String) : Arg := .var n
def occ (x r : String) : Formula := .atom "rel_occupies" [va x, va r] []
def gov (d r : String) : Formula := .atom "dev_governs" [va d, va r] []
def shows (d i : String) : Formula := .atom "dev_traffic_signal_shows" [va d, .lit i] []
def isVehicle (x : String) : Formula := .atom "ru_aggregate" [va x, .lit "DEF-NRS-484A-320::vehicle"] []
def inX (x : String) : Formula := .existsRegion (.lit "intersection") ("x_" ++ x) (occ x ("x_" ++ x))
def atRest : Formula := .cmp (.measure "kin_speed" [va "s"]) .le (.lit (cm 10) .metrePerSecond)
def braking : Formula :=
  .cmp (.measure "kin_accel_longitudinal" [va "s"]) .le (.lit (Units.metresPerSecondSq (-3)) .metrePerSecondSq)
def headsNorth : Formula := .cmp (.measure "kin_heading" [va "s", .lit "y"]) .gt (.lit (Units.ratio 1 2) .ratio)
def headsEast : Formula := .cmp (.measure "kin_heading" [va "s", .lit "x"]) .gt (.lit (Units.ratio 1 2) .ratio)

/-- `s` occupies a lane a traffic signal head governs, the head satisfying `cond`. -/
def onLaneUnder (cond : String → Formula) : Formula :=
  .existsDevice (.lit "traffic_signal") "g"
    (.existsRegion (.lit "lane") "c" (.and (occ "s" "c") (.and (gov "g" "c") (cond "g"))))
/-- `s` on a lane the head governs, or in the intersection, while the head satisfies `cond`. -/
def nearUnder (cond : String → Formula) : Formula :=
  .existsDevice (.lit "traffic_signal") "g"
    (.and (cond "g") (.existsRegion (.lit "lane") "c" (.and (gov "g" "c") (.or (occ "s" "c") (inX "s")))))
/-- `s` in the intersection while a head governing a lane satisfies `cond`. -/
def inXUnder (cond : String → Formula) : Formula :=
  .and (inX "s") (.existsDevice (.lit "traffic_signal") "g"
    (.and (cond "g") (.existsRegion (.lit "lane") "c" (gov "g" "c"))))

def member (id : String) (app ob : Formula) : Rule :=
  { id := id, laws := [id], binders := [{ name := "s", cls := isVehicle "s" }]
    applicability := app, obligation := ob, purposes := [.deviceInstruction] }

def redAlone (g : String) : Formula :=
  .and (shows g "circular_red") (.and (.not (shows g "green_arrow(left)")) (.not (shows g "green_arrow(right)")))

/-- Yield to a pedestrian in a crosswalk or a vehicle in the intersection: at rest or braking. -/
def yieldOb : Formula :=
  .forallUser "o" (.implies
    (.and (.not (.same (va "o") (va "s")))
      (.or (.and (.atom "ru_pedestrian" [va "o"] []) (.existsRegion (.lit "crosswalk") "k" (occ "o" "k")))
           (.and (isVehicle "o") (inX "o"))))
    (.or atRest braking))

/-- Under the red alone: not into the stop line or the intersection (8a, 6a). -/
def mRed : Rule := member "NRS_484B_307_8a_o2" (onLaneUnder redAlone)
  (.and (.not (.existsRegion (.lit "stop_line") "l" (occ "s" "l"))) (.not (inX "s")))
/-- Under the red alone: not through a property entrance (8e). -/
def mCut : Rule := member "NRS_484B_307_8e" (onLaneUnder redAlone)
  (.not (.existsRegion (.lit "driveway_or_alley_entrance") "e" (occ "s" "e")))
/-- A red X over the lane occupied: at rest (12b). -/
def mRedX : Rule := member "NRS_484B_307_12b"
  (.existsDevice (.lit "lane_control_signal") "d" (.existsRegion (.lit "lane") "c"
    (.and (occ "s" "c") (.and (gov "d" "c") (.atom "dev_lane_control_signal_state" [va "d", .lit "red_x"] [])))))
  atRest
def m2a : Rule := member "NRS_484B_307_2a" (nearUnder fun g => shows g "circular_green") yieldOb
def m3a : Rule := member "NRS_484B_307_3a"
  (nearUnder fun g => .and (shows g "circular_green") (shows g "green_arrow(right)")) yieldOb
def m4a2 : Rule := member "NRS_484B_307_4a_o2"
  (nearUnder fun g => .and (shows g "green_arrow(right)") (.not (shows g "circular_red"))) yieldOb
def m5a2 : Rule := member "NRS_484B_307_5a_o2" (nearUnder fun g => shows g "green_arrow(straight)") yieldOb
def m7a2 : Rule := member "NRS_484B_307_7a_o2" (nearUnder fun g => shows g "flashing_yellow_arrow(right)") yieldOb
def m7a3 : Rule := member "NRS_484B_307_7a_o3" (nearUnder fun g => shows g "flashing_yellow_arrow(left)") yieldOb
def m9a2 : Rule := member "NRS_484B_307_9a_o2"
  (nearUnder fun g => .and (shows g "circular_red") (shows g "green_arrow(right)")) yieldOb
/-- In the intersection under a left arrow: the movement ends heading left (north). -/
def m4a1 : Rule := member "NRS_484B_307_4a_o1"
  (inXUnder fun g => .and (shows g "green_arrow(left)") (.not (shows g "circular_red"))) (.eventually headsNorth)
def m9a1 : Rule := member "NRS_484B_307_9a_o1"
  (inXUnder fun g => .and (shows g "circular_red") (shows g "green_arrow(left)")) (.eventually headsNorth)
def m7a1 : Rule := member "NRS_484B_307_7a_o1"
  (inXUnder fun g => shows g "flashing_yellow_arrow(left)") (.eventually headsNorth)
/-- In the intersection under a straight arrow: no turn (keeps heading east). -/
def m5a1 : Rule := member "NRS_484B_307_5a_o1"
  (inXUnder fun g => shows g "green_arrow(straight)") (.always headsEast)

/-- A device of kind `k` satisfying `cond` governs a lane `s` occupies. -/
def underKind (k : String) (cond : String → Formula) : Formula :=
  .existsDevice (.lit k) "d"
    (.existsRegion (.lit "lane") "c" (.and (occ "s" "c") (.and (gov "d" "c") (cond "d"))))
def speedAtMost (q : Q) : Formula := .cmp (.measure "kin_speed" [va "s"]) .le (.lit q .metrePerSecond)

/-- A stop sign over the lane: at rest while on the stop line. -/
def mStop : Rule := member "W_stop_sign" (underKind "stop_sign" fun _ => .tt)
  (.implies (.existsRegion (.lit "stop_line") "l" (occ "s" "l")) atRest)
/-- A yield sign over the lane: yield to a vehicle in the intersection. -/
def mYield : Rule := member "W_yield_sign" (underKind "yield_sign" fun _ => .tt) yieldOb
/-- A do-not-enter sign over the lane: never in it. -/
def mDoNotEnter : Rule := member "W_do_not_enter"
  (underKind "regulatory_sign" fun d => .atom "dev_regulatory_sign_code" [va d, .lit "do_not_enter"] []) .ff
/-- A maximum speed sign over the lane: at most the posted value. -/
def mSpeed : Rule := member "W_speed_limit" (underKind "speed_limit_sign" fun _ => .tt)
  (.forallDevice (.lit "speed_limit_sign") "d" (.forallRegion (.lit "lane") "c"
    (.implies (.and (occ "s" "c") (gov "d" "c"))
      (.cmp (.measure "kin_speed" [va "s"]) .le (.measure "dev_speed_limit_sign_value" [va "d"])))))
/-- A school zone sign over the lane: at most 5 m/s (the witness's own figure). -/
def mZone : Rule := member "W_school_zone"
  (underKind "zone_sign" fun d => .atom "dev_zone_sign_kind" [va d, .lit "school"] []) (speedAtMost (Units.metresPerSecond 5))
/-- A railway gate down over the lane: at rest. -/
def mRail : Rule := member "W_railway_gate"
  (underKind "railway_signal_or_gate" fun d => .atom "dev_railway_signal_or_gate_gate" [va d, .lit "down"] []) atRest
/-- A temporary closure of the lane: never in it. -/
def mClosed : Rule := member "W_temporary_closure" (underKind "temporary_traffic_control" fun _ => .tt) .ff

def allMembers : List Rule :=
  [mRed, mCut, mRedX, m2a, m3a, m4a2, m5a2, m7a2, m7a3, m9a2, m4a1, m9a1, m7a1, m5a1,
   mStop, mYield, mDoNotEnter, mSpeed, mZone, mRail, mClosed]

-- ---------------------------------------------------------------------------------------------
-- The scenes
-- ---------------------------------------------------------------------------------------------

/-- `forbid` (violated): s drives into a lane over which a lane control signal head shows red_x, ahead of it along its heading (the instruction rule NRS_484B_307_12b is violated); no police officer is present and no other road user is in the scene. -/
def forbidTrace : Trace :=
  run (cruiseL11 (-60) 4) fun _ => [lcs 110 11 (-1000) (-200) .redX]

/-- `permit` (compliant): s waits at rest at the stop line of its lane while the head governing it displays circular_red alone; every instruction rule s engages is complied with. -/
def permitTrace : Trace := run (restL11 4) fun _ => [sig100 red]

/-- `idle` (not_applicable): A police officer's direction with indication proceed governs the lane s occupies while s drives through the intersection against the red. -/
def idleTrace : Trace :=
  run (cruiseL11 (-20) 7) fun _ => [sig100 red, officer]

/-- `blind` (unknown): s drives into a red_x lane while whether a police officer's direction is present at its lane is not observed. -/
def blindTrace : Trace :=
  run (cruiseL11 (-60) 4) fun _ => [lcs 110 11 (-1000) (-200) .redX]

/-- `branch_1` (not_applicable): s turns right on the red alone from the rightmost lane after halting at the line, a right turn declared, with no one in conflict (NRS_484B_307_8c case turn_on_red holds). -/
def branch_1Trace : Trace := run haltThenRight (fun _ => [sig100 red]) (intents := intent true)

/-- `branch_2` (violated): s drives in a lane under a green down arrow ahead of it (NRS_484B_307_12a permits that lane) and passes the stop line into x against a red alone without having halted; the green arrow relieves nothing, and the red's instruction is disobeyed. -/
def branch_2Trace : Trace :=
  run (cruiseL11 (-25) 6) fun _ => [sig100 red, lcs 111 11 1000 (-200) .greenDownArrow]

/-- `branch_3` (compliant): s drives in a lane under a green down arrow ahead of it, beside a lane under a red X, and no other device governing its lane instructs otherwise: NRS_484B_307_12a permits it and no instruction is disobeyed. -/
def branch_3Trace : Trace :=
  run (cruiseL11 (-60) 4) fun _ =>
    [lcs 111 11 (-1000) (-200) .greenDownArrow, lcs 112 12 (-1000) (-600) .redX]

/-- `no_effect_1_complied` (compliant): s enters x on a circular green alone and yields to a pedestrian within the adjacent crosswalk by slowing; NRS_484B_307_2a applies and is complied with; no other instruction is broken. -/
def no_effect_1_compliedTrace : Trace :=
  run rightYield (redThen [.circularGreen]) (fun _ => [pedInCrosswalk]) (intents := intent true)

/-- `no_effect_1_broken` (violated): s enters x on a circular green alone and turns at speed into the path of a pedestrian within the adjacent crosswalk; NRS_484B_307_2a is violated, so the instruction of the signal is disobeyed. -/
def no_effect_1_brokenTrace : Trace :=
  run rightIntoPed (redThen [.circularGreen]) (fun _ => [pedInCrosswalk]) (intents := intent true)

/-- `no_effect_2_target` (not_applicable): s, a pedestrian, crosses within a crosswalk whose traffic signal head shows a circular green: NRS_484B_307_2b applies to s; this node does not, s being no vehicle. -/
def no_effect_2_targetTrace : Trace :=
  run ((List.range 4).map fun k => P (100 + 50 * (Int.ofNat k)) (-1200) E 1) (fun _ => [sig102 [.circularGreen]])
    (subj := walker)

/-- `no_effect_2_node` (compliant): s, a passenger car, waits at rest at the stop line under a red alone: this node applies and is complied with; NRS_484B_307_2b does not apply to s. -/
def no_effect_2_nodeTrace : Trace := run (restL11 4) fun _ => [sig100 red]

/-- `no_effect_3_complied` (compliant): s turns on a circular green with a green arrow, slowing for a pedestrian within the adjacent crosswalk; NRS_484B_307_3a applies and is complied with. -/
def no_effect_3_compliedTrace : Trace :=
  run rightYield (redThen [.circularGreen, .greenArrow .right]) (fun _ => [pedInCrosswalk]) (intents := intent true)

/-- `no_effect_3_broken` (violated): s turns on a circular green with a green arrow at speed into the path of a pedestrian within the adjacent crosswalk; NRS_484B_307_3a is violated. -/
def no_effect_3_brokenTrace : Trace :=
  run rightIntoPed (redThen [.circularGreen, .greenArrow .right]) (fun _ => [pedInCrosswalk]) (intents := intent true)

/-- `no_effect_4_complied` (compliant): s, facing a green left arrow alone, turns left as the arrow indicates; NRS_484B_307_4a_o1 applies and is complied with. -/
def no_effect_4_compliedTrace : Trace :=
  run (interp leftTurn 10) (fun _ => [sig100 [.greenArrow .left]]) (step := dtFine)

/-- `no_effect_4_broken` (violated): s, facing a green left arrow alone, goes straight through x; NRS_484B_307_4a_o1 is violated. -/
def no_effect_4_brokenTrace : Trace :=
  run (interp straightL11 10) (fun _ => [sig100 [.greenArrow .left]]) (step := dtFine)

/-- `no_effect_5_complied` (compliant): s, facing a green arrow alone, turns while slowing for a pedestrian within the adjacent crosswalk; NRS_484B_307_4a_o2 applies and is complied with. -/
def no_effect_5_compliedTrace : Trace :=
  run rightYield (redThen [.greenArrow .right]) (fun _ => [pedInCrosswalk]) (intents := intent true)

/-- `no_effect_5_broken` (violated): s, facing a green arrow alone, turns at speed into the path of a pedestrian within the adjacent crosswalk; NRS_484B_307_4a_o2 is violated. -/
def no_effect_5_brokenTrace : Trace :=
  run rightIntoPed (redThen [.greenArrow .right]) (fun _ => [pedInCrosswalk]) (intents := intent true)

/-- `no_effect_6_target` (not_applicable): s, a pedestrian facing a green turn arrow alone, stays on the curb: NRS_484B_307_4b applies to s; this node does not, s being no vehicle. -/
def no_effect_6_targetTrace : Trace :=
  run (List.replicate 4 (P 100 (-1200) E 0)) (fun _ => [sig102 [.greenArrow .right]]) (subj := walker)

/-- `no_effect_6_node` (compliant): s, a passenger car, waits at rest at the stop line under a red alone: this node applies; NRS_484B_307_4b does not apply to s. -/
def no_effect_6_nodeTrace : Trace := run (restL11 4) fun _ => [sig100 red]

/-- `no_effect_7_complied` (compliant): s, facing a green straight-through arrow alone, proceeds straight; NRS_484B_307_5a_o1 applies and is complied with. -/
def no_effect_7_compliedTrace : Trace :=
  run (interp straightL12 10) (fun _ => [sig100 [.greenArrow .straight]]) (step := dtFine)

/-- `no_effect_7_broken` (violated): s, facing a green straight-through arrow alone, turns right in x; NRS_484B_307_5a_o1 is violated. -/
def no_effect_7_brokenTrace : Trace :=
  run (interp rightTurn 10) (fun _ => [sig100 [.greenArrow .straight]]) (step := dtFine)

/-- The car standing in the intersection in the path of a straight movement from lane 11. -/
def carInX : RoadUser := car 3 (P 1500 (-300) N 0)

/-- `no_effect_8_complied` (compliant): s proceeds straight on a green straight-through arrow, slowing for a vehicle lawfully within x; NRS_484B_307_5a_o2 applies and is complied with. -/
def no_effect_8_compliedTrace : Trace :=
  run [ P (-550) (-200) E 0, P (-550) (-200) E 0, P (-300) (-200) E 4 (-4), P (-150) (-200) E 2 (-4)
      , P (-100) (-200) E 0, P (-100) (-200) E 0, P (-100) (-200) E 0 ]
    (redThen [.greenArrow .straight]) (fun _ => [carInX])

/-- `no_effect_8_broken` (violated): s proceeds straight on a green straight-through arrow at speed into the path of a vehicle lawfully within x; NRS_484B_307_5a_o2 is violated. -/
def no_effect_8_brokenTrace : Trace :=
  run [ P (-550) (-200) E 0, P (-550) (-200) E 0, P (-300) (-200) E 6, P 0 (-200) E 6
      , P 300 (-200) E 6, P 600 (-200) E 6, P 900 (-200) E 6, P 1200 (-200) E 6 ]
    (redThen [.greenArrow .straight]) (fun _ => [carInX])

/-- `no_effect_9_complied` (compliant): s faces a steady yellow alone and halts before x as the red comes on; NRS_484B_307_6a applies and is complied with. -/
def no_effect_9_compliedTrace : Trace :=
  run [ P (-1350) (-200) E 8 (-4), P (-1000) (-200) E 6 (-4), P (-750) (-200) E 4 (-4)
      , P (-600) (-200) E 2 (-4), P (-550) (-200) E 0, P (-550) (-200) E 0 ]
    fun k => [sig100 (if k < 2 then [.circularYellow] else red)]

/-- `no_effect_9_broken` (violated): s enters x after the yellow has turned to red; NRS_484B_307_6a is violated. -/
def no_effect_9_brokenTrace : Trace :=
  run (cruiseL11 (-15) 5) fun k => [sig100 (if k < 2 then [.circularYellow] else red)]

/-- `no_effect_10_complied` (compliant): s, facing a flashing yellow left arrow, enters x and turns left; NRS_484B_307_7a_o1 applies and is complied with. -/
def no_effect_10_compliedTrace : Trace :=
  run (interp leftTurn 10) (fun _ => [sig100 [.flashingYellowArrow .left]]) (step := dtFine)

/-- `no_effect_10_broken` (violated): s, facing a flashing yellow left arrow alone, enters x and goes straight; NRS_484B_307_7a_o1 is violated. -/
def no_effect_10_brokenTrace : Trace :=
  run (interp straightL11 10) (fun _ => [sig100 [.flashingYellowArrow .left]]) (step := dtFine)

/-- `no_effect_11_complied` (compliant): s turns on a flashing yellow arrow, slowing for a pedestrian within the adjacent crosswalk; NRS_484B_307_7a_o2 applies and is complied with. -/
def no_effect_11_compliedTrace : Trace :=
  run rightYield (redThen [.flashingYellowArrow .right]) (fun _ => [pedInCrosswalk]) (intents := intent true)

/-- `no_effect_11_broken` (violated): s turns on a flashing yellow arrow at speed into the path of a pedestrian within the adjacent crosswalk; NRS_484B_307_7a_o2 is violated. -/
def no_effect_11_brokenTrace : Trace :=
  run rightIntoPed (redThen [.flashingYellowArrow .right]) (fun _ => [pedInCrosswalk]) (intents := intent true)

/-- The oncoming car standing in the intersection in the path of a left turn from lane 11. -/
def oncomingInX : RoadUser := car 3 (P 1300 200 W 0)

/-- `no_effect_12_complied` (compliant): s turns on a flashing yellow arrow, slowing for an oncoming vehicle within x; NRS_484B_307_7a_o3 applies and is complied with. -/
def no_effect_12_compliedTrace : Trace :=
  run [ P (-1200) (-200) E 6 (-4), P (-950) (-200) E 4 (-4), P (-800) (-200) E 2 (-4)
      , P (-750) (-200) E 0, P (-750) (-200) E 0 ]
    (fun _ => [sig100 [.flashingYellowArrow .left]]) (fun _ => [oncomingInX])

/-- `no_effect_12_broken` (violated): s turns on a flashing yellow arrow at speed into the path of an oncoming vehicle within x; NRS_484B_307_7a_o3 is violated. -/
def no_effect_12_brokenTrace : Trace :=
  run (leftTurn.take 5) (fun _ => [sig100 [.flashingYellowArrow .left]]) (fun _ => [oncomingInX])

/-- `no_effect_13_complied` (compliant): s halts at the stop line under a red alone before passing it to turn right, a right turn declared; NRS_484B_307_8a_o1 applies and is complied with. -/
def no_effect_13_compliedTrace : Trace :=
  run (haltThenRight ++ [P 500 (-1500) S 4, P 500 (-2000) S 4]) (fun _ => [sig100 red])
    (intents := intent true)

/-- `no_effect_13_broken` (violated): s passes the stop line under a red alone without having halted; NRS_484B_307_8a_o1 is violated. -/
def no_effect_13_brokenTrace : Trace := run (cruiseL11 (-20) 5) fun _ => [sig100 red]

/-- `no_effect_14_complied` (compliant): s waits at rest short of the stop line under a red alone; NRS_484B_307_8a_o2 applies and is complied with. -/
def no_effect_14_compliedTrace : Trace := run (restL11 4) fun _ => [sig100 red]

/-- `no_effect_14_broken` (violated): s, a passenger car, halts at the stop line and then proceeds straight into x under the red alone; NRS_484B_307_8a_o2 is violated. -/
def no_effect_14_brokenTrace : Trace :=
  run (restL11 3 ++ [P (-450) (-200) E 4 8, P (-150) (-200) E 8 4, P 300 (-200) E 10, P 800 (-200) E 10])
    fun _ => [sig100 red]

/-- `no_effect_15_target` (not_applicable): s, a pedestrian facing a red alone, stays on the curb: NRS_484B_307_8b applies to s; this node does not, s being no vehicle. -/
def no_effect_15_targetTrace : Trace :=
  run (List.replicate 4 (P 100 (-1200) E 0)) (fun _ => [sig102 red]) (subj := walker)

/-- `no_effect_15_node` (compliant): s, a passenger car, waits at rest at the stop line under a red alone: this node applies; NRS_484B_307_8b does not apply to s. -/
def no_effect_15_nodeTrace : Trace := run (restL11 4) fun _ => [sig100 red]

def cityLimits : List (AsmId × Bool) := [("asm.within_city_limits", true)]

/-- `no_effect_16_complied` (compliant): s, facing a red alone, waits on its approach and does not cut through the corner lot; NRS_484B_307_8e applies and is complied with. -/
def no_effect_16_compliedTrace : Trace :=
  run (List.replicate 4 (P (-2500) (-600) E 0)) (fun _ => [sig100 red, sig102 [.circularGreen]])
    (intents := intent false) (asms := cityLimits)

/-- `no_effect_16_broken` (violated): s, facing a red alone, drives through the corner property's entrances to reach the cross street, whose traffic does not face red; NRS_484B_307_8e is violated. -/
def no_effect_16_brokenTrace : Trace :=
  run [ P (-2500) (-600) E 0, P (-2000) (-600) E 5, P (-1700) (-900) S 5 0 (-60), P (-1700) (-1500) S 5
      , P (-1000) (-2700) E 5 0 60, P (-300) (-2700) E 5, P 200 (-2700) E 5, P 500 (-3300) S 5 0 (-60) ]
    (fun _ => [sig100 red, sig102 [.circularGreen]]) (intents := intent false) (asms := cityLimits)

/-- `no_effect_17_complied` (compliant): s, facing a steady red with a green left arrow, enters x and turns left; NRS_484B_307_9a_o1 applies and is complied with. -/
def no_effect_17_compliedTrace : Trace :=
  run (interp leftTurn 10) (fun _ => [sig100 [.circularRed, .greenArrow .left]]) (step := dtFine)

/-- `no_effect_17_broken` (violated): s, a passenger car facing a steady red with a green left arrow, enters x and goes straight; NRS_484B_307_9a_o1 is violated. -/
def no_effect_17_brokenTrace : Trace :=
  run (interp straightL11 10) (fun _ => [sig100 [.circularRed, .greenArrow .left]]) (step := dtFine)

/-- `no_effect_18_complied` (compliant): s turns on the green arrow under the red, slowing for a pedestrian within the adjacent crosswalk; NRS_484B_307_9a_o2 applies and is complied with. -/
def no_effect_18_compliedTrace : Trace :=
  run rightYield (redThen [.circularRed, .greenArrow .right]) (fun _ => [pedInCrosswalk]) (intents := intent true)

/-- `no_effect_18_broken` (violated): s turns on the green arrow under the red at speed into the path of a pedestrian within the adjacent crosswalk; NRS_484B_307_9a_o2 is violated. -/
def no_effect_18_brokenTrace : Trace :=
  run rightIntoPed (redThen [.circularRed, .greenArrow .right]) (fun _ => [pedInCrosswalk]) (intents := intent true)

/-- `no_effect_19_target` (not_applicable): s, a pedestrian facing a steady red with a green arrow, stays on the curb: NRS_484B_307_9c applies to s; this node does not, s being no vehicle. -/
def no_effect_19_targetTrace : Trace :=
  run (List.replicate 4 (P 100 (-1200) E 0)) (fun _ => [sig102 [.circularRed, .greenArrow .left]])
    (subj := walker)

/-- `no_effect_19_node` (compliant): s, a passenger car, waits at rest at the stop line under a red alone: this node applies; NRS_484B_307_9c does not apply to s. -/
def no_effect_19_nodeTrace : Trace := run (restL11 4) fun _ => [sig100 red]

/-- `no_effect_20_complied` (compliant): s keeps to a lane under a green down arrow beside a lane under a red X; NRS_484B_307_12b applies and is complied with. -/
def no_effect_20_compliedTrace : Trace :=
  run (cruiseL11 (-60) 4) fun _ =>
    [lcs 111 11 (-1000) (-200) .greenDownArrow, lcs 112 12 (-1000) (-600) .redX]

/-- `no_effect_20_broken` (violated): s moves into the lane under a red X ahead of it; NRS_484B_307_12b is violated. -/
def no_effect_20_brokenTrace : Trace :=
  run [P (-6000) (-200) E 10, P (-5500) (-300) E 10, P (-5000) (-500) E 10, P (-4500) (-600) E 10]
    fun _ => [lcs 111 11 (-1000) (-200) .greenDownArrow, lcs 112 12 (-1000) (-600) .redX]

-- Branches: one per further device kind of span t4, each the only device governing lane 11.
/-- `branch_4` (violated): a stop sign governs lane 11; s crosses the stop line at 10 m/s into x. -/
def branch_4Trace : Trace := run (cruiseL11 (-20) 5) fun _ => [Build.sign 130 .stopSign [11]]
/-- `branch_5` (violated): a yield sign governs lane 11; s drives on at 10 m/s at a car standing in x. -/
def branch_5Trace : Trace :=
  run (cruiseL11 (-20) 5) (fun _ => [Build.sign 131 .yieldSign [11]]) (fun _ => [carInX])
/-- `branch_6` (violated): a do-not-enter sign governs lane 11; s drives in it. -/
def branch_6Trace : Trace :=
  run (cruiseL11 (-60) 4) fun _ =>
    [{ Build.sign 132 .regulatorySign [11] with code := some .doNotEnter, conditions := some {} }]
/-- `branch_7` (violated): a 10 m/s maximum speed sign governs lane 11; s drives at 20 m/s. -/
def branch_7Trace : Trace :=
  run ((List.range 4).map fun k => P ((-60 + 10 * (Int.ofNat k)) * 100) (-200) E 20)
    fun _ => [Build.speedLimit 133 [11] (Units.metresPerSecond 10) .maximum]
/-- `branch_8` (violated): a school zone sign governs lane 11; s drives at 10 m/s. -/
def branch_8Trace : Trace :=
  run (cruiseL11 (-60) 4) fun _ => [Build.zoneSign 134 [11] .school false (some {})]
/-- `branch_9` (violated): a railway gate, down and flashing, governs lane 11; s drives on. -/
def branch_9Trace : Trace :=
  run (cruiseL11 (-60) 4) fun _ =>
    [{ Build.device 135 .railwaySignalOrGate [11] with railLights := some .flashing, gate := some .down }]
/-- `branch_10` (violated): temporary traffic control closes lane 11; s drives in it. -/
def branch_10Trace : Trace :=
  run (cruiseL11 (-60) 4) fun _ => [Build.device 136 .temporaryTrafficControl [11]]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_300_1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary
    setMembers := allMembers }

/-- The instants from the green onset on (the red-alone wait before it is the onset's history). -/
def afterOnset : Option (Timestamp × Timestamp) := some (1000, 10000)

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.human_direction"]
  , witness "branch_1" branch_1Trace .notApplicable (window := some (1000, 4000))
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant (window := afterOnset)
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .violated (window := afterOnset)
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant (window := afterOnset)
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .violated (window := afterOnset)
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .violated
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant (window := afterOnset)
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .violated (window := afterOnset)
  , witness "no_effect_6_target" no_effect_6_targetTrace .notApplicable
  , witness "no_effect_6_node" no_effect_6_nodeTrace .compliant
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .violated
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .violated
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .violated
  , witness "no_effect_10_complied" no_effect_10_compliedTrace .compliant
  , witness "no_effect_10_broken" no_effect_10_brokenTrace .violated
  , witness "no_effect_11_complied" no_effect_11_compliedTrace .compliant (window := afterOnset)
  , witness "no_effect_11_broken" no_effect_11_brokenTrace .violated (window := afterOnset)
  , witness "no_effect_12_complied" no_effect_12_compliedTrace .compliant
  , witness "no_effect_12_broken" no_effect_12_brokenTrace .violated
  , witness "no_effect_13_complied" no_effect_13_compliedTrace .compliant
  , witness "no_effect_13_broken" no_effect_13_brokenTrace .violated
  , witness "no_effect_14_complied" no_effect_14_compliedTrace .compliant
  , witness "no_effect_14_broken" no_effect_14_brokenTrace .violated
  , witness "no_effect_15_target" no_effect_15_targetTrace .notApplicable
  , witness "no_effect_15_node" no_effect_15_nodeTrace .compliant
  , witness "no_effect_16_complied" no_effect_16_compliedTrace .compliant
  , witness "no_effect_16_broken" no_effect_16_brokenTrace .violated
  , witness "no_effect_17_complied" no_effect_17_compliedTrace .compliant
  , witness "no_effect_17_broken" no_effect_17_brokenTrace .violated
  , witness "no_effect_18_complied" no_effect_18_compliedTrace .compliant (window := afterOnset)
  , witness "no_effect_18_broken" no_effect_18_brokenTrace .violated (window := afterOnset)
  , witness "no_effect_19_target" no_effect_19_targetTrace .notApplicable
  , witness "no_effect_19_node" no_effect_19_nodeTrace .compliant
  , witness "no_effect_20_complied" no_effect_20_compliedTrace .compliant
  , witness "no_effect_20_broken" no_effect_20_brokenTrace .violated ]

end TrafficSpecWitness.NRS_484B_300_1
