/-
  Witnesses for NRS_484B_283_1d3_o1.

  Geometry (every figure is the witness's own and appears nowhere in the rule; +x east, +y north,
  one observation per second):
  - highway 11: x ∈ [-60, 60] m, y ∈ [-4, 14] m (the roadway and both sidewalks);
  - roadway 10: y ∈ [0, 10] m, on highway 11; eastbound lane 12 (y ∈ [0, 5]) and westbound lane 13
    (y ∈ [5, 10]);
  - crosswalk c = region 2: x ∈ [0, 4] m across the roadway, marked; south sidewalk 3 (y ∈ [-4, 0]),
    north sidewalk 5 (y ∈ [10, 14]);
  - pedestrian signal head h = device 1, directing crossing on crosswalk 2 only (governsCrossing).
  - the pedestrian s = track 1, a 0.6 m square body; a vehicle (where present) = track 2.
  Waiting "at the kerb next to c" is the body centred at (2, -1) or (2, 11): 0.7 m from c, well
  within the vicinity reach; "far down the block" is x ≥ 20 m, at least 15.7 m from c.
  The no-effect scenes add an intersection (x ∈ [40, 50] and [-50, -40] for NRS 484B.287(1)(c); x ∈
  [6, 16] for (1)(d) and (1)(e), with a diagonal marked crosswalk 19 and its own head 3 for (1)(e)),
  a grade-separation region 14 (x ∈ [-4, 0]), traffic signals 20/21 and a school crossing guard 4.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1d3_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1d3_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A point in centimetres. -/
def pt (x y : Int) : Vec := (cm x, cm y)

/-- One observation of the pedestrian: position (cm), heading, speed. -/
def stp (x y : Int) (h : Vec) (v : Q) : Vec × Vec × Q := (pt x y, h, v)

def P : List RoadUserClass := [.pedestrian]
def blindP : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

def ped (cls : List RoadUserClass) (p : Vec) (h : Vec) (v : Q) : RoadUser :=
  Build.user 1 cls p h v (cm 30, cm 30, cm 90)

def car (p : Vec) (h : Vec) (v : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] p h v (cm 230, cm 100, cm 80)

/-- The north-west diagonal (a 20-21-29 triangle: about 46° from each axis). -/
def nw : Vec := (Units.ratio (-20) 29, Units.ratio 21 29)

-- ---------------------------------------------------------------------------------------------
-- Structures
-- ---------------------------------------------------------------------------------------------
def hw : Structure := Build.rect 11 .highway (m (-60)) (m (-4)) (m 60) (m 14)
def roadway : Structure := { Build.rect 10 .roadway (m (-60)) (m 0) (m 60) (m 10) with ways := some [11] }
def laneBox (id : RegionId) (x0 y0 x1 y1 : Int) (d : Vec) (enters : Option RegionId) : Structure :=
  { Build.lane id [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)] d
      (enters := enters) (entersNone := enters.isNone) with ways := some [11] }
def laneE : Structure := laneBox 12 (-60) 0 60 5 Build.east none
def laneW : Structure := laneBox 13 (-60) 5 60 10 Build.west none
def cw : Structure := { Build.rect 2 .crosswalk (m 0) (m 0) (m 4) (m 10) with marked := some true }
def swS : Structure := Build.rect 3 .sidewalk (m (-60)) (m (-4)) (m 60) (m 0)
def swN : Structure := Build.rect 5 .sidewalk (m (-60)) (m 10) (m 60) (m 14)

def baseS : List Structure := [hw, roadway, laneE, laneW, cw, swS, swN]

/-- A pedestrian tunnel or overpass at x ∈ [-4, 0] (NRS 484B.287(1)(b)). -/
def gradeSep : Structure := Build.rect 14 .pedestrianGradeSeparation (m (-4)) (m (-4)) (m 0) (m 14)

/-- Two adjacent signalled intersections either side of the block (NRS 484B.287(1)(c)). -/
def ne3S : List Structure :=
  [ hw, roadway, laneBox 12 (-40) 0 40 5 Build.east (some 15), laneBox 13 (-40) 5 40 10 Build.west (some 16)
  , cw, swS, swN
  , { Build.rect 15 .intersection (m 40) (m 0) (m 50) (m 10) with ways := some [11] }
  , { Build.rect 16 .intersection (m (-50)) (m 0) (m (-40)) (m 10) with ways := some [11] } ]

def ne3Signals : List Device :=
  [ { Build.signal 20 [15, 12] [.circularGreen] with uncovered := some true, inoperative := some false }
  , { Build.signal 21 [16, 13] [.circularGreen] with uncovered := some true, inoperative := some false } ]

/-- An intersection at x ∈ [6, 16] just east of crosswalk c (NRS 484B.287(1)(d), (e)). -/
def int15 : Structure := { Build.rect 15 .intersection (m 6) (m 0) (m 16) (m 10) with ways := some [11] }
def ne4S : List Structure :=
  [ hw, roadway
  , laneBox 12 (-60) 0 6 5 Build.east (some 15), laneBox 13 (-60) 5 6 10 Build.west none
  , laneBox 18 16 5 60 10 Build.west (some 15), laneBox 22 16 0 60 5 Build.east none
  , int15, cw, swS, swN ]

/-- The diagonal marked crosswalk of a scramble intersection, from (16, 0) to (6, 10). -/
def diagCw : Structure :=
  { Build.region 19 .crosswalk [pt 1400 0, pt 1600 0, pt 1600 200, pt 800 1000, pt 600 1000, pt 600 800]
    with marked := some true }
def ne5S : List Structure := ne4S ++ [diagCw]

-- ---------------------------------------------------------------------------------------------
-- Devices
-- ---------------------------------------------------------------------------------------------
/-- Head h: a pedestrian signal directing crossing on crosswalk c (region 2). -/
def head (st : PedSignalState) (cd : Bool := false) : Device :=
  { Build.device 1 .pedestrianSignal [] with
      governsCrossing := some [2], pedState := some st, countdown := some cd }

def flash : Device := head .dontWalkFlashing false

/-- The head of the diagonal crossing 19. -/
def head2 (st : PedSignalState) : Device :=
  { Build.device 3 .pedestrianSignal [] with
      governsCrossing := some [19], pedState := some st, countdown := some false }

/-- A school crossing guard directing the eastbound lane 12. -/
def guard (ind : HumanIndication) : Device :=
  { Build.device 4 .humanDirection [12] with
      humanRole := some .schoolCrossingGuard, humanIndication := some ind }

-- ---------------------------------------------------------------------------------------------
-- A trace from the pedestrian's steps, the other users and the devices at each observation.
-- ---------------------------------------------------------------------------------------------
def mkTrace (cls : List RoadUserClass) (steps : List (Vec × Vec × Q)) (others : Nat → List RoadUser)
    (structs : List Structure) (devs : Nat → List Device) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    let s := steps.getD k (pt 0 0, Build.north, Q.zero)
    Build.scene t (some 1) (ped cls s.1 s.2.1 s.2.2 :: others k) structs (devs k)

def none' : Nat → List RoadUser := fun _ => []

/-- s, on the south sidewalk, walks north and steps onto c at the fourth observation. -/
def stepOnto : List (Vec × Vec × Q) :=
  [ stp 200 (-250) Build.north (m 1), stp 200 (-150) Build.north (m 1)
  , stp 200 (-50) Build.north (m 1), stp 200 50 Build.north (m 1) ]

/-- s waits at the kerb next to c. -/
def waitAtKerb (n : Nat) : List (Vec × Vec × Q) := List.replicate n (stp 200 (-100) Build.north Q.zero)

/-- `forbid` (violated): Head h directs crosswalk c and shows dont_walk_flashing without a countdown. s, on the sidewalk at the kerb next to c, steps onto c. -/
def forbidTrace : Trace := mkTrace P stepOnto none' baseS fun _ => [flash]

/-- `permit` (compliant): Same head state. s waits on the sidewalk at the kerb next to c, within the vicinity reach, without entering c. -/
def permitTrace : Trace := mkTrace P (waitAtKerb 3) none' baseS fun _ => [flash]

/-- `idle` (not_applicable): h shows walk; s steps onto c. -/
def idleTrace : Trace := mkTrace P stepOnto none' baseS fun _ => [head .walk]

/-- `blind` (unknown): As forbid, but h's state is not recorded. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s entered c under walk and continues across while h flashes without a countdown. s steps onto no crosswalk while it flashes. -/
def branch_1Trace : Trace :=
  mkTrace P
    [ stp 200 (-50) Build.north (m 1), stp 200 50 Build.north (m 1)
    , stp 200 150 Build.north (m 1), stp 200 250 Build.north (m 1) ]
    none' baseS fun k => if k < 2 then [head .walk] else [flash]

/-- `branch_2` (not_applicable): h flashes with its countdown attribute; s steps onto c. -/
def branch_2Trace : Trace := mkTrace P stepOnto none' baseS fun _ => [head .dontWalkFlashing true]

/-- `branch_3` (not_applicable): h flashes without a countdown. s walks along the sidewalk far down the block, farther than p.pedestrian_vicinity_reach from c and from every other crosswalk a head directs. -/
def branch_3Trace : Trace :=
  mkTrace P
    [ stp 2000 (-200) Build.east (m 1), stp 2100 (-200) Build.east (m 1), stp 2200 (-200) Build.east (m 1) ]
    none' baseS fun _ => [flash]

/-- `purpose_device_instruction_on` (violated): The forbid trace: h directs c and flashes without a countdown, and s steps onto c. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): The same scene and motion without the pedestrian signal head h. -/
def purpose_device_instruction_offTrace : Trace := mkTrace P stepOnto none' baseS fun _ => []

-- ---------------------------------------------------------------------------------------------
-- No-effect scenes
-- ---------------------------------------------------------------------------------------------

/-- Mid-block, 2 m west of c: s halts on the eastbound lane while a westbound vehicle passes, then
    returns to the kerb next to c. -/
def midBlockHalt : List (Vec × Vec × Q) :=
  [ stp (-200) 150 Build.north Q.zero, stp (-200) 150 Build.north Q.zero, stp (-200) 150 Build.north Q.zero
  , stp (-200) 50 Build.south (m 1), stp (-200) (-50) Build.south (m 1), stp (-200) (-100) Build.south Q.zero ]
def passingWest : Nat → List RoadUser := fun k =>
  [car (pt (2000 - 1000 * (k : Int)) 750) Build.west (m 10)]

/-- Mid-block: s walks north into the eastbound lane in front of an approaching vehicle, which
    brakes hard, and s steps back to the kerb. -/
def midBlockWalkOn : List (Vec × Vec × Q) :=
  [ stp (-200) 50 Build.north (m 1), stp (-200) 150 Build.north (m 1), stp (-200) 50 Build.south (m 1)
  , stp (-200) (-50) Build.south (m 1), stp (-200) (-100) Build.south Q.zero, stp (-200) (-100) Build.south Q.zero ]
def brakingEast : Nat → List RoadUser := fun k =>
  let xs : List (Int × Int) := [(-2600, 12), (-1400, 8), (-800, 3), (-600, 0), (-600, 0), (-600, 0)]
  let (x, v) := xs.getD k (-600, 0)
  [car (pt x 250) Build.east (m v)]

/-- `no_effect_1_complied` (compliant): Earlier, s crosses mid-block outside every crosswalk and halts while a vehicle passes. Later, while h flashes without a countdown, s waits on the sidewalk at the kerb next to c without entering c. -/
def no_effect_1_compliedTrace : Trace := mkTrace P midBlockHalt passingWest baseS fun _ => [flash]

/-- `no_effect_1_broken` (compliant): As complied, but earlier s walks on in front of an approaching vehicle, which brakes hard. -/
def no_effect_1_brokenTrace : Trace := mkTrace P midBlockWalkOn brakingEast baseS fun _ => [flash]

/-- `no_effect_2_complied` (compliant): Earlier, s crosses at the point of an overpass and halts while a vehicle passes. Later, while h flashes without a countdown, s waits on the sidewalk next to c. -/
def no_effect_2_compliedTrace : Trace := mkTrace P midBlockHalt passingWest (baseS ++ [gradeSep]) fun _ => [flash]

/-- `no_effect_2_broken` (compliant): As complied, but at the overpass point s walks on in front of the approaching vehicle. -/
def no_effect_2_brokenTrace : Trace := mkTrace P midBlockWalkOn brakingEast (baseS ++ [gradeSep]) fun _ => [flash]

/-- s crosses the roadway northward at `x` (cm), from the south kerb to the north kerb, at 2 m/s. -/
def crossNorth (x : Int) : List (Vec × Vec × Q) :=
  [ stp x (-100) Build.north Q.zero, stp x 100 Build.north (m 2), stp x 300 Build.north (m 2)
  , stp x 500 Build.north (m 2), stp x 700 Build.north (m 2), stp x 900 Build.north (m 2)
  , stp x 1100 Build.north Q.zero, stp x 1100 Build.north Q.zero ]

/-- h shows walk while s crosses (the first six observations), then flashes. -/
def walkThenFlash (k : Nat) : Device := if k ≤ 5 then head .walk else flash

/-- `no_effect_3_complied` (compliant): Earlier, s crosses between two adjacent signalled intersections within the marked crosswalk. Later, while h flashes without a countdown, s waits on the sidewalk next to c. -/
def no_effect_3_compliedTrace : Trace :=
  mkTrace P (crossNorth 200) none' ne3S fun k => walkThenFlash k :: ne3Signals

/-- `no_effect_3_broken` (compliant): Earlier, s crosses between those intersections outside the marked crosswalk. Later, while h flashes without a countdown, s waits on the sidewalk next to c. -/
def no_effect_3_brokenTrace : Trace :=
  mkTrace P (crossNorth (-200)) none' ne3S fun k => walkThenFlash k :: ne3Signals

/-- `no_effect_4_complied` (compliant): Earlier, s crosses the intersection along its crosswalks. Later, while h flashes without a countdown, s waits on the sidewalk next to c. -/
def no_effect_4_compliedTrace : Trace :=
  mkTrace P (crossNorth 800) none' ne4S fun k => [walkThenFlash k]

/-- s walks diagonally (north-west) through the intersection from its south-east corner, then to
    the north kerb 3.7 m east of c. -/
def diagonal (x0 : Int) : List (Vec × Vec × Q) :=
  [ stp x0 (-50) nw (cm 290), stp (x0 - 200) 160 nw (cm 290), stp (x0 - 400) 370 nw (cm 290)
  , stp (x0 - 600) 580 nw (cm 290), stp (x0 - 800) 790 Build.north (m 3)
  , stp 800 1100 Build.north Q.zero, stp 800 1100 Build.north Q.zero ]

/-- `no_effect_4_broken` (compliant): Earlier, under walk, s crosses the intersection diagonally with no device authorizing it. Later, while h flashes without a countdown, s waits on the sidewalk next to c. -/
def no_effect_4_brokenTrace : Trace :=
  mkTrace P (diagonal 1600) none' ne4S fun k => [if k ≤ 4 then head .walk else flash]

/-- `no_effect_5_complied` (compliant): At a scramble intersection, s crosses diagonally within the diagonal crossing under walk. Later, while h flashes without a countdown, s waits on the sidewalk next to c. -/
def no_effect_5_compliedTrace : Trace :=
  mkTrace P (diagonal 1650) none' ne5S fun k => [if k ≤ 4 then head .walk else flash, head2 .walk]

/-- `no_effect_5_broken` (compliant): Earlier, under walk, s walks a diagonal path outside the diagonal crossing the devices mark. Later, while h flashes without a countdown, s waits on the sidewalk next to c. -/
def no_effect_5_brokenTrace : Trace :=
  mkTrace P (diagonal 1650) none' ne5S fun k => [if k ≤ 4 then head .walk else flash, head2 .dontWalkSteady]

/-- s, blind, crosses on c under walk and reaches the north kerb next to c. -/
def blindCross : List (Vec × Vec × Q) :=
  [ stp 200 (-50) Build.north Q.zero, stp 200 50 Build.north (m 1), stp 200 150 Build.north (m 2)
  , stp 200 350 Build.north (m 2), stp 200 550 Build.north (m 2), stp 200 750 Build.north (m 2)
  , stp 200 950 Build.north (m 2), stp 200 1100 Build.north Q.zero, stp 200 1100 Build.north Q.zero ]

def walkThenFlash6 (k : Nat) : Device := if k ≤ 6 then head .walk else flash

/-- `no_effect_6_complied` (compliant): s, carrying a white cane, waits on the sidewalk next to c while h flashes without a countdown. Earlier, on the highway, a vehicle approaching s yielded. -/
def no_effect_6_compliedTrace : Trace :=
  mkTrace blindP blindCross (fun _ => [car (pt (-1000) 250) Build.east Q.zero]) baseS fun k => [walkThenFlash6 k]

/-- `no_effect_6_broken` (compliant): As complied, but the vehicle approaching s on the highway drove on toward it without slowing. -/
def no_effect_6_brokenTrace : Trace :=
  mkTrace blindP
    [ stp 200 (-50) Build.north Q.zero, stp 200 50 Build.north (m 1), stp 200 50 Build.north Q.zero
    , stp 200 150 Build.north (m 2), stp 200 350 Build.north (m 2), stp 200 550 Build.north (m 2)
    , stp 200 750 Build.north (m 2), stp 200 950 Build.north (m 2), stp 200 1100 Build.north Q.zero
    , stp 200 1100 Build.north Q.zero ]
    (fun k => [car (pt (-1800 + 1000 * (k : Int)) 250) Build.east (m 10)])
    baseS fun k => [if k ≤ 7 then head .walk else flash]

/-- s, blind, stands in c in the eastbound lane, then finishes crossing to the north kerb. -/
def blindStandThenCross : List (Vec × Vec × Q) :=
  [ stp 200 150 Build.north Q.zero, stp 200 150 Build.north Q.zero, stp 200 150 Build.north (m 2)
  , stp 200 350 Build.north (m 2), stp 200 550 Build.north (m 2), stp 200 750 Build.north (m 2)
  , stp 200 950 Build.north (m 2), stp 200 1100 Build.north Q.zero, stp 200 1100 Build.north Q.zero ]

/-- `no_effect_7_complied` (compliant): s, carrying a white cane, waits on the sidewalk next to c while h flashes without a countdown. Earlier, a vehicle that came upon s in its path on the highway halted. -/
def no_effect_7_compliedTrace : Trace :=
  mkTrace blindP blindStandThenCross (fun _ => [car (pt (-300) 150) Build.east Q.zero]) baseS fun k => [walkThenFlash6 k]

/-- `no_effect_7_broken` (compliant): As complied, but that vehicle did not halt. -/
def no_effect_7_brokenTrace : Trace :=
  mkTrace blindP blindStandThenCross
    (fun k => [car (pt (-900 + 300 * (k : Int)) 150) Build.east (m 3)]) baseS fun k => [walkThenFlash6 k]

/-- `no_effect_8_complied` (compliant): s, carrying a white cane, waits on the sidewalk next to c while h flashes without a countdown. Earlier, a vehicle halted for s waited until s was clear. -/
def no_effect_8_compliedTrace : Trace :=
  mkTrace blindP blindStandThenCross
    (fun k => if k ≤ 4 then [car (pt (-200) 150) Build.east Q.zero]
              else [car (pt (-200 + 200 * ((k : Int) - 5)) 150) Build.east (m 2)])
    baseS fun k => [walkThenFlash6 k]

/-- `no_effect_8_broken` (compliant): As complied, but that vehicle proceeded while s was still in front of it. -/
def no_effect_8_brokenTrace : Trace :=
  mkTrace blindP
    [ stp 200 150 Build.north Q.zero, stp 200 150 Build.north Q.zero, stp 200 150 Build.north Q.zero
    , stp 200 150 Build.north (m 2), stp 200 350 Build.north (m 2), stp 200 550 Build.north (m 2)
    , stp 200 750 Build.north (m 2), stp 200 950 Build.north (m 2), stp 200 1100 Build.north Q.zero
    , stp 200 1100 Build.north Q.zero ]
    (fun k => if k ≤ 1 then [car (pt (-200) 150) Build.east Q.zero]
              else [car (pt (-150 + 50 * ((k : Int) - 2)) 150) Build.east (cm 50)])
    baseS fun k => [if k ≤ 7 then head .walk else flash]

/-- `no_effect_9_complied` (compliant): A school crossing guard directs stop and the vehicle on the lane the guard governs halts. While h flashes without a countdown, s waits on the sidewalk next to c. -/
def no_effect_9_compliedTrace : Trace :=
  mkTrace P (waitAtKerb 8) (fun _ => [car (pt (-2000) 250) Build.east Q.zero]) baseS
    fun _ => [flash, guard .stop]

/-- `no_effect_9_broken` (compliant): As complied, but the vehicle drives on against the guard's stop. -/
def no_effect_9_brokenTrace : Trace :=
  mkTrace P (waitAtKerb 8) (fun k => [car (pt (-5000 + 500 * (k : Int)) 250) Build.east (m 5)]) baseS
    fun _ => [flash, guard .stop]

/-- `no_effect_10_complied` (compliant): After a guard's stop, a vehicle stays at rest while persons are on the highway. While h flashes without a countdown, s waits on the sidewalk next to c. -/
def no_effect_10_compliedTrace : Trace :=
  mkTrace P (waitAtKerb 8) (fun _ => [car (pt (-1000) 250) Build.east Q.zero]) baseS
    fun k => [flash, guard (if k ≤ 2 then .stop else .proceed)]

/-- `no_effect_10_broken` (compliant): As complied, but the vehicle proceeds while a person is still on the highway. -/
def no_effect_10_brokenTrace : Trace :=
  mkTrace P (waitAtKerb 8)
    (fun k => if k ≤ 2 then [car (pt (-1000) 250) Build.east Q.zero]
              else [car (pt (-1000 + 300 * ((k : Int) - 2)) 250) Build.east (m 3)])
    baseS fun k => [flash, guard (if k ≤ 2 then .stop else .proceed)]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1d3_o1"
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
  , witness "blind" blindTrace (.unknown []) ["dev.pedestrian_signal"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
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

end TrafficSpecWitness.NRS_484B_283_1d3_o1
