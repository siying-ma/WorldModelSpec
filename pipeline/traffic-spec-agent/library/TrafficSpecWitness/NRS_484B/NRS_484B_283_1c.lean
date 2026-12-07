/-
  Witnesses for NRS_484B_283_1c.

  The world: a highway (region 1, x −200…200 m, y −8…30 m) carrying a roadway (2, y −6…10 m) with
  two eastbound lanes, A (3, y −2…2, v's lane) and B (4, y 2…6, s's lane), both recorded as
  entering no intersection; a parking strip (y −6…−2) and a verge (y 6…10) are roadway outside the
  lanes. Crosswalk c (5) is marked, x 10…14 m, across the whole roadway. Cars are 5 m × 2 m; v
  stands at x = 6.5 (front at 9 m, 1 m short of c). Instants are 1 s apart.

  The standard pass: s at x = −10 + 6k (6 m/s) in lane B; wholly behind v at k = 0, 1 (front
  below v's rear at 4 m), abreast at k = 2, 3, wholly ahead at k = 4 (rear 11.5 m beyond v's front).

  The no-effect witnesses add, far from c, what the cumulative rule needs: a pedestrian on the
  parking strip (and a pedestrian overpass region 13) for NRS 484B.287(1)(a)/(b); two intersections
  (11, 12) under flashing-yellow signals and a second marked crosswalk (10) for (1)(c); an
  intersection (14) with a marked crosswalk (15) and a pedestrian signal for (1)(d)/(e); a blind
  pedestrian far on the verge-side of the highway or directly ahead of s for NRS 484B.290; a school
  crossing guard governing lane B for NRS 484B.350. Every figure is the witness's own.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1, v ↦ 2

/-! ### Structures -/

def hw : Structure := Build.rect 1 .highway (m (-200)) (m (-8)) (m 200) (m 30)
def rd : Structure := { Build.rect 2 .roadway (m (-200)) (m (-6)) (m 200) (m 10) with ways := some [1] }
def laneA : Structure :=
  { Build.lane 3 [(m (-200), m (-2)), (m 200, m (-2)), (m 200, m 2), (m (-200), m 2)] Build.east
      (left := some 4) (entersNone := true) with ways := some [1] }
def laneB : Structure :=
  { Build.lane 4 [(m (-200), m 2), (m 200, m 2), (m 200, m 6), (m (-200), m 6)] Build.east
      (right := some 3) (entersNone := true) with ways := some [1] }
def cw : Structure :=
  { Build.rect 5 .crosswalk (m 10) (m (-6)) (m 14) (m 10) with marked := some true, ways := some [1] }

def baseStructs : List Structure := [hw, rd, laneA, laneB, cw]

def cw2 : Structure :=
  { Build.rect 10 .crosswalk (m (-102)) (m (-6)) (m (-98)) (m 10) with marked := some true, ways := some [1] }
def xAhead : Structure := { Build.rect 11 .intersection (m (-80)) (m (-6)) (m (-70)) (m 10) with ways := some [1] }
def xBehind : Structure := { Build.rect 12 .intersection (m (-170)) (m (-6)) (m (-160)) (m 10) with ways := some [1] }
def overpass : Structure := Build.rect 13 .pedestrianGradeSeparation (m (-105)) (m (-8)) (m (-95)) (m 12)
def xInt : Structure := { Build.rect 14 .intersection (m (-60)) (m (-6)) (m (-40)) (m 10) with ways := some [1] }
def cwInt : Structure :=
  { Build.rect 15 .crosswalk (m (-50)) (m (-6)) (m (-46)) (m 10) with marked := some true, ways := some [1] }

/-! ### Road users -/

def car (id : TrackId) (pos : Vec) (speed : Q) : RoadUser :=
  Build.user id [.motorVehicle] pos Build.east speed (cm 250, m 1, cm 80)
def walker (id : TrackId) (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user id [.pedestrian] pos heading speed (cm 30, cm 30, cm 90)
def blindWalker (id : TrackId) (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.user id [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal] pos heading speed (cm 30, cm 30, cm 90)

def ki (k : Nat) : Int := Int.ofNat k

/-- v at rest 1 m short of c. -/
def vStopped : RoadUser := car 2 (cm 650, m 0) (m 0)
/-- The standard pass of s, k = 0 … 4. -/
def sStd (k : Nat) : RoadUser := car 1 (m (-10 + 6 * ki k), m 4) (m 6)

def diag : Vec := (Units.ratio 7 10, Units.ratio 7 10)

/-- The standard pass with extra users, structures and devices at instant k. -/
def passScene (k : Nat) (t : Timestamp) (extra : List RoadUser) (structs : List Structure := [])
    (devs : List Device := []) : Scene :=
  Build.scene t (some 1) ([sStd k, vStopped] ++ extra) (baseStructs ++ structs) devs

def stdTrace (extra : Nat → List RoadUser) (structs : List Structure := [])
    (devs : Nat → List Device := fun _ => []) : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t => passScene k t (extra k) structs (devs k)

/-- `forbid` (violated): v halts with its front 1 m short of crosswalk c while a pedestrian walks across c; s, in the adjacent same-direction lane, comes up from wholly behind v and passes it while the pedestrian is still on c. -/
def forbidTrace : Trace :=
  stdTrace fun k => [walker 3 (m 12, m (-5 + ki k)) Build.north (m 1)]

/-- `permit` (compliant): v halts 1 m short of crosswalk c; no pedestrian is in the scene; s comes up from wholly behind v in the adjacent lane and passes it. -/
def permitTrace : Trace := stdTrace fun _ => []

/-- `idle` (not_applicable): v travels at a constant 8 m/s past crosswalk c, never at rest; s comes up from behind and passes it. -/
def idleTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-15 + 14 * ki k), m 4) (m 14), car 2 (m (8 * ki k), m 0) (m 8) ]
      baseStructs []

/-- `blind` (unknown): As forbid, but whether the pedestrian's footprint overlaps c is not recorded. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): v halted at c while a pedestrian crossed; the pedestrian left c before s, still wholly behind v, began to overtake; s then passes v with c empty throughout the overtaking.
    The pedestrian is on c at k = 0 only (y 9.5, walking north at 2 m/s off the roadway); the last
    observation at which s lies wholly behind v is k = 1. -/
def branch_1Trace : Trace :=
  stdTrace fun k => [walker 3 (m 12, cm (950 + 200 * ki k)) Build.north (m 2)]

/-- `branch_2` (not_applicable): v halted 1 m short of c only at k = 0, while s was still far
    behind; v moves off at 1 m/s from k = 1, before the last observation (k = 2) at which s lies
    wholly behind it; s passes the moving v at k = 5. v was not stopped during the overtaking. -/
def branch_2Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-10 + 6 * ki k), m 4) (m 6)
      , if k == 0 then vStopped else car 2 (cm (600 + 100 * ki k), m 0) (m 1) ]
      baseStructs []

/-- `branch_3` (compliant): v stands 1 m short of the empty crosswalk c through the overtaking and
    moves off (1 m/s) at the very observation, k = 4, at which s completes the pass. -/
def branch_3Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sStd k, if k == 4 then car 2 (m 7, m 0) (m 1) else vStopped ]
      baseStructs []

/-! ### NRS 484B.287(1)(a), (b): a pedestrian on the parking strip outside every crosswalk. -/

/-- The pedestrian stands at x = −100 while vehicle 4 drives along the strip well short of it. -/
def stripComplied (k : Nat) : List RoadUser :=
  [ walker 3 (m (-100), m (-4)) Build.north (m 0)
  , car 4 (m (-130 + 5 * ki k), m (-4)) (m 5) ]

/-- The pedestrian walks west toward vehicle 4, which closes at 10 m/s and brakes to a stop. -/
def stripBroken (k : Nat) : List RoadUser :=
  match k with
  | 0 => [ walker 3 (m (-98), m (-4)) Build.west (m 1), car 4 (m (-112), m (-4)) (m 10) ]
  | 1 => [ walker 3 (cm (-9850), m (-4)) Build.west (m 0), car 4 (m (-105), m (-4)) (m 4) ]
  | _ => [ walker 3 (cm (-9850), m (-4)) Build.west (m 0), car 4 (m (-103), m (-4)) (m 0) ]

/-- `no_effect_1_complied` (compliant): A pedestrian crossing mid-block outside every crosswalk halts for an approaching vehicle; later v halts 1 m short of crosswalk c with no pedestrian on c, and s passes it from behind. -/
def no_effect_1_compliedTrace : Trace := stdTrace stripComplied

/-- `no_effect_1_broken` (compliant): As complied, but the mid-block pedestrian walks on in front of an approaching vehicle, which brakes. -/
def no_effect_1_brokenTrace : Trace := stdTrace stripBroken

/-- `no_effect_2_complied` (compliant): A pedestrian crossing at the point of an overpass halts for an approaching vehicle; later v halts at an empty crosswalk c and s passes it from behind. -/
def no_effect_2_compliedTrace : Trace := stdTrace stripComplied [overpass]

/-- `no_effect_2_broken` (compliant): As complied, but the pedestrian at the overpass point walks on in front of the approaching vehicle. -/
def no_effect_2_brokenTrace : Trace := stdTrace stripBroken [overpass]

/-! ### NRS 484B.287(1)(c): between two intersections under flashing-yellow signals. -/

def signalled : Nat → List Device := fun _ =>
  [ Build.signal 1 [11] [.flashingYellow], Build.signal 2 [12] [.flashingYellow] ]

/-- `no_effect_3_complied` (compliant): Between two signalled intersections a pedestrian crosses within the marked crosswalk and leaves it; later v halts at that empty crosswalk and s passes it from behind.
    The pedestrian walks north across the lanes within marked crosswalk 10 (x −100). -/
def no_effect_3_compliedTrace : Trace :=
  stdTrace (fun k => [walker 3 (m (-100), cm (-100 + 120 * ki k)) Build.north (cm 120)])
    [cw2, xAhead, xBehind] signalled

/-- `no_effect_3_broken` (compliant): Between the same intersections a pedestrian crosses outside the marked crosswalk; v halts at the empty crosswalk and s passes it from behind.
    The pedestrian walks north across the lanes at x −120, on no crosswalk. -/
def no_effect_3_brokenTrace : Trace :=
  stdTrace (fun k => [walker 3 (m (-120), cm (-100 + 120 * ki k)) Build.north (cm 120)])
    [cw2, xAhead, xBehind] signalled

/-! ### NRS 484B.287(1)(d), (e): intersection 14 with marked crosswalk 15. -/

/-- `no_effect_4_complied` (compliant): A pedestrian crosses an intersection along a crosswalk and leaves it; later v halts at another, empty crosswalk and s passes it from behind. -/
def no_effect_4_compliedTrace : Trace :=
  stdTrace (fun k => [walker 3 (m (-48), cm (-400 + 120 * ki k)) Build.north (cm 120)]) [xInt, cwInt]

/-- `no_effect_4_broken` (compliant): A pedestrian crosses the intersection diagonally without authorization, on no crosswalk; v halts at an empty crosswalk c and s passes it from behind. -/
def no_effect_4_brokenTrace : Trace :=
  stdTrace (fun k => [walker 3 (cm (-5600 + 70 * ki k), cm (-500 + 70 * ki k)) diag (m 1)]) [xInt, cwInt]

/-- The diagonal walker entering crosswalk 15 at k = 1 and leaving it at k = 3. -/
def diagWalker (k : Nat) : List RoadUser :=
  [walker 3 (cm (-5150 + 200 * ki k), cm (-300 + 200 * ki k)) diag (cm 283)]

def pedSignal (st : PedSignalState) : Nat → List Device := fun _ =>
  [ { Build.device 1 .pedestrianSignal [] with governsCrossing := some [15], pedState := some st } ]

/-- `no_effect_5_complied` (compliant): At a scramble intersection a pedestrian crosses diagonally within the diagonal crossing under walk and leaves it; later v halts at an empty crosswalk and s passes it from behind. -/
def no_effect_5_compliedTrace : Trace := stdTrace diagWalker [xInt, cwInt] (pedSignal .walk)

/-- `no_effect_5_broken` (compliant): At the same intersection a pedestrian walks a diagonal path outside the marked crossing; v halts at an empty crosswalk c and s passes it from behind.
    Written as the same diagonal walk entering the marked crossing against a steady don't-walk: a
    walk outside every marked crossing is outside NRS 484B.287(1)(e)'s applicability. -/
def no_effect_5_brokenTrace : Trace := stdTrace diagWalker [xInt, cwInt] (pedSignal .dontWalkSteady)

/-! ### NRS 484B.290: a blind pedestrian on the highway. -/

/-- Far from s's path: 21 m to the side of lane B, walking east at 1 m/s. -/
def blindFar (k : Nat) : List RoadUser := [blindWalker 3 (m (20 + ki k), m 25) Build.east (m 1)]
/-- Standing in lane B ahead of s, 0.2 m beyond s's front at k = 4. -/
def blindAhead : Nat → List RoadUser := fun _ => [blindWalker 3 (m 17, m 4) Build.north (m 0)]

/-- `no_effect_6_complied` (compliant): s yields to a pedestrian with a white cane walking on the shoulder; later v halts at an empty crosswalk and s passes it from behind. -/
def no_effect_6_compliedTrace : Trace := stdTrace blindFar

/-- `no_effect_6_broken` (compliant): s drives on toward a pedestrian with a white cane walking on the shoulder without yielding; later v halts at an empty crosswalk and s passes it from behind. -/
def no_effect_6_brokenTrace : Trace := stdTrace blindAhead

/-- `no_effect_7_complied` (compliant): s halts for a pedestrian with a white cane in its path on the shoulder; later v halts at an empty crosswalk and s passes it from behind. -/
def no_effect_7_compliedTrace : Trace := stdTrace blindFar

/-- `no_effect_7_broken` (compliant): s does not halt for a pedestrian with a white cane in its path on the shoulder; later v halts at an empty crosswalk and s passes it from behind. -/
def no_effect_7_brokenTrace : Trace := stdTrace blindAhead

/-- `no_effect_8_complied` (compliant): After halting for a pedestrian with a white cane, s waits until it is clear; later v halts at an empty crosswalk and s passes it from behind. -/
def no_effect_8_compliedTrace : Trace := stdTrace blindFar

/-- s's positions and speeds starting from rest at x = −10: it proceeds at k = 1 (0.4 m/s),
    accelerates to 6 m/s, and passes v at k = 6. -/
def sFromRest (k : Nat) : RoadUser :=
  match k with
  | 0 => car 1 (m (-10), m 4) (m 0)
  | 1 => car 1 (cm (-980), m 4) (cm 40)
  | 2 => car 1 (m (-9), m 4) (m 2)
  | 3 => car 1 (cm (-550), m 4) (m 5)
  | 4 => car 1 (m 0, m 4) (m 6)
  | 5 => car 1 (m 6, m 4) (m 6)
  | _ => car 1 (m 12, m 4) (m 6)

/-- `no_effect_8_broken` (compliant): After halting for a pedestrian with a white cane, s proceeds while it is still ahead; later v halts at an empty crosswalk and s passes it from behind.
    The blind pedestrian stands 0.4 m ahead of s at k = 0 and walks north at 0.8 m/s; at k = 1 s
    proceeds with the pedestrian 0.2 m ahead and still in its path. -/
def no_effect_8_brokenTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sFromRest k, vStopped
      , blindWalker 3 (cm (-680), cm (400 + 80 * ki k)) Build.north (if k == 0 then m 0 else cm 80) ]
      baseStructs []

/-! ### NRS 484B.350: a school crossing guard governing lane B. -/

def guard (ind : HumanIndication) : Device :=
  { Build.device 1 .humanDirection [4] with humanRole := some .schoolCrossingGuard, humanIndication := some ind }

/-- `no_effect_9_complied` (compliant): A school crossing guard governing s's lane directs stop and s halts; later v halts at an empty crosswalk and s passes it from behind.
    s at rest at x −10 under stop for k = 0 … 5; the guard then directs proceed and s drives off
    as in `sFromRest`, passing v at k = 11. -/
def no_effect_9_compliedTrace : Trace :=
  Build.trace 12 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sFromRest (k - 5), vStopped ] baseStructs
      [ guard (if k ≤ 5 then .stop else .proceed) ]

/-- `no_effect_9_broken` (compliant): s drives on against a school crossing guard's stop; later v halts at an empty crosswalk and s passes it from behind.
    s at x = −40 + 6k, 6 m/s, under stop throughout; wholly behind v up to k = 6, passing at k = 9. -/
def no_effect_9_brokenTrace : Trace :=
  Build.trace 10 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m (-40 + 6 * ki k), m 4) (m 6), vStopped ] baseStructs [ guard .stop ]

/-- `no_effect_10_complied` (compliant): After the guard's stop s stays at rest until the highway is clear; later v halts at an empty crosswalk and s passes it from behind. -/
def no_effect_10_compliedTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sFromRest k, vStopped ] baseStructs [ guard (if k == 0 then .stop else .proceed) ]

/-- `no_effect_10_broken` (compliant): After the guard's stop s proceeds while a person is still on the highway; later v halts at an empty crosswalk and s passes it from behind.
    A pedestrian stands on the parking strip at x −30 throughout. -/
def no_effect_10_brokenTrace : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ sFromRest k, vStopped, walker 3 (m (-30), m (-4)) Build.north (m 0) ] baseStructs
      [ guard (if k == 0 then .stop else .proceed) ]

/-- The first and last instants of a trace. -/
def spanOf (τ : Trace) : Option (Timestamp × Timestamp) :=
  match τ.head?, τ.getLast? with
  | some a, some b => some (a.t, b.t)
  | _, _ => none

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_283_1c"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1), ("v", 2)]
    expected := expected
    window := spanOf τ
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .compliant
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

end TrafficSpecWitness.NRS_484B_283_1c
