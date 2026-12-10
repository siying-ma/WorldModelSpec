/-
  Witnesses for NRS_484B_283_1d2.

  Geometry (the witness's own figures): an east-west highway (region 5, x ∈ [-60, 60],
  y ∈ [-4, 14]) whose roadway (region 1) spans y ∈ [0, 10]; sidewalks south (region 3,
  y ∈ [-4, 0]) and north (region 4, y ∈ [10, 14]); a marked crosswalk c (region 2, x ∈ [-2, 2],
  y ∈ [0, 10]) across the roadway. A pedestrian signal head h (device 20) directs crossing on c.
  The pedestrian s (track 1, half-extent 0.3 m) crosses along x = 0. Observations every second;
  h's phase is given per observation.

  The main four: s walks north from the south sidewalk while h flashes with its countdown
  (k < 5) and h turns steady at k = 5; slowly (1.5 m/s, still on the roadway at y = 5.5) or
  quickly (3 m/s, on the north sidewalk at y = 13).

  The no_effect witnesses: an earlier part (under walk unless stated) followed by the common
  countdown crossing — s at (0, 12) on the north sidewalk when h begins to flash, walking south at
  3 m/s, at (0, 0) at the last flashing observation and at (0, -3) on the south sidewalk when h
  turns steady. Vehicles are track 2 (half-extent 2.2 × 0.9 m). Intersection scenes (no_effect_3
  to 5) and the guard scenes (no_effect_9, 10) are described where built.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1d2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1d2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highwayId : RegionId := 5
def roadwayId : RegionId := 1
def crosswalkId : RegionId := 2

def highway : Structure := Build.rect highwayId .highway (m (-60)) (m (-4)) (m 60) (m 14)
def crosswalk : Structure :=
  { Build.rect crosswalkId .crosswalk (m (-2)) (m 0) (m 2) (m 10) with
      marked := some true, ways := some [highwayId] }
def sidewalks : List Structure :=
  [ { Build.rect 3 .sidewalk (m (-60)) (m (-4)) (m 60) (m 0) with ways := some [highwayId] }
  , { Build.rect 4 .sidewalk (m (-60)) (m 10) (m 60) (m 14) with ways := some [highwayId] } ]

def structures : List Structure :=
  [ highway
  , { Build.rect roadwayId .roadway (m (-60)) (m 0) (m 60) (m 10) with ways := some [highwayId] }
  , crosswalk ] ++ sidewalks

/-- The pedestrian signal head h, directing crossing on c. -/
def head (st : PedSignalState) (countdown : Bool) : Device :=
  { Build.device 20 .pedestrianSignal [] (some (m 3, m (-3))) with
      governsCrossing := some [crosswalkId], pedState := some st, countdown := some countdown }

/-- The head whose directed crosswalks are not recorded. -/
def headUnrecorded (st : PedSignalState) (countdown : Bool) : Device :=
  { head st countdown with governsCrossing := none }

/-- The pedestrian s at (0, y) heading north at `sp`. -/
def ped (y sp : Q) : RoadUser :=
  Build.user 1 [.pedestrian] (m 0, y) Build.north sp (cm 30, cm 30, cm 90)

/-- Phase of h: dont_walk_flashing (with countdown) for k < 5, dont_walk_steady from k = 5. -/
def countdownPhase (k : Nat) : PedSignalState :=
  if k < 5 then .dontWalkFlashing else .dontWalkSteady

/-- Slow crossing: y = -2 + 1.5 k, still on the roadway (y = 5.5) at k = 5. -/
def slowY (k : Nat) : Q := cm (-200 + 150 * (Int.ofNat k))

/-- Quick crossing: y = -2 + 3 k up to 13 (north sidewalk, reached at k = 5), then at rest. -/
def quickY (k : Nat) : Q := if k < 5 then cm (-200 + 300 * (Int.ofNat k)) else m 13
def quickSpeed (k : Nat) : Q := if k < 5 then Units.metresPerSecond 3 else Q.zero

def slowTraceWith (dev : Nat → List Device) : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (slowY k) (cm 150) ]
      structures
      (dev k)

def quickTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (quickY k) (quickSpeed k) ]
      structures
      [ head (countdownPhase k) true ]

/-- `forbid` (violated): Head h directs crosswalk c; while h shows dont_walk_flashing with the countdown, s steps onto c and walks across; h turns dont_walk_steady while s's footprint still overlaps c and the roadway. -/
def forbidTrace : Trace :=
  slowTraceWith fun k => [ head (countdownPhase k) true ]

/-- `permit` (compliant): As forbid, but s reaches the far sidewalk, overlapping no roadway, before h turns steady. -/
def permitTrace : Trace := quickTrace

/-- `idle` (not_applicable): s crosses c entirely under walk and is on the sidewalk before h begins to flash; s never overlaps c during the countdown. -/
def idlePhase (k : Nat) : PedSignalState :=
  if k < 3 then .walk else if k < 5 then .dontWalkFlashing else .dontWalkSteady
def idleY (k : Nat) : Q := if k < 3 then cm (-200 + 500 * (Int.ofNat k)) else m 13
def idleTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (idleY k) (if k < 3 then Units.metresPerSecond 5 else Q.zero) ]
      structures
      [ head (idlePhase k) true ]

/-- `blind` (unknown): As forbid, but which crosswalks h directs is not recorded. -/
def blindTrace : Trace :=
  slowTraceWith fun k => [ headUnrecorded (countdownPhase k) true ]

/-- `branch_1` (not_applicable): h flashes without a countdown attribute; s is on c when h turns steady. -/
def branch_1Trace : Trace :=
  slowTraceWith fun k => [ head (countdownPhase k) false ]

/-- `purpose_device_instruction_on` (violated): The forbid trace: h directs c, s enters during the flashing countdown and is still on the roadway when h turns steady. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): The same scene and motion without the pedestrian signal head h. -/
def purpose_device_instruction_offTrace : Trace :=
  slowTraceWith fun _ => []

-- ---------------------------------------------------------------------------------------------
-- The no_effect episodes: an earlier part, then the common countdown crossing.
-- ---------------------------------------------------------------------------------------------

/-- One observation of s: x, y (cm), heading, speed (cm/s). -/
abbrev Step := Int × Int × Vec × Int

def dSE : Vec := (Q.mk' 20 29, Q.mk' (-21) 29)
def dNW : Vec := (Q.mk' (-20) 29, Q.mk' 21 29)
def dSW : Vec := (Q.mk' (-20) 29, Q.mk' (-21) 29)

def pedClassesPlain : List RoadUserClass := [.pedestrian]
def pedClassesBlind : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

def pedAt (cls : List RoadUserClass) (st : Step) : RoadUser :=
  let (x, y, hd, sp) := st
  Build.user 1 cls (cm x, cm y) hd (cm sp) (cm 30, cm 30, cm 90)

/-- The vehicle (track 2) at (x, y) cm heading `hd` at `sp` cm/s. -/
def car (x y : Int) (hd : Vec) (sp : Int) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm x, cm y) hd (cm sp) (cm 220, cm 90, cm 75)

/-- The countdown crossing: south from (0, 12) at 3 m/s; h flashes over the first five
    observations and is steady from the sixth, s then at (0, -3) on the south sidewalk. -/
def crossing : List Step :=
  [ (0, 1200, Build.south, 300), (0, 900, Build.south, 300), (0, 600, Build.south, 300)
  , (0, 300, Build.south, 300), (0, 0, Build.south, 300), (0, -300, Build.south, 0)
  , (0, -300, Build.south, 0) ]

def phaseAfter (pre : Nat) (prePhase : Nat → PedSignalState) (k : Nat) : PedSignalState :=
  if k < pre then prePhase k else if k < pre + 5 then .dontWalkFlashing else .dontWalkSteady

def episode (cls : List RoadUserClass) (pre : List Step) (sts : List Structure)
    (prePhase : Nat → PedSignalState := fun _ => .walk)
    (others : Nat → List RoadUser := fun _ => [])
    (extraDevs : Nat → List Device := fun _ => []) : Trace :=
  let path := pre ++ crossing
  Build.trace path.length 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (pedAt cls (path.getD k (0, -300, Build.south, 0)) :: others k)
      sts
      (head (phaseAfter pre.length prePhase k) true :: extraDevs k)

/-- s waits at rest on the north sidewalk at (0, 12) for `n` observations. -/
def waitNorth (n : Nat) : List Step := List.replicate n (0, 1200, Build.south, 0)

/-- Mid-block crossing at x = -6 (outside c), halting at y = 1 for four observations, then on to
    the north sidewalk and east to c. -/
def midBlockHalting : List Step :=
  [ (-600, -200, Build.north, 150), (-600, -50, Build.north, 150)
  , (-600, 100, Build.north, 0), (-600, 100, Build.north, 0), (-600, 100, Build.north, 0)
  , (-600, 100, Build.north, 0)
  , (-600, 250, Build.north, 150), (-600, 400, Build.north, 150), (-600, 550, Build.north, 150)
  , (-600, 700, Build.north, 150), (-600, 850, Build.north, 150), (-600, 1000, Build.north, 150)
  , (-600, 1150, Build.north, 150), (-300, 1200, Build.east, 300) ]

/-- Mid-block crossing at x = -6 without halting. -/
def midBlockWalking : List Step :=
  [ (-600, -200, Build.north, 150), (-600, -50, Build.north, 150), (-600, 100, Build.north, 150)
  , (-600, 250, Build.north, 150), (-600, 400, Build.north, 150), (-600, 550, Build.north, 150)
  , (-600, 700, Build.north, 150), (-600, 850, Build.north, 150), (-600, 1000, Build.north, 150)
  , (-600, 1150, Build.north, 150), (-300, 1200, Build.east, 300) ]

/-- A vehicle eastbound at 15 m/s on y = 7, passing x = -6 between k = 5 and k = 6 while s halts,
    receding from s once s walks on. -/
def passingCar (k : Nat) : List RoadUser :=
  [ car (-5500 + 1500 * (Int.ofNat k - 2)) 700 Build.east 1500 ]

/-- A vehicle eastbound at 10 m/s on y = 2.5, on a collision course with s at k = 2 (s at
    (-6, 1) walking north), then braking to rest at (-11, 2.5) from k = 3. -/
def brakingCar (k : Nat) : List RoadUser :=
  if k < 3 then [ car (-1600 + 1000 * (Int.ofNat k - 2)) 250 Build.east 1000 ]
  else [ car (-1100) 250 Build.east 0 ]

/-- The grade separation (an overpass) over the roadway at x ∈ [-8, -4]. -/
def overpass : Structure := Build.rect 10 .pedestrianGradeSeparation (m (-8)) (m 0) (m (-4)) (m 10)

/-- `no_effect_1_complied` (compliant): Earlier s crosses mid-block outside every crosswalk and halts while a vehicle passes; later s enters c during h's flashing countdown and is off every roadway when h turns steady. -/
def no_effect_1_compliedTrace : Trace :=
  episode pedClassesPlain midBlockHalting structures (others := passingCar)

/-- `no_effect_1_broken` (compliant): As complied, but earlier s walks on in front of an approaching vehicle, which brakes hard. -/
def no_effect_1_brokenTrace : Trace :=
  episode pedClassesPlain midBlockWalking structures (others := brakingCar)

/-- `no_effect_2_complied` (compliant): Earlier s crosses at the point of an overpass and halts while a vehicle passes; later s enters c during the countdown and is off every roadway when h turns steady. -/
def no_effect_2_compliedTrace : Trace :=
  episode pedClassesPlain midBlockHalting (structures ++ [overpass]) (others := passingCar)

/-- `no_effect_2_broken` (compliant): As complied, but at the overpass point s walks on in front of the approaching vehicle. -/
def no_effect_2_brokenTrace : Trace :=
  episode pedClassesPlain midBlockWalking (structures ++ [overpass]) (others := brakingCar)

/-- Two signalled intersections on the highway, x1 (region 11, x ∈ [40, 60]) and x2 (region 12,
    x ∈ [-60, -40]), each governed by a traffic signal flashing yellow; between them the roadway
    (x ∈ [-40, 40]) with an eastbound lane (13, y ∈ [0, 5]) entering x1 and a westbound lane (14,
    y ∈ [5, 10]) entering x2; c lies between them. -/
def structures3 : List Structure :=
  [ highway
  , { Build.rect roadwayId .roadway (m (-40)) (m 0) (m 40) (m 10) with ways := some [highwayId] }
  , { Build.rect 11 .intersection (m 40) (m 0) (m 60) (m 10) with ways := some [highwayId] }
  , { Build.rect 12 .intersection (m (-60)) (m 0) (m (-40)) (m 10) with ways := some [highwayId] }
  , { Build.lane 13 [(m (-40), m 0), (m 40, m 0), (m 40, m 5), (m (-40), m 5)] Build.east
        (enters := some 11) with ways := some [highwayId] }
  , { Build.lane 14 [(m (-40), m 5), (m 40, m 5), (m 40, m 10), (m (-40), m 10)] Build.west
        (enters := some 12) with ways := some [highwayId] }
  , crosswalk ] ++ sidewalks

def flashingYellowAt (id : DeviceId) (x : RegionId) : Device :=
  { Build.signal id [x] [.flashingYellow] with uncovered := some true, inoperative := some false }

def signals3 (_k : Nat) : List Device := [ flashingYellowAt 31 11, flashingYellowAt 32 12 ]

/-- `no_effect_3_complied` (compliant): Between two adjacent signalled intersections s crosses within the marked crosswalk c during the countdown and is off every roadway when h turns steady. -/
def no_effect_3_compliedTrace : Trace :=
  episode pedClassesPlain (waitNorth 2) structures3 (extraDevs := signals3)

/-- `no_effect_3_broken` (compliant): Earlier s crosses between those intersections outside the marked crosswalk; later s crosses c during the countdown and is off every roadway when h turns steady. -/
def no_effect_3_brokenTrace : Trace :=
  episode pedClassesPlain midBlockWalking structures3 (extraDevs := signals3)

/-- An intersection (region 6, x ∈ [-10, 10], y ∈ [0, 10]) on the highway with c inside it; an
    eastbound lane (7) from the west and a westbound lane (8) from the east enter it. -/
def structures4 : List Structure :=
  [ highway
  , { Build.rect roadwayId .roadway (m (-60)) (m 0) (m 60) (m 10) with ways := some [highwayId] }
  , { Build.rect 6 .intersection (m (-10)) (m 0) (m 10) (m 10) with ways := some [highwayId] }
  , { Build.lane 7 [(m (-60), m 0), (m (-10), m 0), (m (-10), m 5), (m (-60), m 5)] Build.east
        (enters := some 6) with ways := some [highwayId] }
  , { Build.lane 8 [(m 10, m 5), (m 60, m 5), (m 60, m 10), (m 10, m 10)] Build.west
        (enters := some 6) with ways := some [highwayId] }
  , crosswalk ] ++ sidewalks

/-- The diagonal crossing w (region 9, marked, x ∈ [4, 9]) inside the intersection. -/
def diagonalCrossing : Structure :=
  { Build.rect 9 .crosswalk (m 4) (m 0) (m 9) (m 10) with marked := some true, ways := some [highwayId] }

def structures5 : List Structure := structures4 ++ [diagonalCrossing]

/-- The pedestrian head g (device 21) directing crossing on w, showing walk. -/
def headW (_k : Nat) : List Device :=
  [ { Build.device 21 .pedestrianSignal [] (some (m 9, m 11)) with
        governsCrossing := some [9], pedState := some .walk, countdown := some false } ]

/-- `no_effect_4_complied` (compliant): Earlier s crosses the intersection along its crosswalks; later s crosses c during the countdown and is off every roadway when h turns steady. -/
def no_effect_4_compliedTrace : Trace :=
  episode pedClassesPlain
    [ (0, -300, Build.north, 300), (0, 0, Build.north, 300), (0, 300, Build.north, 300)
    , (0, 600, Build.north, 300), (0, 900, Build.north, 300), (0, 1200, Build.south, 0) ]
    structures4

/-- `no_effect_4_broken` (compliant): Earlier, under walk, s crosses the intersection diagonally with no device authorizing it; later s crosses c during the countdown and is off every roadway when h turns steady. -/
def no_effect_4_brokenTrace : Trace :=
  episode pedClassesPlain
    [ (400, 1100, dSE, 145), (500, 995, dSE, 145), (600, 890, dSE, 145)
    , (500, 995, dNW, 145), (400, 1100, dNW, 145), (200, 1200, Build.west, 200) ]
    structures4

/-- `no_effect_5_complied` (compliant): At a scramble intersection s crosses diagonally within the diagonal crossing under walk; later s crosses c during the countdown and is off every roadway when h turns steady. -/
def no_effect_5_compliedTrace : Trace :=
  episode pedClassesPlain
    [ (300, 1100, dSE, 145), (400, 995, dSE, 145), (500, 890, dSE, 145), (600, 785, dSE, 145)
    , (500, 890, dNW, 145), (400, 995, dNW, 145), (300, 1100, dNW, 145)
    , (150, 1200, Build.west, 150) ]
    structures5 (extraDevs := headW)

/-- `no_effect_5_broken` (compliant): Earlier s walks a diagonal path outside the diagonal crossing the devices mark; later s crosses c during the countdown and is off every roadway when h turns steady.
    Here the diagonal path enters c while h shows dont_walk_steady (k < 3), before the walk phase. -/
def no_effect_5_brokenTrace : Trace :=
  episode pedClassesPlain
    [ (400, 1100, dSW, 145), (300, 995, dSW, 145), (200, 890, dSW, 145)
    , (200, 1040, Build.north, 150), (150, 1200, Build.north, 150), (0, 1200, Build.south, 0) ]
    structures5 (prePhase := fun k => if k < 3 then .dontWalkSteady else .walk) (extraDevs := headW)

/-- A vehicle at rest at (-6, 2.5), facing east, short of c. -/
def waitingCar (_k : Nat) : List RoadUser := [ car (-600) 250 Build.east 0 ]

/-- `no_effect_6_complied` (compliant): s, carrying a white cane, crosses c during the countdown while a vehicle approaching it yields; s is off every roadway when h turns steady. -/
def no_effect_6_compliedTrace : Trace :=
  episode pedClassesBlind (waitNorth 2) structures (others := waitingCar)

/-- `no_effect_6_broken` (compliant): As complied, but the approaching vehicle drives on toward s without slowing.
    Eastbound at 9 m/s on y = 7: at k = 3 (s at (0, 9)) the centres meet 2/3 s ahead. -/
def no_effect_6_brokenTrace : Trace :=
  episode pedClassesBlind (waitNorth 2) structures
    (others := fun k => [ car (-600 + 900 * (Int.ofNat k - 3)) 700 Build.east 900 ])

/-- `no_effect_7_complied` (compliant): s, carrying a white cane, crosses c during the countdown; a vehicle coming upon it in its path halts; s is off every roadway when h turns steady. -/
def no_effect_7_compliedTrace : Trace :=
  episode pedClassesBlind (waitNorth 2) structures (others := waitingCar)

/-- `no_effect_7_broken` (compliant): As complied, but the vehicle does not halt.
    Eastbound at 5 m/s on y = 6: at k = 4 s at (0, 6) lies 0.6 m ahead of its front. -/
def no_effect_7_brokenTrace : Trace :=
  episode pedClassesBlind (waitNorth 2) structures
    (others := fun k => [ car (-310 + 500 * (Int.ofNat k - 4)) 600 Build.east 500 ])

/-- `no_effect_8_complied` (compliant): s, carrying a white cane, crosses c during the countdown; a vehicle halted for it waits until s is clear; s is off every roadway when h turns steady. -/
def no_effect_8_compliedTrace : Trace :=
  episode pedClassesBlind (waitNorth 2) structures (others := waitingCar)

/-- `no_effect_8_broken` (compliant): As complied, but the halted vehicle proceeds while s is still in front of it.
    At rest at (-2.8, 6) to k = 3; at k = 4, s at (0, 6) 0.2 m ahead of its front, it moves off. -/
def no_effect_8_brokenTrace : Trace :=
  episode pedClassesBlind (waitNorth 2) structures
    (others := fun k =>
      if k < 4 then [ car (-280) 600 Build.east 0 ]
      else [ car (-270 + 100 * (Int.ofNat k - 4)) 600 Build.east 100 ])

/-- A school crossing guard (device 22) directing the roadway. -/
def guard (ind : HumanIndication) : Device :=
  { Build.device 22 .humanDirection [roadwayId] (some (m (-3), m 11)) with
      humanRole := some .schoolCrossingGuard, humanIndication := some ind }

/-- `no_effect_9_complied` (compliant): A school crossing guard directs stop and the vehicle on the lane it governs halts; s crosses c during the countdown and is off every roadway when h turns steady. -/
def no_effect_9_compliedTrace : Trace :=
  episode pedClassesPlain (waitNorth 6) structures
    (others := fun _ => [ car (-2000) 250 Build.east 0 ])
    (extraDevs := fun _ => [ guard .stop ])

/-- `no_effect_9_broken` (compliant): As complied, but the vehicle drives on against the guard's stop. -/
def no_effect_9_brokenTrace : Trace :=
  episode pedClassesPlain (waitNorth 6) structures
    (others := fun k => [ car (-5800 + 400 * Int.ofNat k) 750 Build.east 400 ])
    (extraDevs := fun _ => [ guard .stop ])

/-- `no_effect_10_complied` (compliant): A school crossing guard's direction governs the roadway on which c lies, that roadway lying on the highway; a vehicle whose footprint lies within that governed roadway's own extent (on the roadway itself, not merely on the highway beyond the roadway's end) at every observation comes to rest there while the guard directs stop, and stays at rest on that governed roadway to the end, the guard's direction (stop, then proceed) governing it throughout, while s stands and walks on the highway; s crosses c during the countdown and is off every roadway when h turns steady. -/
def no_effect_10_compliedTrace : Trace :=
  episode pedClassesPlain (waitNorth 6) structures
    (others := fun _ => [ car (-2000) 750 Build.east 0 ])
    (extraDevs := fun k => [ guard (if k < 3 then .stop else .proceed) ])

/-- `no_effect_10_broken` (compliant): As complied, but after halting under the guard's stop the vehicle, its footprint still within the guard-governed roadway at every observation since the halt, moves on while s's footprint overlaps the highway (on c or on the highway's sidewalk); s is off every roadway when h turns steady. -/
def no_effect_10_brokenTrace : Trace :=
  episode pedClassesPlain (waitNorth 6) structures
    (others := fun k =>
      if k < 3 then [ car (-5000) 750 Build.east 0 ]
      else [ car (-5000 + 300 * (Int.ofNat k - 2)) 750 Build.east 300 ])
    (extraDevs := fun k => [ guard (if k < 3 then .stop else .proceed) ])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1d2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := match τ.head?, τ.getLast? with
      | some a, some b => some (a.t, b.t)
      | _, _ => none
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
