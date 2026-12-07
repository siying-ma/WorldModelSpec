/-
  Witnesses for NRS_484B_283_1d2.

  Geometry (the witness's own figures, none of them in the rule): a north–south roadway (region 1)
  x ∈ [0, 10] m, y ∈ [-50, 50] m; a crosswalk (region 2) across it, x ∈ [0, 10], y ∈ [0, 4]; west
  sidewalk (3) x ∈ [-5, 0], east sidewalk (4) x ∈ [10, 15]. The pedestrian (track 1, half extents
  0.3 × 0.3 × 0.9 m) walks east along y = 2. The pedestrian signal head (device 10) directs
  crossing on the crosswalk (`governsCrossing = [2]`). Observations every second from t = 0.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1d2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1d2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def roadway : Structure := Build.rect 1 .roadway (m 0) (m (-50)) (m 10) (m 50)
def crosswalk : Structure := { Build.rect 2 .crosswalk (m 0) (m 0) (m 10) (m 4) with marked := some true }
def westWalk : Structure := Build.rect 3 .sidewalk (m (-5)) (m (-50)) (m 0) (m 50)
def eastWalk : Structure := Build.rect 4 .sidewalk (m 10) (m (-50)) (m 15) (m 50)
def structures : List Structure := [roadway, crosswalk, westWalk, eastWalk]

/-- The pedestrian at `x` on y = 2, walking east at `v`. -/
def ped (x v : Q) : RoadUser := Build.user 1 [.pedestrian] (x, m 2) Build.east v (cm 30, cm 30, cm 90)

/-- The pedestrian signal head: its state, the countdown shown only while flashing (where `cd`),
    and the crosswalks it directs as recorded. -/
def head (st : PedSignalState) (cd : Bool) (gov : Option (List RegionId)) : Device :=
  let c := match st with
    | .dontWalkFlashing => cd
    | _ => false
  { Build.device 10 .pedestrianSignal [] (some (m (-1), m 5)) with
      pedState := some st, countdown := some c, governsCrossing := gov }

/-- A crossing: per observation the head's state, the pedestrian's x and speed. -/
def crossing (states : List PedSignalState) (xs vs : List Q) (cd : Bool := true)
    (gov : Option (List RegionId) := some [2]) (device : Bool := true) : Trace :=
  Build.trace states.length 0 (Units.seconds 1) fun k t =>
    let st := states.getD k .dark
    Build.scene t (some 1) [ped (xs.getD k Q.zero) (vs.getD k Q.zero)] structures
      (if device then [head st cd gov] else [])

def W := PedSignalState.walk
def F := PedSignalState.dontWalkFlashing
def S := PedSignalState.dontWalkSteady

/-- s enters c at the countdown and is at x = 7 (on c and the roadway) when the head turns steady. -/
def forbidStates : List PedSignalState := [W, F, F, F, S, S]
def forbidXs : List Q := [m (-1), m 1, m 3, m 5, m 7, m 9]
def forbidVs : List Q := [mps 2, mps 2, mps 2, mps 2, mps 2, mps 2]

/-- `forbid` (violated): Head h directs crosswalk c; while h shows dont_walk_flashing with the countdown, s steps onto c and walks across; h turns dont_walk_steady while s's footprint still overlaps c and the roadway. -/
def forbidTrace : Trace := crossing forbidStates forbidXs forbidVs

/-- `permit` (compliant): As forbid, but s reaches the far sidewalk, overlapping no roadway, before h turns steady. -/
def permitTrace : Trace :=
  crossing [W, F, F, F, S, S] [m (-1), m 2, m 5, m 8, m 11, m 11]
    [mps 3, mps 3, mps 3, mps 3, mps 0, mps 0]

/-- `idle` (not_applicable): s crosses c entirely under walk and is on the sidewalk before h begins to flash; s never overlaps c during the countdown. -/
def idleTrace : Trace :=
  crossing [W, W, W, W, F, F, S] [m (-1), m 3, m 7, m 11, m 11, m 11, m 11]
    [mps 4, mps 4, mps 4, mps 0, mps 0, mps 0, mps 0]

/-- `blind` (unknown): As forbid, but which crosswalks h directs is not recorded. -/
def blindTrace : Trace := crossing forbidStates forbidXs forbidVs (gov := none)

/-- `branch_1` (not_applicable): h flashes without a countdown attribute; s is on c when h turns steady. -/
def branch_1Trace : Trace := crossing forbidStates forbidXs forbidVs (cd := false)

/-- `purpose_device_instruction_on` (violated): The forbid trace: h directs c, s enters during the flashing countdown and is still on the roadway when h turns steady. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): The same scene and motion without the pedestrian signal head h. -/
def purpose_device_instruction_offTrace : Trace := crossing forbidStates forbidXs forbidVs (device := false)

/-
  The no_effect scenes. Besides the crossing of this rule, a highway (region 5, x ∈ [-5, 15],
  y ∈ [-100, 100]) on which the roadway lies; a vehicle is track 2 (half extents 2.4 × 1.0 ×
  0.75 m). Positions are written in decimetres (`dm`), speeds in decimetres per second (`dmps`).
  Each scene ends with s off every roadway when h turns steady, so this rule is complied with.
-/
def dm (n : Int) : Q := Units.centimetres (n * 10)
def dmps (n : Int) : Q := Units.micrometresPerSecond (n * 100000)

/-- Diagonal headings: south-east (4, -3)/5 and (3, -4)/5. -/
def dSE : Vec := (Units.ratio 4 5, Units.ratio (-3) 5)
def dSE2 : Vec := (Units.ratio 3 5, Units.ratio (-4) 5)

def highway : Structure := Build.rect 5 .highway (m (-5)) (m (-100)) (m 15) (m 100)
def roadwayH : Structure := { roadway with ways := some [5] }
def neBase : List Structure := [roadwayH, crosswalk, westWalk, eastWalk, highway]

/-- The pedestrian at (x, y) dm, heading `h`, at `v` dm/s; with a white cane where `blind`. -/
def walker (x y : Int) (h : Vec) (v : Int) (blind : Bool := false) : RoadUser :=
  Build.user 1 (if blind then [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal] else [.pedestrian])
    (dm x, dm y) h (dmps v) (cm 30, cm 30, cm 90)

def P (st : PedSignalState) (x y : Int) (h : Vec) (v : Int) (blind : Bool := false) :
    PedSignalState × RoadUser := (st, walker x y h v blind)

/-- A vehicle at (x, y) dm, heading `h`, at `v` dm/s. -/
def car (x y : Int) (h : Vec) (v : Int) : RoadUser :=
  Build.user 2 [.motorVehicle] (dm x, dm y) h (dmps v) (cm 240, cm 100, cm 75)

/-- A trace from the head's state and the pedestrian per observation, with other users and devices. -/
def run (structs : List Structure) (path : List (PedSignalState × RoadUser))
    (others : Nat → List RoadUser := fun _ => []) (devs : Nat → List Device := fun _ => []) : Trace :=
  Build.trace path.length 0 (Units.seconds 1) fun k t =>
    match path[k]? with
    | some (st, p) => Build.scene t (some 1) (p :: others k) structs (head st true (some [2]) :: devs k)
    | none => Build.scene t (some 1) (others k) structs (devs k)

/-- s crosses the roadway westward at y = 10 m, halting at x = 9.5 m for k = 1 … 6 where `halt`,
    then walks south on the west sidewalk and crosses c eastward during the countdown. -/
def midBlockThenCrossing (halt : Bool) : List (PedSignalState × RoadUser) :=
  let a :=
    if halt then
      [P W 115 100 Build.west 20] ++ List.replicate 6 (P W 95 100 Build.west 0) ++
      [P W 95 100 Build.west 25]
    else [P W 115 100 Build.west 20, P W 95 100 Build.west 25]
  a ++
  [ P W 70 100 Build.west 25, P W 45 100 Build.west 25, P W 20 100 Build.west 25
  , P W (-5) 100 Build.south 40, P W (-5) 60 Build.south 40, P W (-5) 20 Build.east 30
  , P F 25 20 Build.east 30, P F 55 20 Build.east 30, P F 85 20 Build.east 30
  , P S 115 20 Build.east 0, P S 115 20 Build.east 0 ]

/-- The vehicle northbound at x = 7.5 m, 10 m/s, passing the halted pedestrian (k = 5) and
    stopping at y = 80 m. -/
def passingCar (k : Nat) : List RoadUser :=
  if k ≤ 12 then [car 75 (-400 + 100 * (Int.ofNat k)) Build.north (if k = 12 then 0 else 100)]
  else [car 75 800 Build.north 0]

/-- The vehicle on a collision course with the walking pedestrian at k = 1 (closest approach 0.8 s
    ahead, centres meeting), then braking to rest at y = 6 m. -/
def brakingCar (k : Nat) : List RoadUser :=
  match k with
  | 0 => [car 75 (-80) Build.north 100]
  | 1 => [car 75 20 Build.north 100]
  | _ => [car 75 60 Build.north 0]

/-- `no_effect_1_complied` (compliant): Earlier s crosses mid-block outside every crosswalk and halts while a vehicle passes; later s enters c during h's flashing countdown and is off every roadway when h turns steady. -/
def no_effect_1_compliedTrace : Trace := run neBase (midBlockThenCrossing true) passingCar

/-- `no_effect_1_broken` (compliant): As complied, but earlier s walks on in front of an approaching vehicle, which brakes hard. -/
def no_effect_1_brokenTrace : Trace := run neBase (midBlockThenCrossing false) brakingCar

/-- A pedestrian overpass over the roadway at the mid-block crossing point, y ∈ [8, 12] m. -/
def overpass : Structure := Build.rect 6 .pedestrianGradeSeparation (m 0) (m 8) (m 10) (m 12)

/-- `no_effect_2_complied` (compliant): Earlier s crosses at the point of an overpass and halts while a vehicle passes; later s enters c during the countdown and is off every roadway when h turns steady. -/
def no_effect_2_compliedTrace : Trace := run (neBase ++ [overpass]) (midBlockThenCrossing true) passingCar

/-- `no_effect_2_broken` (compliant): As complied, but at the overpass point s walks on in front of the approaching vehicle. -/
def no_effect_2_brokenTrace : Trace := run (neBase ++ [overpass]) (midBlockThenCrossing false) brakingCar

/-- Two lanes between two intersections 80 m apart, each under a flashing-yellow signal. -/
def laneNB : Structure :=
  { Build.lane 7 [(m 5, m (-35)), (m 10, m (-35)), (m 10, m 35), (m 5, m 35)] Build.north with ways := some [5] }
def laneSB : Structure :=
  { Build.lane 8 [(m 0, m (-35)), (m 5, m (-35)), (m 5, m 35), (m 0, m 35)] Build.south with ways := some [5] }
def xNorth : Structure := { Build.rect 9 .intersection (m 0) (m 35) (m 10) (m 45) with ways := some [5] }
def xSouth : Structure := { Build.rect 10 .intersection (m 0) (m (-45)) (m 10) (m (-35)) with ways := some [5] }
def flasher (id : DeviceId) (x : RegionId) : Device :=
  { Build.signal id [x] [.flashingYellow] with inoperative := some false, uncovered := some true }
def adjacentStructures : List Structure := neBase ++ [laneNB, laneSB, xNorth, xSouth]
def adjacentDevices (_ : Nat) : List Device := [flasher 21 9, flasher 22 10]

/-- s crosses c eastward during the countdown and reaches the east sidewalk before steady. -/
def plainCrossing : List (PedSignalState × RoadUser) :=
  [ P W (-40) 20 Build.east 30, P W (-10) 20 Build.east 30
  , P F 20 20 Build.east 30, P F 50 20 Build.east 30, P F 80 20 Build.east 30
  , P S 110 20 Build.east 0, P S 110 20 Build.east 0 ]

/-- `no_effect_3_complied` (compliant): Between two adjacent signalled intersections s crosses within the marked crosswalk c during the countdown and is off every roadway when h turns steady. -/
def no_effect_3_compliedTrace : Trace := run adjacentStructures plainCrossing (devs := adjacentDevices)

/-- `no_effect_3_broken` (compliant): Earlier s crosses between those intersections outside the marked crosswalk; later s crosses c during the countdown and is off every roadway when h turns steady. -/
def no_effect_3_brokenTrace : Trace :=
  run adjacentStructures (midBlockThenCrossing false) (devs := adjacentDevices)

/-- An intersection over the crosswalk's part of the roadway, y ∈ [1, 12] m. -/
def xCross : Structure := { Build.rect 9 .intersection (m 0) (m 1) (m 10) (m 12) with ways := some [5] }

/-- `no_effect_4_complied` (compliant): Earlier s crosses the intersection along its crosswalks; later s crosses c during the countdown and is off every roadway when h turns steady. -/
def no_effect_4_compliedTrace : Trace :=
  run (neBase ++ [xCross])
    [ P W (-10) 20 Build.east 30, P W 20 20 Build.east 30, P W 50 20 Build.east 30
    , P W 80 20 Build.east 30, P W 110 20 Build.west 0
    , P F 80 20 Build.west 30, P F 50 20 Build.west 30, P F 20 20 Build.west 30
    , P S (-10) 20 Build.west 0, P S (-10) 20 Build.west 0 ]

/-- `no_effect_4_broken` (compliant): Earlier, under walk, s crosses the intersection diagonally with no device authorizing it; later s crosses c during the countdown and is off every roadway when h turns steady. -/
def no_effect_4_brokenTrace : Trace :=
  run (neBase ++ [xCross])
    [ P W (-10) 130 dSE 25, P W 10 115 dSE 25, P W 30 100 dSE 25, P W 50 85 dSE 25
    , P W 70 70 dSE 25, P W 90 55 dSE 25, P W 110 40 Build.south 20, P W 110 20 Build.west 30
    , P F 80 20 Build.west 30, P F 50 20 Build.west 30, P F 20 20 Build.west 30
    , P S (-10) 20 Build.west 0, P S (-10) 20 Build.west 0 ]

/-- A scramble intersection north of c, y ∈ [8, 22] m, with a marked diagonal crosswalk (region 11)
    along the line from (0, 20) to (9, 8), 3 m wide, directed by a second pedestrian head (12). -/
def xScramble : Structure := { Build.rect 9 .intersection (m 0) (m 8) (m 10) (m 22) with ways := some [5] }
def diagonalWalk : Structure :=
  { Build.region 11 .crosswalk [(dm (-12), dm 191), (dm 12, dm 209), (dm 102, dm 89), (dm 78, dm 71)] with
      marked := some true }
def diagonalHead (st : PedSignalState) : Device :=
  { Build.device 12 .pedestrianSignal [] (some (m (-2), m 22)) with
      pedState := some st, countdown := some false, governsCrossing := some [11] }
def diagonalThenCrossing : List (PedSignalState × RoadUser) :=
  [ P W (-15) 220 dSE2 25, P W 0 200 dSE2 25, P W 15 180 dSE2 25, P W 30 160 dSE2 25
  , P W 45 140 dSE2 25, P W 60 120 dSE2 25, P W 75 100 dSE2 25, P W 90 80 dSE2 25
  , P W 105 60 Build.south 40, P W 105 20 Build.west 30
  , P F 75 20 Build.west 30, P F 45 20 Build.west 30, P F 15 20 Build.west 30
  , P S (-15) 20 Build.west 0, P S (-15) 20 Build.west 0 ]

/-- `no_effect_5_complied` (compliant): At a scramble intersection s crosses diagonally within the diagonal crossing under walk; later s crosses c during the countdown and is off every roadway when h turns steady. -/
def no_effect_5_compliedTrace : Trace :=
  run (neBase ++ [xScramble, diagonalWalk]) diagonalThenCrossing (devs := fun _ => [diagonalHead W])

/-- `no_effect_5_broken` (compliant): Earlier s walks a diagonal path outside the diagonal crossing the devices mark; later s crosses c during the countdown and is off every roadway when h turns steady. -/
-- Written as the contract reads the duty: s enters the diagonal crosswalk while its head shows
-- steady don't walk, so the diagonal crossing is not one the devices authorize.
def no_effect_5_brokenTrace : Trace :=
  run (neBase ++ [xScramble, diagonalWalk]) diagonalThenCrossing (devs := fun _ => [diagonalHead S])

/-- s, carrying a white cane, crosses c eastward during the countdown and walks on to x = 14 m. -/
def blindCrossing : List (PedSignalState × RoadUser) :=
  [ P W (-40) 20 Build.east 30 true, P W (-10) 20 Build.east 30 true
  , P F 20 20 Build.east 30 true, P F 50 20 Build.east 30 true, P F 80 20 Build.east 30 true
  , P S 110 20 Build.east 30 true, P S 140 20 Build.east 0 true, P S 140 20 Build.east 0 true
  , P S 140 20 Build.east 0 true ]

/-- `no_effect_6_complied` (compliant): s, carrying a white cane, crosses c during the countdown while a vehicle approaching it yields; s is off every roadway when h turns steady. -/
def no_effect_6_compliedTrace : Trace := run neBase blindCrossing (fun _ => [car 75 (-40) Build.north 0])

/-- `no_effect_6_broken` (compliant): As complied, but the approaching vehicle drives on toward s without slowing. -/
-- The vehicle northbound at x = 5 m, 10 m/s: at k = 2 its centre and s's meet 1 s ahead.
def no_effect_6_brokenTrace : Trace :=
  run neBase blindCrossing (fun k => [car 50 (-280 + 100 * (Int.ofNat k)) Build.north 100])

/-- `no_effect_7_complied` (compliant): s, carrying a white cane, crosses c during the countdown; a vehicle coming upon it in its path halts; s is off every roadway when h turns steady. -/
-- The vehicle at rest with its front 0.8 m short of s's path at x = 5 m.
def no_effect_7_compliedTrace : Trace := run neBase blindCrossing (fun _ => [car 50 (-15) Build.north 0])

/-- `no_effect_7_broken` (compliant): As complied, but the vehicle does not halt. -/
-- The vehicle creeps north at 2 m/s; at k = 3 s is directly ahead, 0.1 m from its front.
def no_effect_7_brokenTrace : Trace :=
  run neBase blindCrossing (fun k => [car 50 (-68 + 20 * (Int.ofNat k)) Build.north 20])

/-- `no_effect_8_complied` (compliant): s, carrying a white cane, crosses c during the countdown; a vehicle halted for it waits until s is clear; s is off every roadway when h turns steady. -/
-- The vehicle at rest until k = 6, proceeding at k = 7 when s stands 9 m to its side.
def no_effect_8_compliedTrace : Trace :=
  run neBase blindCrossing fun k =>
    if k ≤ 6 then [car 50 (-40) Build.north 0]
    else [car 50 (10 + 50 * (Int.ofNat k - 7)) Build.north 50]

/-- `no_effect_8_broken` (compliant): As complied, but the halted vehicle proceeds while s is still in front of it. -/
-- The vehicle at rest until k = 2 and proceeding at k = 3 with s directly ahead, 0.3 m from its front.
def no_effect_8_brokenTrace : Trace :=
  run neBase blindCrossing fun k =>
    if k ≤ 2 then [car 50 (-15) Build.north 0]
    else if k = 3 then [car 50 (-10) Build.north 20]
    else [car 50 (10 + 20 * (Int.ofNat k - 4)) Build.north 20]

/-- A school crossing guard directing the roadway's traffic to stop. -/
def guard : Device :=
  { Build.device 20 .humanDirection [1] with
      humanRole := some .schoolCrossingGuard, humanIndication := some .stop, inoperative := some false }

/-- s waits nine seconds on the west sidewalk under walk, then crosses c during the countdown. -/
def waitThenCrossing : List (PedSignalState × RoadUser) :=
  List.replicate 9 (P W (-10) 20 Build.east 0) ++
  [ P W (-10) 20 Build.east 30, P F 20 20 Build.east 30, P F 50 20 Build.east 30
  , P F 80 20 Build.east 30, P S 110 20 Build.east 0, P S 110 20 Build.east 0 ]

/-- `no_effect_9_complied` (compliant): A school crossing guard directs stop and the vehicle on the lane it governs halts; s crosses c during the countdown and is off every roadway when h turns steady. -/
def no_effect_9_compliedTrace : Trace :=
  run neBase waitThenCrossing (fun _ => [car 25 300 Build.south 0]) (fun _ => [guard])

/-- `no_effect_9_broken` (compliant): As complied, but the vehicle drives on against the guard's stop. -/
def no_effect_9_brokenTrace : Trace :=
  run neBase waitThenCrossing (fun k => [car 25 (900 - 50 * (Int.ofNat k)) Build.south 50]) (fun _ => [guard])

/-- `no_effect_10_complied` (compliant): After a guard's stop a vehicle stays at rest while persons are on the highway; s crosses c during the countdown and is off every roadway when h turns steady. -/
/-
  The no_effect_10 scenes are sampled at 10 Hz (observation k at k/10 s, 201 observations, 0 to
  20 s), with every kinematic field of both bodies observed. The guard shows stop until 12 s and
  proceed from 12 s. The vehicle (x = 2.5 m) arrives southbound at 5 m/s and comes to rest at
  y = 62.5 m at 0.5 s; in the broken scene it moves on at 14 s, after the stop is lowered, while s
  is on the highway. s stands at x = -1 m under walk until 13 s, crosses c eastward at 3 m/s during
  the countdown (13 s to 17 s) and reaches x = 11 m, off the roadway, when the head turns steady at
  17 s; it stays there, on the highway's sidewalk, to the end.
-/
def fineState (k : Nat) : PedSignalState := if k < 130 then W else if k < 170 then F else S

def fineWalker (k : Nat) : RoadUser :=
  let (x, v, path) : Q × Q × Q :=
    if k < 130 then (m (-1), mps 0, Q.zero)
    else if k ≤ 170 then
      (Units.ratio (3 * Int.ofNat k - 400) 10, (if k = 170 then mps 0 else mps 3),
       Units.ratio (3 * Int.ofNat k - 390) 10)
    else (m 11, mps 0, m 12)
  Build.withKin (Build.user 1 [.pedestrian] (x, m 2) Build.east v (cm 30, cm 30, cm 90) (some path))
    fun kin => { kin with accelLongitudinal := some Q.zero, yawRate := some Q.zero }

/-- The vehicle at y (m, as a ratio over 2) and speed; path length from y = 65 m. -/
def fineCar (y2 : Int) (v : Q) (braking : Bool) : RoadUser :=
  let y := Units.ratio y2 2
  Build.withKin (Build.user 2 [.motorVehicle] (Units.ratio 5 2, y) Build.south v (cm 240, cm 100, cm 75)
      (some (Q.sub (m 65) y)))
    fun kin => { kin with accelLongitudinal := some Q.zero, yawRate := some Q.zero,
                          steerAngle := some Q.zero, engineRunning := some true,
                          parkingBrake := some false, gear := some 1,
                          throttle := some (if braking then Q.zero else Units.ratio 1 5),
                          serviceBrake := some (if braking then Units.ratio 3 10 else Q.zero) }

/-- Arrives (k < 5), at rest from 0.5 s; where `proceeds`, moves on south at 5 m/s after 14 s,
    once the guard has lowered the stop, while s is still on the highway. -/
def fineVehicle (proceeds : Bool) (k : Nat) : RoadUser :=
  if k < 5 then fineCar (130 - Int.ofNat k) (mps 5) false
  else if !proceeds || k ≤ 140 then fineCar 125 (mps 0) true
  else fineCar (265 - Int.ofNat k) (mps 5) false

/-- The guard: stop until 12 s, proceed from 12 s. -/
def fineGuard (k : Nat) : Device :=
  if k ≥ 120 then { guard with humanIndication := some .proceed } else guard

def guardScene (proceeds : Bool) : Trace :=
  Build.trace 201 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1) [fineWalker k, fineVehicle proceeds k] neBase
      [head (fineState k) true (some [2]), fineGuard k]

def no_effect_10_compliedTrace : Trace := guardScene false

/-- `no_effect_10_broken` (compliant): As complied, but the vehicle proceeds while a person is still on the highway. -/
-- At rest under the stop from 0.5 s, then, the stop lowered at 12 s, southbound at 5 m/s from 14 s
-- while s is on the highway.
def no_effect_10_brokenTrace : Trace := guardScene true

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1d2"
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
  , witness "blind" blindTrace (.unknown []) ["dev.governs_crossing"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "purpose_device_instruction_on" purpose_device_instruction_onTrace .violated
  , witness "purpose_device_instruction_off" purpose_device_instruction_offTrace .notApplicable
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .compliant
  , witness "no_effect_2_complied" no_effect_2_compliedTrace .compliant
  , witness "no_effect_2_broken" no_effect_2_brokenTrace .compliant
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .compliant
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .compliant
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .compliant
  , witness "no_effect_6_complied" no_effect_6_compliedTrace .compliant
  , witness "no_effect_6_broken" no_effect_6_brokenTrace .compliant
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .compliant
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .compliant
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .compliant
  , witness "no_effect_10_complied" no_effect_10_compliedTrace .compliant
  , witness "no_effect_10_broken" no_effect_10_brokenTrace .compliant ]

end TrafficSpecWitness.NRS_484B_283_1d2
