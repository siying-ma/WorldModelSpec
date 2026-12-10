/-
  Witnesses for NRS_484B_283_1d1.

  World A (the street): highway 10 (x ∈ [-80, 80], y ∈ [-10, 10]); roadway 11 (y ∈ [-7, 7]) and
  the eastbound lane 14 (y ∈ [-7, 0]) on it; marked crosswalk 12 (x ∈ [0, 4], y ∈ [-7, 7]).
  Pedestrian head 20 at (5, -8) directs crossing on 12 (`governsCrossing = [12]`).
  Vehicle s (track 1, motor vehicle, half-extent 2.25 × 0.9 m) drives east on y = -3; pedestrian p
  (track 2, half-extent 0.25 m) walks north on the crosswalk at x = 2 at 1 m/s.
  Base instants: 4 observations 0.5 s apart.

  `forbid` motion: s from x = -10 at 6 m/s, p from y = -4: under constant velocities the centres
  close to about 0.99 m within about 2 s at every observation (clearance 3 m, horizon 3 s).
  At rest: s at (-6, -3) at speed 0.

  World B adds intersections 15 (x ∈ [40, 54]) and 16 (x ∈ [-54, -40]) on highway 10, each governed
  by a traffic signal flashing yellow (NRS_484B_287_1c's signalled intersections).
  World C: intersection 15 at the origin (x, y ∈ [-7, 7]) with marked crosswalk 12 on its west part
  (x ∈ [-7, -3]); no lane. World D: the same intersection with a diagonal marked crosswalk 12
  (the strip |x − y| ≤ 2) for a scramble crossing.
  Guard 40 (school crossing guard) governs lane 14 in the 350 witnesses.

  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1d1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1d1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1, p ↦ 2

/-- Vehicle s at (x, y) heading east at speed v. -/
def sAt (x y : Q) (v : Q) (cls : List RoadUserClass := [.motorVehicle]) : RoadUser :=
  Build.user 1 cls (x, y) Build.east v (cm 225, cm 90, cm 75)

/-- Pedestrian p at (x, y) with heading h and speed v. -/
def pAt (x y : Q) (h : Vec) (v : Q) (cls : List RoadUserClass := [.pedestrian]) : RoadUser :=
  Build.user 2 cls (x, y) h v (cm 25, cm 25, cm 90)

def blindClasses : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

/-- A diagonal unit heading (3/5, 4/5). -/
def diag : Vec := (Units.ratio 3 5, Units.ratio 4 5)

-- Structures
def highway : Structure := Build.rect 10 .highway (m (-80)) (m (-10)) (m 80) (m 10)
def roadway : Structure :=
  { Build.rect 11 .roadway (m (-80)) (m (-7)) (m 80) (m 7) with ways := some [10] }
def laneE : Structure :=
  { Build.lane 14 [(m (-80), m (-7)), (m 80, m (-7)), (m 80, m 0), (m (-80), m 0)] Build.east
    with ways := some [10] }
def crosswalk : Structure :=
  { Build.rect 12 .crosswalk (m 0) (m (-7)) (m 4) (m 7) with marked := some true, ways := some [10] }
def crosswalkOther : Structure :=
  { Build.rect 17 .crosswalk (m 20) (m (-7)) (m 24) (m 7) with marked := some true, ways := some [10] }
def gradeSeparation : Structure :=
  Build.rect 13 .pedestrianGradeSeparation (m 0) (m (-8)) (m 4) (m 8)
def interAhead : Structure :=
  { Build.rect 15 .intersection (m 40) (m (-7)) (m 54) (m 7) with ways := some [10] }
def interBehind : Structure :=
  { Build.rect 16 .intersection (m (-54)) (m (-7)) (m (-40)) (m 7) with ways := some [10] }
def interCentre : Structure :=
  { Build.rect 15 .intersection (m (-7)) (m (-7)) (m 7) (m 7) with ways := some [10] }
def crosswalkWest : Structure :=
  { Build.rect 12 .crosswalk (m (-7)) (m (-7)) (m (-3)) (m 7) with marked := some true, ways := some [10] }
def crosswalkDiagonal : Structure :=
  { Build.region 12 .crosswalk [(m (-7), m (-5)), (m (-5), m (-7)), (m 7, m 5), (m 5, m 7)]
    with marked := some true, ways := some [10] }

def crosswalkWestEdge : Structure :=
  { Build.rect 18 .crosswalk (m (-7)) (m (-7)) (m (-5)) (m 7) with marked := some true, ways := some [10] }
/-- A diagonal unit heading (-3/5, 4/5), north-west. -/
def diagNW : Vec := (Units.ratio (-3) 5, Units.ratio 4 5)

def worldA : List Structure := [highway, roadway, laneE, crosswalk]
def worldB : List Structure := worldA ++ [interAhead, interBehind]
def worldC : List Structure := [highway, roadway, interCentre, crosswalkWest]
def worldD : List Structure := [highway, roadway, interCentre, crosswalkDiagonal]

-- Devices
def head (st : PedSignalState) (gc : Option (List RegionId) := some [12]) : Device :=
  { Build.device 20 .pedestrianSignal [] (some (m 5, m (-8))) with pedState := some st, governsCrossing := gc }
def headWest : Device :=
  { Build.device 21 .pedestrianSignal [] (some (m (-8), m (-8)))
    with pedState := some .walk, governsCrossing := some [18] }
def signalsB : List Device :=
  [Build.signal 31 [15] [.flashingYellow], Build.signal 32 [16] [.flashingYellow]]
def guard (ind : HumanIndication) : Device :=
  { Build.device 40 .humanDirection [14] (some (m 3, m (-8)))
    with humanRole := some .schoolCrossingGuard, humanIndication := some ind }

-- Motions (k counts observations 0.5 s apart)
/-- s at 6 m/s from x = -10 on y = -3. -/
def sDrive (k : Nat) (cls : List RoadUserClass := [.motorVehicle]) : RoadUser :=
  sAt (cm (-1000 + 300 * (k : Int))) (m (-3)) (Units.metresPerSecond 6) cls
/-- s at rest at (-6, -3). -/
def sHalt : RoadUser := sAt (m (-6)) (m (-3)) Q.zero
/-- s braking to a stop far short of the crossing. -/
def sBrake (k : Nat) : RoadUser :=
  match k with
  | 0 => sAt (m (-20)) (m (-3)) (Units.metresPerSecond 6)
  | 1 => sAt (cm (-1750)) (m (-3)) (Units.metresPerSecond 4)
  | 2 => sAt (m (-16)) (m (-3)) (Units.metresPerSecond 2)
  | _ => sAt (cm (-1550)) (m (-3)) Q.zero
/-- p walking north on crosswalk 12 at x = 2 from y = -4. -/
def pWalk (k : Nat) (cls : List RoadUserClass := [.pedestrian]) : RoadUser :=
  pAt (m 2) (cm (-400 + 50 * (k : Int))) Build.north (Units.metresPerSecond 1) cls
/-- p walking north mid-block at x = 20, on no crosswalk. -/
def pMidBlock (k : Nat) : RoadUser :=
  pAt (m 20) (cm (-400 + 50 * (k : Int))) Build.north (Units.metresPerSecond 1)

def base (users : Nat → List RoadUser) (structs : List Structure) (devs : Nat → List Device)
    (n : Nat := 4) : Trace :=
  Build.trace n 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) (users k) structs (devs k)

/-- `forbid` (violated): Pedestrian head h directs crosswalk c and shows walk; p walks across c; s turns right toward c at 6 m/s without slowing, closest approach to p below the clearance within the horizon. -/
def forbidTrace : Trace :=
  base (fun k => [sDrive k, pWalk k]) worldA (fun _ => [head .walk])

/-- `permit` (compliant): As forbid, but s halts short of c until p has passed. -/
def permitTrace : Trace :=
  base (fun k => [sHalt, pWalk k]) worldA (fun _ => [head .walk])

/-- `idle` (not_applicable): As forbid, but h shows dont_walk_steady while p is on c. -/
def idleTrace : Trace :=
  base (fun k => [sDrive k, pWalk k]) worldA (fun _ => [head .dontWalkSteady])

/-- `blind` (unknown): As forbid, but which crosswalks h directs is not recorded. -/
def blindTrace : Trace :=
  base (fun k => [sDrive k, pWalk k]) worldA (fun _ => [head .walk none])

/-- `branch_1` (not_applicable): As forbid, but a pedestrian overpass is provided at the crossing point and p is on the roadway there in conflict with s: the case conflict_with_vehicle_on_highway of NRS_484B_287_1b holds for p. -/
def branch_1Trace : Trace :=
  base (fun k => [sDrive k, pWalk k]) (worldA ++ [gradeSeparation]) (fun _ => [head .walk])

/-- `no_effect_1_target` (not_applicable): While a nearby head shows walk for its crosswalk, p crosses mid-block outside every crosswalk in front of s: NRS_484B_287_1a applies to p, this node does not. -/
def no_effect_1_targetTrace : Trace :=
  base (fun k => [sDrive k, pMidBlock k]) worldA (fun _ => [head .walk])

/-- `no_effect_1_node` (compliant): p crosses within the crosswalk a head showing walk directs; s turning toward it halts: this node applies, NRS_484B_287_1a does not. -/
def no_effect_1_nodeTrace : Trace :=
  base (fun k => [sHalt, pWalk k]) worldA (fun _ => [head .walk])

/-- `no_effect_2_complied` (compliant): Between two adjacent signalled intersections p crosses within a marked crosswalk whose pedestrian head shows walk; s halts before it. -/
def no_effect_2_compliedTrace : Trace :=
  base (fun k => [sHalt, pWalk k]) worldB (fun _ => head .walk :: signalsB)

/-- `no_effect_2_broken` (not_applicable): Between the same intersections, while that head shows walk, p crosses outside the marked crosswalk in front of s, which brakes. -/
def no_effect_2_brokenTrace : Trace :=
  base (fun k => [sBrake k, pMidBlock k]) worldB (fun _ => head .walk :: signalsB)

/-- `no_effect_3_complied` (compliant): p crosses along a crosswalk whose head shows walk; s halts before it. -/
def no_effect_3_compliedTrace : Trace :=
  base (fun k => [sAt (m (-15)) (m (-3)) Q.zero,
                  pAt (m (-5)) (cm (-400 + 50 * (k : Int))) Build.north (Units.metresPerSecond 1)])
    worldC (fun _ => [head .walk])

/-- `no_effect_3_broken` (not_applicable): While the heads show walk, p crosses the intersection diagonally through its middle on no crosswalk; s brakes. -/
def no_effect_3_brokenTrace : Trace :=
  base (fun k => [sBrake k,
                  pAt (cm (-200 + 30 * (k : Int))) (cm (-200 + 40 * (k : Int))) diag (Units.metresPerSecond 1)])
    worldC (fun _ => [head .walk])

/-- `no_effect_4_complied` (compliant): At a scramble intersection p crosses diagonally within the diagonal crosswalk whose head shows walk; s halts. -/
def no_effect_4_compliedTrace : Trace :=
  base (fun k => [sAt (m (-15)) (m (-3)) Q.zero,
                  pAt (cm (-100 + 30 * (k : Int))) (cm (-120 + 40 * (k : Int))) diag (Units.metresPerSecond 1)])
    worldD (fun _ => [head .walk])

/-- `no_effect_4_broken` (not_applicable): At the same intersection, under walk, p walks a diagonal path outside the diagonal crosswalk, on no crosswalk; s brakes.
    Built so that NRS_484B_287_1e is broken, which by its record it can only be on a marked crosswalk
    it enters: p, walking diagonally at 2 m/s, enters the diagonal crosswalk 12 while the head 20
    directing it shows dont_walk_steady; head 21 shows walk for the west crosswalk 18, which p never
    touches. No walk head directs a crosswalk p is on: this node does not apply. -/
def no_effect_4_brokenTrace : Trace :=
  base (fun k => [sBrake k,
                  pAt (cm (300 - 60 * (k : Int))) (cm (-100 + 80 * (k : Int))) diagNW (Units.metresPerSecond 2)])
    (worldD ++ [crosswalkWestEdge])
    (fun _ => [head .dontWalkSteady, headWest])

/-- `no_effect_5_complied` (compliant): p, carrying a white cane, crosses within a crosswalk whose head shows walk; s halts before it. -/
def no_effect_5_compliedTrace : Trace :=
  base (fun k => [sHalt, pWalk k blindClasses]) worldA (fun _ => [head .walk])

/-- `no_effect_5_broken` (violated): As complied, but s turns toward p without slowing, closest approach below the clearance within the horizon. -/
def no_effect_5_brokenTrace : Trace :=
  base (fun k => [sDrive k, pWalk k blindClasses]) worldA (fun _ => [head .walk])

/-- `no_effect_6_complied` (compliant): p, carrying a white cane, is on a crosswalk under walk in s's path ahead; s comes to a full stop. -/
def no_effect_6_compliedTrace : Trace :=
  base (fun k => [sAt (m (-3)) (m (-3)) Q.zero, pWalk k blindClasses]) worldA (fun _ => [head .walk])

/-- `no_effect_6_broken` (violated): As complied, but s keeps moving toward p, closest approach below the clearance within the horizon. -/
def no_effect_6_brokenTrace : Trace :=
  base (fun k => [sDrive k, pWalk k blindClasses]) worldA (fun _ => [head .walk])

/-- `no_effect_7_complied` (compliant): p, carrying a white cane, crosses under walk; s halts and waits until p is clear before proceeding. -/
def no_effect_7_compliedTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sAt (m (-2)) (m (-3)) (if k < 4 then Q.zero else Units.metresPerSecond 3)
      , pAt (m 2) (m (-3 + (k : Int))) Build.north (Units.metresPerSecond 1) blindClasses ]
      worldA [head .walk]

/-- `no_effect_7_broken` (violated): As complied, but s proceeds while p is still ahead, closest approach below the clearance within the horizon. -/
def no_effect_7_brokenTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ (match k with
          | 0 => sAt (m (-2)) (m (-3)) Q.zero
          | 1 => sAt (m (-2)) (m (-3)) (Units.metresPerSecond 3)
          | _ => sAt (m 1) (m (-3)) (Units.metresPerSecond 3))
      , pAt (m 2) (m (-3 + (k : Int))) Build.north (Units.metresPerSecond 1) blindClasses ]
      worldA [head .walk]

/-- `no_effect_8_complied` (compliant): A school crossing guard governing s's lane directs stop while p crosses under walk; s halts. -/
def no_effect_8_compliedTrace : Trace :=
  Build.pad (base (fun k => [sHalt, pWalk k]) worldA (fun _ => [head .walk, guard .stop]))
    (Units.seconds 10) Q.zero (Units.milliseconds 500)

/-- `no_effect_8_broken` (violated): As complied, but s drives on toward p, closest approach below the clearance within the horizon. -/
def no_effect_8_brokenTrace : Trace :=
  Build.pad (base (fun k => [sDrive k, pWalk k]) worldA (fun _ => [head .walk, guard .stop]))
    (Units.seconds 10) Q.zero (Units.milliseconds 500)

/-- `no_effect_9_complied` (compliant): After the guard's stop, s stays at rest while p crosses under walk. -/
def no_effect_9_compliedTrace : Trace :=
  base (fun k => [sHalt, pWalk k]) worldA (fun _ => [head .walk, guard .stop])

/-- `no_effect_9_broken` (violated): After the guard's stop, s moves off toward p, still on the crosswalk under walk, closest approach below the clearance within the horizon. -/
def no_effect_9_brokenTrace : Trace :=
  base (fun k => [ (match k with
                    | 0 | 1 => sHalt
                    | 2 => sAt (m (-6)) (m (-3)) (Units.metresPerSecond 3)
                    | _ => sAt (cm (-450)) (m (-3)) (Units.metresPerSecond 3))
                 , pWalk k ])
    worldA (fun k => [head .walk, guard (if k < 2 then .stop else .proceed)])

/-- `branch_2` (compliant): s has passed the crossing and drives away east while p crosses under
    walk: the centres do not approach within the horizon (`not prim_closest_approach_within`). -/
def branch_2Trace : Trace :=
  base (fun k => [sAt (cm (1000 + 300 * (k : Int))) (m (-3)) (Units.metresPerSecond 6), pWalk k])
    worldA (fun _ => [head .walk])

/-- `branch_3` (compliant): s drives east on y = +3, passing the crossing ahead of p; the centres
    approach within the horizon but no closer than about 4.9 m (the distance leaf). -/
def branch_3Trace : Trace :=
  base (fun k => [sAt (cm (-1000 + 300 * (k : Int))) (m 3) (Units.metresPerSecond 6), pWalk k])
    worldA (fun _ => [head .walk])

/-- `branch_4` (not_applicable): as forbid, but the walk head directs another crosswalk (17), not
    the one p is on (dev_governs_crossing decided false). -/
def branch_4Trace : Trace :=
  base (fun k => [sDrive k, pWalk k]) (worldA ++ [crosswalkOther]) (fun _ => [head .walk (some [17])])

/-- `branch_5` (not_applicable): as forbid, but s is a bicycle, no vehicle of the aggregate. -/
def branch_5Trace : Trace :=
  base (fun k => [sDrive k [.bicycle], pWalk k]) worldA (fun _ => [head .walk])

/-- `branch_6` (not_applicable): as forbid, but the crossing road user is an electric scooter, no
    pedestrian of the aggregate. -/
def branch_6Trace : Trace :=
  base (fun k => [sDrive k, pWalk k [.electricScooter]]) worldA (fun _ => [head .walk])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1d1"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1), ("p", 2)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["dev.governs_crossing"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .compliant
  , witness "no_effect_2_complied" no_effect_2_compliedTrace .compliant
  , witness "no_effect_2_broken" no_effect_2_brokenTrace .notApplicable
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .compliant
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .notApplicable
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .compliant
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .notApplicable
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .compliant
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .violated
  , witness "no_effect_6_complied" no_effect_6_compliedTrace .compliant
  , witness "no_effect_6_broken" no_effect_6_brokenTrace .violated
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .compliant
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .violated
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .compliant
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .violated
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .compliant
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_283_1d1
