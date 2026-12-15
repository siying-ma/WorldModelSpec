/-
  Witnesses for NRS_484B_283_1d3_o2.

  Geometry (metres, +x east, +y north), every figure the witness's own:
  - highway 100: x ∈ [-60, 60], y ∈ [-6, 18] (sidewalks included);
  - roadway 101: x ∈ [-60, 60], y ∈ [0, 12], on highway 100;
  - crosswalk c 102: x ∈ [-2, 2], y ∈ [0, 12], marked, on highway 100;
  - sidewalks 103 (y ∈ [-6, 0]) and 104 (y ∈ [12, 18]);
  - safety zone 105 (branch_1 only): x ∈ [-3, 3], y ∈ [5, 7], within the roadway;
  - pedestrian signal head h 200 at (3, 13), directing crossing on c only (`governsCrossing`).
  The pedestrian s (track 1) is 0.6 m × 0.6 m, crossing c northward along x = 0.

  Main timeline (7 observations, 1 s apart): h shows walk at k = 0, 1, dont_walk_flashing at
  k = 2..4 (countdown absent unless stated), dont_walk_steady at k = 5, 6. The rule is judged at
  k = 5. s steps onto c at k = 1 (under walk) from the south sidewalk.

  no_effect timeline (14 observations): an earlier part k = 0..6 shows the other rule's situation;
  s stands on the south sidewalk at (0, -2) at k = 7, steps onto c under walk at k = 8, h flashes
  without countdown at k = 9..11 and turns steady at k = 12, when s is on the north sidewalk.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1d3_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1d3_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hwy : Structure := Build.rect 100 .highway (m (-60)) (m (-6)) (m 60) (m 18)
def road : Structure := { Build.rect 101 .roadway (m (-60)) (m 0) (m 60) (m 12) with ways := some [100] }
def cw : Structure :=
  { Build.rect 102 .crosswalk (m (-2)) (m 0) (m 2) (m 12) with marked := some true, ways := some [100] }
def walkS : Structure := Build.rect 103 .sidewalk (m (-60)) (m (-6)) (m 60) (m 0)
def walkN : Structure := Build.rect 104 .sidewalk (m (-60)) (m 12) (m 60) (m 18)
def zone : Structure := { Build.rect 105 .safetyZone (m (-3)) (m 5) (m 3) (m 7) with ways := some [100] }

def base : List Structure := [hwy, road, cw, walkS, walkN]

/-- The pedestrian signal head h, directing crossing on the crosswalks `rec` records. -/
def head (st : PedSignalState) (cd : Bool) (rec : Option (List RegionId) := some [102]) : Device :=
  { Build.device 200 .pedestrianSignal [] (some (m 3, m 13)) with
    governsCrossing := rec, pedState := some st, countdown := some cd }

def ped (cls : List RoadUserClass) (x y : Q) (hd : Vec) (v : Q) : RoadUser :=
  Build.user 1 cls (x, y) hd v (cm 30, cm 30, cm 90)

def car (x y : Q) (hd : Vec) (v : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, y) hd v (cm 250, cm 100, cm 80)

-- ---------------------------------------------------------------------------------------------
-- Main timeline
-- ---------------------------------------------------------------------------------------------

def mainPhase (k : Nat) : PedSignalState :=
  if k ≤ 1 then .walk else if k ≤ 4 then .dontWalkFlashing else .dontWalkSteady

def mainTimer (timer : Bool) (k : Nat) : Bool := if 2 ≤ k ∧ k ≤ 4 then timer else false

/-- s walks north along x = 0 through the positions `ys`; h on the main timeline. -/
def crossTrace (ys : List Int) (timer : Bool := false) (rec : Option (List RegionId) := some [102])
    (withHead : Bool := true) (extra : List Structure := []) : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    let y := ys.getD k 0
    let v := ys.getD (k + 1) y - y
    Build.scene t (some 1)
      [ped [.pedestrian] (m 0) (m y) Build.north (m v)]
      (base ++ extra)
      (if withHead then [head (mainPhase k) (mainTimer timer k) rec] else [])

def forbidYs : List Int := [-2, 1, 3, 5, 7, 9, 11]

/-- `forbid` (violated): Head h directs crosswalk c; s steps onto c under walk; h flashes without a countdown; s, walking slowly, still overlaps c and the roadway, in no safety zone, when h turns steady. -/
def forbidTrace : Trace := crossTrace forbidYs

/-- `permit` (compliant): As forbid, but s reaches the far sidewalk, overlapping no roadway, before h turns steady. -/
def permitTrace : Trace := crossTrace [-2, 1, 4, 7, 10, 14, 14]

/-- `idle` (not_applicable): s steps onto c while h already flashes without a countdown (not under walk) and is still on c when h turns steady. -/
def idleTrace : Trace := crossTrace [-2, -2, 1, 4, 7, 10, 10]

/-- `blind` (unknown): As forbid, but which crosswalks h directs is not recorded. -/
def blindTrace : Trace := crossTrace forbidYs (rec := none)

/-- `branch_1` (compliant): s steps onto c under walk and, when h turns steady, stands within a safety zone in the median that c crosses. -/
def branch_1Trace : Trace := crossTrace [-2, 1, 3, 5, 6, 6, 6] (extra := [zone])

/-- `branch_2` (not_applicable): s steps onto c under walk; h then flashes with its countdown attribute; s is still on c when h turns steady. -/
def branch_2Trace : Trace := crossTrace forbidYs (timer := true)

/-- `purpose_device_instruction_on` (violated): The forbid trace: h directs c and s, who entered under walk, is still on the roadway when h turns steady after flashing without a countdown. -/
def purpose_device_instruction_onTrace : Trace := crossTrace forbidYs

/-- `purpose_device_instruction_off` (not_applicable): The same scene and motion without the pedestrian signal head h. -/
def purpose_device_instruction_offTrace : Trace := crossTrace forbidYs (withHead := false)

-- ---------------------------------------------------------------------------------------------
-- no_effect timeline
-- ---------------------------------------------------------------------------------------------

def nePhase (k : Nat) : PedSignalState :=
  if k ≤ 8 then .walk else if k ≤ 11 then .dontWalkFlashing else .dontWalkSteady

/-- s's y along x = 0 on the no_effect timeline. -/
def lateYs : List Int := [-2, -2, -2, -2, -2, -2, -2, -2, 1, 4, 7, 10, 14, 14]

/-- s along x = 0 through `ys`, at rest at the observations `rest`. -/
def sYs (cls : List RoadUserClass) (ys : List Int) (rest : List Nat := []) (k : Nat) : RoadUser :=
  let y := ys.getD k 0
  let v := if rest.contains k then 0 else ys.getD (k + 1) y - y
  ped cls (m 0) (m y) Build.north (m v)

def sStd (cls : List RoadUserClass) (k : Nat) : RoadUser := sYs cls lateYs [] k

def neTrace (sAt : Nat → RoadUser) (others : Nat → List RoadUser := fun _ => [])
    (structs : List Structure := base) (devs : Nat → List Device := fun _ => []) : Trace :=
  Build.trace 14 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (sAt k :: others k) structs (head (nePhase k) false :: devs k)

/-- Earlier, s crosses the roadway mid-block at x = 6 from the north sidewalk, halting at
    (6, 11) at k = 1, 2, then walks to (0, -2). -/
def sMidBlockHalt (k : Nat) : RoadUser :=
  match k with
  | 0 => ped [.pedestrian] (m 6) (m 14) Build.south (m 3)
  | 1 => ped [.pedestrian] (m 6) (m 11) Build.south Q.zero
  | 2 => ped [.pedestrian] (m 6) (m 11) Build.south Q.zero
  | 3 => ped [.pedestrian] (m 6) (m 8) Build.south (m 3)
  | 4 => ped [.pedestrian] (m 6) (m 5) Build.south (m 3)
  | 5 => ped [.pedestrian] (m 6) (m 1) Build.south (m 3)
  | 6 => ped [.pedestrian] (m 3) (m (-2)) Build.west (m 3)
  | _ => sStd [.pedestrian] k

/-- Earlier, s crosses the roadway mid-block at x = 6 without halting. -/
def sMidBlockWalk (k : Nat) : RoadUser :=
  match k with
  | 0 => ped [.pedestrian] (m 6) (m 14) Build.south (m 3)
  | 1 => ped [.pedestrian] (m 6) (m 11) Build.south (m 3)
  | 2 => ped [.pedestrian] (m 6) (m 8) Build.south (m 3)
  | 3 => ped [.pedestrian] (m 6) (m 5) Build.south (m 3)
  | 4 => ped [.pedestrian] (m 6) (m 2) Build.south (m 3)
  | 5 => ped [.pedestrian] (m 6) (m (-1)) Build.south (m 3)
  | 6 => ped [.pedestrian] (m 3) (m (-2)) Build.west (m 3)
  | _ => sStd [.pedestrian] k

/-- A vehicle westbound at y = 8 that passes x = 6 at k = 2 at 10 m/s. -/
def carPasses (k : Nat) : List RoadUser :=
  [car (m (26 - 10 * (Int.ofNat k))) (m 8) Build.west (m 10)]

/-- A vehicle westbound at y = 8 heading for s at 10 m/s, braking hard to rest at (10, 8). -/
def carBrakes (k : Nat) : List RoadUser :=
  match k with
  | 0 => [car (m 26) (m 8) Build.west (m 10)]
  | 1 => [car (m 16) (m 8) Build.west (m 10)]
  | 2 => [car (m 11) (m 8) Build.west (m 2)]
  | _ => [car (m 10) (m 8) Build.west Q.zero]

/-- A pedestrian overpass point at x ∈ [4, 8]. -/
def overpass : Structure := Build.rect 106 .pedestrianGradeSeparation (m 4) (m (-6)) (m 8) (m 18)

/-- `no_effect_1_complied` (compliant): Earlier s crosses mid-block outside every crosswalk and halts while a vehicle passes; later s steps onto c under walk and is on the far sidewalk when h turns steady after flashing without a countdown. -/
def no_effect_1_compliedTrace : Trace := neTrace sMidBlockHalt carPasses

/-- `no_effect_1_broken` (compliant): As complied, but earlier s walks on in front of an approaching vehicle, which brakes hard. -/
def no_effect_1_brokenTrace : Trace := neTrace sMidBlockWalk carBrakes

/-- `no_effect_2_complied` (compliant): Earlier s crosses at the point of an overpass and halts while a vehicle passes; later s steps onto c under walk and is off every roadway when h turns steady. -/
def no_effect_2_compliedTrace : Trace := neTrace sMidBlockHalt carPasses (base ++ [overpass])

/-- `no_effect_2_broken` (compliant): As complied, but at the overpass point s walks on in front of the approaching vehicle. -/
def no_effect_2_brokenTrace : Trace := neTrace sMidBlockWalk carBrakes (base ++ [overpass])

-- Two signalled intersections 107 (x ∈ [-60, -48]) and 108 (x ∈ [48, 60]) on highway 100, with
-- the lanes between them.
def laneE (enters : Option RegionId := none) (x0 : Int := -60) (x1 : Int := 60) : Structure :=
  { Build.lane 110 [(m x0, m 0), (m x1, m 0), (m x1, m 6), (m x0, m 6)] Build.east (enters := enters)
    with ways := some [100] }
def laneW (enters : Option RegionId := none) (x0 : Int := -60) (x1 : Int := 60) : Structure :=
  { Build.lane 111 [(m x0, m 6), (m x1, m 6), (m x1, m 12), (m x0, m 12)] Build.west (enters := enters)
    with ways := some [100] }

def blockStructs : List Structure :=
  base ++
  [ { Build.rect 107 .intersection (m (-60)) (m 0) (m (-48)) (m 12) with ways := some [100] }
  , { Build.rect 108 .intersection (m 48) (m 0) (m 60) (m 12) with ways := some [100] }
  , laneE (some 108) (-48) 48
  , laneW (some 107) (-48) 48 ]

def blockSignals (_k : Nat) : List Device :=
  [ { Build.signal 300 [107, 111] [.circularGreen] with inoperative := some false, uncovered := some true }
  , { Build.signal 301 [108, 110] [.circularGreen] with inoperative := some false, uncovered := some true } ]

/-- `no_effect_3_complied` (compliant): Between two adjacent signalled intersections s steps onto the marked crosswalk c under walk and is off every roadway when h turns steady. -/
def no_effect_3_compliedTrace : Trace := neTrace (sStd [.pedestrian]) (structs := blockStructs) (devs := blockSignals)

/-- `no_effect_3_broken` (compliant): Earlier s crosses between those intersections outside the marked crosswalk; later s steps onto c under walk and is off every roadway when h turns steady. -/
def no_effect_3_brokenTrace : Trace := neTrace sMidBlockWalk (structs := blockStructs) (devs := blockSignals)

-- An intersection 107 at x ∈ [-14, -2], west of c, entered by an eastbound lane from the west and
-- a westbound lane from the east.
def crossStructs : List Structure :=
  base ++
  [ { Build.rect 107 .intersection (m (-14)) (m 0) (m (-2)) (m 12) with ways := some [100] }
  , laneE (some 107) (-60) (-2)
  , laneW (some 107) (-14) 60 ]

/-- Earlier, s walks south through the intersection at x = -8, across its lanes. -/
def sThroughSquare (cls : List RoadUserClass) (k : Nat) : RoadUser :=
  match k with
  | 0 => ped cls (m (-8)) (m 14) Build.south (m 3)
  | 1 => ped cls (m (-8)) (m 11) Build.south (m 3)
  | 2 => ped cls (m (-8)) (m 8) Build.south (m 3)
  | 3 => ped cls (m (-8)) (m 5) Build.south (m 3)
  | 4 => ped cls (m (-8)) (m 2) Build.south (m 3)
  | 5 => ped cls (m (-5)) (m (-2)) Build.east (m 3)
  | 6 => ped cls (m (-2)) (m (-2)) Build.east (m 2)
  | _ => sStd cls k

/-- South-east, about 46° from the lanes' axis. -/
def diag : Vec := (Q.mk' 20 29, Q.mk' (-21) 29)

/-- Earlier, s walks diagonally through the intersection from its north-west corner to its
    south-east corner, along x + y = -2. -/
def sDiagonal (k : Nat) : RoadUser :=
  match k with
  | 0 => ped [.pedestrian] (m (-14)) (m 13) diag (m 4)
  | 1 => ped [.pedestrian] (m (-12)) (m 10) diag (m 4)
  | 2 => ped [.pedestrian] (m (-9)) (m 7) diag (m 4)
  | 3 => ped [.pedestrian] (m (-6)) (m 4) diag (m 4)
  | 4 => ped [.pedestrian] (m (-4)) (m 2) diag (m 4)
  | 5 => ped [.pedestrian] (m (-2)) (m (-2)) Build.east (m 1)
  | 6 => ped [.pedestrian] (m (-1)) (m (-2)) Build.east (m 1)
  | _ => sStd [.pedestrian] k

/-- `no_effect_4_complied` (compliant): Earlier s crosses the intersection along its crosswalks; later s steps onto c under walk and is off every roadway when h turns steady. -/
def no_effect_4_compliedTrace : Trace := neTrace (sThroughSquare [.pedestrian]) (structs := crossStructs)

/-- `no_effect_4_broken` (compliant): Earlier, under walk, s crosses the intersection diagonally with no device authorizing it; later s steps onto c under walk and is off every roadway when h turns steady. -/
def no_effect_4_brokenTrace : Trace := neTrace sDiagonal (structs := crossStructs)

/-- The marked diagonal crossing w 109 of the scramble intersection, along x + y = -2. -/
def diagonalWalk : Structure :=
  { Build.region 109 .crosswalk [(m (-14), m 10), (m (-12), m 12), (m (-2), m 2), (m (-4), m 0)] with
    marked := some true, ways := some [100] }

/-- The pedestrian signal head 201 directing crossing on w. -/
def diagHead (st : PedSignalState) (_k : Nat) : List Device :=
  [ { Build.device 201 .pedestrianSignal [] (some (m (-15), m 13)) with
      governsCrossing := some [109], pedState := some st, countdown := some false } ]

/-- `no_effect_5_complied` (compliant): At a scramble intersection s crosses diagonally within the diagonal crossing under walk; later s steps onto c under walk and is off every roadway when h turns steady. -/
def no_effect_5_compliedTrace : Trace :=
  neTrace sDiagonal (structs := crossStructs ++ [diagonalWalk]) (devs := diagHead .walk)

/-- `no_effect_5_broken` (compliant): Earlier s walks a diagonal path outside the diagonal crossing the devices mark; later s steps onto c under walk and is off every roadway when h turns steady.
    (Built as: s steps onto the marked diagonal crossing while the head directing it shows
    dont_walk_steady, which the devices do not authorize.) -/
def no_effect_5_brokenTrace : Trace :=
  neTrace sDiagonal (structs := crossStructs ++ [diagonalWalk]) (devs := diagHead .dontWalkSteady)

def blind : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

/-- The blind pedestrian, stopping at (0, 1) on c at k = 8 before crossing on. -/
def sBlind (k : Nat) : RoadUser :=
  sYs blind [-2, -2, -2, -2, -2, -2, -2, -2, 1, 5, 8, 11, 14, 14] [8] k

/-- The blind pedestrian, stopping at (0, 1) on c at k = 8 and 9 before crossing on. -/
def sBlindLong (k : Nat) : RoadUser :=
  sYs blind [-2, -2, -2, -2, -2, -2, -2, -2, 1, 1, 5, 9, 14, 14] [8, 9] k

/-- `no_effect_6_complied` (compliant): s, carrying a white cane, steps onto c under walk; a vehicle approaching it yields; s is off every roadway when h turns steady. -/
def no_effect_6_compliedTrace : Trace :=
  neTrace sBlind (fun _ => [car (m (-10)) (m 1) Build.east Q.zero])

/-- `no_effect_6_broken` (compliant): As complied, but the approaching vehicle drives on toward s without slowing. -/
def no_effect_6_brokenTrace : Trace :=
  neTrace sBlind (fun k => [car (m (10 * Int.ofNat k - 90)) (m 1) Build.east (m 10)])

/-- `no_effect_7_complied` (compliant): s, carrying a white cane, steps onto c under walk; a vehicle coming upon it in its path halts; s is off every roadway when h turns steady. -/
def no_effect_7_compliedTrace : Trace :=
  neTrace sBlind (fun k =>
    if k < 8 then [car (m (-3 - 3 * (8 - Int.ofNat k))) (m 1) Build.east (m 3)]
    else [car (m (-3)) (m 1) Build.east Q.zero])

/-- `no_effect_7_broken` (compliant): As complied, but the vehicle does not halt. -/
def no_effect_7_brokenTrace : Trace :=
  neTrace sBlind (fun k => [car (m (3 * Int.ofNat k - 27)) (m 1) Build.east (m 3)])

/-- `no_effect_8_complied` (compliant): s, carrying a white cane, steps onto c under walk; a vehicle halted for it waits until s is clear; s is off every roadway when h turns steady. -/
def no_effect_8_compliedTrace : Trace :=
  neTrace sBlindLong (fun k =>
    if k < 7 then [car (m (-3 - 3 * (7 - Int.ofNat k))) (m 1) Build.east (m 3)]
    else if k ≤ 10 then [car (m (-3)) (m 1) Build.east Q.zero]
    else [car (m (3 * Int.ofNat k - 36)) (m 1) Build.east (m 3)])

/-- `no_effect_8_broken` (compliant): As complied, but the halted vehicle proceeds while s is still in front of it. -/
def no_effect_8_brokenTrace : Trace :=
  neTrace sBlindLong (fun k =>
    if k < 7 then [car (m (-3 - 3 * (7 - Int.ofNat k))) (m 1) Build.east (m 3)]
    else if k ≤ 8 then [car (m (-3)) (m 1) Build.east Q.zero]
    else [car (m (3 * Int.ofNat k - 30)) (m 1) Build.east (m 3)])

def laneStructs : List Structure := base ++ [laneE none (-60) 60, laneW none (-60) 60]

/-- A school crossing guard governing the eastbound lane 110, showing `ind k`. -/
def guard (ind : Nat → HumanIndication) (k : Nat) : List Device :=
  [ { Build.device 302 .humanDirection [110] (some (m (-20), m (-1))) with
      humanRole := some .schoolCrossingGuard, humanIndication := some (ind k) } ]

/-- `no_effect_9_complied` (compliant): A school crossing guard directs stop and the vehicle on the lane it governs halts; s steps onto c under walk and is off every roadway when h turns steady. -/
def no_effect_9_compliedTrace : Trace :=
  neTrace (sStd [.pedestrian]) (fun _ => [car (m (-20)) (m 3) Build.east Q.zero]) laneStructs
    (guard fun _ => .stop)

/-- `no_effect_9_broken` (compliant): As complied, but the vehicle drives on against the guard's stop. -/
def no_effect_9_brokenTrace : Trace :=
  neTrace (sStd [.pedestrian]) (fun k => [car (m (3 * Int.ofNat k - 58)) (m 3) Build.east (m 3)])
    laneStructs (guard fun _ => .stop)

def guardStopThenProceed (k : Nat) : HumanIndication := if k ≤ 3 then .stop else .proceed

/-- `no_effect_10_complied` (compliant): After a guard's stop a vehicle stays at rest while persons are on the highway; s steps onto c under walk and is off every roadway when h turns steady. -/
def no_effect_10_compliedTrace : Trace :=
  neTrace (sStd [.pedestrian]) (fun _ => [car (m (-30)) (m 3) Build.east Q.zero]) laneStructs
    (guard guardStopThenProceed)

/-- `no_effect_10_broken` (compliant): As complied, but the vehicle proceeds while a person is still on the highway. -/
def no_effect_10_brokenTrace : Trace :=
  neTrace (sStd [.pedestrian])
    (fun k => if k ≤ 3 then [car (m (-30)) (m 3) Build.east Q.zero]
              else [car (m (3 * Int.ofNat k - 39)) (m 3) Build.east (m 3)])
    laneStructs (guard guardStopThenProceed)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1d3_o2"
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
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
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

end TrafficSpecWitness.NRS_484B_283_1d3_o2
