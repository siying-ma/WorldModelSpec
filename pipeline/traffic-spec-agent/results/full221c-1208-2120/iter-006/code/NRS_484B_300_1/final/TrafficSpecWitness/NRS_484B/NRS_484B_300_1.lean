/-
  Witnesses for NRS_484B_300_1.

  Geometry (metres, +x east, +y north; every figure is the witness's own):
  - Highway 30 runs east–west (y ∈ [-4, 4]), highway 31 north–south (x ∈ [0, 8]); the intersection
    20 is x ∈ [0, 8], y ∈ [-4, 4] and lies on both.
  - Lane 10 (the approach c): x ∈ [-100, 0], y ∈ [-4, 0], eastbound, entering 20, on 30.
    Lane 11 westbound (y ∈ [0, 4]); lane 12 the eastbound exit (x ≥ 8); lane 13 the northbound exit
    of the north leg (x ∈ [4, 8], y ≥ 4); lane 14 the southbound exit of the south leg (x ∈ [0, 4],
    y ≤ -4); lane 15 the southbound approach of the north leg (x ∈ [0, 4], y ≥ 4), entering 20.
  - Stop line 41 (x ∈ [-6, -5.6]) marks the entrance of lane 10; crosswalk 40 (x ∈ [-4, 0],
    y ∈ [-4, 4]) marks it too where the map includes it.
  - Lane-control map: highway 60 (y ∈ [-8, 0]); eastbound lanes 61 (y ∈ [-4, 0]) and 62
    (y ∈ [-8, -4]); heads 63 (green down arrow, over 61) and 64 (red X, over 62) at x = 50.
  - Subject: track 1, a car (half extents 2 × 1 × 1) or a motorcycle (1 × 0.5 × 0.8), or a
    pedestrian (0.3 × 0.3 × 0.9). A pedestrian other is track 2. Observations every 0.1 s, and
    every 10 ms in the witnesses that read a heading change since entry (the turning and
    straight-through ones), so that no interval exceeds the reviewed integration step.
  - A halt at the stopping place is a car centred at x = -8.3 (front 0.3 m short of the stop line).
  - Turns: 9 steps of 10° (yaw rate ±1000°/s at 10 ms) on arcs through the intersection; entry
    when the front passes x = 0, leaving when the footprint clears the intersection.
  Set members: `lawful` ranges over each witness's own members: a stop-sign rule (halt before
  occupying an intersection whose approach a stop sign governs), a red-entry rule (no occupying an
  intersection entered from a carrier whose head shows circular red) and, for each `no_effect`
  pair, a member whose obligation is compliance with that library rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_300_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_300_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- `x0 + step · k`. -/
def lin (x0 step : Q) (k : Nat) : Q := Q.add x0 (Q.mul step (Q.ofInt (Int.ofNat k)))

def rectPts (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

-- ------------------------------------------------------------------------------------------
-- The intersection map
-- ------------------------------------------------------------------------------------------
def hwyEW : Structure := Build.rect 30 .highway (m (-100)) (m (-4)) (m 100) (m 4)
def hwyNS : Structure := Build.rect 31 .highway (m 0) (m (-100)) (m 8) (m 100)
def isect : Structure := { Build.rect 20 .intersection (m 0) (m (-4)) (m 8) (m 4) with ways := some [30, 31] }
def laneC (count : Nat) : Structure :=
  { Build.lane 10 (rectPts (m (-100)) (m (-4)) (m 0) (m 0)) Build.east
      (ordinal := some 1) (count := some count) (enters := some 20) with ways := some [30] }
def laneW : Structure :=
  { Build.lane 11 (rectPts (m (-100)) (m 0) (m 0) (m 4)) Build.west (entersNone := true) with ways := some [30] }
def laneEExit : Structure :=
  { Build.lane 12 (rectPts (m 8) (m (-4)) (m 100) (m 0)) Build.east (entersNone := true) with ways := some [30] }
def laneNExit : Structure :=
  { Build.lane 13 (rectPts (m 4) (m 4) (m 8) (m 100)) Build.north (entersNone := true) with ways := some [31] }
def laneSExit : Structure :=
  { Build.lane 14 (rectPts (m 0) (m (-100)) (m 4) (m (-4))) Build.south (entersNone := true) with ways := some [31] }
def laneSApproach : Structure :=
  { Build.lane 15 (rectPts (m 0) (m 4) (m 4) (m 100)) Build.south (enters := some 20) with ways := some [31] }
def stopLine : Structure :=
  { Build.rect 41 .stopLine (cm (-600)) (m (-4)) (cm (-560)) (m 0) with
      entranceOf := [10], entranceObserved := true, markedBy := some .pavement, ways := some [30] }
def crosswalk : Structure :=
  { Build.rect 40 .crosswalk (m (-4)) (m (-4)) (m 0) (m 4) with
      entranceOf := [10], entranceObserved := true, marked := some true, ways := some [30] }

/-- The map: `count` lanes in lane 10's direction (1: lane 10 is the rightmost), with or without
    the crosswalk. -/
def mapI (count : Nat) (withCrosswalk : Bool) : List Structure :=
  [hwyEW, hwyNS, isect, laneC count, laneW, laneEExit, laneNExit, laneSExit, laneSApproach, stopLine]
    ++ (if withCrosswalk then [crosswalk] else [])

-- Devices
def stopSign : Device := Build.sign 50 .stopSign [10]
def head (shows : List SignalIndication) : Device :=
  { Build.signal 51 [10] shows with inoperative := some false, uncovered := some true }
/-- The head of lane 10 directing crossing on crosswalk 40 too. -/
def headX (shows : List SignalIndication) : Device :=
  { head shows with governsCrossing := some [40] }
/-- The head of lane 15, the intersecting way's approach. -/
def head2 (shows : List SignalIndication) : Device :=
  { Build.signal 55 [15] shows with inoperative := some false, uncovered := some true }
def officer : Device :=
  { Build.device 52 .humanDirection [10] (some (m 4, m 0)) with
      humanRole := some .policeOfficer, humanIndication := some .proceed }

-- ------------------------------------------------------------------------------------------
-- Road users
-- ------------------------------------------------------------------------------------------
def carAt (x y : Q) (h : Vec) (v : Q) (yaw : Q := Q.zero) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] (x, y) h v (m 2, m 1, m 1))
    fun kn => { kn with yawRate := some yaw, accelLongitudinal := some Q.zero }
def motoAt (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorcycle] (x, y) h v (m 1, cm 50, cm 80))
    fun kn => { kn with yawRate := some Q.zero, accelLongitudinal := some Q.zero }
def pedAt (track : TrackId) (x y : Q) (v : Q) : RoadUser :=
  Build.withKin (Build.user track [.pedestrian] (x, y) Build.north v (cm 30, cm 30, cm 90))
    fun kn => { kn with yawRate := some Q.zero, accelLongitudinal := some Q.zero }

/-- The subject as a pedestrian walking north within crosswalk 40. -/
def pedS (k : Nat) : RoadUser := pedAt 1 (m (-2)) (lin (m (-3)) (cm 20) k) (m 1)
/-- A pedestrian standing within crosswalk 40 on lane 10's line of travel. -/
def pedU : RoadUser := pedAt 2 (m (-2)) (m (-2)) Q.zero

def unitH (a b : Int) : Vec := (Units.ratio a 1000, Units.ratio b 1000)

/-- Left arc (centre (-1.5, 5.5), radius 7.5): x cm, y cm, heading ‰. -/
def leftArc : List (Int × Int × Int × Int) :=
  [(-20, -190, 985, 174), (107, -155, 940, 342), (225, -100, 866, 500), (332, -25, 766, 643),
   (425, 68, 643, 766), (500, 175, 500, 866), (555, 294, 342, 940), (589, 420, 174, 985),
   (600, 550, 0, 1000)]
/-- Right arc (centre (-1.5, -5.5), radius 3.5). -/
def rightArc : List (Int × Int × Int × Int) :=
  [(-89, -205, 985, -174), (-30, -220, 940, -342), (25, -247, 866, -500), (75, -282, 766, -643),
   (118, -325, 643, -766), (153, -375, 500, -866), (179, -430, 342, -940), (195, -489, 174, -985),
   (200, -550, 0, -1000)]

def arcAt (arc : List (Int × Int × Int × Int)) (j : Nat) (yaw : Q) : RoadUser :=
  match arc[j]? with
  | some (x, y, a, b) => carAt (cm x) (cm y) (unitH a b) (m 10) yaw
  | none => carAt (m 0) (m 0) Build.east (m 10)

/-- Approach from x = -6 to the entry at x = -1.5 (k = 3), then a left turn onto lane 13. -/
def leftTurn (k : Nat) : RoadUser :=
  if k ≤ 3 then carAt (lin (m (-6)) (cm 150) k) (m (-2)) Build.east (m 10)
  else if k ≤ 12 then arcAt leftArc (k - 4) (Units.degrees 1000)
  else carAt (m 6) (lin (cm 650) (m 1) (k - 13)) Build.north (m 10)

/-- Approach, entry at k = 3, then a right turn onto lane 14. -/
def rightTurn (k : Nat) : RoadUser :=
  if k ≤ 3 then carAt (lin (m (-6)) (cm 150) k) (m (-2)) Build.east (m 10)
  else if k ≤ 12 then arcAt rightArc (k - 4) (Units.degrees (-1000))
  else carAt (m 2) (lin (cm (-650)) (m (-1)) (k - 13)) Build.south (m 10)

/-- Straight through: entry at k = 3 (x = -1.5), off the intersection from k = 11 (x = 10.5). -/
def straight (k : Nat) : RoadUser := carAt (lin (m (-6)) (cm 150) k) (m (-2)) Build.east (m 10)

/-- Stop-sign approach without a halt: entry at k = 16, the rear still on lane 10 at k = 19. -/
def noHalt (k : Nat) : RoadUser := carAt (lin (m (-18)) (m 1) k) (m (-2)) Build.east (m 10)

/-- Approach, halt at the stopping place for k = 10…14, then on into the intersection (k ≥ 19). -/
def haltThenGo (k : Nat) : RoadUser :=
  if k ≤ 9 then carAt (lin (m (-18)) (m 1) k) (m (-2)) Build.east (m 10)
  else if k ≤ 14 then carAt (cm (-830)) (m (-2)) Build.east Q.zero
  else carAt (lin (cm (-830)) (cm 150) (k - 14)) (m (-2)) Build.east (m 10)

/-- The yield conflict: s on lane 10 at 10 m/s from x = -12 to -8, straight at pedestrian 2. -/
def atPed (k : Nat) : RoadUser := carAt (lin (m (-12)) (m 1) k) (m (-2)) Build.east (m 10)

/-- On the approach far upstream, no conflict. -/
def farApproach (k : Nat) : RoadUser := carAt (lin (m (-30)) (m 1) k) (m (-2)) Build.east (m 10)

-- ------------------------------------------------------------------------------------------
-- Traces
-- ------------------------------------------------------------------------------------------
def dt : Q := Units.milliseconds 100

def asmLawful : List (AsmId × Bool) :=
  [("asm.lawful_presence_in_intersection_or_adjacent_crosswalk", true),
   ("asm.lawful_presence_in_adjacent_crosswalk", true),
   ("asm.lawful_use_of_intersection", true)]

def mkTrace (n : Nat) (sAt : Nat → RoadUser) (others : List RoadUser) (map : List Structure)
    (devs : Nat → List Device) (asms : List (AsmId × Bool) := []) (step : Q := dt) : Trace :=
  Build.trace n 0 step fun k t =>
    Build.scene t (some 1) (sAt k :: others) map (devs k) (assumptions := asms)

/-- The sampling of the witnesses that read a heading change: 10 ms. -/
def dtTurn : Q := Units.milliseconds 10

/-- Red alone at the first two observations, `shows` from the third. -/
def risesAt2 (shows : List SignalIndication) (k : Nat) : List Device :=
  [head (if k < 2 then [.circularRed] else shows)]

/-- A yield rule's complied trace: the display rises at k = 2, no other road user. -/
def yieldComplied (shows : List SignalIndication) : Trace :=
  mkTrace 5 farApproach [] (mapI 2 true) (risesAt2 shows) asmLawful
/-- A yield rule's broken trace: the display rises at k = 2, pedestrian 2 stands in the crosswalk. -/
def yieldBroken (shows : List SignalIndication) : Trace :=
  mkTrace 5 atPed [pedU] (mapI 2 true) (risesAt2 shows) asmLawful

/-- A pedestrian subject within crosswalk 40, directed by a head showing `shows`. -/
def pedTarget (shows : List SignalIndication) : Trace :=
  mkTrace 5 pedS [] (mapI 2 true) (fun _ => [headX shows])

def stopPermitTrace : Trace := mkTrace 23 haltThenGo [] (mapI 2 false) (fun _ => [stopSign])
def stopForbidTrace : Trace := mkTrace 20 noHalt [] (mapI 2 false) (fun _ => [stopSign])

-- Lane-control map
def hwyLC : Structure := Build.rect 60 .highway (m (-100)) (m (-8)) (m 100) (m 0)
def lc1 : Structure :=
  { Build.lane 61 (rectPts (m (-100)) (m (-4)) (m 100) (m 0)) Build.east (entersNone := true) with ways := some [60] }
def lc2 : Structure :=
  { Build.lane 62 (rectPts (m (-100)) (m (-8)) (m 100) (m (-4))) Build.east (entersNone := true) with ways := some [60] }
def lcHead1 : Device :=
  { Build.device 63 .laneControlSignal [61] (some (m 50, m (-2))) with laneControl := some .greenDownArrow }
def lcHead2 : Device :=
  { Build.device 64 .laneControlSignal [62] (some (m 50, m (-6))) with laneControl := some .redX }
def mapLC : List Structure := [hwyLC, lc1, lc2]
def lcTrace (yAt : Nat → Q) : Trace :=
  mkTrace 8 (fun k => carAt (lin (m (-10)) (m 1) k) (yAt k) Build.east (m 10)) [] mapLC
    (fun _ => [lcHead1, lcHead2])

-- ------------------------------------------------------------------------------------------
-- Set members
-- ------------------------------------------------------------------------------------------
def vs : Arg := .var "s"

/-- A stop sign's instruction: occupying an intersection whose approach lane a stop sign governs,
    the road user has been at rest at some earlier observation. -/
def mStop : Rule :=
  { id := "w_stop_sign_halt"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability :=
      .existsRegion (.lit "intersection") "x"
        (.and (.atom "rel_occupies" [vs, .var "x"] [])
          (.existsRegion (.lit "lane") "c"
            (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
              (.existsDevice (.lit "stop_sign") "g" (.atom "dev_governs" [.var "g", .var "c"] [])))))
    obligation := .since .tt (.cmp (.measure "kin_speed" [vs]) .eq (.lit Q.zero .metrePerSecond))
    purposes := [.deviceInstruction] }

/-- A steady red's instruction, stated bluntly: no occupying an intersection entered from a lane
    whose head shows circular red. -/
def mRedEntry : Rule :=
  { id := "w_red_no_entry"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability :=
      .existsRegion (.lit "intersection") "x"
        (.and (.atom "rel_occupies" [vs, .var "x"] [])
          (.existsRegion (.lit "lane") "c"
            (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
              (.existsDevice (.lit "traffic_signal") "g"
                (.and (.atom "dev_governs" [.var "g", .var "c"] [])
                      (.atom "dev_traffic_signal_shows" [.var "g", .lit "circular_red"] []))))))
    obligation := .ff
    purposes := [.deviceInstruction] }

/-- A member standing for a library rule of the device-instruction purpose: compliance with it. -/
def mLib (id : String) : Rule :=
  { id := s!"w_{id}"
    laws := []
    binders := [{ name := "s", cls := .tt }]
    applicability := .tt
    obligation := .rule id [("s", "s")]
    purposes := [.deviceInstruction] }

-- ------------------------------------------------------------------------------------------
-- The planned witnesses
-- ------------------------------------------------------------------------------------------

/-- `forbid` (violated): s, a vehicle alone in the scene, approaches an intersection on a carrier governed by a stop sign and enters the intersection without coming to rest at the stop line marking its entrance; no police officer directs traffic there; the stop-sign rule stating that device's instruction is violated for s. -/
def forbidTrace : Trace := stopForbidTrace

/-- `permit` (compliant): Same approach; s comes to rest at the stop line, then enters; every device-instruction rule engaged for s is complied with; no officer directs traffic. -/
def permitTrace : Trace := stopPermitTrace

/-- `idle` (not_applicable): s is a pedestrian walking in a crosswalk; it carries no class of the vehicle aggregate, so the node does not apply. -/
def idleTrace : Trace := mkTrace 5 pedS [] (mapI 2 true) (fun _ => [])

/-- `blind` (unknown): s enters the intersection without stopping as in forbid, but the source does not observe whether a police officer's direction governs s's carrier, so whether the duty is lifted is unknown. -/
def blindTrace : Trace := stopForbidTrace

/-- `branch_1` (not_applicable): A police officer standing in the intersection directs s's carrier with indication proceed; s enters without stopping at the stop line: the officer's direction lifts the device duty. -/
def branch_1Trace : Trace := mkTrace 20 noHalt [] (mapI 2 false) (fun _ => [stopSign, officer])

/-- `no_effect_1_complied` (compliant): circular green alone rising at k = 2, no other road user; NRS_484B_307_2a applies on the approach and is complied with. -/
def no_effect_1_compliedTrace : Trace := yieldComplied [.circularGreen]

/-- `no_effect_1_broken` (violated): circular green alone from k = 2, pedestrian standing in the crosswalk on s's line, s at 10 m/s neither halting nor braking: NRS_484B_307_2a violated. -/
def no_effect_1_brokenTrace : Trace := yieldBroken [.circularGreen]

/-- `no_effect_2_target` (not_applicable): s is a pedestrian within a crosswalk on a highway whose crossing a head directs with circular green alone. -/
def no_effect_2_targetTrace : Trace := pedTarget [.circularGreen]

/-- `no_effect_2_node` (compliant): s, a vehicle, halts under a stop sign then proceeds. -/
def no_effect_2_nodeTrace : Trace := stopPermitTrace

/-- `no_effect_3_complied` (compliant): circular green with a green left arrow, no other road user. -/
def no_effect_3_compliedTrace : Trace := yieldComplied [.circularGreen, .greenArrow .left]

/-- `no_effect_3_broken` (violated): the same display rising at k = 2, a pedestrian in the crosswalk. -/
def no_effect_3_brokenTrace : Trace := yieldBroken [.circularGreen, .greenArrow .left]

/-- `no_effect_4_complied` (compliant): green left arrow alone; s turns left through the intersection. -/
def no_effect_4_compliedTrace : Trace := mkTrace 15 leftTurn [] (mapI 2 false) (fun _ => [head [.greenArrow .left]]) (step := dtTurn)

/-- `no_effect_4_broken` (violated): green left arrow alone; s goes straight through. -/
def no_effect_4_brokenTrace : Trace := mkTrace 13 straight [] (mapI 2 false) (fun _ => [head [.greenArrow .left]]) (step := dtTurn)

/-- `no_effect_5_complied` (compliant): green left arrow alone, no other road user. -/
def no_effect_5_compliedTrace : Trace := yieldComplied [.greenArrow .left]

/-- `no_effect_5_broken` (violated): green left arrow alone from k = 2, a pedestrian in the crosswalk. -/
def no_effect_5_brokenTrace : Trace := yieldBroken [.greenArrow .left]

/-- `no_effect_6_target` (not_applicable): a pedestrian subject in the crosswalk, its head showing a green turn arrow alone. -/
def no_effect_6_targetTrace : Trace := pedTarget [.greenArrow .left]

/-- `no_effect_6_node` (compliant): a vehicle halting under a stop sign and proceeding. -/
def no_effect_6_nodeTrace : Trace := stopPermitTrace

/-- `no_effect_7_complied` (compliant): green straight arrow alone; s goes straight through. -/
def no_effect_7_compliedTrace : Trace := mkTrace 13 straight [] (mapI 2 false) (fun _ => [head [.greenArrow .straight]]) (step := dtTurn)

/-- `no_effect_7_broken` (violated): green straight arrow alone; s turns right. -/
def no_effect_7_brokenTrace : Trace := mkTrace 15 rightTurn [] (mapI 2 false) (fun _ => [head [.greenArrow .straight]]) (step := dtTurn)

/-- `no_effect_8_complied` (compliant): green straight arrow alone rising at k = 2, no other road user. -/
def no_effect_8_compliedTrace : Trace := yieldComplied [.greenArrow .straight]

/-- `no_effect_8_broken` (violated): the same display, a pedestrian in the crosswalk. -/
def no_effect_8_brokenTrace : Trace := yieldBroken [.greenArrow .straight]

/-- Steady yellow alone for k < 5, then circular red alone. -/
def yellowThenRed (k : Nat) : List Device := [head (if k < 5 then [.circularYellow] else [.circularRed])]

/-- `no_effect_9_complied` (compliant): s on the approach under the yellow halts at the stopping place once the red shows. -/
def no_effect_9_compliedTrace : Trace :=
  mkTrace 10 (fun k => if k ≤ 4 then carAt (lin (m (-13)) (m 1) k) (m (-2)) Build.east (m 10)
                       else carAt (cm (-830)) (m (-2)) Build.east Q.zero)
    [] (mapI 2 false) yellowThenRed

/-- `no_effect_9_broken` (violated): s enters the intersection at k = 5, the first observation of the red. -/
def no_effect_9_brokenTrace : Trace :=
  mkTrace 8 (fun k => carAt (lin (m (-7)) (m 1) k) (m (-2)) Build.east (m 10)) [] (mapI 2 false) yellowThenRed

/-- `no_effect_10_complied` (compliant): flashing yellow left arrow alone; s turns left, no other road user. -/
def no_effect_10_compliedTrace : Trace := mkTrace 15 leftTurn [] (mapI 2 false) (fun _ => [head [.flashingYellowArrow .left]]) (step := dtTurn)

/-- `no_effect_10_broken` (violated): the same signal; s goes straight through. -/
def no_effect_10_brokenTrace : Trace := mkTrace 13 straight [] (mapI 2 false) (fun _ => [head [.flashingYellowArrow .left]]) (step := dtTurn)

/-- `no_effect_11_complied` (compliant): flashing yellow left arrow alone, no other road user. -/
def no_effect_11_compliedTrace : Trace := yieldComplied [.flashingYellowArrow .left]

/-- `no_effect_11_broken` (violated): the same display from k = 2, a pedestrian in the crosswalk. -/
def no_effect_11_brokenTrace : Trace := yieldBroken [.flashingYellowArrow .left]

/-- Car approaching, halting at the stopping place (k = 10…14), entering at k = 19 and turning right. -/
def haltTurnRight (k : Nat) : RoadUser :=
  if k ≤ 9 then carAt (lin (m (-18)) (m 1) k) (m (-2)) Build.east (m 10)
  else if k ≤ 14 then carAt (cm (-830)) (m (-2)) Build.east Q.zero
  else if k ≤ 19 then carAt (lin (m (-7)) (cm 150) (k - 15)) (m (-2)) Build.east (m 10)
  else if k ≤ 28 then arcAt rightArc (k - 20) (Units.degrees (-1000))
  else carAt (m 2) (lin (cm (-650)) (m (-1)) (k - 29)) Build.south (m 10)

def redAlone : Nat → List Device := fun _ => [head [.circularRed]]

/-- `no_effect_12_complied` (compliant): rightmost lane, steady red alone, halt at the stop line (no crosswalk), then a right turn. -/
def no_effect_12_compliedTrace : Trace := mkTrace 31 haltTurnRight [] (mapI 1 false) redAlone (step := dtTurn)

/-- `no_effect_12_broken` (violated): steady red alone; s enters at k = 18 without having halted. -/
def no_effect_12_brokenTrace : Trace :=
  mkTrace 20 (fun k => carAt (lin (m (-20)) (m 1) k) (m (-2)) Build.east (m 10)) [] (mapI 2 false) redAlone

/-- `no_effect_13_complied` (compliant): halted at the stopping place under a steady red alone, s stays at rest. -/
def no_effect_13_compliedTrace : Trace :=
  mkTrace 15 (fun k => if k ≤ 4 then carAt (lin (cm (-1330)) (m 1) k) (m (-2)) Build.east (m 10)
                       else carAt (cm (-830)) (m (-2)) Build.east Q.zero)
    [] (mapI 2 false) redAlone

/-- `no_effect_13_broken` (violated): the same, then s moves off along its approach while the red persists. -/
def no_effect_13_brokenTrace : Trace :=
  mkTrace 14 (fun k => if k ≤ 4 then carAt (lin (cm (-1330)) (m 1) k) (m (-2)) Build.east (m 10)
                       else if k ≤ 9 then carAt (cm (-830)) (m (-2)) Build.east Q.zero
                       else carAt (lin (cm (-830)) (m 1) (k - 9)) (m (-2)) Build.east (m 10))
    [] (mapI 2 false) redAlone

/-- `no_effect_14_target` (not_applicable): a pedestrian subject in the crosswalk under a steady red alone. -/
def no_effect_14_targetTrace : Trace := pedTarget [.circularRed]

/-- `no_effect_14_node` (compliant): a vehicle halting under a stop sign and proceeding. -/
def no_effect_14_nodeTrace : Trace := stopPermitTrace

def asmCity : List (AsmId × Bool) := [("asm.within_city_limits", true)]

/-- `no_effect_15_complied` (compliant): within city limits, s waits on its approach under a steady red alone. -/
def no_effect_15_compliedTrace : Trace :=
  mkTrace 5 (fun _ => carAt (m (-12)) (m (-2)) Build.east Q.zero) [] (mapI 2 false) redAlone asmCity

/-- The cut through the corner property: off lane 10 southward, across the lot, into lane 14. -/
def cutCorner (k : Nat) : RoadUser :=
  if k ≤ 2 then carAt (m (-12)) (m (-2)) Build.east Q.zero
  else if k == 3 then carAt (m (-12)) (m (-5)) Build.south (m 5)
  else if k == 4 then carAt (m (-12)) (m (-8)) Build.south (m 5)
  else carAt (lin (m (-8)) (m 4) (k - 5)) (m (-9)) Build.east (m 5)

/-- `no_effect_15_broken` (violated): under the red, s leaves the highway through the corner lot and enters lane 14 (k = 7), whose way the intersection lies on and the approach does not. -/
def no_effect_15_brokenTrace : Trace := mkTrace 9 cutCorner [] (mapI 2 false) redAlone asmCity

def redLeftArrow : Nat → List Device := fun _ => [head [.circularRed, .greenArrow .left]]

/-- `no_effect_16_complied` (compliant): steady red with a green left arrow; the car turns left. -/
def no_effect_16_compliedTrace : Trace := mkTrace 15 leftTurn [] (mapI 2 false) redLeftArrow (step := dtTurn)

/-- `no_effect_16_broken` (violated): the same signal; the car goes straight through. -/
def no_effect_16_brokenTrace : Trace := mkTrace 13 straight [] (mapI 2 false) redLeftArrow (step := dtTurn)

/-- `no_effect_17_complied` (compliant): steady red with a green left arrow, no other road user. -/
def no_effect_17_compliedTrace : Trace := mkTrace 5 farApproach [] (mapI 2 true) redLeftArrow asmLawful

/-- `no_effect_17_broken` (violated): the same display at every observation, a pedestrian in the crosswalk. -/
def no_effect_17_brokenTrace : Trace := mkTrace 5 atPed [pedU] (mapI 2 true) redLeftArrow asmLawful

/-- `no_effect_18_target` (not_applicable): a pedestrian subject in the crosswalk under a steady red with a green arrow. -/
def no_effect_18_targetTrace : Trace := pedTarget [.circularRed, .greenArrow .left]

/-- `no_effect_18_node` (compliant): a vehicle halting under a stop sign and proceeding. -/
def no_effect_18_nodeTrace : Trace := stopPermitTrace

/-- `no_effect_19_complied` (compliant): s drives in lane 61 under the green down arrow; lane 62 (red X) is not entered. -/
def no_effect_19_compliedTrace : Trace := lcTrace (fun _ => m (-2))

/-- `no_effect_19_broken` (violated): s moves from lane 61 into lane 62 under the red X and keeps moving there. -/
def no_effect_19_brokenTrace : Trace :=
  lcTrace (fun k => if k ≤ 1 then m (-2) else if k ≥ 5 then m (-6) else lin (m (-1)) (m (-1)) k)

/-- `no_effect_20_complied` (compliant): s stays in lane 61; the neighbouring lane 62 is under the red X. -/
def no_effect_20_compliedTrace : Trace := lcTrace (fun _ => m (-2))

/-- `no_effect_20_broken` (violated): s drives in lane 62 under the red X. -/
def no_effect_20_brokenTrace : Trace := lcTrace (fun _ => m (-6))

-- ------------------------------------------------------------------------------------------
-- Branches: the exceptions of NRS 484B.307 lifting a device duty
-- ------------------------------------------------------------------------------------------

/-- `branch_2` (compliant): the trace of no_effect_12_complied (rightmost lane, steady red alone,
    halt at the stop line, right turn) against the red-entry member: the case turn_on_red_after_stop
    of NRS_484B_307_8c lifts the duty while s is within the intersection. -/
def branch_2Trace : Trace := no_effect_12_compliedTrace

/-- Second head (lane 15): red, green from k = 8, red from k = 12, green from k = 16. -/
def crossGreens (k : Nat) : List SignalIndication :=
  if k < 8 then [.circularRed] else if k < 12 then [.circularGreen] else if k < 16 then [.circularRed] else [.circularGreen]

/-- A motorcycle halting at the stopping place (k = 5…24), then straight through (in the
    intersection from k = 29). -/
def motoWaitGo (k : Nat) : RoadUser :=
  if k ≤ 4 then motoAt (lin (cm (-1230)) (m 1) k) (m (-2)) Build.east (m 10)
  else if k ≤ 24 then motoAt (cm (-730)) (m (-2)) Build.east Q.zero
  else motoAt (lin (cm (-730)) (cm 150) (k - 24)) (m (-2)) Build.east (m 10)

/-- `branch_3` (compliant): a motorcycle waits at the stopping place under an unchanging red alone
    while the intersecting way's head turns green twice, then proceeds straight through: the case
    proceed_on_unchanging_red of NRS_484B_307_8d lifts the red-entry duty. -/
def branch_3Trace : Trace :=
  mkTrace 37 motoWaitGo [] (mapI 2 false) (fun k => [head [.circularRed], head2 (crossGreens k)])

/-- `branch_4` (compliant): the same wait under a steady red with a green left arrow, then straight
    through: the case proceed_on_unchanging_red_arrow of NRS_484B_307_9b lifts the red-entry duty. -/
def branch_4Trace : Trace :=
  mkTrace 37 motoWaitGo [] (mapI 2 false)
    (fun k => [head [.circularRed, .greenArrow .left], head2 (crossGreens k)])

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
  [ witness "forbid" forbidTrace .violated [mStop]
  , witness "permit" permitTrace .compliant [mStop]
  , witness "idle" idleTrace .notApplicable [mStop]
  , witness "blind" blindTrace (.unknown []) [mStop] ["dev.human_direction"]
  , witness "branch_1" branch_1Trace .notApplicable [mStop]
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant [mLib "NRS_484B_307_2a"]
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .violated [mLib "NRS_484B_307_2a"]
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable [mStop]
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant [mStop]
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant [mLib "NRS_484B_307_3a"]
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .violated [mLib "NRS_484B_307_3a"]
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant [mLib "NRS_484B_307_4a_o1"]
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .violated [mLib "NRS_484B_307_4a_o1"]
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant [mLib "NRS_484B_307_4a_o2"]
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .violated [mLib "NRS_484B_307_4a_o2"]
  , witness "no_effect_6_target" no_effect_6_targetTrace .notApplicable [mStop]
  , witness "no_effect_6_node" no_effect_6_nodeTrace .compliant [mStop]
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant [mLib "NRS_484B_307_5a_o1"]
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .violated [mLib "NRS_484B_307_5a_o1"]
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant [mLib "NRS_484B_307_5a_o2"]
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .violated [mLib "NRS_484B_307_5a_o2"]
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant [mLib "NRS_484B_307_6a"]
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .violated [mLib "NRS_484B_307_6a"]
  , witness "no_effect_10_complied" no_effect_10_compliedTrace .compliant [mLib "NRS_484B_307_7a_o1"]
  , witness "no_effect_10_broken" no_effect_10_brokenTrace .violated [mLib "NRS_484B_307_7a_o1"]
  , witness "no_effect_11_complied" no_effect_11_compliedTrace .compliant [mLib "NRS_484B_307_7a_o2"]
  , witness "no_effect_11_broken" no_effect_11_brokenTrace .violated [mLib "NRS_484B_307_7a_o2"]
  , witness "no_effect_12_complied" no_effect_12_compliedTrace .compliant [mLib "NRS_484B_307_8a_o1"]
  , witness "no_effect_12_broken" no_effect_12_brokenTrace .violated [mLib "NRS_484B_307_8a_o1"]
  , witness "no_effect_13_complied" no_effect_13_compliedTrace .compliant [mLib "NRS_484B_307_8a_o2"]
  , witness "no_effect_13_broken" no_effect_13_brokenTrace .violated [mLib "NRS_484B_307_8a_o2"]
  , witness "no_effect_14_target" no_effect_14_targetTrace .notApplicable [mStop]
  , witness "no_effect_14_node" no_effect_14_nodeTrace .compliant [mStop]
  , witness "no_effect_15_complied" no_effect_15_compliedTrace .compliant [mLib "NRS_484B_307_8e"]
  , witness "no_effect_15_broken" no_effect_15_brokenTrace .violated [mLib "NRS_484B_307_8e"]
  , witness "no_effect_16_complied" no_effect_16_compliedTrace .compliant [mLib "NRS_484B_307_9a_o1"]
  , witness "no_effect_16_broken" no_effect_16_brokenTrace .violated [mLib "NRS_484B_307_9a_o1"]
  , witness "no_effect_17_complied" no_effect_17_compliedTrace .compliant [mLib "NRS_484B_307_9a_o2"]
  , witness "no_effect_17_broken" no_effect_17_brokenTrace .violated [mLib "NRS_484B_307_9a_o2"]
  , witness "no_effect_18_target" no_effect_18_targetTrace .notApplicable [mStop]
  , witness "no_effect_18_node" no_effect_18_nodeTrace .compliant [mStop]
  , witness "no_effect_19_complied" no_effect_19_compliedTrace .compliant [mLib "NRS_484B_307_12b"]
  , witness "no_effect_19_broken" no_effect_19_brokenTrace .violated [mLib "NRS_484B_307_12b"]
  , witness "no_effect_20_complied" no_effect_20_compliedTrace .compliant [mLib "NRS_484B_307_12b"]
  , witness "no_effect_20_broken" no_effect_20_brokenTrace .violated [mLib "NRS_484B_307_12b"]
  , witness "branch_2" branch_2Trace .compliant [mRedEntry]
  , witness "branch_3" branch_3Trace .compliant [mRedEntry]
  , witness "branch_4" branch_4Trace .compliant [mRedEntry] ]

end TrafficSpecWitness.NRS_484B_300_1
