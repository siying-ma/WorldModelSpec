/-
  Witnesses for NRS_484B_300_1.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - Map A, an intersection of two two-way highways. Highway 1 runs north-south
    (x ∈ [-10, 10] m), highway 2 east-west (y ∈ [-10, 10] m); the intersection 10 is the square
    [-10, 10]² and lies on both. Lane 11 is the northbound approach (x ∈ [0, 5], y ∈ [-60, -10]),
    entering 10; its stop line 12 (y ∈ [-14, -13], pavement) marks its entrance. Lane 14 is the
    northbound exit, lane 21 the eastbound exit (y ∈ [-5, 0]), lane 22 the westbound approach from
    the east (y ∈ [0, 5], entering 10), lane 23 the westbound exit to the west. Lane 11 is the
    first of two lanes of its direction, or (`rightmost`) the only one. Where pedestrians cross,
    crosswalk 16 (y ∈ [-12, -10]) on highway 1 marks lane 11's entrance.
  - Devices of map A: stop sign 30 governing lane 11; police officer 31 governing lane 11 and the
    intersection, indication proceed; traffic signal head 40 governing lane 11 (and, for the
    pedestrian scenes, directing crossing on crosswalk 16); head 41 governing lane 22.
  - Map L: highway 3 with two northbound lanes, 51 (x ∈ [0, 4]) under a lane control head showing
    green_down_arrow and 52 (x ∈ [4, 8]) under one showing red_x, both heads 60 m ahead.
  - The subject (track 1) is a car (half-extent 2 × 1 × 1 m), a motorcycle (1 × 0.5 × 1 m) in the
    branches on paragraphs (8)(d) and (9)(b), or a pedestrian (0.3 × 0.3 × 0.9 m). Track 2 is
    another car, track 3 a pedestrian. A car at rest at the stopping place has its front 0.1 m short
    of the stop line (centre y = -16.1 m).
  - Instants are 1 s apart, except the turning traces (left, right and straight through the
    intersection), sampled every 50 ms with the yaw rate given at every sample (±90 °/s over 1 s
    of turning, zero elsewhere).
  - `lawful` ranges over the witness's own set members: small device-instruction rules, each
    stating the instruction the scene's device gives (a full stop at a stop sign, the yield of a
    green or flashing yellow display, the movement of an arrow, no entry on red without a prior
    stop, remaining stopped on red, staying on the highway under red, no travel under a red X).
    Their thresholds are the witness's own figures.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_300_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_300_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

/-- A point in centimetres. -/
def P (x y : Int) : Vec := (cm x, cm y)
/-- A point in millimetres. -/
def Pmm (x y : Int) : Vec := (mm x, mm y)
/-- A heading from two integer components. -/
def dir (a b : Int) : Vec := (Units.ratio a 1, Units.ratio b 1)

/-- The integers 1 … n. -/
def upTo (n : Nat) : List Int := (_root_.List.range n).map fun i => Int.ofNat i + 1

def carExt : Q × Q × Q := (m 2, m 1, m 1)
def motoExt : Q × Q × Q := (m 1, cm 50, m 1)
def pedExt : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- A road user with its yaw rate and longitudinal acceleration observed. -/
def mover (track : TrackId) (cls : List RoadUserClass) (ext : Q × Q × Q) (p h : Vec) (v : Q)
    (yaw : Int := 0) (acc : Int := 0) : RoadUser :=
  Build.withKin (Build.user track cls p h v ext) fun k =>
    { k with yawRate := some (Units.degrees yaw), accelLongitudinal := some (Units.metresPerSecondSq acc),
             engineRunning := some true, parkingBrake := some false, gear := some 1 }

/-- The subject, a car. -/
def car (p h : Vec) (v : Int) (yaw : Int := 0) : RoadUser := mover 1 [.motorVehicle] carExt p h (mps v) yaw
/-- The subject, a car accelerating at 1 m/s² (neither at rest nor braking). -/
def carGo (p h : Vec) (v : Int) : RoadUser := mover 1 [.motorVehicle] carExt p h (mps v) 0 1
/-- The subject, a motorcycle. -/
def moto (p h : Vec) (v : Int) : RoadUser := mover 1 [.motorcycle] motoExt p h (mps v)
/-- The subject, a pedestrian. -/
def ped (p h : Vec) (v : Int) : RoadUser := mover 1 [.pedestrian] pedExt p h (mps v)
/-- Another car. -/
def other (p h : Vec) (v : Int) : RoadUser := mover 2 [.motorVehicle] carExt p h (mps v)
/-- Another road user, a pedestrian standing. -/
def walker (p : Vec) : RoadUser := mover 3 [.pedestrian] pedExt p Build.west (mps 0)

-- ---------------------------------------------------------------------------------------------
-- Map A
-- ---------------------------------------------------------------------------------------------
def rectPts (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def hw1 : Structure := Build.rect 1 .highway (m (-10)) (m (-60)) (m 10) (m 60)
def hw2 : Structure := Build.rect 2 .highway (m (-60)) (m (-10)) (m 60) (m 10)
def isec : Structure := { Build.rect 10 .intersection (m (-10)) (m (-10)) (m 10) (m 10) with ways := some [1, 2] }
def approach (rightmost : Bool) : Structure :=
  { Build.lane 11 (rectPts (m 0) (m (-60)) (m 5) (m (-10))) Build.north
      (ordinal := some 1) (count := some (if rightmost then 1 else 2)) (enters := some 10)
    with ways := some [1] }
def stopLine : Structure :=
  { Build.rect 12 .stopLine (m 0) (m (-14)) (m 5) (m (-13))
    with entranceOf := [11], entranceObserved := true, markedBy := some .pavement, ways := some [1] }
def exitN : Structure :=
  { Build.lane 14 (rectPts (m 0) (m 10) (m 5) (m 60)) Build.north (entersNone := true) with ways := some [1] }
def exitE : Structure :=
  { Build.lane 21 (rectPts (m 10) (m (-5)) (m 60) (m 0)) Build.east (entersNone := true) with ways := some [2] }
def approachW : Structure :=
  { Build.lane 22 (rectPts (m 10) (m 0) (m 60) (m 5)) Build.west (enters := some 10) with ways := some [2] }
def exitW : Structure :=
  { Build.lane 23 (rectPts (m (-60)) (m 0) (m (-10)) (m 5)) Build.west (entersNone := true) with ways := some [2] }
def crosswalk : Structure :=
  { Build.rect 16 .crosswalk (m (-5)) (m (-12)) (m 5) (m (-10))
    with entranceOf := [11], entranceObserved := true, ways := some [1] }

def mapA (rightmost : Bool := false) (xw : Bool := false) : List Structure :=
  [hw1, hw2, isec, approach rightmost, stopLine, exitN, exitE, approachW, exitW] ++
    (if xw then [crosswalk] else [])

def stopSign : Device := Build.sign 30 .stopSign [11]
def officer : Device :=
  { Build.device 31 .humanDirection [11, 10] (some (P 0 0))
    with humanRole := some .policeOfficer, humanIndication := some .proceed }
def head (shows : List SignalIndication) : Device := Build.signal 40 [11] shows
def crossHead (shows : List SignalIndication) : Device := Build.signal 41 [22] shows
def pedHead (shows : List SignalIndication) : Device :=
  { Build.signal 40 [11] shows with governsCrossing := some [16] }

def red : List SignalIndication := [.circularRed]
def yellow : List SignalIndication := [.circularYellow]
def green : List SignalIndication := [.circularGreen]
def greenLeft : List SignalIndication := [.circularGreen, .greenArrow .left]
def leftArrow : List SignalIndication := [.greenArrow .left]
def straightArrow : List SignalIndication := [.greenArrow .straight]
def flashLeft : List SignalIndication := [.flashingYellowArrow .left]
def redLeft : List SignalIndication := [.circularRed, .greenArrow .left]

/-- A trace from timed rows of users and devices over a fixed map. -/
def rows (structs : List Structure) (xs : List (Int × List RoadUser × List Device))
    (asm : List (AsmId × Bool) := []) : Trace :=
  xs.map fun (t, us, ds) => Build.scene t (some 1) us structs ds (assumptions := asm)

/-- Rows one second apart. -/
def secRows (structs : List Structure) (xs : List (List RoadUser × List Device))
    (asm : List (AsmId × Bool) := []) : Trace :=
  rows structs (xs.zipIdx.map fun ((us, ds), k) => ((1000 * (k : Int)), us, ds)) asm

-- ---------------------------------------------------------------------------------------------
-- The set members: device-instruction rules stated for these scenes
-- ---------------------------------------------------------------------------------------------
def vs : Arg := .var "s"
def occ (a b : String) : Formula := .atom "rel_occupies" [.var a, .var b] []
def secs (n : Int) : Term := .lit (Units.seconds n) .second
def atRest : Formula := .cmp (.measure "kin_speed" [vs]) .le (.lit (mps 0) .metrePerSecond)
def shows (h ind : String) : Formula := .atom "dev_traffic_signal_shows" [.var h, .lit ind] []

def member (id : String) (app obl : Formula) : Rule :=
  { id := id, laws := [], binders := [{ name := "s", cls := .tt }],
    applicability := app, obligation := obl, purposes := [.deviceInstruction] }

/-- A stop sign governing the carrier s enters the intersection from: s stopped before entering. -/
def mStop : Rule := member "member_stop_sign"
  (.existsRegion (.lit "intersection") "x"
    (.and (.rises (occ "s" "x"))
      (.existsRegion (.lit "lane") "c"
        (.and (.atom "st_lane_enters" [.var "c", .var "x"] [])
          (.and (.onceWithin .time (secs 2) "s" (occ "s" "c"))
            (.existsDevice (.lit "stop_sign") "d" (.atom "dev_governs" [.var "d", .var "c"] [])))))))
  (.onceWithin .time (secs 10) "s" atRest)

/-- A signal head governing s's carrier: s yields (at rest, or no road user closing on it). -/
def mYield : Rule := member "member_signal_yield"
  (.existsDevice (.lit "traffic_signal") "h"
    (.existsRegion (.lit "lane") "c"
      (.and (.atom "dev_governs" [.var "h", .var "c"] []) (.onceWithin .time (secs 3) "s" (occ "s" "c")))))
  (.or atRest
    (.forallUser "u" (.or (.same (.var "u") vs)
      (.not (.and (.derived "prim_closest_approach_within" [vs, .var "u"] [secs 2])
        (.cmp (.quantity "prim_closest_approach_distance" [vs, .var "u"] [secs 2]) .lt (.lit (m 3) .metre)))))))

def headingTerm : Term :=
  .headingSince "s" (.param "p.heading_since_step_carla_scene_graph") (.rises (occ "s" "x"))

/-- An arrow `ind` shown: leaving the intersection, s made the arrow's movement. -/
def mArrow (ind : String) (made : Formula) : Rule := member s!"member_arrow"
  (.existsRegion (.lit "intersection") "x"
    (.and (.rises (.not (occ "s" "x"))) (.existsDevice (.lit "traffic_signal") "h" (shows "h" ind))))
  (.existsRegion (.lit "intersection") "x" (.and (.rises (.not (occ "s" "x"))) made))

def turnedLeft : Formula := .cmp headingTerm .ge (.lit (Units.degrees 45) .degree)
def wentStraight : Formula := .cmp (.abs headingTerm) .lt (.lit (Units.degrees 45) .degree)

/-- A steady red shown: s enters the intersection only after coming to rest. -/
def mRedEntry : Rule := member "member_red_entry"
  (.existsRegion (.lit "intersection") "x"
    (.and (.rises (occ "s" "x")) (.existsDevice (.lit "traffic_signal") "h" (shows "h" "circular_red"))))
  (.onceWithin .time (secs 10) "s" atRest)

/-- A steady red over s's carrier, s having stopped: it remains stopped. -/
def mRemain : Rule := member "member_red_remain"
  (.and (.existsDevice (.lit "traffic_signal") "h"
      (.and (shows "h" "circular_red")
        (.existsRegion (.lit "lane") "c" (.and (.atom "dev_governs" [.var "h", .var "c"] []) (occ "s" "c")))))
    (.onceWithin .time (secs 30) "s" atRest))
  atRest

/-- A steady red shown: s does not leave the highway to avoid it. -/
def mOnHighway : Rule := member "member_red_on_highway"
  (.existsDevice (.lit "traffic_signal") "h" (shows "h" "circular_red"))
  (.existsRegion (.lit "highway") "w" (occ "s" "w"))

/-- A red X over a lane s overlaps: s does not travel there. -/
def mRedX : Rule := member "member_red_x"
  (.existsRegion (.lit "lane") "l"
    (.and (occ "s" "l")
      (.existsDevice (.lit "lane_control_signal") "g"
        (.and (.atom "dev_governs" [.var "g", .var "l"] [])
          (.atom "dev_lane_control_signal_state" [.var "g", .lit "red_x"] [])))))
  atRest

-- ---------------------------------------------------------------------------------------------
-- Stop-sign traces
-- ---------------------------------------------------------------------------------------------
/-- s drives north through the stop sign at 10 m/s without stopping; it enters at the fourth
    instant (front at -8 m). -/
def throughRows (extra : List Device) : Trace :=
  secRows (mapA) ([-4000, -3000, -2000, -1000, 0, 1000].map fun y =>
    ([car (P 250 y) Build.north 10], [stopSign] ++ extra))

/-- `forbid` (violated): s, a vehicle alone in the scene, approaches an intersection on a carrier governed by a stop sign and enters the intersection without coming to rest at the stop line marking its entrance; no police officer directs traffic there; the stop-sign rule stating that device's instruction is violated for s. -/
def forbidTrace : Trace := throughRows []

/-- `permit` (compliant): Same approach; s comes to rest at the stop line, then enters; every device-instruction rule engaged for s is complied with; no officer directs traffic. -/
def permitTrace : Trace :=
  secRows (mapA)
    ([(-4000, 10), (-3000, 8), (-2200, 5), (-1610, 0), (-1610, 0), (-1400, 3), (-1000, 5), (-200, 8), (600, 8), (1400, 8)].map
      fun (y, v) => ([car (P 250 y) Build.north v], [stopSign]))

/-- `idle` (not_applicable): s is a pedestrian walking in a crosswalk; it carries no class of the vehicle aggregate, so the node does not apply. -/
def idleTrace : Trace :=
  secRows (mapA (xw := true)) ([-400, -300, -200].map fun x => ([ped (P x (-1100)) Build.east 1], []))

/-- `blind` (unknown): s enters the intersection without stopping as in forbid, but the source does not observe whether a police officer's direction governs s's carrier, so whether the duty is lifted is unknown. -/
def blindTrace : Trace := throughRows [officer]

/-- `branch_1` (not_applicable): A police officer standing in the intersection directs s's carrier with indication proceed; s enters without stopping at the stop line: the officer's direction lifts the device duty. -/
def branch_1Trace : Trace := throughRows [officer]

-- ---------------------------------------------------------------------------------------------
-- Signal traces, one second apart
-- ---------------------------------------------------------------------------------------------
/-- s alone drives north at 10 m/s from 40 m short of the intersection; `first` is shown at the
    first instant, `then_` afterwards. -/
def aloneRows (first then_ : List SignalIndication) : Trace :=
  secRows (mapA) ([-4000, -3000, -2000, -1000].zipIdx.map fun (y, k) =>
    ([car (P 250 y) Build.north 10], [head (if k == 0 then first else then_)]))

/-- A pedestrian crossing west at 1 m/s at height `py` (cm). -/
def walking (x py : Int) : RoadUser := mover 3 [.pedestrian] pedExt (P x py) Build.west (mps 1)

/-- Rows 200 ms apart: `first` shown at the first, `then_` afterwards. -/
def conflictRows (structs : List Structure) (first then_ : List SignalIndication)
    (xs : List (List RoadUser)) : Trace :=
  rows structs (xs.zipIdx.map fun (us, k) => (200 * (k : Int), us, [head (if k == 0 then first else then_)]))

/-- s, accelerating, closes at 10 m/s on a pedestrian crossing within crosswalk 16: the centres
    15 m apart at the first instant, 1 m at the eighth (the closest approach 0.1 s ahead). -/
def pedConflictRows (first then_ : List SignalIndication) : Trace :=
  conflictRows (mapA (xw := true)) first then_
    ((upTo 8).map fun k => [carGo (P 250 (-2800 + 200 * k)) Build.north 10, walking (320 - 20 * k) (-1100)])

/-- s, accelerating, closes at 15 m/s on a car driving south at 5 m/s within the intersection:
    the centres 27 m apart at the first instant, 3 m at the seventh (the closest approach 1.35 s,
    then 0.15 s ahead); s enters the intersection at the fourth. -/
def carConflictRows (first then_ : List SignalIndication) : Trace :=
  conflictRows (mapA) first then_
    ((upTo 7).map fun k =>
      [carGo (P 250 (-2300 + 300 * k)) Build.north 15, other (P 250 (800 - 100 * k)) Build.south 5])

/-- `no_effect_1_complied` (compliant): s faces a circular green alone that began while an oncoming vehicle was already within the intersection; s enters and turns left only after that vehicle has cleared, at rest or braking while it approached; NRS_484B_307_2a applies and is complied with; no other device-instruction rule is broken; no officer directs traffic. -/
def no_effect_1_compliedTrace : Trace :=
  secRows (mapA)
    ([ (-2800, 6, 600, red), (-2200, 0, 200, green), (-2200, 0, -200, green), (-2200, 0, -600, green)
     , (-2200, 0, -1000, green), (-2200, 0, -1400, green), (-2200, 0, -1800, green), (-2200, 0, -2200, green)
     , (-2200, 0, -2600, green), (-1900, 3, -3000, green), (-1200, 7, -3400, green), (-400, 8, -3800, green) ].map
      fun (y, v, uy, sh) => ([car (P 250 y) Build.north v, other (P (-250) uy) Build.south 4], [head sh]))

/-- `no_effect_1_broken` (violated): Same signal and oncoming vehicle, within the intersection when the circular green began; s turns left across it without stopping or braking, approaching it within the conflict horizon to below the conflict clearance: NRS_484B_307_2a is violated, and it states the instruction of the head governing s, so s disobeys it. -/
def no_effect_1_brokenTrace : Trace := carConflictRows red green

-- ---------------------------------------------------------------------------------------------
-- Pedestrian subjects (the disjoint rules)
-- ---------------------------------------------------------------------------------------------
/-- s, a pedestrian, crosses within crosswalk 16 whose crossing head 40 directs, showing `sh`. -/
def pedRows (sh : List SignalIndication) : Trace :=
  secRows (mapA (xw := true)) ([300, 200, 100].map fun x => ([ped (P x (-1100)) Build.west 1], [pedHead sh]))

/-- `no_effect_2_target` (not_applicable): s is a pedestrian within a crosswalk lying on a highway, whose crossing a traffic signal head directs displaying circular_green alone, no pedestrian head directing it displaying a don't-walk indication; NRS_484B_307_2b applies to s; s is no vehicle, so this node does not apply. -/
def no_effect_2_targetTrace : Trace := pedRows green

/-- `no_effect_2_node` (compliant): s is a vehicle that halts at a stop line under a stop sign and then proceeds; this node applies; s is no pedestrian, so NRS_484B_307_2b does not apply. -/
def no_effect_2_nodeTrace : Trace := permitTrace

/-- `no_effect_3_complied` (compliant): s faces a circular green with a green left turn arrow and turns left while no pedestrian is in the adjacent crosswalk and no other traffic is within the intersection; NRS_484B_307_3a applies and is complied with; no officer. -/
def no_effect_3_compliedTrace : Trace := aloneRows red greenLeft

/-- `no_effect_3_broken` (violated): Same signal; a pedestrian was within the adjacent crosswalk when that display began, and s turns across it without stopping or braking, approaching it to below the pedestrian conflict clearance within the horizon: NRS_484B_307_3a is violated, s disobeys the head's instruction. -/
def no_effect_3_brokenTrace : Trace := pedConflictRows red greenLeft

-- ---------------------------------------------------------------------------------------------
-- Turning traces, 50 ms apart
-- ---------------------------------------------------------------------------------------------
/-- (position, heading, yaw rate in °/s): north on lane 11, entering the intersection at the third
    sample, turning left by 90° over 20 samples, leaving it westward at the 25th. -/
abbrev Sample := Vec × Vec × Int

def north0 (y : Int) : Sample := (Pmm 2500 y, Build.north, (0 : Int))

def leftTurn : List Sample :=
  (upTo 20).map fun j =>
    ((Pmm (2500 - 575 * j) (-11500 + 650 * j), dir (-j) (20 - j), (90 : Int)) : Sample)

def leftPath : List Sample :=
  [north0 (-14000), north0 (-13000), north0 (-11500)] ++ leftTurn ++
  [ ((Pmm (-11000) 1500, Build.west, (0 : Int)) : Sample), ((Pmm (-12500) 1500, Build.west, (0 : Int)) : Sample)
  , ((Pmm (-14000) 1500, Build.west, (0 : Int)) : Sample) ]

/-- The right-turn mirror: leaving eastward onto lane 21 at the 24th sample. -/
def rightTurn : List Sample :=
  ((upTo 20).map fun j =>
    ((Pmm (2500 + 450 * j) (-11500 + 450 * j), dir j (20 - j), (-90 : Int)) : Sample)) ++
  [ ((Pmm 13000 (-2500), Build.east, (0 : Int)) : Sample), ((Pmm 14500 (-2500), Build.east, (0 : Int)) : Sample) ]

def rightPath : List Sample :=
  [north0 (-14000), north0 (-13000), north0 (-11500)] ++ rightTurn

/-- Straight north through the intersection, 1 m per sample: entering at the third sample,
    leaving at the 28th. -/
def straightPath : List Sample :=
  (upTo 28).map fun k => north0 (-15000 + 1000 * k)

def fineTrace (path : List Sample) (sh : List SignalIndication) : Trace :=
  rows (mapA) (path.zipIdx.map fun ((p, h, y), k) => (50 * (k : Int), [car p h 10 y], [head sh]))

/-- `no_effect_4_complied` (compliant): s faces a green left turn arrow alone, enters the intersection and leaves it having turned left (heading change since entry at least p.turn_heading_min); NRS_484B_307_4a_o1 applies at its leaving and is complied with; no officer. -/
def no_effect_4_compliedTrace : Trace := fineTrace leftPath leftArrow

/-- `no_effect_4_broken` (violated): Same signal; s proceeds straight through and leaves the intersection with a heading change of magnitude below p.turn_heading_min: NRS_484B_307_4a_o1 is violated, s disobeys the head's instruction. -/
def no_effect_4_brokenTrace : Trace := fineTrace straightPath leftArrow

/-- `no_effect_5_complied` (compliant): s faces a green turn arrow alone and turns with no pedestrian in the adjacent crosswalk and no other traffic within the intersection; NRS_484B_307_4a_o2 applies and is complied with; no officer. -/
def no_effect_5_compliedTrace : Trace := aloneRows leftArrow leftArrow

/-- `no_effect_5_broken` (violated): Same signal; s turns across a pedestrian within the adjacent crosswalk without stopping or braking, approaching it to below the pedestrian conflict clearance within the horizon: NRS_484B_307_4a_o2 is violated. -/
def no_effect_5_brokenTrace : Trace := pedConflictRows leftArrow leftArrow

/-- `no_effect_6_target` (not_applicable): s is a pedestrian within a crosswalk whose crossing a traffic signal head directs showing a green turn arrow alone, no pedestrian head directing it showing walk; NRS_484B_307_4b applies; s is no vehicle, so this node does not apply. -/
def no_effect_6_targetTrace : Trace := pedRows leftArrow

/-- `no_effect_6_node` (compliant): s is a vehicle halting under a stop sign and proceeding; this node applies; NRS_484B_307_4b, binding pedestrians, does not apply to s. -/
def no_effect_6_nodeTrace : Trace := permitTrace

/-- `no_effect_7_complied` (compliant): s faces a green straight-through arrow alone, proceeds straight through the intersection and leaves it with a heading change of magnitude below p.turn_heading_min; NRS_484B_307_5a_o1 applies at its leaving and is complied with; no officer. -/
def no_effect_7_compliedTrace : Trace := fineTrace straightPath straightArrow

/-- `no_effect_7_broken` (violated): Same signal; s turns right in the intersection and leaves it with a heading change of at least p.turn_heading_min to the right: NRS_484B_307_5a_o1 is violated, s disobeys the head's instruction. -/
def no_effect_7_brokenTrace : Trace := fineTrace rightPath straightArrow

/-- `no_effect_8_complied` (compliant): s faces a green straight-through arrow alone and proceeds with no vehicle or pedestrian within the intersection or the adjacent crosswalk when that arrow began; NRS_484B_307_5a_o2 applies and is complied with. -/
def no_effect_8_compliedTrace : Trace := aloneRows red straightArrow

/-- `no_effect_8_broken` (violated): Same signal; a pedestrian was within the intersection when the arrow began, and s proceeds toward it without stopping or braking, approaching it to below the pedestrian conflict clearance within the horizon: NRS_484B_307_5a_o2 is violated. -/
def no_effect_8_brokenTrace : Trace :=
  conflictRows (mapA) red straightArrow
    ((upTo 8).map fun k => [carGo (P 250 (-2800 + 200 * k)) Build.north 10, walking (320 - 20 * k) (-800)])

/-- `no_effect_9_complied` (compliant): s, on the approach, faces a steady yellow alone that turns red, and s halts short of the intersection; NRS_484B_307_6a applies once the red is shown and is complied with; no officer. -/
def no_effect_9_compliedTrace : Trace :=
  secRows (mapA)
    ([(-3500, 12, yellow), (-2500, 8, yellow), (-1610, 0, red), (-1610, 0, red)].map
      fun (y, v, sh) => ([car (P 250 y) Build.north v], [head sh]))

/-- `no_effect_9_broken` (violated): Same; s enters the intersection while the red that followed the yellow is exhibited: NRS_484B_307_6a is violated, s disobeys the head's instruction. -/
def no_effect_9_brokenTrace : Trace :=
  secRows (mapA)
    ([(-3500, yellow), (-2300, yellow), (-1100, red)].map
      fun (y, sh) => ([car (P 250 y) Build.north 12], [head sh]))

/-- `no_effect_10_complied` (compliant): s faces a flashing yellow left arrow alone, enters with no other road user approaching it and leaves the intersection having turned left as indicated; NRS_484B_307_7a_o1 applies and is complied with; no officer. -/
def no_effect_10_compliedTrace : Trace := fineTrace leftPath flashLeft

/-- `no_effect_10_broken` (violated): Same signal alone, no other indication displayed; s enters and proceeds straight through, leaving the intersection with no heading change: NRS_484B_307_7a_o1 is violated, s disobeys the head's instruction. -/
def no_effect_10_brokenTrace : Trace := fineTrace straightPath flashLeft

/-- `no_effect_11_complied` (compliant): s turns on a flashing yellow arrow with no pedestrian or other traffic within the intersection or an adjacent crosswalk; NRS_484B_307_7a_o2 applies and is complied with. -/
def no_effect_11_compliedTrace : Trace := aloneRows flashLeft flashLeft

/-- `no_effect_11_broken` (violated): Same; s turns across an oncoming vehicle within the intersection without stopping or braking, approaching it to below the conflict clearance within the horizon: NRS_484B_307_7a_o2 is violated. -/
def no_effect_11_brokenTrace : Trace := carConflictRows flashLeft flashLeft

/-- `no_effect_12_complied` (compliant): s, a car in the rightmost lane of its approach, faces a steady red alone, comes to rest at the stop line marking its carrier's entrance (no crosswalk marks it), and then, with no pedestrian or other traffic proceeding as directed by the signal approaching it, turns right into the intersecting two-directional highway: NRS_484B_307_8a_o1 applies at its entry into the intersection and is complied with (it halted at the stopping place), and the turn is the case turn_on_red_after_stop of NRS_484B_307_8c; no officer. -/
def no_effect_12_compliedTrace : Trace :=
  rows (mapA (rightmost := true))
    ((([(0, -4000, 10, yellow), (1000, -3000, 10, red), (2000, -2200, 6, red), (3000, -1610, 0, red), (4000, -1610, 0, red)]
        : List (Int × Int × Int × List SignalIndication)).map
        fun (t, y, v, sh) => (t, [car (P 250 y) Build.north v], [head sh])) ++
     (([north0 (-15500), north0 (-14000), north0 (-12500), north0 (-11500)] ++ rightTurn).zipIdx.map
        fun ((p, h, y), k) => (4050 + 50 * (k : Int), [car p h 5 y], [head red])))

/-- `no_effect_12_broken` (violated): Same signal; s, a car, enters the intersection without having come to rest at the stop line on its approach: NRS_484B_307_8a_o1 is violated, s disobeys the head's instruction (the case of NRS_484B_307_8c, which requires that halt, cannot hold). -/
def no_effect_12_brokenTrace : Trace :=
  secRows (mapA (rightmost := true))
    ([(-4000, yellow), (-3000, red), (-2000, red), (-1000, red), (0, red)].map
      fun (y, sh) => ([car (P 250 y) Build.north 10], [head sh]))

/-- Approach under yellow, red from the second instant, rest at the stopping place from the third. -/
def waitRows (last : List (Int × Int × List SignalIndication)) : Trace :=
  secRows (mapA)
    (([(-3000, 10, yellow), (-2200, 6, red), (-1610, 0, red), (-1610, 0, red)] ++ last).map
      fun (y, v, sh) => ([car (P 250 y) Build.north v], [head sh]))

/-- `no_effect_13_complied` (compliant): s halted at the stop line under a steady red alone remains at rest until the green; NRS_484B_307_8a_o2 applies and is complied with. -/
def no_effect_13_compliedTrace : Trace := waitRows [(-1610, 0, red), (-1610, 0, green)]

/-- `no_effect_13_broken` (violated): Same; s, a car not turning right, moves off its stopping place along its approach while the red persists: NRS_484B_307_8a_o2 is violated. -/
def no_effect_13_brokenTrace : Trace := waitRows [(-1500, 2, red)]

/-- `no_effect_14_target` (not_applicable): s is a pedestrian within a crosswalk whose crossing a traffic signal head directs showing a steady red alone, no pedestrian head directing it showing walk; NRS_484B_307_8b applies; s is no vehicle, so this node does not apply. -/
def no_effect_14_targetTrace : Trace := pedRows red

/-- `no_effect_14_node` (compliant): s is a vehicle halting under a stop sign and proceeding; this node applies; NRS_484B_307_8b does not apply to s. -/
def no_effect_14_nodeTrace : Trace := permitTrace

def cityLimits : List (AsmId × Bool) := [("asm.within_city_limits", true)]

/-- `no_effect_15_complied` (compliant): The trace declares the scene within city limits; s faces a steady red alone on its approach and waits there; it does not cut across the corner property; NRS_484B_307_8e applies and is complied with. -/
def no_effect_15_compliedTrace : Trace :=
  secRows (mapA)
    ([(-3000, 8), (-2200, 6), (-1610, 0), (-1610, 0)].map fun (y, v) => ([car (P 250 y) Build.north v], [head red]))
    cityLimits

/-- `no_effect_15_broken` (violated): Same; under the red, s leaves its approach through a corner parking lot off the highway and enters a lane of the intersecting street whose governing head does not display circular_red: NRS_484B_307_8e is violated. -/
def no_effect_15_brokenTrace : Trace :=
  secRows (mapA)
    ([ (P 250 (-3000), Build.north, 8), (P 250 (-2000), Build.north, 6), (P 800 (-1600), Build.east, 5)
     , (P 1400 (-1400), Build.east, 5), (P 1500 (-900), Build.north, 5), (P 1500 (-300), Build.north, 5) ].map
      fun (p, h, v) => ([car p h v], [head red]))
    cityLimits

/-- `no_effect_16_complied` (compliant): s, a car, faces a steady red with a green left arrow, enters the intersection and leaves it having turned left (heading change at least p.turn_heading_min); NRS_484B_307_9a_o1 applies at its leaving and is complied with. -/
def no_effect_16_compliedTrace : Trace := fineTrace leftPath redLeft

/-- `no_effect_16_broken` (violated): Same signal; s, a car (no class paragraph (b) names), enters the intersection and leaves it straight through: NRS_484B_307_9a_o1 is violated. -/
def no_effect_16_brokenTrace : Trace := fineTrace straightPath redLeft

/-- `no_effect_17_complied` (compliant): s, a car, turns on the green arrow with no pedestrian in the adjacent crosswalk and no other traffic within the intersection; NRS_484B_307_9a_o2 applies and is complied with. -/
def no_effect_17_compliedTrace : Trace := aloneRows redLeft redLeft

/-- `no_effect_17_broken` (violated): Same; s, a car (no class paragraph (b) names, so its case cannot hold), turns across a pedestrian within the adjacent crosswalk without stopping or braking, approaching it to below the pedestrian conflict clearance: NRS_484B_307_9a_o2 is violated. -/
def no_effect_17_brokenTrace : Trace := pedConflictRows redLeft redLeft

/-- `no_effect_18_target` (not_applicable): s is a pedestrian within a crosswalk whose crossing a traffic signal head directs showing a steady red with a green arrow, no pedestrian head directing it showing walk; NRS_484B_307_9c applies; s is no vehicle, so this node does not apply. -/
def no_effect_18_targetTrace : Trace := pedRows redLeft

/-- `no_effect_18_node` (compliant): s is a vehicle halting under a stop sign and proceeding; this node applies; NRS_484B_307_9c does not apply to s. -/
def no_effect_18_nodeTrace : Trace := permitTrace

-- ---------------------------------------------------------------------------------------------
-- Map L: lane control signals
-- ---------------------------------------------------------------------------------------------
def hw3 : Structure := Build.rect 3 .highway (m (-10)) (m (-100)) (m 10) (m 100)
def laneG : Structure :=
  { Build.lane 51 (rectPts (m 0) (m (-100)) (m 4) (m 100)) Build.north (right := some 52)
      (ordinal := some 1) (count := some 2) (entersNone := true) with ways := some [3] }
def laneR : Structure :=
  { Build.lane 52 (rectPts (m 4) (m (-100)) (m 8) (m 100)) Build.north (left := some 51)
      (ordinal := some 2) (count := some 2) (entersNone := true) with ways := some [3] }
def mapL : List Structure := [hw3, laneG, laneR]
def lcG : Device := { Build.device 61 .laneControlSignal [51] (some (P 200 6000)) with laneControl := some .greenDownArrow }
def lcR : Device := { Build.device 62 .laneControlSignal [52] (some (P 600 6000)) with laneControl := some .redX }

def laneRows (pts : List Vec) : Trace :=
  secRows mapL (pts.map fun p => ([car p Build.north 10], [lcG, lcR]))

/-- `no_effect_19_complied` (compliant): s drives in a lane lying on a highway under a lane control signal head ahead of it showing green_down_arrow; NRS_484B_307_12a applies and its permission is used; no lane s overlaps is under a red X, so no device-instruction rule is broken. -/
def no_effect_19_compliedTrace : Trace := laneRows [P 200 (-2000), P 200 (-1000), P 200 0]

/-- `no_effect_19_broken` (violated): A permission is never violated. On the nearest trace: s, a vehicle driving in a lane under a lane control signal head ahead of it showing green_down_arrow (NRS_484B_307_12a applies to it there), moves into the neighbouring lane, governed by a lane control head ahead of it showing red_x, comes to overlap that lane only and keeps moving there; it has left the case drive_in_green_arrow_lane of NRS_484B_307_12a, and NRS_484B_307_12b (case in_red_x_lane) is violated, so s disobeys a device instruction. -/
def no_effect_19_brokenTrace : Trace := laneRows [P 200 (-2000), P 300 (-1000), P 600 0, P 600 1000]

/-- `no_effect_20_complied` (compliant): s drives in a lane of a highway whose neighbouring lane is under a lane control head showing red_x, and stays out of that lane; NRS_484B_307_12b applies and is complied with. -/
def no_effect_20_compliedTrace : Trace := laneRows [P 200 (-2000), P 200 (-1000), P 200 0]

/-- `no_effect_20_broken` (violated): s enters and drives in the lane under the red X, the head ahead of it: NRS_484B_307_12b is violated, s disobeys the head's instruction. -/
def no_effect_20_brokenTrace : Trace := laneRows [P 600 (-2000), P 600 (-1000), P 600 0]

-- ---------------------------------------------------------------------------------------------
-- Branches on the composed cases of paragraphs (8)(d) and (9)(b)
-- ---------------------------------------------------------------------------------------------
/-- A motorcycle stops at the stop line under `sh` (red from the second instant), waits while the
    cross street's head 41 turns green twice, then proceeds straight through on the unchanging red. -/
def unchangingRows (sh : List SignalIndication) : Trace :=
  secRows (mapA)
    ([ (-3000, 8, yellow, green), (-2000, 5, sh, green), (-1510, 0, sh, red), (-1510, 0, sh, green)
     , (-1510, 0, sh, red), (-1510, 0, sh, green), (-1300, 3, sh, green), (-900, 5, sh, green)
     , (-100, 8, sh, green), (700, 8, sh, green), (1200, 8, sh, green) ].map
      fun (y, v, a, b) => ([moto (P 250 y) Build.north v], [head a, crossHead b]))

/-- `branch_2` (compliant): a motorcycle, halted under a steady red alone while the cross street's
    green began twice, proceeds straight through: the case proceed_on_unchanging_red of
    NRS_484B_307_8d lifts the duty to remain stopped; compliant before it. -/
def branch_2Trace : Trace := unchangingRows red

/-- `branch_3` (compliant): the same under a steady red with a green left arrow: the case
    proceed_on_unchanging_red_arrow of NRS_484B_307_9b lifts the duty to remain stopped. -/
def branch_3Trace : Trace := unchangingRows redLeft

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (members : List Rule := []) : Scenario :=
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
  [ witness "forbid" forbidTrace .violated (members := [mStop])
  , witness "permit" permitTrace .compliant (members := [mStop])
  , witness "idle" idleTrace .notApplicable (members := [mStop])
  , witness "blind" blindTrace (.unknown []) ["dev.human_direction"] (members := [mStop])
  , witness "branch_1" branch_1Trace .notApplicable (members := [mStop])
  , witness "branch_2" branch_2Trace .compliant (members := [mRemain])
  , witness "branch_3" branch_3Trace .compliant (members := [mRemain])
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant (members := [mYield])
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .violated (members := [mYield])
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable (members := [mYield])
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant (members := [mStop])
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant (members := [mYield])
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .violated (members := [mYield])
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant (members := [mArrow "green_arrow(left)" turnedLeft])
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .violated (members := [mArrow "green_arrow(left)" turnedLeft])
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant (members := [mYield])
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .violated (members := [mYield])
  , witness "no_effect_6_target" no_effect_6_targetTrace .notApplicable (members := [mYield])
  , witness "no_effect_6_node" no_effect_6_nodeTrace .compliant (members := [mStop])
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant (members := [mArrow "green_arrow(straight)" wentStraight])
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .violated (members := [mArrow "green_arrow(straight)" wentStraight])
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant (members := [mYield])
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .violated (members := [mYield])
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant (members := [mRedEntry])
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .violated (members := [mRedEntry])
  , witness "no_effect_10_complied" no_effect_10_compliedTrace .compliant (members := [mArrow "flashing_yellow_arrow(left)" turnedLeft])
  , witness "no_effect_10_broken" no_effect_10_brokenTrace .violated (members := [mArrow "flashing_yellow_arrow(left)" turnedLeft])
  , witness "no_effect_11_complied" no_effect_11_compliedTrace .compliant (members := [mYield])
  , witness "no_effect_11_broken" no_effect_11_brokenTrace .violated (members := [mYield])
  , witness "no_effect_12_complied" no_effect_12_compliedTrace .compliant (members := [mRedEntry, mRemain])
  , witness "no_effect_12_broken" no_effect_12_brokenTrace .violated (members := [mRedEntry])
  , witness "no_effect_13_complied" no_effect_13_compliedTrace .compliant (members := [mRemain])
  , witness "no_effect_13_broken" no_effect_13_brokenTrace .violated (members := [mRemain])
  , witness "no_effect_14_target" no_effect_14_targetTrace .notApplicable (members := [mYield])
  , witness "no_effect_14_node" no_effect_14_nodeTrace .compliant (members := [mStop])
  , witness "no_effect_15_complied" no_effect_15_compliedTrace .compliant (members := [mOnHighway])
  , witness "no_effect_15_broken" no_effect_15_brokenTrace .violated (members := [mOnHighway])
  , witness "no_effect_16_complied" no_effect_16_compliedTrace .compliant (members := [mArrow "green_arrow(left)" turnedLeft])
  , witness "no_effect_16_broken" no_effect_16_brokenTrace .violated (members := [mArrow "green_arrow(left)" turnedLeft])
  , witness "no_effect_17_complied" no_effect_17_compliedTrace .compliant (members := [mYield])
  , witness "no_effect_17_broken" no_effect_17_brokenTrace .violated (members := [mYield])
  , witness "no_effect_18_target" no_effect_18_targetTrace .notApplicable (members := [mYield])
  , witness "no_effect_18_node" no_effect_18_nodeTrace .compliant (members := [mStop])
  , witness "no_effect_19_complied" no_effect_19_compliedTrace .compliant (members := [mRedX])
  , witness "no_effect_19_broken" no_effect_19_brokenTrace .violated (members := [mRedX])
  , witness "no_effect_20_complied" no_effect_20_compliedTrace .compliant (members := [mRedX])
  , witness "no_effect_20_broken" no_effect_20_brokenTrace .violated (members := [mRedX]) ]

end TrafficSpecWitness.NRS_484B_300_1
