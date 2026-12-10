/-
  Witnesses for NRS_484B_283_1d4_o2.

  Geometry (the witness's own figures; none appears in the rule): an east–west roadway 10 spans
  y ∈ [0, 14] m, x ∈ [-30, 30] m, with sidewalks 11 (south, y ∈ [-4, 0]) and 12 (north,
  y ∈ [14, 18]). A marked crosswalk 13 spans x ∈ [-2, 2] across the whole roadway. Pedestrian signal
  head 20 directs crossing on crosswalk 13 (its recorded `governsCrossing`). Branch_2 adds a safety
  zone 14 in the median, x ∈ [-2, 2], y ∈ [6, 8].

  The pedestrian (track 1, class pedestrian, half-extent 0.3 × 0.3 m) starts on the south sidewalk
  at (0, -2) and walks north at 1 m/s; observations every 0.5 s, so each moving step advances
  0.5 m and a halted step leaves it at speed zero in place. Its footprint first overlaps the
  crosswalk at k = 4 (y = 0): that observation is its entry. The head shows the entry state up to
  k = 9 and steady don't walk from k = 10 (t = 5 s, y = 3 m, mid-roadway) unless stated.

  Against the reading (pause time 2 s, halt tolerance 0.1 m/s): a halt of 4 s (9 observations at
  speed zero) breaks the pause time by a clear margin; a halt of 1 s (3 observations) keeps it.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1d4_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1d4_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def roadway : Structure :=
  { Build.rect 10 .roadway (m (-60)) (m 0) (m 60) (m 14) with ways := some [15] }
def swSouth : Structure := Build.rect 11 .sidewalk (m (-60)) (m (-4)) (m 60) (m 0)
def swNorth : Structure := Build.rect 12 .sidewalk (m (-60)) (m 14) (m 60) (m 18)
def crosswalk : Structure :=
  { Build.rect 13 .crosswalk (m (-2)) (m 0) (m 2) (m 14) with marked := some true }
def safetyZone : Structure := Build.rect 14 .safetyZone (m (-2)) (m 6) (m 2) (m 8)
def highway : Structure := Build.rect 15 .highway (m (-60)) (m (-4)) (m 60) (m 18)

def baseStructures : List Structure := [roadway, swSouth, swNorth, crosswalk, highway]

/-- An intersection whose west edge holds crosswalk 13 (no_effect 4 and 5). -/
def junction : Structure := Build.rect 16 .intersection (m (-2)) (m 0) (m 16) (m 14)
/-- An eastbound lane over the whole roadway, on highway 15 (no_effect 3). -/
def laneEast : Structure :=
  { Build.lane 17 [(m (-60), m 0), (m 60, m 0), (m 60, m 14), (m (-60), m 14)] Build.east with
      ways := some [15] }
/-- Two signalled intersections on highway 15, east and west of the crosswalk (no_effect 3). -/
def junctionEast : Structure :=
  { Build.rect 18 .intersection (m 30) (m 0) (m 44) (m 14) with ways := some [15] }
def junctionWest : Structure :=
  { Build.rect 19 .intersection (m (-44)) (m 0) (m (-30)) (m 14) with ways := some [15] }
/-- A pedestrian overpass spanning the highway at x = -20 (no_effect 2). -/
def overpass : Structure := Build.rect 24 .pedestrianGradeSeparation (m (-23)) (m (-4)) (m (-17)) (m 18)

/-- Flashing-yellow traffic signals operating at the two intersections (no_effect 3). -/
def flasherEast : Device := Build.signal 21 [18] [.flashingYellow]
def flasherWest : Device := Build.signal 22 [19] [.flashingYellow]
/-- A school crossing guard directing stop to the roadway (no_effect 9 and 10). -/
def guard : Device :=
  { Build.device 23 .humanDirection [10] with
      humanRole := some .schoolCrossingGuard, humanIndication := some .stop }

/-- A car (track 2), heading east at speed `v`. -/
def car (x y v : Q) : RoadUser := Build.user 2 [.motorVehicle] (x, y) Build.east v (cm 250, m 1, cm 75)

/-- Pedestrian signal head 20, directing crossing on crosswalk 13, showing `st` (countdown `cd`). -/
def head (st : PedSignalState) (cd : Bool) : Device :=
  { Build.device 20 .pedestrianSignal [] with
      governsCrossing := some [13], pedState := some st, countdown := some cd }

/-- The pedestrian at (0, y), heading north at speed `v`. -/
def ped (y v : Q) : RoadUser := Build.user 1 [.pedestrian] (m 0, y) Build.north v (cm 30, cm 30, cm 90)

/-- Observation spacing, 0.5 s. -/
def dt : Q := Units.milliseconds 500

/-- The pedestrian's y in cm at observation `k`: 0.5 m per moving step before `k`, from -2 m. -/
def posCm (moving : Nat → Bool) (k : Nat) : Int :=
  -200 + 50 * Int.ofNat ((List.range k).filter moving).length

/-- A crossing of crosswalk 13: `n` observations, the pedestrian moving where `moving k`, the
    head showing `state k` (present where `withHead`). -/
def crossing (n : Nat) (moving : Nat → Bool) (state : Nat → PedSignalState × Bool)
    (structs : List Structure := baseStructures) (withHead : Bool := true) : Trace :=
  Build.trace n 0 dt fun k t =>
    let sc := state k
    Build.scene t (some 1)
      [ped (cm (posCm moving k)) (if moving k then Units.metresPerSecond 1 else Q.zero)]
      structs
      (if withHead then [head sc.1 sc.2] else [])

/-- One observation of a no_effect witness: the pedestrian's position, heading and speed, the
    head's state, and the other road users and devices beside the head. -/
structure Obs where
  pos : Vec
  heading : Vec := Build.north
  speed : Q := Units.metresPerSecond 1
  state : PedSignalState × Bool := (.dontWalkSteady, false)
  others : List RoadUser := []
  extra : List Device := []

/-- The pedestrian of an observation; `blind` adds the white-cane class. -/
def pedOf (blind : Bool) (o : Obs) : RoadUser :=
  Build.user 1 (if blind then [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal] else [.pedestrian])
    o.pos o.heading o.speed (cm 30, cm 30, cm 90)

/-- A trace of observations every 0.5 s over the map `structs`, head 20 in every scene. -/
def obsTrace (structs : List Structure) (obs : List Obs) (blind : Bool := false) : Trace :=
  Build.trace obs.length 0 dt fun k t =>
    match obs[k]? with
    | some o => Build.scene t (some 1) (pedOf blind o :: o.others) structs (head o.state.1 o.state.2 :: o.extra)
    | none => Build.scene t (some 1) [] structs []

/-- The permit crossing of crosswalk 13 as observations (walk to k = 9, steady from k = 10, the
    pedestrian walking from (0, -2) to (0, 16)), with `others k` and `extra k` beside it. -/
def crossObs (others : Nat → List RoadUser := fun _ => []) (extra : Nat → List Device := fun _ => []) :
    List Obs :=
  (List.range 37).map fun k =>
    { pos := (m 0, cm (-200 + 50 * Int.ofNat k))
      state := if k < 10 then (.walk, false) else (.dontWalkSteady, false)
      others := others k
      extra := extra k }

/-- Walk up to k = 9, steady don't walk from k = 10. -/
def walkThenSteady (k : Nat) : PedSignalState × Bool :=
  if k < 10 then (.walk, false) else (.dontWalkSteady, false)

/-- Flashing don't walk with its countdown up to k = 9, steady from k = 10. -/
def countdownThenSteady (k : Nat) : PedSignalState × Bool :=
  if k < 10 then (.dontWalkFlashing, true) else (.dontWalkSteady, false)

/-- Flashing don't walk without a countdown up to k = 9, steady from k = 10. -/
def flashingNoCountdownThenSteady (k : Nat) : PedSignalState × Bool :=
  if k < 10 then (.dontWalkFlashing, false) else (.dontWalkSteady, false)

/-- Steady don't walk throughout. -/
def steadyThroughout (_k : Nat) : PedSignalState × Bool := (.dontWalkSteady, false)

/-- Moves up to k = 13 (y = 5 m at k = 14), then stands still. -/
def stopMidRoadway (k : Nat) : Bool := decide (k < 14)

/-- Moves throughout. -/
def keepWalking (_k : Nat) : Bool := true

/-- `forbid` (violated): Head h directs crosswalk c; s steps onto c under walk; h turns steady while s is mid-roadway; s then stands still on the roadway, outside any safety zone, for 4 s. -/
def forbidTrace : Trace := crossing 23 stopMidRoadway walkThenSteady

/-- `permit` (compliant): As forbid, but after h turns steady s keeps walking without stopping and reaches the far sidewalk. -/
def permitTrace : Trace := crossing 37 keepWalking walkThenSteady

/-- `idle` (not_applicable): s steps onto c while h already shows steady don't walk and stands still on the roadway for 4 s. -/
def idleTrace : Trace := crossing 23 stopMidRoadway steadyThroughout

/-- `blind` (unknown): As forbid, but s's speed is not recorded. -/
def blindTrace : Trace := Build.masked (Build.manifest ["kin.speed"]) forbidTrace

/-- `branch_1` (violated): s steps onto c while h flashes with its countdown; h turns steady while s is mid-roadway; s then stands still on the roadway, outside any safety zone, for 4 s. -/
def branch_1Trace : Trace := crossing 23 stopMidRoadway countdownThenSteady

/-- `branch_2` (compliant): s steps onto c under walk; h turns steady while s is mid-roadway; s walks into a safety zone in the median and stands there for 10 s. -/
def branch_2Trace : Trace :=
  crossing 39 (fun k => decide (k < 18)) walkThenSteady (baseStructures ++ [safetyZone])

/-- `branch_3` (compliant): s steps onto c under walk; after h turns steady s halts on the roadway for 1 s to let a turning vehicle by, then walks on to the far sidewalk. -/
def branch_3Trace : Trace :=
  crossing 39 (fun k => decide (k < 14 ∨ k > 16)) walkThenSteady

/-- `branch_4` (not_applicable): s steps onto c while h flashes without a countdown; h turns
    steady while s is mid-roadway; s stands still on the roadway for 4 s. The entry was lawful
    under neither subparagraph. -/
def branch_4Trace : Trace := crossing 23 stopMidRoadway flashingNoCountdownThenSteady

/-- `branch_5` (compliant): s steps onto c under walk and stands in it for 4 s while h still shows
    walk, then walks on; h turns steady at k = 22 while s is moving mid-roadway; s reaches the far
    sidewalk. A halt under walk is no part of the duty. -/
def branch_5Trace : Trace :=
  crossing 45 (fun k => decide (k < 6 ∨ k > 14))
    (fun k => if k < 22 then (.walk, false) else (.dontWalkSteady, false))

/-- `purpose_device_instruction_on` (violated): The forbid trace: h directs c, s entered under walk and stands still on the roadway for 4 s after h turns steady. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): The same scene and motion without the pedestrian signal head h. -/
def purpose_device_instruction_offTrace : Trace :=
  crossing 23 stopMidRoadway walkThenSteady (withHead := false)

/-- s waits on the roadway at (-20, 1), outside every crosswalk, while the car passes east at
    10 m/s along y = 5 (k < 8), then walks north as the car draws away (k = 8 … 11). -/
def midBlockYield : List Obs :=
  (List.range 12).map fun k =>
    { pos := (m (-20), cm (if k < 8 then 100 else 100 + 50 * (Int.ofNat k - 8)))
      speed := if k < 8 then Q.zero else Units.metresPerSecond 1
      others := [car (cm (-4500 + 500 * Int.ofNat k)) (m 5) (Units.metresPerSecond 10)] }

/-- s walks north from (-20, 1), outside every crosswalk, as the car at (-25, 1.5), 10 m/s east, is
    0.5 s from meeting it (k = 0); the car brakes hard and stops short (k = 1 … 3). -/
def midBlockConflict : List Obs :=
  (List.range 4).map fun k =>
    { pos := (m (-20), cm (100 + 50 * Int.ofNat k))
      others :=
        [ if k = 0 then car (m (-25)) (cm 150) (Units.metresPerSecond 10)
          else if k = 1 then car (cm (-2350)) (cm 150) (Units.metresPerSecond 2)
          else car (cm (-2320)) (cm 150) Q.zero ] }

/-- `no_effect_1_complied` (compliant): Earlier s crosses mid-block outside every crosswalk and halts while a vehicle passes; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_1_compliedTrace : Trace := obsTrace baseStructures (midBlockYield ++ crossObs)

/-- `no_effect_1_broken` (compliant): As complied, but earlier s walks on in front of an approaching vehicle, which brakes hard. -/
def no_effect_1_brokenTrace : Trace := obsTrace baseStructures (midBlockConflict ++ crossObs)

/-- `no_effect_2_complied` (compliant): Earlier s crosses at the point of an overpass and halts while a vehicle passes; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_2_compliedTrace : Trace :=
  obsTrace (baseStructures ++ [overpass]) (midBlockYield ++ crossObs)

/-- `no_effect_2_broken` (compliant): As complied, but at the overpass point s walks on in front of the approaching vehicle. -/
def no_effect_2_brokenTrace : Trace :=
  obsTrace (baseStructures ++ [overpass]) (midBlockConflict ++ crossObs)

/-- The corridor between two signalled intersections, with its eastbound lane (no_effect 3). -/
def corridorStructures : List Structure := baseStructures ++ [laneEast, junctionEast, junctionWest]
def flashers : List Device := [flasherEast, flasherWest]

/-- s crosses north at x = -10, between the intersections and outside the crosswalk (k = 0 … 3). -/
def midBlockCrossing : List Obs :=
  (List.range 4).map fun k => { pos := (m (-10), cm (100 + 50 * Int.ofNat k)), extra := flashers }

/-- `no_effect_3_complied` (compliant): Between two adjacent signalled intersections s steps onto the marked crosswalk c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_3_compliedTrace : Trace :=
  obsTrace corridorStructures (crossObs (extra := fun _ => flashers))

/-- `no_effect_3_broken` (compliant): Earlier s crosses between those intersections outside the marked crosswalk; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_3_brokenTrace : Trace :=
  obsTrace corridorStructures (midBlockCrossing ++ crossObs (extra := fun _ => flashers))

/-- The intersection whose west edge holds crosswalk 13 (no_effect 4 and 5). -/
def junctionStructures : List Structure := baseStructures ++ [junction]

/-- A diagonal heading, north-north-east (3/5, 4/5). -/
def diagonalHeading : Vec := (Units.ratio 3 5, Units.ratio 4 5)

/-- s walks diagonally through the intersection, away from every crosswalk, under walk (k = 0 … 3). -/
def diagonalInJunction : List Obs :=
  (List.range 4).map fun k =>
    { pos := (cm (600 + 30 * Int.ofNat k), cm (200 + 40 * Int.ofNat k))
      heading := diagonalHeading
      state := (.walk, false) }

/-- s walks diagonally from the south sidewalk onto crosswalk 13 within the intersection while the
    head directing it shows steady don't walk; its footprint first overlaps it at k = 3. -/
def diagonalIntoCrosswalk : List Obs :=
  (List.range 5).map fun k =>
    { pos := (cm (-100 + 30 * Int.ofNat k), cm (-150 + 40 * Int.ofNat k))
      heading := diagonalHeading }

/-- `no_effect_4_complied` (compliant): Earlier s crosses the intersection along its crosswalks; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_4_compliedTrace : Trace := obsTrace junctionStructures crossObs

/-- `no_effect_4_broken` (compliant): Earlier, under walk, s crosses the intersection diagonally with no device authorizing it; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_4_brokenTrace : Trace := obsTrace junctionStructures (diagonalInJunction ++ crossObs)

/-- `no_effect_5_complied` (compliant): At a scramble intersection s crosses diagonally within the diagonal crossing under walk; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_5_compliedTrace : Trace := obsTrace junctionStructures crossObs

/-- `no_effect_5_broken` (compliant): Earlier s walks a diagonal path outside the diagonal crossing the devices mark; later s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_5_brokenTrace : Trace := obsTrace junctionStructures (diagonalIntoCrosswalk ++ crossObs)

/-- A car standing on the roadway west of the crosswalk, its front 0.5 m short of s's path. -/
def standingCar (_k : Nat) : List RoadUser := [car (cm (-330)) (m 1) Q.zero]

/-- The blind crossing with the car standing for s throughout (no_effect 6, 7 and 8 complied). -/
def blindCrossingYielded : Trace := obsTrace baseStructures (crossObs (others := standingCar)) (blind := true)

/-- `no_effect_6_complied` (compliant): s, carrying a white cane, steps onto c under walk; a vehicle approaching it yields; when h turns steady mid-roadway s walks on to the far sidewalk. -/
def no_effect_6_compliedTrace : Trace := blindCrossingYielded

/-- `no_effect_6_broken` (compliant): As complied, but the approaching vehicle drives on toward s without slowing. The car runs east at 10 m/s along y = 2 on a course meeting s's at (0, 2); it is out of the record after k = 7. -/
def no_effect_6_brokenTrace : Trace :=
  obsTrace baseStructures
    (crossObs (others := fun k =>
      if k ≤ 7 then [car (cm (-4000 + 500 * Int.ofNat k)) (m 2) (Units.metresPerSecond 10)] else []))
    (blind := true)

/-- `no_effect_7_complied` (compliant): s, carrying a white cane, steps onto c under walk; a vehicle coming upon it in its path halts; when h turns steady mid-roadway s walks on to the far sidewalk. -/
def no_effect_7_compliedTrace : Trace := blindCrossingYielded

/-- The car creeping east at 0.4 m/s, its front 0.5 m short of s when s is at (0, 1) (k = 6). -/
def creepingCar (k : Nat) : List RoadUser :=
  [car (cm (-330 + 20 * (Int.ofNat k - 6))) (m 1) (Units.ratio 2 5)]

/-- `no_effect_7_broken` (compliant): As complied, but the vehicle does not halt. -/
def no_effect_7_brokenTrace : Trace :=
  obsTrace baseStructures (crossObs (others := creepingCar)) (blind := true)

/-- `no_effect_8_complied` (compliant): s, carrying a white cane, steps onto c under walk; a vehicle halted for it waits until s is clear; when h turns steady mid-roadway s walks on to the far sidewalk. -/
def no_effect_8_compliedTrace : Trace := blindCrossingYielded

/-- `no_effect_8_broken` (compliant): As complied, but the halted vehicle proceeds while s is still in front of it: at rest to k = 5, creeping on from k = 6. -/
def no_effect_8_brokenTrace : Trace :=
  obsTrace baseStructures
    (crossObs (others := fun k => if k < 6 then standingCar k else creepingCar k)) (blind := true)

def guardDevices (_k : Nat) : List Device := [guard]

/-- The car standing at (-10, 3) on the roadway the guard directs. -/
def carStoppedForGuard (_k : Nat) : List RoadUser := [car (m (-10)) (m 3) Q.zero]

/-- `no_effect_9_complied` (compliant): A school crossing guard directs stop and the vehicle on the lane it governs halts; s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_9_compliedTrace : Trace :=
  obsTrace baseStructures (crossObs (others := carStoppedForGuard) (extra := guardDevices))

/-- `no_effect_9_broken` (compliant): As complied, but the vehicle drives on against the guard's stop (east at 2 m/s from x = -40). -/
def no_effect_9_brokenTrace : Trace :=
  obsTrace baseStructures
    (crossObs (others := fun k => [car (cm (-4000 + 100 * Int.ofNat k)) (m 3) (Units.metresPerSecond 2)])
      (extra := guardDevices))

/-- `no_effect_10_complied` (compliant): After a guard's stop a vehicle stays at rest while persons are on the highway; s steps onto c under walk and, when h turns steady mid-roadway, walks on to the far sidewalk. -/
def no_effect_10_compliedTrace : Trace :=
  obsTrace baseStructures (crossObs (others := carStoppedForGuard) (extra := guardDevices))

/-- `no_effect_10_broken` (compliant): As complied, but the vehicle proceeds while a person is still on the highway: at rest to k = 9, east at 2 m/s from k = 10. -/
def no_effect_10_brokenTrace : Trace :=
  obsTrace baseStructures
    (crossObs
      (others := fun k =>
        if k < 10 then carStoppedForGuard k
        else [car (cm (-1000 + 100 * (Int.ofNat k - 10))) (m 3) (Units.metresPerSecond 2)])
      (extra := guardDevices))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1d4_o2"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .compliant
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

end TrafficSpecWitness.NRS_484B_283_1d4_o2
