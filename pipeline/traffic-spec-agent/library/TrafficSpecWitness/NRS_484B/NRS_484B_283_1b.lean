/-
  Witnesses for NRS_484B_283_1b.

  Geometry (the witness's own figures; none appears in the rule). +x east, +y north, metres.
  - Highway 10: x ∈ [-200, 200], y ∈ [-4, 11]. Roadway 11: y ∈ [0, 7], on highway 10. Sidewalk 12:
    y ∈ [7, 11] (the curb is the line y = 7).
  - The pedestrian s (track 1, half-extent 0.25 × 0.25 m) walks south at 1.4 m/s; its footprint first
    overlaps the roadway at centre y = 6.9 or 7.2. Halting at the curb is standing at y = 7.3 (footprint
    clear of the roadway) at speed 0.
  - The vehicle v (track 2, half-length 2.25 m, half-width 0.9 m) drives west in the south half of the
    roadway (centre y = 3.0 or 5.25).
  - forbid, permit, branch_2, branch_3: observations every 0.5 s (a 1.5 s look-back is adequately
    sampled only at spacings of at most 0.75 s), departure at k = 4 (t = 2 s); the other witnesses
    every 1 s, where a halt observed inside the window decides the look-back.
  - forbid: v at 14 m/s with a 15 m body gap: stopping distance 21 + 14 = 35 m; centres meet about
    1.25 s ahead, 0.2 m apart.
    branch_2: v at 10 m/s, 60 m gap (stopping distance about 22 m; centres meet after about 6 s).
    branch_3: roadway y ∈ [0, 14] with a safety zone 13 at x ∈ [-3, 3], y ∈ [6, 8] inside it; s leaves the
    zone at k = 4 with v at 14 m/s and a 12 m gap.
  - blind: the forbid trace with kin.speed masked (v's speed, and s's, which also decides the halt).
  - The no_effect witnesses all halt s at the curb (k = 1..3, or 1..7) before stepping off, so the
    departure is never sudden; each builds the situation of the rule it pairs with.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def pedExt : Q × Q × Q := (cm 25, cm 25, cm 90)
def carExt : Q × Q × Q := (cm 225, cm 90, cm 75)
def walk : Q := cm 140

def diag : Vec := (Units.ratio 7071 10000, Units.ratio (-7071) 10000)

def plain : List RoadUserClass := [.pedestrian]
def blindPed : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

def ped (cls : List RoadUserClass) (x y : Q) (h : Vec) (v : Q) : RoadUser :=
  Build.user 1 cls (x, y) h v pedExt

def car (x y v : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, y) Build.west v carExt

def rectPoly (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

def highway : Structure := Build.rect 10 .highway (m (-200)) (m (-4)) (m 200) (m 11)
def roadway : Structure := { Build.rect 11 .roadway (m (-200)) (m 0) (m 200) (m 7) with ways := some [10] }
def sidewalk : Structure := Build.rect 12 .sidewalk (m (-200)) (m 7) (m 200) (m 11)
def base : List Structure := [highway, roadway, sidewalk]

/-- s halts at the curb at x: moving at k = 0, at rest k = 1..3, stepping off at k = 4 and walking on. -/
def curbPed (cls : List RoadUserClass) (x : Q) (k : Nat) : RoadUser :=
  if k == 0 then ped cls x (cm 860) Build.south walk
  else if k ≤ 3 then ped cls x (cm 730) Build.south Q.zero
  else ped cls x (cm (690 - 140 * ((k : Int) - 4))) Build.south walk

/-- Walking south without halting, observed every 0.5 s: the footprint first overlaps the roadway at
    k = 4 (t = 2 s, centre y = 7.2). -/
def walkingPed (k : Nat) : RoadUser := ped plain (m 0) (cm (1000 - 70 * (k : Int))) Build.south walk

def scn (t : Timestamp) (us : List RoadUser) (ss : List Structure) (ds : List Device := []) : Scene :=
  Build.scene t (some 1) us ss ds

/-- `forbid` (violated): s walks along the sidewalk at 1.4 m/s and, without halting, steps onto the roadway; vehicle v approaches in the near lane at 14 m/s with 15 m between their bodies, closest approach below the clearance within the horizon. -/
def forbidTrace : Trace :=
  Build.trace 5 0 (Units.milliseconds 500) fun k t =>
    scn t [walkingPed k, car (cm (1750 + 700 * (4 - (k : Int)))) (cm 525) (m 14)] base

/-- `permit` (compliant): s walks along the sidewalk and steps onto the roadway without halting; no vehicle is in the scene. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.milliseconds 500) fun k t => scn t [walkingPed k] base

/-- `idle` (not_applicable): s walks along the sidewalk and never enters a roadway or leaves a safety zone. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn t [ped plain (cm (-140 * (k : Int))) (m 9) Build.west walk] base

/-- `blind` (unknown): As forbid, but v's speed is masked (and with it the speed that decides s's halt). -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): As forbid, but s halts at the curb for 3 s before stepping onto the roadway: the departure is not sudden. -/
def branch_1Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    let s :=
      if k == 0 then ped plain (m 0) (cm 860) Build.south walk
      else if k ≤ 4 then ped plain (m 0) (cm 730) Build.south Q.zero
      else ped plain (m 0) (cm 690) Build.south walk
    scn t [s, car (cm (1750 + 1400 * (5 - (k : Int)))) (cm 525) (m 14)] base

/-- `branch_2` (compliant): s steps off the curb without halting while v approaches at 10 m/s with 60 m between their bodies, more than its stopping distance. -/
def branch_2Trace : Trace :=
  Build.trace 5 0 (Units.milliseconds 500) fun k t =>
    scn t [walkingPed k, car (cm (6250 + 500 * (4 - (k : Int)))) (cm 525) (m 10)] base

def wideRoadway : Structure := { Build.rect 11 .roadway (m (-200)) (m 0) (m 200) (m 14) with ways := some [10] }
def wideHighway : Structure := Build.rect 10 .highway (m (-200)) (m (-4)) (m 200) (m 18)
def safetyZone : Structure := Build.rect 13 .safetyZone (m (-3)) (m 6) (m 3) (m 8)

/-- `branch_3` (violated): s walks out of a safety zone in the middle of the roadway without halting into the lane of v, which approaches at 14 m/s with 12 m between their bodies on a conflict course. -/
def branch_3Trace : Trace :=
  Build.trace 5 0 (Units.milliseconds 500) fun k t =>
    scn t
      [ ped plain (m 0) (cm (820 - 70 * (k : Int))) Build.south walk
      , car (cm (1450 + 700 * (4 - (k : Int)))) (m 3) (m 14) ]
      [wideHighway, wideRoadway, safetyZone]

/-- `no_effect_1_complied` (compliant): s halts at the curb for 3 s, steps onto the roadway mid-block outside every crosswalk with no vehicle within its stopping distance, and halts while an approaching vehicle passes. -/
def ne1CompliedPed (k : Nat) : RoadUser :=
  if k ≤ 4 then curbPed plain (m 0) k else ped plain (m 0) (cm 550) Build.south Q.zero

def no_effect_1_compliedTrace : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    scn t [ne1CompliedPed k, car (m (116 - 14 * (k : Int))) (m 3) (m 14)] base

/-- `no_effect_1_broken` (compliant): As complied, but after stepping off s walks on in front of a vehicle that approaches later and brakes hard. -/
def no_effect_1_brokenTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    scn t [curbPed plain (m 0) k, car (m (100 - 14 * (k : Int))) (m 3) (m 14)] base

def overpass : Structure := Build.rect 14 .pedestrianGradeSeparation (m (-3)) (m 0) (m 3) (m 7)

/-- `no_effect_2_complied` (compliant): At the point of a pedestrian overpass s halts at the curb for 3 s, steps onto the roadway with no vehicle within its stopping distance and halts while an approaching vehicle passes. -/
def no_effect_2_compliedTrace : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    scn t [ne1CompliedPed k, car (m (116 - 14 * (k : Int))) (m 3) (m 14)] (base ++ [overpass])

/-- `no_effect_2_broken` (compliant): As complied, but s walks on in front of the approaching vehicle, which brakes hard. -/
def no_effect_2_brokenTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    scn t [curbPed plain (m 0) k, car (m (100 - 14 * (k : Int))) (m 3) (m 14)] (base ++ [overpass])

-- Two signalled intersections 16 (x ∈ [-90, -70]) and 17 (x ∈ [70, 90]) on highway 10, two lanes
-- between them, a marked mid-block crosswalk 15 at x ∈ [-2, 2].
def midLaneW : Structure :=
  { Build.lane 20 (rectPoly (m (-70)) (m 0) (m 70) (cm 350)) Build.west (enters := some 16) with ways := some [10] }
def midLaneE : Structure :=
  { Build.lane 21 (rectPoly (m (-70)) (cm 350) (m 70) (m 7)) Build.east (enters := some 17) with ways := some [10] }
def xWest : Structure := { Build.rect 16 .intersection (m (-90)) (m 0) (m (-70)) (m 7) with ways := some [10] }
def xEast : Structure := { Build.rect 17 .intersection (m 70) (m 0) (m 90) (m 7) with ways := some [10] }
def midCrosswalk : Structure :=
  { Build.rect 15 .crosswalk (m (-2)) (m 0) (m 2) (m 7) with marked := some true, ways := some [10] }
def twoSignals : List Device :=
  [ { Build.signal 30 [16, 20] [.circularGreen] with
        inoperative := some false, uncovered := some true, mounting := some .overhead
        position := some (m (-70), m 2) }
  , { Build.signal 31 [17, 21] [.circularGreen] with
        inoperative := some false, uncovered := some true, mounting := some .overhead
        position := some (m 70, m 5) } ]
def betweenSignals : List Structure := base ++ [midLaneW, midLaneE, xWest, xEast, midCrosswalk]

/-- `no_effect_3_complied` (compliant): Between two adjacent signalled intersections s halts at the curb, then crosses within the marked crosswalk with no vehicle within its stopping distance. -/
def no_effect_3_compliedTrace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    scn t [curbPed plain (m 0) k] betweenSignals twoSignals

/-- `no_effect_3_broken` (compliant): Between the same intersections s halts at the curb, then crosses outside the marked crosswalk with no vehicle within its stopping distance. -/
def no_effect_3_brokenTrace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    scn t [curbPed plain (m 20) k] betweenSignals twoSignals

-- One intersection 16 (x ∈ [-5, 5]) with a westbound lane 20 entering it from the east and an
-- eastbound lane 21 from the west.
def xMid : Structure := { Build.rect 16 .intersection (m (-5)) (m 0) (m 5) (m 7) with ways := some [10] }
def inLaneW : Structure :=
  { Build.lane 20 (rectPoly (m 5) (m 0) (m 200) (cm 350)) Build.west (enters := some 16) with ways := some [10] }
def inLaneE : Structure :=
  { Build.lane 21 (rectPoly (m (-200)) (cm 350) (m (-5)) (m 7)) Build.east (enters := some 16) with ways := some [10] }
def westCrosswalk : Structure :=
  { Build.rect 15 .crosswalk (m (-5)) (m 0) (m (-2)) (m 7) with marked := some true, ways := some [10] }

/-- s halts at the curb at (x, 7.3), then walks south-east diagonally. -/
def diagPed (x : Q) (k : Nat) : RoadUser :=
  if k == 0 then ped plain x (cm 860) Build.south walk
  else if k ≤ 3 then ped plain x (cm 730) Build.south Q.zero
  else
    let j : Int := (k : Int) - 4
    ped plain (Q.add x (cm (40 + 100 * j))) (cm (690 - 100 * j)) diag walk

/-- `no_effect_4_complied` (compliant): s halts at the corner, then crosses the intersection along its crosswalk with no vehicle within its stopping distance. -/
def no_effect_4_compliedTrace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    scn t [curbPed plain (cm (-350)) k] (base ++ [xMid, inLaneW, inLaneE, westCrosswalk])

/-- `no_effect_4_broken` (compliant): s halts at the corner, then crosses the intersection diagonally with no device authorizing it and no vehicle within its stopping distance. -/
def no_effect_4_brokenTrace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    scn t [diagPed (m 0) k] (base ++ [xMid, inLaneW, inLaneE, westCrosswalk])

-- A marked diagonal crossing 15 through intersection 16: the band x + y ∈ [2, 5].
def diagCrosswalk : Structure :=
  { Build.region 15 .crosswalk [(m (-5), m 7), (m (-2), m 7), (m 5, m 0), (m 2, m 0)] with
      marked := some true, ways := some [10] }
def pedHead (st : PedSignalState) : Device :=
  { Build.device 30 .pedestrianSignal [16] with governsCrossing := some [15], pedState := some st }

/-- `no_effect_5_complied` (compliant): At an intersection whose pedestrian heads authorize diagonal crossing, s halts at the corner, then crosses diagonally within the diagonal crossing under walk. -/
def no_effect_5_compliedTrace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    scn t [diagPed (cm (-440)) k] (base ++ [xMid, inLaneW, inLaneE, diagCrosswalk]) [pedHead .walk]

/-- `no_effect_5_broken` (compliant): At the same intersection s halts at the corner, then walks the diagonal into the crossing against the steady don't-walk of its head, with no vehicle within its stopping distance. -/
def no_effect_5_brokenTrace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    scn t [diagPed (cm (-440)) k] (base ++ [xMid, inLaneW, inLaneE, diagCrosswalk]) [pedHead .dontWalkSteady]

/-- `no_effect_6_complied` (compliant): s, carrying a white cane, halts at the curb, steps onto the roadway with no vehicle within its stopping distance, and a vehicle approaching it later yields. -/
def no_effect_6_compliedTrace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    scn t [curbPed blindPed (m 0) k, car (m 6) (m 4) Q.zero] base

/-- `no_effect_6_broken` (compliant): As complied, but the vehicle approaching it later drives on toward s without slowing. -/
def no_effect_6_brokenTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    scn t [curbPed blindPed (m 0) k, car (m (100 - 14 * (k : Int))) (m 3) (m 14)] base

/-- s with a white cane crossing in front of a westbound vehicle: halted k = 1..3, then at y = 6.9,
    5.0, 3.0 (squarely in the vehicle's path), 1.0. -/
def caneCrosser (k : Nat) : RoadUser :=
  if k ≤ 4 then curbPed blindPed (m 0) k
  else ped blindPed (m 0) (cm (500 - 200 * ((k : Int) - 5))) Build.south walk

/-- `no_effect_7_complied` (compliant): s, carrying a white cane, halts at the curb, steps onto the roadway, and a vehicle that comes upon it in its path halts. -/
def no_effect_7_compliedTrace : Trace :=
  Build.trace 8 0 (Units.seconds 1) fun k t =>
    let v := if k ≤ 4 then car (m (30 - 5 * (k : Int))) (m 3) (m 5) else car (m 5) (m 3) Q.zero
    scn t [caneCrosser k, v] base

/-- `no_effect_7_broken` (compliant): As complied, but the vehicle coming upon s in its path does not halt. -/
def no_effect_7_brokenTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    let v :=
      if k ≤ 4 then car (m (30 - 5 * (k : Int))) (m 3) (m 5)
      else if k == 5 then car (m 6) (m 3) (cm 250)
      else car (cm 350) (m 3) (m 2)
    scn t [caneCrosser k, v] base

/-- `no_effect_8_complied` (compliant): s, carrying a white cane, halts at the curb, steps onto the roadway, and a vehicle halted for it waits until s is clear. -/
def no_effect_8_compliedTrace : Trace :=
  Build.trace 9 0 (Units.seconds 1) fun k t =>
    scn t [caneCrosser k, car (m 5) (m 3) Q.zero] base

/-- `no_effect_8_broken` (compliant): As complied, but the halted vehicle proceeds while s is still in front of it. -/
def no_effect_8_brokenTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    let v := if k ≤ 5 then car (m 5) (m 3) Q.zero else car (m 4) (m 3) (m 2)
    scn t [caneCrosser k, v] base

def guard : Device :=
  { Build.device 40 .humanDirection [11] with
      humanRole := some .schoolCrossingGuard, humanIndication := some .stop }

/-- s at the curb a long while: moving at k = 0, at rest k = 1..7, stepping off at k = 8. -/
def longCurbPed (k : Nat) : RoadUser :=
  if k == 0 then ped plain (m 0) (cm 860) Build.south walk
  else if k ≤ 7 then ped plain (m 0) (cm 730) Build.south Q.zero
  else ped plain (m 0) (cm (690 - 140 * ((k : Int) - 8))) Build.south walk

/-- `no_effect_9_complied` (compliant): A school crossing guard directs stop and the vehicle on the lane it governs halts; s halts at the curb, then steps onto the roadway. -/
def no_effect_9_compliedTrace : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    scn t [longCurbPed k, car (m 12) (m 3) Q.zero] base [guard]

/-- `no_effect_9_broken` (compliant): As complied, but the vehicle drives on against the guard's stop while s is still on the sidewalk; s later halts at the curb and steps off with no vehicle within its stopping distance. -/
def no_effect_9_brokenTrace : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    scn t [longCurbPed k, car (m (-10 - 8 * (k : Int))) (m 3) (m 8)] base [guard]

def otherPerson : RoadUser := Build.user 3 [.pedestrian] (m (-20), m 3) Build.south Q.zero pedExt

/-- `no_effect_10_complied` (compliant): After halting at a guard's stop, a vehicle stays at rest while persons are on the highway; s halts at the curb, then steps onto the roadway. -/
def no_effect_10_compliedTrace : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    scn t [longCurbPed k, car (m 12) (m 3) Q.zero, otherPerson] base [guard]

/-- `no_effect_10_broken` (compliant): As complied, but the vehicle proceeds while a person is still on the highway beyond it; s, still on the sidewalk, later halts at the curb and steps off with no vehicle within its stopping distance. -/
def no_effect_10_brokenTrace : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    let v := if k ≤ 2 then car (m 12) (m 3) Q.zero else car (m (16 - 2 * (k : Int))) (m 3) (m 2)
    scn t [longCurbPed k, v, otherPerson] base [guard]

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Nat)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1b"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 2000
  , witness "permit" permitTrace .compliant 2000
  , witness "idle" idleTrace .notApplicable 2000
  , witness "blind" blindTrace (.unknown []) 2000 ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant 5000
  , witness "branch_2" branch_2Trace .compliant 2000
  , witness "branch_3" branch_3Trace .violated 2000
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant 9000
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .compliant 5000
  , witness "no_effect_2_complied" no_effect_2_compliedTrace .compliant 9000
  , witness "no_effect_2_broken" no_effect_2_brokenTrace .compliant 5000
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant 7000
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .compliant 7000
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant 7000
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .compliant 7000
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant 7000
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .compliant 7000
  , witness "no_effect_6_complied" no_effect_6_compliedTrace .compliant 7000
  , witness "no_effect_6_broken" no_effect_6_brokenTrace .compliant 5000
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant 7000
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .compliant 6000
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant 8000
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .compliant 6000
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant 9000
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .compliant 9000
  , witness "no_effect_10_complied" no_effect_10_compliedTrace .compliant 9000
  , witness "no_effect_10_broken" no_effect_10_brokenTrace .compliant 9000 ]

end TrafficSpecWitness.NRS_484B_283_1b
