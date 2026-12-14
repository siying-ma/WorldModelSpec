/-
  Witnesses for NRS_484B_300_1.

  Two maps; every figure here is the witness's own and appears nowhere in the rule.

  Map A (a signalised intersection, s approaching eastbound, +x east, +y north):
    lane 1  eastbound approach, x ∈ [-80, 0], y ∈ [-3.5, 0], ordinal 1 of 2, enters intersection 10;
    lane 2  eastbound approach, x ∈ [-80, 0], y ∈ [-7, -3.5], ordinal 2 of 2, enters 10;
    stop line 3 at x ∈ [-6, -5.5] and crosswalk 4 at x ∈ [-5, -1], both marking lanes 1 and 2;
    intersection 10, x ∈ [0, 20], y ∈ [-10, 10], on highways 20 (east–west) and 21 (north–south);
    exit lanes: 5 eastbound (x ≥ 20, y ∈ [-3.5, 0], highway 20), 6 and 9 southbound (x ∈ [3.5, 7]
    and [0, 3.5], y ≤ -10, highway 21), 7 northbound (x ∈ [10, 13.5], y ≥ 10, highway 21);
    driveway entrance 41 (x ∈ [-30, -24], y ∈ [-12, -9]) only in the 8e witnesses.
    Signal head 100 governs lanes 1, 2 and the intersection, and directs crossing on crosswalk 4.
  Map B (a straight two-lane eastbound road, no intersection): lanes 1 (y ∈ [-3.5, 0]) and 2
    (y ∈ [-7, -3.5]) on highway 20, both entering no intersection.

  A car is 4.5 m × 1.8 m (half 2.25 × 0.9), a pedestrian 0.6 m × 0.6 m. A car halted at the line has
  its centre at x = -8.5 (its front 0.25 m short of the stop line). Turns are drawn at 0.1 s: a left
  turn from lane 1 on a radius of 11.75 m about (0, 10) into lane 7, a right turn from lane 2 on a
  radius of 5.25 m about (0, -10.5) into lane 6, each in 18 steps of 5° drawn at 0.05 s (yaw rate
  ±100 °/s); a straight run through the intersection is drawn at the same rate. In the 8e
  witnesses the head governs the two approach lanes only.

  The instructions `lawful` ranges over are small fixture rules (`setMembers`), each declaring the
  purpose device_instruction: a steady red (no entry into the intersection from a lane whose head
  shows circular_red without a green arrow), a red X (at rest in a lane under it), yielding (no
  approach within 15 m of another road user unless at rest or braking at 3 m/s²), the arrows (no
  straight-through exit under a lone turn arrow, no turning exit under a lone straight arrow), no
  cutting through a driveway while a red shows, and one per other device kind for the branches.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_300_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_300_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def um (n : Int) : Q := Units.micrometres n
def mps (n : Int) : Q := Units.metresPerSecond n
def degps (n : Int) : Q := Units.degrees n
def hdgQ (n : Int) : Q := Units.ratio n 10000

-- Binders ↦ tracks: s ↦ 1

-- ---------------------------------------------------------------------------------------------
-- Fixture instructions (the rules `lawful (purpose device_instruction)` ranges over here)
-- ---------------------------------------------------------------------------------------------
def sv : Arg := .var "s"
def occ (r : String) : Formula := .atom "rel_occupies" [sv, .var r] []
def gov (d r : String) : Formula := .atom "dev_governs" [.var d, .var r] []
def showsInd (g ind : String) : Formula := .atom "dev_traffic_signal_shows" [.var g, .lit ind] []
def restS : Formula := .cmp (.measure "kin_speed" [sv]) .le (.lit Q.zero .metrePerSecond)
def orAll : List Formula → Formula
  | [] => .ff
  | [φ] => φ
  | φ :: rest => .or φ (orAll rest)
def inX : Formula := .existsRegion (.lit "intersection") "x" (occ "x")

def fixture (id : String) (obl : Formula) (app : Formula := .tt) : Rule :=
  { id := id
    laws := ["fixture"]
    binders := [ { name := "s", cls := .atom "ru_aggregate" [sv, .lit "DEF-NRS-484A-320::vehicle"] [] } ]
    applicability := app
    obligation := obl
    purposes := [.deviceInstruction] }

def anyGreenArrow (g : String) : Formula :=
  orAll (["left", "right", "straight", "u_turn"].map fun d => showsInd g s!"green_arrow({d})")

/-- Steady red: s does not occupy an intersection while occupying a lane whose head shows
    circular_red and no green arrow. -/
def mRed : Rule :=
  fixture "fixture_steady_red"
    (.not (.existsRegion (.lit "lane") "c"
      (.and (occ "c")
        (.and (.existsDevice (.lit "traffic_signal") "g"
                (.and (gov "g" "c") (.and (showsInd "g" "circular_red") (.not (anyGreenArrow "g")))))
          inX))))

/-- Red X: s is at rest wherever it occupies a lane a lane control signal showing red_x governs. -/
def mRedX : Rule :=
  fixture "fixture_red_x"
    (.forallRegion (.lit "lane") "l"
      (.implies
        (.and (occ "l")
          (.existsDevice (.lit "lane_control_signal") "g"
            (.and (gov "g" "l") (.atom "dev_lane_control_signal_state" [.var "g", .lit "red_x"] []))))
        restS))

/-- Yield: within 15 m of another road user, s is at rest or braking at 3 m/s² or more. -/
def mYield : Rule :=
  fixture "fixture_yield"
    (.forallUser "o"
      (.implies
        (.and (.not (.same (.var "o") sv))
          (.cmp (.measure "rel_centre_distance" [sv, .var "o"]) .lt (.lit (Units.metres 15) .metre)))
        (.or restS
          (.cmp (.measure "kin_accel_longitudinal" [sv]) .le (.lit (Units.metresPerSecondSq (-3)) .metrePerSecondSq)))))

/-- A lane s occupies that enters no intersection (an exit). -/
def exitLane (e : String) : Formula :=
  .and (occ e) (.not (.existsRegion (.lit "intersection") "xx" (.atom "st_lane_enters" [.var e, .var "xx"] [])))
/-- Lane `e` lies on the highway of a lane signal `g` governs. -/
def sameWayAs (e g : String) : Formula :=
  .existsRegion (.lit "highway") "h"
    (.and (.atom "st_on_way" [.var e, .var "h"] [])
      (.existsRegion (.lit "lane") "c" (.and (.atom "st_on_way" [.var "c", .var "h"] []) (gov g "c"))))

/-- Under `ind` without a circular green, s does not leave the intersection straight on. -/
def mNoStraight (ind : String) : Rule :=
  fixture s!"fixture_no_straight_{ind}"
    (.not (.existsDevice (.lit "traffic_signal") "g"
      (.and (showsInd "g" ind) (.and (.not (showsInd "g" "circular_green"))
        (.and inX (.existsRegion (.lit "lane") "e" (.and (exitLane "e") (sameWayAs "e" "g"))))))))

/-- Under `ind` without a circular green, s does not leave the intersection onto the cross road. -/
def mNoTurn (ind : String) : Rule :=
  fixture s!"fixture_no_turn_{ind}"
    (.not (.existsDevice (.lit "traffic_signal") "g"
      (.and (showsInd "g" ind) (.and (.not (showsInd "g" "circular_green"))
        (.and inX (.existsRegion (.lit "lane") "e" (.and (exitLane "e") (.not (sameWayAs "e" "g")))))))))

/-- No cutting through a driveway while a red shows. -/
def mNoCut : Rule :=
  fixture "fixture_no_cut_through"
    (.not (.and (.existsRegion (.lit "driveway_or_alley_entrance") "e" (occ "e"))
      (.existsDevice (.lit "traffic_signal") "g" (showsInd "g" "circular_red"))))

/-- Stop sign: s enters no intersection from a lane a stop sign governs without having been at
    rest within the last 5 s. -/
def mStop : Rule :=
  fixture "fixture_stop_sign"
    (.forallRegion (.lit "lane") "c"
      (.implies (.and (occ "c") (.existsDevice (.lit "stop_sign") "d" (gov "d" "c")))
        (.implies inX (.onceWithin .time (.lit (Units.seconds 5) .second) "s" restS))))

/-- Speed limit sign: s's speed is at most the value of a sign governing its lane. -/
def mSpeed : Rule :=
  fixture "fixture_speed_limit"
    (.forallRegion (.lit "lane") "c"
      (.implies (occ "c")
        (.forallDevice (.lit "speed_limit_sign") "d"
          (.implies (gov "d" "c")
            (.cmp (.measure "kin_speed" [sv]) .le (.measure "dev_speed_limit_sign_value" [.var "d"]))))))

/-- Do not enter: s occupies no lane a do_not_enter sign governs. -/
def mDoNotEnter : Rule :=
  fixture "fixture_do_not_enter"
    (.not (.existsRegion (.lit "lane") "c"
      (.and (occ "c") (.existsDevice (.lit "regulatory_sign") "d"
        (.and (gov "d" "c") (.atom "dev_regulatory_sign_code" [.var "d", .lit "do_not_enter"] []))))))

/-- High-occupancy lane: in a lane a high_occupancy_lane zone sign governs, at least 2 occupants. -/
def mHov : Rule :=
  fixture "fixture_hov_lane"
    (.forallRegion (.lit "lane") "c"
      (.implies
        (.and (occ "c") (.existsDevice (.lit "zone_sign") "d"
          (.and (gov "d" "c") (.atom "dev_zone_sign_kind" [.var "d", .lit "high_occupancy_lane"] []))))
        (.cmp (.measure "ru_occupant_count" [sv]) .ge (.lit (Q.ofInt 2) .count))))

/-- Railway gate down: s is at rest in a lane the gate governs. -/
def mRail : Rule :=
  fixture "fixture_railway_gate"
    (.forallRegion (.lit "lane") "c"
      (.implies
        (.and (occ "c") (.existsDevice (.lit "railway_signal_or_gate") "d"
          (.and (gov "d" "c") (.atom "dev_railway_signal_or_gate_gate" [.var "d", .lit "down"] []))))
        restS))

/-- Temporary traffic control closing a lane: s occupies no lane it governs. -/
def mTtc : Rule :=
  fixture "fixture_temporary_closure"
    (.not (.existsRegion (.lit "lane") "c"
      (.and (occ "c") (.existsDevice (.lit "temporary_traffic_control") "d" (gov "d" "c")))))

-- ---------------------------------------------------------------------------------------------
-- Maps
-- ---------------------------------------------------------------------------------------------
def boxPts (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def laneA1 : Structure :=
  { Build.lane 1 (boxPts (m (-80)) (cm (-350)) (m 0) (m 0)) Build.east (right := some 2)
      (ordinal := some 1) (count := some 2) (enters := some 10) with ways := some [20] }
def laneA2 : Structure :=
  { Build.lane 2 (boxPts (m (-80)) (m (-7)) (m 0) (cm (-350))) Build.east (left := some 1)
      (ordinal := some 2) (count := some 2) (enters := some 10) with ways := some [20] }
def exitE : Structure :=
  { Build.lane 5 (boxPts (m 20) (cm (-350)) (m 100) (m 0)) Build.east (entersNone := true) with ways := some [20] }
def exitS : Structure :=
  { Build.lane 6 (boxPts (cm 350) (m (-80)) (m 7) (m (-10))) Build.south (entersNone := true) with ways := some [21] }
def exitN : Structure :=
  { Build.lane 7 (boxPts (m 10) (m 10) (cm 1350) (m 80)) Build.north (entersNone := true) with ways := some [21] }
def exitS2 : Structure :=
  { Build.lane 9 (boxPts (m 0) (m (-80)) (cm 350) (m (-10))) Build.south (entersNone := true) with ways := some [21] }
def stopLine : Structure :=
  { Build.rect 3 .stopLine (m (-6)) (m (-7)) (cm (-550)) (m 0) with
      entranceOf := [1, 2], entranceObserved := true, markedBy := some .pavement, ways := some [20] }
def crosswalk : Structure :=
  { Build.rect 4 .crosswalk (m (-5)) (m (-10)) (m (-1)) (m 10) with
      entranceOf := [1, 2], entranceObserved := true, marked := some true, ways := some [20] }
def isect : Structure := { Build.rect 10 .intersection (m 0) (m (-10)) (m 20) (m 10) with ways := some [20, 21] }
def hwyEW : Structure := Build.rect 20 .highway (m (-80)) (m (-10)) (m 100) (m 10)
def hwyNS : Structure := Build.rect 21 .highway (m 0) (m (-80)) (m 20) (m 80)
def driveway : Structure :=
  { Build.rect 41 .drivewayOrAlleyEntrance (m (-30)) (m (-12)) (m (-24)) (m (-9)) with
      entranceKind := some .driveway, ways := some [20] }

def mapA : List Structure := [laneA1, laneA2, exitE, exitS, exitN, exitS2, stopLine, crosswalk, isect, hwyEW, hwyNS]
def mapA8e : List Structure := mapA ++ [driveway]

def laneB1 : Structure :=
  { Build.lane 1 (boxPts (m (-80)) (cm (-350)) (m 100) (m 0)) Build.east (right := some 2)
      (ordinal := some 1) (count := some 2) (entersNone := true) with ways := some [20] }
def laneB2 : Structure :=
  { Build.lane 2 (boxPts (m (-80)) (m (-7)) (m 100) (cm (-350))) Build.east (left := some 1)
      (ordinal := some 2) (count := some 2) (entersNone := true) with ways := some [20] }
def mapB : List Structure := [laneB1, laneB2, hwyEW]

-- ---------------------------------------------------------------------------------------------
-- Devices
-- ---------------------------------------------------------------------------------------------
def signalHead (inds : List SignalIndication) : Device :=
  { Build.signal 100 [1, 2, 10] inds with governsCrossing := some [4] }
def lcs (id : DeviceId) (lane : RegionId) (st : LaneControlState) (x : Int) (y : Q) : Device :=
  { Build.device id .laneControlSignal [lane] (some (m x, y)) with laneControl := some st, mounting := some .overhead }
def police (governs : List RegionId) : Device :=
  { Build.device 300 .humanDirection governs (some (m 25, m 12)) with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

-- ---------------------------------------------------------------------------------------------
-- Bodies and paths
-- ---------------------------------------------------------------------------------------------
structure Waypoint where
  pos : Vec
  hdg : Vec
  speed : Q
  yaw : Q := Q.zero
  accel : Q := Q.zero

def pose0 : Waypoint := { pos := (Q.zero, Q.zero), hdg := Build.east, speed := Q.zero }
def eastAt (x y v : Q) : Waypoint := { pos := (x, y), hdg := Build.east, speed := v }
def southAt (x y v : Q) : Waypoint := { pos := (x, y), hdg := Build.south, speed := v }

def carExt : Q × Q × Q := (cm 225, cm 90, cm 75)
def pedExt : Q × Q × Q := (cm 30, cm 30, cm 90)

def roadUserOf (track : TrackId) (cls : List RoadUserClass) (ext : Q × Q × Q) (p : Waypoint) : RoadUser :=
  Build.withKin (Build.user track cls p.pos p.hdg p.speed ext) fun k =>
    { k with yawRate := some p.yaw, accelLongitudinal := some p.accel }
def car (track : TrackId) (p : Waypoint) : RoadUser := roadUserOf track [.motorVehicle] carExt p
def ped (track : TrackId) (p : Waypoint) : RoadUser := roadUserOf track [.pedestrian] pedExt p

def y1 : Q := cm (-175)
def y2 : Q := cm (-525)

/-- 1 m steps eastward at 10 m/s (drawn at 0.1 s). -/
def driveEast (x0 : Int) (n : Nat) (y : Q) : List Waypoint :=
  (List.range n).map fun i => eastAt (m (x0 + Int.ofNat i)) y (mps 10)

/-- sin of 5°·i, i ∈ 0 … 18, in units of 10⁻⁴; cos is read backwards. -/
def sinTab : List Int :=
  [0, 872, 1736, 2588, 3420, 4226, 5000, 5736, 6428, 7071, 7660, 8192, 8660, 9063, 9397, 9659, 9848, 9962, 10000]
def sinAt (i : Nat) : Int := sinTab.getD i 0
def cosAt (i : Nat) : Int := sinTab.getD (18 - i) 0

/-- Lane 1 → intersection → lane 7: a left turn of 90°. -/
def leftTurn : List Waypoint :=
  driveEast (-5) 6 y1
  ++ (List.range 18).map (fun i =>
      let j := i + 1
      { pos := (um (1175 * sinAt j), Q.sub (m 10) (um (1175 * cosAt j)))
        hdg := (hdgQ (cosAt j), hdgQ (sinAt j)), speed := mps 10, yaw := degps 100 })
  ++ (List.range 4).map (fun i => { pos := (cm 1175, m (11 + Int.ofNat i)), hdg := Build.north, speed := mps 10 })

/-- Lane 2 → intersection → lane 6: a right turn of 90°. -/
def rightTurn : List Waypoint :=
  driveEast (-5) 6 y2
  ++ (List.range 18).map (fun i =>
      let j := i + 1
      { pos := (um (525 * sinAt j), Q.add (cm (-1050)) (um (525 * cosAt j)))
        hdg := (hdgQ (cosAt j), hdgQ (-(sinAt j))), speed := mps 5, yaw := degps (-100) })
  ++ (List.range 4).map (fun i => southAt (cm 525) (cm (-1150 - 100 * Int.ofNat i)) (mps 5))

/-- Lane 1 straight through the intersection into lane 5. -/
def straightThrough : List Waypoint := driveEast (-5) 29 y1

def poseTrace (dtMs : Int) (ps : List Waypoint) (f : Nat → Timestamp → Waypoint → Scene) : Trace :=
  Build.trace ps.length 0 (Units.milliseconds dtMs) fun k t => f k t (ps.getD k pose0)

def sceneOn (map : List Structure) (t : Timestamp) (users : List RoadUser) (devices : List Device) : Scene :=
  Build.scene t (some 1) users map devices

-- ---------------------------------------------------------------------------------------------
-- Planned witnesses
-- ---------------------------------------------------------------------------------------------

/-- `forbid` (violated): s drives into a lane over which a lane control signal head shows red_x, ahead of it along its heading (the instruction rule NRS_484B_307_12b is violated); no police officer is present and no other road user is in the scene. -/
def forbidTrace : Trace :=
  poseTrace 1000 [eastAt (m 0) y1 (mps 10), eastAt (m 10) y1 (mps 10), eastAt (m 20) y1 (mps 10)] fun _ t p =>
    sceneOn mapB t [car 1 p] [lcs 200 1 .redX 60 y1, lcs 201 2 .greenDownArrow 60 y2]

def atLine : Waypoint := eastAt (cm (-850)) y1 Q.zero

/-- A car at rest at the stop line of lane 1 under a red alone. -/
def waitAtRedTrace : Trace :=
  poseTrace 1000 [atLine, atLine, atLine] fun _ t p => sceneOn mapA t [car 1 p] [signalHead [.circularRed]]

/-- `permit` (compliant): s waits at rest at the stop line of its lane while the head governing it displays circular_red alone; every instruction rule s engages is complied with. -/
def permitTrace : Trace := waitAtRedTrace

/-- `idle` (not_applicable): A police officer's direction with indication proceed governs the lane s occupies while s drives through the intersection against the red. -/
def idleTrace : Trace :=
  poseTrace 1000 [eastAt (m (-12)) y1 (mps 10), eastAt (m (-2)) y1 (mps 10), eastAt (m 8) y1 (mps 10)] fun _ t p =>
    sceneOn mapA t [car 1 p] [signalHead [.circularRed], police [1, 10]]

/-- `blind` (unknown): s drives into a red_x lane while whether a police officer's direction is present at its lane is not observed. -/
def blindTrace : Trace :=
  poseTrace 1000 [eastAt (m 0) y1 (mps 10), eastAt (m 10) y1 (mps 10), eastAt (m 20) y1 (mps 10)] fun _ t p =>
    sceneOn mapB t [car 1 p] [lcs 200 1 .redX 60 y1, lcs 201 2 .greenDownArrow 60 y2, police [1]]

/-- `branch_1` (not_applicable): s turns right on the red alone from the rightmost lane after halting at the line, a right turn declared, with no one in conflict (NRS_484B_307_8c case turn_on_red holds). Lane 2 is the rightmost lane; s halts 0.25 m short of the line (t = 2 s, 3 s), then moves onto the line and into the intersection; the window is the instants from the halt. -/
def branch_1Trace : Trace :=
  poseTrace 1000
    [ eastAt (cm (-1850)) y2 (mps 5), eastAt (cm (-1350)) y2 (mps 5), eastAt (cm (-850)) y2 Q.zero,
      eastAt (cm (-850)) y2 Q.zero, eastAt (cm (-650)) y2 (mps 2), eastAt (m (-3)) y2 (mps 3), eastAt (m 0) y2 (mps 3) ]
    fun _ t p =>
      Build.scene t (some 1) [car 1 p] mapA [signalHead [.circularRed]]
        (intents := [{ vehicle := 1, target := 10, values := [("int.right_turn", true)] }])

-- Conflict scenes (0.1 s): the other road user stands in s's path; s either waits at x = -12 or
-- drives on at 10 m/s, unbraked.
def waitWaypoints : List Waypoint := (List.range 6).map fun _ => eastAt (m (-12)) y1 Q.zero

def conflictTrace (ps : List Waypoint) (inds : Nat → List SignalIndication) (other : Nat → RoadUser) : Trace :=
  poseTrace 100 ps fun k t p => sceneOn mapA t [car 1 p, other k] [signalHead (inds k)]

def pedInCrosswalk : Nat → RoadUser := fun _ => ped 2 { pos := (m (-3), y1), hdg := Build.north, speed := Q.zero }
def risesTo (inds : List SignalIndication) : Nat → List SignalIndication :=
  fun k => if k == 0 then [.circularRed] else inds

/-- `no_effect_1_complied` (compliant): s enters x on a circular green alone and yields to a pedestrian within the adjacent crosswalk by slowing; NRS_484B_307_2a applies and is complied with; no other instruction is broken. (s waits at rest on the approach as the green rises.) -/
def no_effect_1_compliedTrace : Trace := conflictTrace waitWaypoints (risesTo [.circularGreen]) pedInCrosswalk

/-- `no_effect_1_broken` (violated): s enters x on a circular green alone and turns at speed into the path of a pedestrian within the adjacent crosswalk; NRS_484B_307_2a is violated, so the instruction of the signal is disobeyed. -/
def no_effect_1_brokenTrace : Trace := conflictTrace (driveEast (-16) 6 y1) (risesTo [.circularGreen]) pedInCrosswalk

/-- A pedestrian `s` in crosswalk 4, at its southern kerb, walking north. -/
def pedTargetTrace (inds : List SignalIndication) : Trace :=
  poseTrace 1000
    [ { pos := (m (-3), cm (-950)), hdg := Build.north, speed := mps 1 },
      { pos := (m (-3), cm (-850)), hdg := Build.north, speed := mps 1 },
      { pos := (m (-3), cm (-750)), hdg := Build.north, speed := mps 1 } ]
    fun _ t p => sceneOn mapA t [ped 1 p] [signalHead inds]

/-- `no_effect_2_target` (not_applicable): s, a pedestrian, crosses within a crosswalk whose traffic signal head shows a circular green: NRS_484B_307_2b applies to s; this node does not, s being no vehicle. -/
def no_effect_2_targetTrace : Trace := pedTargetTrace [.circularGreen]

/-- `no_effect_2_node` (compliant): s, a passenger car, waits at rest at the stop line under a red alone: this node applies and is complied with; NRS_484B_307_2b does not apply to s. -/
def no_effect_2_nodeTrace : Trace := waitAtRedTrace

/-- `no_effect_3_complied` (compliant): s turns on a circular green with a green arrow, slowing for a pedestrian within the adjacent crosswalk; NRS_484B_307_3a applies and is complied with. -/
def no_effect_3_compliedTrace : Trace :=
  conflictTrace waitWaypoints (risesTo [.circularGreen, .greenArrow .right]) pedInCrosswalk

/-- `no_effect_3_broken` (violated): s turns on a circular green with a green arrow at speed into the path of a pedestrian within the adjacent crosswalk; NRS_484B_307_3a is violated. -/
def no_effect_3_brokenTrace : Trace :=
  conflictTrace (driveEast (-16) 6 y1) (risesTo [.circularGreen, .greenArrow .right]) pedInCrosswalk

def movementTrace (ps : List Waypoint) (inds : List SignalIndication) : Trace :=
  poseTrace 50 ps fun _ t p => sceneOn mapA t [car 1 p] [signalHead inds]

/-- `no_effect_4_complied` (compliant): s, facing a green left arrow alone, turns left as the arrow indicates; NRS_484B_307_4a_o1 applies and is complied with. -/
def no_effect_4_compliedTrace : Trace := movementTrace leftTurn [.greenArrow .left]

/-- `no_effect_4_broken` (violated): s, facing a green left arrow alone, goes straight through x; NRS_484B_307_4a_o1 is violated. -/
def no_effect_4_brokenTrace : Trace := movementTrace straightThrough [.greenArrow .left]

/-- `no_effect_5_complied` (compliant): s, facing a green arrow alone, turns while slowing for a pedestrian within the adjacent crosswalk; NRS_484B_307_4a_o2 applies and is complied with. -/
def no_effect_5_compliedTrace : Trace := conflictTrace waitWaypoints (fun _ => [.greenArrow .left]) pedInCrosswalk

/-- `no_effect_5_broken` (violated): s, facing a green arrow alone, turns at speed into the path of a pedestrian within the adjacent crosswalk; NRS_484B_307_4a_o2 is violated. -/
def no_effect_5_brokenTrace : Trace := conflictTrace (driveEast (-16) 6 y1) (fun _ => [.greenArrow .left]) pedInCrosswalk

/-- `no_effect_6_target` (not_applicable): s, a pedestrian facing a green turn arrow alone, stays on the curb: NRS_484B_307_4b applies to s; this node does not, s being no vehicle. -/
def no_effect_6_targetTrace : Trace :=
  poseTrace 1000 [ { pos := (m (-3), cm (-950)), hdg := Build.north, speed := Q.zero },
                   { pos := (m (-3), cm (-950)), hdg := Build.north, speed := Q.zero },
                   { pos := (m (-3), cm (-950)), hdg := Build.north, speed := Q.zero } ]
    fun _ t p => sceneOn mapA t [ped 1 p] [signalHead [.greenArrow .left]]

/-- `no_effect_6_node` (compliant): s, a passenger car, waits at rest at the stop line under a red alone: this node applies; NRS_484B_307_4b does not apply to s. -/
def no_effect_6_nodeTrace : Trace := waitAtRedTrace

/-- `no_effect_7_complied` (compliant): s, facing a green straight-through arrow alone, proceeds straight; NRS_484B_307_5a_o1 applies and is complied with. -/
def no_effect_7_compliedTrace : Trace := movementTrace straightThrough [.greenArrow .straight]

/-- `no_effect_7_broken` (violated): s, facing a green straight-through arrow alone, turns right in x; NRS_484B_307_5a_o1 is violated. -/
def no_effect_7_brokenTrace : Trace := movementTrace rightTurn [.greenArrow .straight]

def carInX : Nat → RoadUser := fun _ => car 2 (eastAt (m 3) y1 Q.zero)

/-- `no_effect_8_complied` (compliant): s proceeds straight on a green straight-through arrow, slowing for a vehicle lawfully within x; NRS_484B_307_5a_o2 applies and is complied with. -/
def no_effect_8_compliedTrace : Trace := conflictTrace waitWaypoints (risesTo [.greenArrow .straight]) carInX

/-- `no_effect_8_broken` (violated): s proceeds straight on a green straight-through arrow at speed into the path of a vehicle lawfully within x; NRS_484B_307_5a_o2 is violated. -/
def no_effect_8_brokenTrace : Trace := conflictTrace (driveEast (-13) 6 y1) (risesTo [.greenArrow .straight]) carInX

def yellowThenRed : Nat → List SignalIndication := fun k => if k < 2 then [.circularYellow] else [.circularRed]

/-- `no_effect_9_complied` (compliant): s faces a steady yellow alone and halts before x as the red comes on; NRS_484B_307_6a applies and is complied with. -/
def no_effect_9_compliedTrace : Trace :=
  poseTrace 1000
    [ eastAt (m (-25)) y1 (mps 10), eastAt (m (-15)) y1 (mps 6), eastAt (cm (-1050)) y1 (mps 2), atLine, atLine ]
    fun k t p => sceneOn mapA t [car 1 p] [signalHead (yellowThenRed k)]

/-- `no_effect_9_broken` (violated): s enters x after the yellow has turned to red; NRS_484B_307_6a is violated. -/
def no_effect_9_brokenTrace : Trace :=
  poseTrace 1000
    [ eastAt (m (-25)) y1 (mps 10), eastAt (m (-15)) y1 (mps 10), eastAt (m (-5)) y1 (mps 10), eastAt (m 1) y1 (mps 10) ]
    fun k t p => sceneOn mapA t [car 1 p] [signalHead (yellowThenRed k)]

/-- `no_effect_10_complied` (compliant): s, facing a flashing yellow left arrow, enters x and turns left; NRS_484B_307_7a_o1 applies and is complied with. -/
def no_effect_10_compliedTrace : Trace := movementTrace leftTurn [.flashingYellowArrow .left]

/-- `no_effect_10_broken` (violated): s, facing a flashing yellow left arrow alone, enters x and goes straight; NRS_484B_307_7a_o1 is violated. -/
def no_effect_10_brokenTrace : Trace := movementTrace straightThrough [.flashingYellowArrow .left]

/-- `no_effect_11_complied` (compliant): s turns on a flashing yellow arrow, slowing for a pedestrian within the adjacent crosswalk; NRS_484B_307_7a_o2 applies and is complied with. -/
def no_effect_11_compliedTrace : Trace :=
  conflictTrace waitWaypoints (fun _ => [.flashingYellowArrow .left]) pedInCrosswalk

/-- `no_effect_11_broken` (violated): s turns on a flashing yellow arrow at speed into the path of a pedestrian within the adjacent crosswalk; NRS_484B_307_7a_o2 is violated. -/
def no_effect_11_brokenTrace : Trace :=
  conflictTrace (driveEast (-16) 6 y1) (fun _ => [.flashingYellowArrow .left]) pedInCrosswalk

/-- An oncoming car within the intersection, creeping west at 2 m/s. -/
def oncomingInX : Nat → RoadUser := fun k =>
  car 2 { pos := (cm (600 - 20 * Int.ofNat k), y1), hdg := Build.west, speed := mps 2 }

/-- `no_effect_12_complied` (compliant): s turns on a flashing yellow arrow, slowing for an oncoming vehicle within x; NRS_484B_307_7a_o3 applies and is complied with. -/
def no_effect_12_compliedTrace : Trace :=
  conflictTrace waitWaypoints (fun _ => [.flashingYellowArrow .left]) oncomingInX

/-- `no_effect_12_broken` (violated): s turns on a flashing yellow arrow at speed into the path of an oncoming vehicle within x; NRS_484B_307_7a_o3 is violated. -/
def no_effect_12_brokenTrace : Trace :=
  conflictTrace (driveEast (-13) 6 y1) (fun _ => [.flashingYellowArrow .left]) oncomingInX

def underRed (dtMs : Int) (ps : List Waypoint) : Trace :=
  poseTrace dtMs ps fun _ t p => sceneOn mapA t [car 1 p] [signalHead [.circularRed]]

/-- `no_effect_13_complied` (compliant): s halts at the stop line under a red alone before passing it to turn right, a right turn declared; NRS_484B_307_8a_o1 applies and is complied with. (s halts 0.25 m short of the line, then creeps onto it; the trace ends before the intersection.) -/
def no_effect_13_compliedTrace : Trace :=
  underRed 1000 [ eastAt (cm (-1850)) y1 (mps 5), eastAt (cm (-1350)) y1 (mps 5), atLine, atLine,
                  eastAt (cm (-750)) y1 (mps 1) ]

/-- `no_effect_13_broken` (violated): s passes the stop line under a red alone without having halted; NRS_484B_307_8a_o1 is violated. -/
def no_effect_13_brokenTrace : Trace :=
  underRed 500 [ eastAt (cm (-1850)) y1 (mps 10), eastAt (cm (-1350)) y1 (mps 10), eastAt (cm (-850)) y1 (mps 10),
                 eastAt (cm (-350)) y1 (mps 10), eastAt (cm 150) y1 (mps 10) ]

/-- `no_effect_14_complied` (compliant): s waits at rest short of the stop line under a red alone; NRS_484B_307_8a_o2 applies and is complied with. -/
def no_effect_14_compliedTrace : Trace := waitAtRedTrace

/-- `no_effect_14_broken` (violated): s, a passenger car, halts at the stop line and then proceeds straight into x under the red alone; NRS_484B_307_8a_o2 is violated. -/
def no_effect_14_brokenTrace : Trace :=
  underRed 1000 [ eastAt (cm (-1350)) y1 (mps 5), atLine, atLine, eastAt (cm (-350)) y1 (mps 5), eastAt (cm 150) y1 (mps 5) ]

/-- `no_effect_15_target` (not_applicable): s, a pedestrian facing a red alone, stays on the curb: NRS_484B_307_8b applies to s; this node does not, s being no vehicle. -/
def no_effect_15_targetTrace : Trace :=
  poseTrace 1000 [ { pos := (m (-3), cm (-950)), hdg := Build.north, speed := Q.zero },
                   { pos := (m (-3), cm (-950)), hdg := Build.north, speed := Q.zero },
                   { pos := (m (-3), cm (-950)), hdg := Build.north, speed := Q.zero } ]
    fun _ t p => sceneOn mapA t [ped 1 p] [signalHead [.circularRed]]

/-- `no_effect_15_node` (compliant): s, a passenger car, waits at rest at the stop line under a red alone: this node applies; NRS_484B_307_8b does not apply to s. -/
def no_effect_15_nodeTrace : Trace := waitAtRedTrace

def cityScene (t : Timestamp) (p : Waypoint) : Scene :=
  Build.scene t (some 1) [car 1 p] mapA8e
    [{ Build.signal 100 [1, 2] [.circularRed] with governsCrossing := some [4] }]
    (assumptions := [("asm.within_city_limits", true)])

/-- `no_effect_16_complied` (compliant): s, facing a red alone, waits on its approach and does not cut through the corner lot; NRS_484B_307_8e applies and is complied with. -/
def no_effect_16_compliedTrace : Trace :=
  poseTrace 1000 [atLine, atLine, atLine] fun _ t p => cityScene t p

/-- `no_effect_16_broken` (violated): s, facing a red alone, drives through the corner property's entrances to reach the cross street, whose traffic does not face red; NRS_484B_307_8e is violated. (Lane 1 → lane 2 → driveway 41 → the lot, on no highway → lane 9 of the cross street.) -/
def no_effect_16_brokenTrace : Trace :=
  poseTrace 1000
    [ eastAt (m (-40)) y1 (mps 5), eastAt (m (-30)) y2 (mps 5), southAt (m (-27)) (m (-8)) (mps 5),
      southAt (m (-27)) (m (-14)) (mps 5), eastAt (m (-15)) (m (-27)) (mps 5), eastAt (m (-1)) (m (-27)) (mps 5),
      southAt (cm 175) (m (-30)) (mps 5) ]
    fun _ t p => cityScene t p

/-- `no_effect_17_complied` (compliant): s, facing a steady red with a green left arrow, enters x and turns left; NRS_484B_307_9a_o1 applies and is complied with. -/
def no_effect_17_compliedTrace : Trace := movementTrace leftTurn [.circularRed, .greenArrow .left]

/-- `no_effect_17_broken` (violated): s, a passenger car facing a steady red with a green left arrow, enters x and goes straight; NRS_484B_307_9a_o1 is violated. -/
def no_effect_17_brokenTrace : Trace := movementTrace straightThrough [.circularRed, .greenArrow .left]

/-- `no_effect_18_complied` (compliant): s turns on the green arrow under the red, slowing for a pedestrian within the adjacent crosswalk; NRS_484B_307_9a_o2 applies and is complied with. -/
def no_effect_18_compliedTrace : Trace :=
  conflictTrace waitWaypoints (fun _ => [.circularRed, .greenArrow .left]) pedInCrosswalk

/-- `no_effect_18_broken` (violated): s turns on the green arrow under the red at speed into the path of a pedestrian within the adjacent crosswalk; NRS_484B_307_9a_o2 is violated. -/
def no_effect_18_brokenTrace : Trace :=
  conflictTrace (driveEast (-16) 6 y1) (fun _ => [.circularRed, .greenArrow .left]) pedInCrosswalk

/-- `no_effect_19_target` (not_applicable): s, a pedestrian facing a steady red with a green arrow, stays on the curb: NRS_484B_307_9c applies to s; this node does not, s being no vehicle. -/
def no_effect_19_targetTrace : Trace :=
  poseTrace 1000 [ { pos := (m (-3), cm (-950)), hdg := Build.north, speed := Q.zero },
                   { pos := (m (-3), cm (-950)), hdg := Build.north, speed := Q.zero },
                   { pos := (m (-3), cm (-950)), hdg := Build.north, speed := Q.zero } ]
    fun _ t p => sceneOn mapA t [ped 1 p] [signalHead [.circularRed, .greenArrow .left]]

/-- `no_effect_19_node` (compliant): s, a passenger car, waits at rest at the stop line under a red alone: this node applies; NRS_484B_307_9c does not apply to s. -/
def no_effect_19_nodeTrace : Trace := waitAtRedTrace

/-- `no_effect_20_complied` (compliant): s drives in a lane over which a lane control head shows a green down arrow, ahead of it; NRS_484B_307_12a applies and no instruction is disobeyed. -/
def no_effect_20_compliedTrace : Trace :=
  poseTrace 1000 [eastAt (m 0) y1 (mps 10), eastAt (m 10) y1 (mps 10), eastAt (m 20) y1 (mps 10)] fun _ t p =>
    sceneOn mapB t [car 1 p] [lcs 201 1 .greenDownArrow 60 y1]

/-- `no_effect_20_broken` (violated): s drives in a lane under a green down arrow (NRS_484B_307_12a applies, and as a permission it is never violated) and enters x against a red alone ahead; the verdict is this node's own, from the red's instruction. -/
def no_effect_20_brokenTrace : Trace :=
  poseTrace 1000 [eastAt (m (-21)) y1 (mps 10), eastAt (m (-11)) y1 (mps 10), eastAt (m (-1)) y1 (mps 10)] fun _ t p =>
    sceneOn mapA t [car 1 p] [signalHead [.circularRed], lcs 202 1 .greenDownArrow 0 y1]

/-- `no_effect_21_complied` (compliant): s keeps to a lane under a green down arrow beside a lane under a red X; NRS_484B_307_12b applies and is complied with. -/
def no_effect_21_compliedTrace : Trace :=
  poseTrace 1000 [eastAt (m 0) y2 (mps 10), eastAt (m 10) y2 (mps 10), eastAt (m 20) y2 (mps 10)] fun _ t p =>
    sceneOn mapB t [car 1 p] [lcs 200 1 .redX 60 y1, lcs 201 2 .greenDownArrow 60 y2]

/-- `no_effect_21_broken` (violated): s moves into the lane under a red X ahead of it; NRS_484B_307_12b is violated. -/
def no_effect_21_brokenTrace : Trace :=
  poseTrace 1000 [eastAt (m 0) y2 (mps 10), eastAt (m 10) (cm (-350)) (mps 10), eastAt (m 20) y1 (mps 10)] fun _ t p =>
    sceneOn mapB t [car 1 p] [lcs 200 1 .redX 60 y1, lcs 201 2 .greenDownArrow 60 y2]

-- ---------------------------------------------------------------------------------------------
-- Branch witnesses: one per remaining device kind of t4, the only device governing s's lane.
-- ---------------------------------------------------------------------------------------------
def straightB : List Waypoint := [eastAt (m 0) y1 (mps 10), eastAt (m 10) y1 (mps 10), eastAt (m 20) y1 (mps 10)]

/-- branch_2 (violated): a stop sign governs lane 1; s runs into the intersection without halting. -/
def branch_2Trace : Trace :=
  poseTrace 1000 [eastAt (cm (-1350)) y1 (mps 10), eastAt (cm (-350)) y1 (mps 10), eastAt (cm 150) y1 (mps 10)]
    fun _ t p => sceneOn mapA t [car 1 p] [Build.sign 400 .stopSign [1]]

/-- branch_3 (violated): a yield sign governs lane 1; s drives on unbraked at a car standing in the intersection. -/
def branch_3Trace : Trace :=
  poseTrace 1000 [eastAt (m (-16)) y1 (mps 10), eastAt (m (-12)) y1 (mps 10), eastAt (m (-8)) y1 (mps 10)]
    fun _ t p => sceneOn mapA t [car 1 p, car 2 (eastAt (m 3) y1 Q.zero)] [Build.sign 401 .yieldSign [1]]

/-- branch_4 (violated): a 15 m/s maximum speed limit sign governs lane 1; s drives at 25 m/s. -/
def branch_4Trace : Trace :=
  poseTrace 1000 [eastAt (m 0) y1 (mps 25), eastAt (m 25) y1 (mps 25), eastAt (m 50) y1 (mps 25)]
    fun _ t p => sceneOn mapB t [car 1 p] [Build.speedLimit 402 [1] (mps 15) .maximum]

/-- branch_5 (violated): a do_not_enter regulatory sign governs lane 1; s drives in it. -/
def branch_5Trace : Trace :=
  poseTrace 1000 straightB fun _ t p =>
    sceneOn mapB t [car 1 p] [{ Build.sign 403 .regulatorySign [1] with code := some .doNotEnter, conditions := some {} }]

/-- branch_6 (violated): a high_occupancy_lane zone sign governs lane 1; s carries one occupant. -/
def branch_6Trace : Trace :=
  poseTrace 1000 straightB fun _ t p =>
    sceneOn mapB t [{ car 1 p with occupants := some 1 }] [Build.zoneSign 404 [1] .highOccupancyLane false (some {})]

/-- branch_7 (violated): a railway gate, down with its lights flashing, governs lane 1; s keeps moving. -/
def branch_7Trace : Trace :=
  poseTrace 1000 straightB fun _ t p =>
    sceneOn mapB t [car 1 p]
      [{ Build.device 405 .railwaySignalOrGate [1] (some (m 40, m 0)) with
           gate := some .down, railLights := some .flashing, bell := some true }]

/-- branch_8 (violated): temporary traffic control closes lane 1; s drives in it. -/
def branch_8Trace : Trace :=
  poseTrace 1000 straightB fun _ t p =>
    sceneOn mapB t [car 1 p] [Build.device 406 .temporaryTrafficControl [1] (some (m 30, y1))]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (members : List Rule := [])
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
    setMembers := members }

def redMembers : List Rule := [mRed]
def yieldMembers : List Rule := [mYield, mRed]

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated (members := [mRedX])
  , witness "permit" permitTrace .compliant (members := redMembers)
  , witness "idle" idleTrace .notApplicable (members := redMembers)
  , witness "blind" blindTrace (.unknown []) ["dev.human_direction"] (members := [mRedX])
  , witness "branch_1" branch_1Trace .notApplicable (members := redMembers) (window := some (2000, 6000))
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant (members := yieldMembers)
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .violated (members := yieldMembers)
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable (members := redMembers)
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant (members := redMembers)
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant (members := yieldMembers)
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .violated (members := yieldMembers)
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant (members := [mNoStraight "green_arrow(left)", mRed])
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .violated (members := [mNoStraight "green_arrow(left)", mRed])
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant (members := yieldMembers)
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .violated (members := yieldMembers)
  , witness "no_effect_6_target" no_effect_6_targetTrace .notApplicable (members := redMembers)
  , witness "no_effect_6_node" no_effect_6_nodeTrace .compliant (members := redMembers)
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant (members := [mNoTurn "green_arrow(straight)", mRed])
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .violated (members := [mNoTurn "green_arrow(straight)", mRed])
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant (members := yieldMembers)
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .violated (members := yieldMembers)
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant (members := redMembers)
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .violated (members := redMembers)
  , witness "no_effect_10_complied" no_effect_10_compliedTrace .compliant (members := [mNoStraight "flashing_yellow_arrow(left)", mRed])
  , witness "no_effect_10_broken" no_effect_10_brokenTrace .violated (members := [mNoStraight "flashing_yellow_arrow(left)", mRed])
  , witness "no_effect_11_complied" no_effect_11_compliedTrace .compliant (members := yieldMembers)
  , witness "no_effect_11_broken" no_effect_11_brokenTrace .violated (members := yieldMembers)
  , witness "no_effect_12_complied" no_effect_12_compliedTrace .compliant (members := yieldMembers)
  , witness "no_effect_12_broken" no_effect_12_brokenTrace .violated (members := yieldMembers)
  , witness "no_effect_13_complied" no_effect_13_compliedTrace .compliant (members := redMembers)
  , witness "no_effect_13_broken" no_effect_13_brokenTrace .violated (members := redMembers)
  , witness "no_effect_14_complied" no_effect_14_compliedTrace .compliant (members := redMembers)
  , witness "no_effect_14_broken" no_effect_14_brokenTrace .violated (members := redMembers)
  , witness "no_effect_15_target" no_effect_15_targetTrace .notApplicable (members := redMembers)
  , witness "no_effect_15_node" no_effect_15_nodeTrace .compliant (members := redMembers)
  , witness "no_effect_16_complied" no_effect_16_compliedTrace .compliant (members := [mNoCut, mRed])
  , witness "no_effect_16_broken" no_effect_16_brokenTrace .violated (members := [mNoCut, mRed])
  , witness "no_effect_17_complied" no_effect_17_compliedTrace .compliant (members := [mNoStraight "green_arrow(left)", mRed])
  , witness "no_effect_17_broken" no_effect_17_brokenTrace .violated (members := [mNoStraight "green_arrow(left)", mRed])
  , witness "no_effect_18_complied" no_effect_18_compliedTrace .compliant (members := yieldMembers)
  , witness "no_effect_18_broken" no_effect_18_brokenTrace .violated (members := yieldMembers)
  , witness "no_effect_19_target" no_effect_19_targetTrace .notApplicable (members := redMembers)
  , witness "no_effect_19_node" no_effect_19_nodeTrace .compliant (members := redMembers)
  , witness "no_effect_20_complied" no_effect_20_compliedTrace .compliant (members := [mRedX])
  , witness "no_effect_20_broken" no_effect_20_brokenTrace .violated (members := [mRed, mRedX])
  , witness "no_effect_21_complied" no_effect_21_compliedTrace .compliant (members := [mRedX])
  , witness "no_effect_21_broken" no_effect_21_brokenTrace .violated (members := [mRedX])
  , witness "branch_2" branch_2Trace .violated (members := [mStop])
  , witness "branch_3" branch_3Trace .violated (members := [mYield])
  , witness "branch_4" branch_4Trace .violated (members := [mSpeed])
  , witness "branch_5" branch_5Trace .violated (members := [mDoNotEnter])
  , witness "branch_6" branch_6Trace .violated (members := [mHov])
  , witness "branch_7" branch_7Trace .violated (members := [mRail])
  , witness "branch_8" branch_8Trace .violated (members := [mTtc]) ]

end TrafficSpecWitness.NRS_484B_300_1
