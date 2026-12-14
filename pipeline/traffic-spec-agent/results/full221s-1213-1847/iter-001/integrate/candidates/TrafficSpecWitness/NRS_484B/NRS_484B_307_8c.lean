/-
  Witnesses for NRS_484B_307_8c.

  Geometry (metres, +x east, +y north; one observation per second from t = 0).

  Layout A (two-way highways): highway 100 runs north-south, highway 101 east-west. Intersection 10
  is the box x ∈ [-5, 5], y ∈ [0, 10], on both highways. Lane 1, the northbound approach
  (x ∈ [0, 5], y ∈ [-60, 0]), is the only lane of its direction (ordinal 1 of 1, so the extreme
  right), enters 10 and lies on 100; its stop line 20 spans y ∈ [-6, -5.5] and its crosswalk 21
  y ∈ [-4, -1], both recorded as marking lane 1. Lane 2 is the southbound approach from the north
  (x ∈ [-5, 0], y ∈ [10, 60]) with its own stop line 25 and crosswalk 26, which mark lane 2 only.
  Head 1 governs lane 1.

  Layout B (one-way highways): one-way roadway 31 (x ∈ [0, 10], y ≤ 0, northbound) on highway 100
  carries lanes 1 (ordinal 1 of 2, leftmost) and 3 (ordinal 2 of 2), both entering intersection 10
  (x ∈ [0, 10], y ∈ [0, 10]); stop line 20 (y ∈ [-6, -5.5]) marks both. Highway 101 is one-way
  westbound: one-way roadway 32 west of 10, and lane 4 (x ≥ 10, westbound) its approach from the
  east, governed by head 2 (circular_green).

  The subject (track 1, a motor vehicle, half-extents 2 × 1 m) halts with its reference point at
  y = -8.5 (body ending 0.5 m short of the stop line), pulls off at 5 m/s, straddles lane 1 and the
  intersection at y = -1 (its entry), and is in the intersection at (4.5, 3) heading east (right
  turn) or straddling at entry (left turn). A pedestrian (track 2) walking north at 1.5 m/s at
  x = 8.5 reaches (8.5, 0) when the subject is at (4.5, 3): centres close to about 1.7 m in about
  0.9 s (clearance 3 m, horizon 3 s). Other vehicles (track 3) close to under 0.4 m or about 1.8 m
  within about 1–2.3 s (clearance 2.5 m, horizon 3 s). Every figure here is the witness's own.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_307_8c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_307_8c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def car : Q × Q × Q := (m 2, m 1, m 1)
def walker : Q × Q × Q := (cm 30, cm 30, cm 90)

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]
/-- Highway 100 is the north-south way, 101 the east-west way (boundaries cover both layouts). -/
def hwy (id : RegionId) : Structure :=
  if id == 100 then Build.rect id .highway (m (-10)) (m (-60)) (m 15) (m 60)
  else Build.rect id .highway (m (-60)) (m (-2)) (m 60) (m 12)
def onWays (st : Structure) (ws : List RegionId) : Structure := { st with ways := some ws }
def marking (st : Structure) (carriers : List RegionId) (ws : List RegionId) : Structure :=
  { st with entranceOf := carriers, entranceObserved := true, ways := some ws }
def oneWay (id : RegionId) (x0 y0 x1 y1 : Q) (dir : Vec) (ws : List RegionId) : Structure :=
  { Build.rect id .oneWayRoadway x0 y0 x1 y1 with lane := some { direction := some dir }, ways := some ws }

/-- A pose of a vehicle: position, heading, speed, longitudinal acceleration. -/
structure Pose where
  pos : Vec
  head : Vec
  speed : Q
  accel : Q

def rest (x y : Q) : Pose := ⟨(x, y), Build.north, Q.zero, Q.zero⟩
def go (x y : Q) (h : Vec) (v : Q) : Pose := ⟨(x, y), h, v, Q.zero⟩

def vehicle (id : TrackId) (p : Pose) : RoadUser :=
  Build.withKin (Build.user id [.motorVehicle] p.pos p.head p.speed car)
    (fun k => { k with accelLongitudinal := some p.accel })

def pedestrian (id : TrackId) (pos : Vec) (h : Vec) (v : Q) : RoadUser :=
  Build.user id [.pedestrian] pos h v walker

def turnIntent (right left : Bool) : List DeclaredIntent :=
  [{ vehicle := 1, target := 10, values := [("int.right_turn", right), ("int.left_turn", left)] }]

def mkTrace (structs : List Structure) (devs : List Device) (path : List Pose)
    (others : Nat → List RoadUser) (intents : List DeclaredIntent) : Trace :=
  Build.trace path.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (vehicle 1 (path.getD k (rest Q.zero Q.zero)) :: others k) structs devs
      (intents := intents)

-- ---------------------------------------------------------------------------------------------
-- Layout A
-- ---------------------------------------------------------------------------------------------
def laneA : Structure :=
  onWays (Build.lane 1 (box (m 0) (m (-60)) (m 5) (m 0)) Build.north
    (ordinal := some 1) (count := some 1) (enters := some 10)) [100]
def laneSouth : Structure :=
  onWays (Build.lane 2 (box (m (-5)) (m 10) (m 0) (m 60)) Build.south
    (ordinal := some 1) (count := some 1) (enters := some 10)) [100]
def xA : Structure := onWays (Build.rect 10 .intersection (m (-5)) (m 0) (m 5) (m 10)) [100, 101]
def stopA : Structure := marking (Build.rect 20 .stopLine (m 0) (cm (-600)) (m 5) (cm (-550))) [1] [100]
def walkA : Structure := marking (Build.rect 21 .crosswalk (m (-5)) (m (-4)) (m 5) (m (-1))) [1] [100]
def stopSouth : Structure := marking (Build.rect 25 .stopLine (m (-5)) (cm 1350) (m 0) (cm 1400)) [2] [100]
def walkSouth : Structure := marking (Build.rect 26 .crosswalk (m (-5)) (m 11) (m 5) (m 13)) [2] [100]

def roadA : List Structure := [laneA, laneSouth, xA, stopSouth, walkSouth, hwy 100, hwy 101]
def baseA : List Structure := roadA ++ [stopA, walkA]

def headA (shows : List SignalIndication) : Device := Build.signal 1 [1] shows
def redA : List Device := [headA [.circularRed]]

/-- Halt short of the stop line, pull off, enter, turn right. -/
def rightPath : List Pose :=
  [ rest (cm 250) (cm (-850)), rest (cm 250) (cm (-850)),
    go (cm 250) (m (-6)) Build.north (m 5), go (cm 250) (m (-1)) Build.north (m 5),
    go (cm 450) (m 3) Build.east (m 5) ]

/-- A pedestrian crossing the east leg northward, at (8.5, 0) at the fifth observation. -/
def walkerNorth (y0 : Int) (k : Nat) : List RoadUser :=
  [pedestrian 2 (cm 850, cm (y0 + 150 * (k : Int))) Build.north (cm 150)]

def noOne (_k : Nat) : List RoadUser := []

/-- `forbid` (violated): s halted at the stop line of the rightmost lane under a head displaying circular_red alone, a right turn is declared for it at x, the intersecting highway is undivided and two-way; s turns right at speed while a pedestrian crossing the cross street approaches it within the pedestrian conflict horizon to below the clearance; s neither halts nor decelerates. -/
def forbidTrace : Trace := mkTrace baseA redA rightPath (walkerNorth (-600)) (turnIntent true false)

/-- `permit` (compliant): Same scene with no other road user present: s, after the halt at the line, turns right into x under the red alone. -/
def permitTrace : Trace := mkTrace baseA redA rightPath noOne (turnIntent true false)

/-- `idle` (not_applicable): s proceeds through x while the head governing its lane displays circular_green. -/
def idleTrace : Trace :=
  mkTrace baseA [headA [.circularGreen]]
    ((List.range 5).map fun (k : Nat) => go (cm 250) (m (-20 + 5 * (k : Int))) Build.north (m 5))
    noOne (turnIntent false false)

/-- `blind` (unknown): s, after halting at the line, turns right with a pedestrian in conflict, while the state of the head governing its lane is not observed. -/
def blindTrace : Trace :=
  Build.masked (Build.manifest ["dev.traffic_signal"])
    (mkTrace baseA redA rightPath (walkerNorth (-600)) (turnIntent true false))

/-- `branch_1` (not_applicable): As permit, but s halted only inside the crosswalk beyond the stop line, not short of the line: the requirement to stop was not complied with at the place, so the node does not apply. -/
def branch_1Trace : Trace :=
  mkTrace baseA redA
    [ { go (cm 250) (cm (-450)) Build.north (m 3) with accel := Units.metresPerSecondSq (-3) },
      rest (cm 250) (m (-3)), rest (cm 250) (m (-3)),
      go (cm 250) (cm 50) Build.north (m 5), go (cm 450) (m 4) Build.east (m 5) ]
    noOne (turnIntent true false)

-- ---------------------------------------------------------------------------------------------
-- Layout B
-- ---------------------------------------------------------------------------------------------
def laneB1 : Structure :=
  onWays (Build.lane 1 (box (m 0) (m (-60)) (m 5) (m 0)) Build.north (right := some 3)
    (ordinal := some 1) (count := some 2) (enters := some 10)) [100]
def laneB2 : Structure :=
  onWays (Build.lane 3 (box (m 5) (m (-60)) (m 10) (m 0)) Build.north (left := some 1)
    (ordinal := some 2) (count := some 2) (enters := some 10)) [100]
def laneEast : Structure :=
  onWays (Build.lane 4 (box (m 10) (m 0) (m 60) (m 10)) Build.west
    (ordinal := some 1) (count := some 1) (enters := some 10)) [101]
def xB : Structure := onWays (Build.rect 10 .intersection (m 0) (m 0) (m 10) (m 10)) [100, 101]
def stopB : Structure := marking (Build.rect 20 .stopLine (m 0) (cm (-600)) (m 10) (cm (-550))) [1, 3] [100]
def baseB : List Structure :=
  [ laneB1, laneB2, laneEast, xB, stopB,
    oneWay 31 (m 0) (m (-60)) (m 10) (m 0) Build.north [100],
    oneWay 32 (m (-60)) (m 0) (m 0) (m 10) Build.west [101],
    hwy 100, hwy 101 ]
def devB : List Device := [Build.signal 1 [1, 3] [.circularRed], Build.signal 2 [4] [.circularGreen]]

/-- A vehicle that came off the green east approach into x. -/
def greenEntrant (k : Nat) : List RoadUser :=
  [ vehicle 3 (match k with
      | 0 => go (cm 1850) (cm 450) Build.west (m 3)
      | 1 => go (cm 1550) (cm 450) Build.west (m 3)
      | 2 => go (cm 1250) (cm 450) Build.west (m 3)
      | _ => go (cm 750) (cm 450) Build.west (m 5)) ]

/-- `branch_2` (violated): s halted at the stop line of lane ordinal one of a one-way roadway, a left turn declared at x onto a one-way street running to the left; it turns while a vehicle that entered x on a circular_green approaches it within the conflict horizon to below the clearance, s not slowing. -/
def branch_2Trace : Trace :=
  mkTrace baseB devB
    [ rest (cm 250) (cm (-850)), rest (cm 250) (cm (-850)),
      go (cm 250) (m (-6)) Build.north (m 5), go (cm 250) (m (-1)) Build.north (m 5) ]
    greenEntrant (turnIntent false true)

-- ---------------------------------------------------------------------------------------------
-- Further branches (layout A variants)
-- ---------------------------------------------------------------------------------------------
def eastLegOneWay (dir : Vec) : List Structure :=
  [ oneWay 31 (m (-60)) (m 0) (m (-5)) (m 10) dir [101], oneWay 32 (m 5) (m 0) (m 60) (m 10) dir [101] ]

/-- `branch_3` (not_applicable): s in the rightmost lane, right turn declared, but the intersecting street is one-way running to the left of s's direction (toward s's turn): the node does not apply. -/
def branch_3Trace : Trace :=
  mkTrace (baseA ++ eastLegOneWay Build.west) redA rightPath noOne (turnIntent true false)

/-- `branch_4` (not_applicable): the head shows circular_red with a green right arrow: not the red alone. -/
def branch_4Trace : Trace :=
  mkTrace baseA [headA [.circularRed, .greenArrow .right]] rightPath noOne (turnIntent true false)

/-- `branch_5` (violated): the intersecting street is one-way to the right; s turns at speed with the pedestrian in conflict. -/
def branch_5Trace : Trace :=
  mkTrace (baseA ++ eastLegOneWay Build.east) redA rightPath (walkerNorth (-600)) (turnIntent true false)

/-- `branch_6` (violated): no stop line marks the lane; s halts short of the crosswalk, then turns with the pedestrian in conflict. -/
def branch_6Trace : Trace :=
  mkTrace (roadA ++ [walkA]) redA
    [ rest (cm 250) (cm (-650)), rest (cm 250) (cm (-650)),
      go (cm 250) (m (-4)) Build.north (m 5), go (cm 250) (m (-1)) Build.north (m 5),
      go (cm 450) (m 3) Build.east (m 5) ]
    (walkerNorth (-600)) (turnIntent true false)

/-- `branch_7` (violated): no mark for the lane; s halts at the intersection's edge, then turns with the pedestrian in conflict. -/
def branch_7Trace : Trace :=
  mkTrace roadA redA
    [ rest (cm 250) (m (-3)), rest (cm 250) (m (-3)),
      go (cm 250) (cm (-50)) Build.north (m 5), go (cm 450) (m 3) Build.east (m 5) ]
    (walkerNorth (-450)) (turnIntent true false)

/-- `branch_8` (not_applicable): s halted 8 m short of the stop line only, then drove on and turned. -/
def branch_8Trace : Trace :=
  mkTrace baseA redA
    [ rest (cm 250) (m (-16)), rest (cm 250) (m (-16)),
      go (cm 250) (cm (-1350)) Build.north (m 5), go (cm 250) (cm (-850)) Build.north (m 5),
      go (cm 250) (cm (-350)) Build.north (m 5), go (cm 250) (cm 150) Build.north (m 5),
      go (cm 450) (m 5) Build.east (m 5) ]
    noOne (turnIntent true false)

/-- `branch_9` (compliant): s waits at the line while a pedestrian passes close in front of it. -/
def branch_9Trace : Trace :=
  mkTrace baseA redA
    [ rest (cm 250) (cm (-850)), rest (cm 250) (cm (-850)), rest (cm 250) (cm (-850)) ]
    (fun k => [pedestrian 2 (cm (950 - 150 * (k : Int)), cm (-750)) Build.west (cm 150)])
    (turnIntent true false)

/-- `branch_10` (violated): s pulls off the line to turn right while a vehicle on the green west-bound approach of the cross street closes on it; s does not slow. -/
def branch_10Trace : Trace :=
  mkTrace
    (baseA ++ [onWays (Build.lane 4 (box (m 5) (m 5) (m 60) (m 10)) Build.west
                 (ordinal := some 1) (count := some 1) (enters := some 10)) [101]])
    [headA [.circularRed], Build.signal 2 [4] [.circularGreen]]
    [ rest (cm 250) (cm (-850)), rest (cm 250) (cm (-850)), go (cm 250) (m (-6)) Build.north (m 5) ]
    (fun k => [vehicle 3 (go (cm (2250 - 500 * (k : Int))) (cm 650) Build.west (m 5))])
    (turnIntent true false)

/-- `branch_11` (compliant): s pulls off and brakes hard as a pedestrian steps across its path. -/
def branch_11Trace : Trace :=
  mkTrace baseA redA
    [ rest (cm 250) (cm (-850)), rest (cm 250) (cm (-850)),
      { go (cm 250) (m (-6)) Build.north (m 5) with accel := Units.metresPerSecondSq (-3) } ]
    (fun k => [pedestrian 2 (cm (850 - 150 * (k : Int)), m (-2)) Build.west (cm 150)])
    (turnIntent true false)

/-- `branch_12` (not_applicable): s halted with its body over the stop line, then turned. -/
def branch_12Trace : Trace :=
  mkTrace baseA redA
    [ rest (cm 250) (cm (-750)), rest (cm 250) (cm (-750)),
      go (cm 250) (m (-5)) Build.north (m 5), go (cm 250) (m (-1)) Build.north (m 5),
      go (cm 450) (m 3) Build.east (m 5) ]
    noOne (turnIntent true false)

/-- `branch_13` (not_applicable): the intersecting highway is divided by a median. -/
def branch_13Trace : Trace :=
  mkTrace (baseA ++ [onWays (Build.rect 40 .medianOrDivider (m 6) (cm 450) (m 60) (cm 550)) [101]])
    redA rightPath noOne (turnIntent true false)

/-- `branch_14` (not_applicable): s rolls past the line at walking pace without coming to rest, then turns. -/
def branch_14Trace : Trace :=
  mkTrace baseA redA
    [ go (cm 250) (m (-11)) Build.north (m 3), go (cm 250) (cm (-850)) Build.north (m 2),
      go (cm 250) (m (-6)) Build.north (m 3), go (cm 250) (m (-1)) Build.north (m 5),
      go (cm 450) (m 3) Build.east (m 5) ]
    noOne (turnIntent true false)

/-- `branch_15` (violated): s's own highway carries a median south of x and a one-way street lies on a
    third way (neither on the intersecting highway, which stays undivided and two-way); the cross
    street's west-bound approach is a roadway segment (no lanes) on green, beside an east-bound exit
    lane; a vehicle straddling that segment and the exit lane closes on s as it pulls off the line. -/
def branch_15Trace : Trace :=
  let approach : Structure :=
    { Build.rect 6 .roadway (m 5) (m 5) (m 60) (m 10) with
      lane := some { direction := some Build.west, entersIntersection := some 10 }, ways := some [101] }
  let exitLane : Structure :=
    onWays (Build.lane 5 (box (m 5) (m 0) (m 60) (m 5)) Build.east
      (ordinal := some 1) (count := some 1) (entersNone := true)) [101]
  mkTrace
    (baseA ++ [ approach, exitLane,
                onWays (Build.rect 40 .medianOrDivider (m (-3)) (m (-60)) (m (-1)) (m (-20))) [100],
                Build.rect 102 .highway (m 30) (m (-60)) (m 40) (m (-20)),
                oneWay 33 (m 31) (m (-60)) (m 39) (m (-20)) Build.north [102] ])
    [headA [.circularRed], Build.signal 2 [6] [.circularGreen]]
    [ rest (cm 250) (cm (-850)), rest (cm 250) (cm (-850)), go (cm 250) (m (-6)) Build.north (m 5) ]
    (fun k => [vehicle 3 (go (cm (2250 - 500 * (k : Int))) (cm 550) Build.west (m 5))])
    (turnIntent true false)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_307_8c"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 1000 * ((τ.length : Int) - 1))
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.traffic_signal"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .notApplicable
  , witness "branch_13" branch_13Trace .notApplicable
  , witness "branch_14" branch_14Trace .notApplicable
  , witness "branch_15" branch_15Trace .violated ]

end TrafficSpecWitness.NRS_484B_307_8c
