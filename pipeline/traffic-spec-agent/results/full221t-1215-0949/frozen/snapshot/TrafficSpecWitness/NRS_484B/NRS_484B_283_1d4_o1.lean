/-
  Witnesses for NRS_484B_283_1d4_o1.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - A highway region (100) and its roadway (101), x ∈ [-100, 100] m, y ∈ [0, 10] m; an eastbound
    lane (102) y ∈ [0, 5] and a westbound lane (103) y ∈ [5, 10], both on the highway.
  - Crosswalk c (110), marked, across the roadway at x ∈ [0, 4] (x ∈ [0, 3] in the intersection
    world); the south sidewalk (120), y ∈ [-4, 0], whose edge y = 0 is c's kerb.
  - Pedestrian head h (device 10) directs crossing on c only (`governsCrossing = [110]`).
  - The pedestrian s (track 1) has a 0.6 m square body. At the kerb (2, -1) its body is 0.7 m from c;
    a step to y = 0.5 puts it on c; at (20, -1) it is 15.7 m from c; on the roadway at x = 6 to 7 it
    is 1.7 to 3 m from c, never on it. The reading's reach is 5 m.
  - The intersection world (no_effect 4 and 5): intersection X (150), x ∈ [0, 12], with c inside it
    at x ∈ [0, 3]; the eastbound lane ends at X and enters it, the westbound lane starts at x = 12
    and enters it; a diagonal crossing w (151), marked, x ∈ [6, 10], y ∈ [4, 8], directed by a
    second head h2 (device 11). s walks the heading (20/29, 21/29), about 46° from every lane.
  - Vehicles (track 2) are 4.5 m × 1.8 m motor vehicles; track 3 (no_effect 10) is another
    pedestrian on the roadway far from c. Device 20 is a school crossing guard governing lane 102;
    devices 12 and 13 are flashing-yellow signals at intersections 140 (x ∈ [60, 70]) and 141
    (x ∈ [-70, -60]).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1d4_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1d4_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def pedExt : Q × Q × Q := (cm 30, cm 30, cm 90)
def carExt : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- About 46° from east: a diagonal walk, neither along nor across an east–west lane. -/
def diag : Vec := (Units.ratio 20 29, Units.ratio 21 29)

def ped (pos : Vec) (hd : Vec) (v : Q) : RoadUser := Build.user 1 [.pedestrian] pos hd v pedExt
def blindPed (pos : Vec) (hd : Vec) (v : Q) : RoadUser :=
  Build.user 1 [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal] pos hd v pedExt
def car (pos : Vec) (hd : Vec) (v : Q) : RoadUser := Build.user 2 [.motorVehicle] pos hd v carExt
def kerb : RoadUser := ped (m 2, m (-1)) Build.north Q.zero

-- Structures
def highway : Structure := Build.rect 100 .highway (m (-100)) (m 0) (m 100) (m 10)
def roadway : Structure := { Build.rect 101 .roadway (m (-100)) (m 0) (m 100) (m 10) with ways := some [100] }
def laneE : Structure :=
  { Build.lane 102 [(m (-100), m 0), (m 100, m 0), (m 100, m 5), (m (-100), m 5)] Build.east with ways := some [100] }
def laneW : Structure :=
  { Build.lane 103 [(m (-100), m 5), (m 100, m 5), (m 100, m 10), (m (-100), m 10)] Build.west with ways := some [100] }
def crosswalkC : Structure :=
  { Build.rect 110 .crosswalk (m 0) (m 0) (m 4) (m 10) with marked := some true, ways := some [100] }
def sidewalkS : Structure := Build.rect 120 .sidewalk (m (-100)) (m (-4)) (m 100) (m 0)
def base : List Structure := [highway, roadway, laneE, laneW, crosswalkC, sidewalkS]

def gradeSep : Structure := Build.rect 130 .pedestrianGradeSeparation (m 5) (m 0) (m 8) (m 10)
def inter1 : Structure := { Build.rect 140 .intersection (m 60) (m 0) (m 70) (m 10) with ways := some [100] }
def inter2 : Structure := { Build.rect 141 .intersection (m (-70)) (m 0) (m (-60)) (m 10) with ways := some [100] }

-- The intersection world
def interX : Structure := { Build.rect 150 .intersection (m 0) (m 0) (m 12) (m 10) with ways := some [100] }
def crosswalkC4 : Structure :=
  { Build.rect 110 .crosswalk (m 0) (m 0) (m 3) (m 10) with marked := some true, ways := some [100] }
def laneE4 : Structure :=
  { Build.lane 102 [(m (-100), m 0), (m 0, m 0), (m 0, m 5), (m (-100), m 5)] Build.east (enters := some 150)
    with ways := some [100] }
def laneW4 : Structure :=
  { Build.lane 103 [(m 12, m 5), (m 100, m 5), (m 100, m 10), (m 12, m 10)] Build.west (enters := some 150)
    with ways := some [100] }
def diagW : Structure :=
  { Build.rect 151 .crosswalk (m 6) (m 4) (m 10) (m 8) with marked := some true, ways := some [100] }
def world4 : List Structure := [highway, roadway, interX, crosswalkC4, laneE4, laneW4, sidewalkS]

-- Devices
def head (st : PedSignalState) : Device :=
  { Build.device 10 .pedestrianSignal [] with governsCrossing := some [110], pedState := some st }
def head2 (st : PedSignalState) : Device :=
  { Build.device 11 .pedestrianSignal [] with governsCrossing := some [151], pedState := some st }
def guard (ind : HumanIndication) : Device :=
  { Build.device 20 .humanDirection [102] with humanRole := some .schoolCrossingGuard, humanIndication := some ind }
def flashers : List Device :=
  [Build.signal 12 [140] [.flashingYellow], Build.signal 13 [141] [.flashingYellow]]

/-- `forbid` (violated): Head h directs crosswalk c and shows dont_walk_steady. s, on the sidewalk at the kerb of c, steps onto c. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m 2, cm (-250 + 150 * (k : Int))) Build.north (cm 150) ]
      base
      [ head .dontWalkSteady ]

/-- `permit` (compliant): Same head state. s waits on the sidewalk at the kerb of c, within reach of it, without entering c. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ kerb ] base [ head .dontWalkSteady ]

/-- `idle` (not_applicable): h shows walk; s steps onto c. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m 2, cm (-250 + 150 * (k : Int))) Build.north (cm 150) ]
      base
      [ head .walk ]

/-- `blind` (unknown): As forbid, but h's state is not recorded (the manifest masks dev.pedestrian_signal). -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): s entered c under walk and is still crossing on c when h turns steady. s steps onto no crosswalk while h is steady. -/
def branch_1Trace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m 2, cm (-100 + 150 * (k : Int))) Build.north (cm 150) ]
      base
      [ head (if k < 2 then .walk else .dontWalkSteady) ]

/-- `branch_2` (not_applicable): h directs c and shows dont_walk_steady. s walks along a sidewalk far from c, beyond p.pedestrian_vicinity_reach of it, and near no other crosswalk. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (cm (2000 + 150 * (k : Int)), m (-1)) Build.east (cm 150) ]
      base
      [ head .dontWalkSteady ]

/-- `purpose_device_instruction_on` (violated): The forbid trace: h directs c and shows steady don't walk, and s steps onto c from its kerb. -/
def purpose_device_instruction_onTrace : Trace := forbidTrace

/-- `purpose_device_instruction_off` (not_applicable): The same scene and motion without the pedestrian signal head h. -/
def purpose_device_instruction_offTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m 2, cm (-250 + 150 * (k : Int))) Build.north (cm 150) ]
      base
      [ ]

/-- `no_effect_1_complied` (compliant): s, on the roadway outside every crosswalk 1.7 m from c, halts
    while a vehicle passes in the far lane; h is steady and s does not enter c. -/
def no_effect_1_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m 6, cm 250) Build.north Q.zero
      , car (m (30 - 10 * (k : Int)), cm 750) Build.west (Units.metresPerSecond 10) ]
      base
      [ head .dontWalkSteady ]

/-- `no_effect_1_broken` (compliant): As complied, but s walks on in front of a vehicle approaching
    in its lane; s still does not enter c. -/
def no_effect_1_brokenTrace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ ped (m 6, cm (200 + 25 * (k : Int))) Build.north (cm 50)
      , car (m (-4 + 5 * (k : Int)), cm 250) Build.east (Units.metresPerSecond 10) ]
      base
      [ head .dontWalkSteady ]

/-- `no_effect_2_complied` (compliant): s, on the roadway at the point of an overpass, halts while a vehicle passes; h steady, s does not enter c. -/
def no_effect_2_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m 6, cm 250) Build.north Q.zero
      , car (m (30 - 10 * (k : Int)), cm 750) Build.west (Units.metresPerSecond 10) ]
      (base ++ [gradeSep])
      [ head .dontWalkSteady ]

/-- `no_effect_2_broken` (compliant): As complied, but at the overpass point s walks on in front of the approaching vehicle. -/
def no_effect_2_brokenTrace : Trace :=
  Build.trace 2 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ ped (m 6, cm (200 + 25 * (k : Int))) Build.north (cm 50)
      , car (m (-4 + 5 * (k : Int)), cm 250) Build.east (Units.metresPerSecond 10) ]
      (base ++ [gradeSep])
      [ head .dontWalkSteady ]

/-- `no_effect_3_complied` (compliant): Between two signalled intersections, s crosses within the
    marked crosswalk c, which it was already on; h steady, no entry. -/
def no_effect_3_compliedTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m 2, cm (300 + 150 * (k : Int))) Build.north (cm 150) ]
      (base ++ [inter1, inter2])
      (head .dontWalkSteady :: flashers)

/-- `no_effect_3_broken` (compliant): Between those intersections, s crosses outside the marked crosswalk, 1.7 m from c. -/
def no_effect_3_brokenTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m 6, cm (200 + 150 * (k : Int))) Build.north (cm 150) ]
      (base ++ [inter1, inter2])
      (head .dontWalkSteady :: flashers)

/-- `no_effect_4_complied` (compliant): s crosses the intersection along its crosswalk c (already on it); h steady. -/
def no_effect_4_compliedTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (cm 150, cm (300 + 150 * (k : Int))) Build.north (cm 150) ]
      world4
      [ head .dontWalkSteady ]

/-- `no_effect_4_broken` (compliant): s walks diagonally through the intersection outside every crosswalk, within reach of c; h steady, no entry into c. -/
def no_effect_4_brokenTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m (5 + (k : Int)), cm (200 + 105 * (k : Int))) diag (cm 145) ]
      world4
      [ head .dontWalkSteady ]

/-- `no_effect_5_complied` (compliant): s walks diagonally into the diagonal crossing w while h2 shows walk; h steady over c, which s never enters. -/
def no_effect_5_compliedTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m (5 + (k : Int)), cm (200 + 105 * (k : Int))) diag (cm 145) ]
      (world4 ++ [diagW])
      [ head .dontWalkSteady, head2 .walk ]

/-- `no_effect_5_broken` (compliant): As complied, but s steps onto w while h2 shows flashing don't walk. -/
def no_effect_5_brokenTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ ped (m (5 + (k : Int)), cm (200 + 105 * (k : Int))) diag (cm 145) ]
      (world4 ++ [diagW])
      [ head .dontWalkSteady, head2 .dontWalkFlashing ]

/-- `no_effect_6_complied` (compliant): s, carrying a white cane, walks on the roadway 1.7 m from c toward a vehicle that is at rest (it yields); h steady. -/
def no_effect_6_compliedTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ blindPed (m 6, cm (650 + 100 * (k : Int))) Build.north (Units.metresPerSecond 1)
      , car (m 9, cm 750) Build.west Q.zero ]
      base
      [ head .dontWalkSteady ]

/-- `no_effect_6_broken` (compliant): s, white cane, stands on the roadway; the vehicle drives on toward it without slowing. -/
def no_effect_6_brokenTrace : Trace :=
  Build.trace 2 0 (Units.milliseconds 250) fun k t =>
    Build.scene t (some 1)
      [ blindPed (m 6, cm 750) Build.north Q.zero
      , car (m (16 - 2 * (k : Int)), cm 750) Build.west (Units.metresPerSecond 8) ]
      base
      [ head .dontWalkSteady ]

/-- `no_effect_7_complied` (compliant): s, white cane, stands 0.25 m in front of a vehicle that has halted; h steady. -/
def no_effect_7_compliedTrace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ blindPed (m 7, cm 750) Build.north Q.zero
      , car (cm 980, cm 750) Build.west Q.zero ]
      base
      [ head .dontWalkSteady ]

/-- `no_effect_7_broken` (compliant): As complied, but the vehicle creeps on toward s. -/
def no_effect_7_brokenTrace : Trace :=
  Build.trace 2 0 (Units.milliseconds 250) fun k t =>
    Build.scene t (some 1)
      [ blindPed (m 7, cm 750) Build.north Q.zero
      , car (cm (1015 - 25 * (k : Int)), cm 750) Build.west (Units.metresPerSecond 1) ]
      base
      [ head .dontWalkSteady ]

/-- `no_effect_8_complied` (compliant): s, white cane, in front of a vehicle that stays halted; h steady. -/
def no_effect_8_compliedTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun _k t =>
    Build.scene t (some 1)
      [ blindPed (m 7, cm 750) Build.north Q.zero
      , car (cm 980, cm 750) Build.west Q.zero ]
      base
      [ head .dontWalkSteady ]

/-- `no_effect_8_broken` (compliant): As complied, but the vehicle proceeds while s is still in front of it. -/
def no_effect_8_brokenTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 250) fun k t =>
    Build.scene t (some 1)
      [ blindPed (m 7, cm 750) Build.north Q.zero
      , if k < 2 then car (cm 1015, cm 750) Build.west Q.zero
        else car (cm 990, cm 750) Build.west (Units.metresPerSecond 1) ]
      base
      [ head .dontWalkSteady ]

/-- `no_effect_9_complied` (compliant): A school crossing guard directs stop on the eastbound lane and the vehicle there is at rest; s waits at the kerb of c while h is steady. -/
def no_effect_9_compliedTrace : Trace :=
  Build.trace 21 0 (Units.milliseconds 500) fun _k t =>
    Build.scene t (some 1)
      [ kerb, car (m (-20), cm 250) Build.east Q.zero ]
      base
      [ head .dontWalkSteady, guard .stop ]

/-- `no_effect_9_broken` (compliant): As complied, but the vehicle drives on against the guard's stop. -/
def no_effect_9_brokenTrace : Trace :=
  Build.trace 21 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ kerb, car (cm (-4000 + 250 * (k : Int)), cm 250) Build.east (Units.metresPerSecond 5) ]
      base
      [ head .dontWalkSteady, guard .stop ]

/-- `no_effect_10_complied` (compliant): After a guard's stop, a vehicle stays at rest while a person is on the highway; s waits at the kerb of c while h is steady. -/
def no_effect_10_compliedTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ kerb, car (m (-20), cm 250) Build.east Q.zero
      , Build.user 3 [.pedestrian] (m 40, m 5) Build.north Q.zero pedExt ]
      base
      [ head .dontWalkSteady, guard .stop ]

/-- `no_effect_10_broken` (compliant): As complied, but the vehicle proceeds while that person is still on the highway. -/
def no_effect_10_brokenTrace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ kerb
      , if k < 3 then car (m (-20), cm 250) Build.east Q.zero
        else car (m (-20 + 5 * ((k : Int) - 2)), cm 250) Build.east (Units.metresPerSecond 5)
      , Build.user 3 [.pedestrian] (m 40, m 5) Build.north Q.zero pedExt ]
      base
      [ head .dontWalkSteady, guard (if k < 3 then .stop else .proceed) ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1d4_o1"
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

end TrafficSpecWitness.NRS_484B_283_1d4_o1
