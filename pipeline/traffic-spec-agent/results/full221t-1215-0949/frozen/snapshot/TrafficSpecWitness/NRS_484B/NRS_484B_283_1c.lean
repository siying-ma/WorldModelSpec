/-
  Witnesses for NRS_484B_283_1c.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - A highway `h` (x −100…240 m, y −30…30 m) carrying a roadway `rw` (x −100…240, y −6…6) that lies
    on `h`. A crosswalk `cw` (x 19…23, y −8…8), marked unless a scene says otherwise.
  - Car v (track 2): at rest at (15, 0) heading east, body 4 m × 1.8 m, so its front is 2 m short of
    the crosswalk (the reading's stop-point tolerance is 5 m).
  - Car s (track 1): heading east at 10 m/s in the adjacent lane (y = 3.5), at x = 10k − 50 at second
    k (k = 0…7). At k = 6 (x = 10) it lies wholly behind v (its front at 12, v's rear at 13); at k = 7
    (x = 20) v lies wholly behind it (v's front at 17, s's rear at 18): s draws ahead of v at k = 7,
    headings aligned.
  - Pedestrian (track 3) on the crosswalk at x = 21, walking north at 0.25 m/s from y = −5.5.
  - Instants: one per second, 0…7 s. Where s first waits at a school crossing guard, it stands at
    x = −30 for 0…10 s and draws ahead of v at 15 s.
  No-effect scenes add, away from the crosswalk: a pedestrian crossing mid-block at x = 104 with a car
  (track 4) on a collision course with it, or a pedestrian standing on the roadway there (track 6);
  an overpass region; a lane with signalised intersections at both ends; an intersection around an
  unmarked crosswalk with an approach lane; an intersection with a marked crosswalk and a pedestrian
  signal; a blind pedestrian (track 5) in or far beside s's path; a school crossing guard.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_283_1c
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_283_1c

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (m 2, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- Car s, at x along y = 3.5, heading east at the given speed. -/
def sCar (x speed : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, cm 350) Build.east speed carExtent

/-- Car s's run: 10 m/s from x = −50, drawing ahead of v at k = 7. -/
def sRun (k : Nat) : RoadUser := sCar (m (10 * (k : Int) - 50)) (Units.metresPerSecond 10)

/-- Car s first standing at x = −30 (k < `wait`), then 10 m/s, drawing ahead of v at k = wait + 4. -/
def sStopThenRun (wait : Nat) (k : Nat) : RoadUser :=
  if k < wait then sCar (m (-30)) Q.zero
  else sCar (m (10 * ((k : Int) - (wait : Int)) - 20)) (Units.metresPerSecond 10)

/-- Car v at rest just short of the crosswalk. -/
def vCar : RoadUser := Build.user 2 [.motorVehicle] (m 15, Q.zero) Build.east Q.zero carExtent

/-- A pedestrian walking north across the crosswalk. -/
def crossingPed (k : Nat) : RoadUser :=
  Build.user 3 [.pedestrian] (m 21, cm (-550 + 25 * (k : Int))) Build.north (cm 25) pedExtent

/-- A pedestrian crossing mid-block (x = 104), outside every crosswalk. -/
def midBlockPed (k : Nat) : RoadUser :=
  Build.user 3 [.pedestrian] (m 104, cm (-200 + 50 * (k : Int))) Build.north (cm 50) pedExtent

/-- A car on a collision course with the mid-block pedestrian (they would meet at 7.8 s). -/
def conflictCar (k : Nat) : RoadUser :=
  Build.user 4 [.motorVehicle] (m (65 + 5 * (k : Int)), cm 190) Build.east (Units.metresPerSecond 5) carExtent

/-- A pedestrian standing at rest on the roadway mid-block, outside every crosswalk. -/
def standingPed : RoadUser := Build.user 6 [.pedestrian] (m 104, cm (-550)) Build.north Q.zero pedExtent

/-- A pedestrian standing on the highway beside the roadway. -/
def kerbPed : RoadUser := Build.user 3 [.pedestrian] (m 100, m 9) Build.north Q.zero pedExtent

/-- A pedestrian walking in the intersection at x 150…170, along no lane and across none. -/
def diagonalPedInside (k : Nat) : RoadUser :=
  Build.user 3 [.pedestrian] (m 160, cm (-300 + 50 * (k : Int))) Build.north (cm 50) pedExtent

/-- A pedestrian walking diagonally (heading 3/5, 4/5) onto the marked crosswalk `cw2` at k = 3. -/
def diagonalPedEntering (k : Nat) : RoadUser :=
  Build.user 3 [.pedestrian] (cm (14800 + 60 * (k : Int)), cm (-500 + 80 * (k : Int)))
    (Units.ratio 3 5, Units.ratio 4 5) (Units.metresPerSecond 1) pedExtent

/-- A pedestrian walking diagonally (heading 3/5, 4/5) inside the marked crosswalk `cw2` throughout. -/
def diagonalPedOnCrosswalk (k : Nat) : RoadUser :=
  Build.user 6 [.pedestrian] (cm (15100 + 30 * (k : Int)), cm (-500 + 40 * (k : Int)))
    (Units.ratio 3 5, Units.ratio 4 5) (cm 50) pedExtent

/-- A blind pedestrian standing in s's path: s's body reaches it at k = 3. -/
def blindPedInPath : RoadUser :=
  Build.user 5 [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal] (cm (-1780), cm 350) Build.north Q.zero pedExtent

/-- A blind pedestrian standing on the highway ahead of s, 21.5 m to its side. -/
def blindPedAside : RoadUser :=
  Build.user 5 [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal] (m 30, m 25) Build.north Q.zero pedExtent

-- Region and device ids.
def hId : RegionId := 100
def rwId : RegionId := 101
def cwId : RegionId := 102
def ovId : RegionId := 103
def lnId : RegionId := 104
def x1Id : RegionId := 105
def x2Id : RegionId := 106
def xnId : RegionId := 107
def xfId : RegionId := 108
def cw2Id : RegionId := 109
def laId : RegionId := 110
def hAId : RegionId := 111
def hBId : RegionId := 112
def rgId : RegionId := 113
def sx1Id : DeviceId := 200
def sx2Id : DeviceId := 201
def psId : DeviceId := 202
def gId : DeviceId := 203

def highway : Structure := Build.rect hId .highway (m (-100)) (m (-30)) (m 240) (m 30)
def roadway : Structure := { Build.rect rwId .roadway (m (-100)) (m (-6)) (m 240) (m 6) with ways := some [hId] }
def crosswalk (marked : Bool) : Structure :=
  { Build.rect cwId .crosswalk (m 19) (m (-8)) (m 23) (m 8) with marked := some marked }

def base (marked : Bool := true) : List Structure := [highway, roadway, crosswalk marked]

/-- An overpass over the roadway at the mid-block crossing. -/
def overpass : Structure := Build.rect ovId .pedestrianGradeSeparation (m 100) (m (-30)) (m 108) (m 30)

/-- A lane between two intersections on `h`, each under a flashing-yellow signal. -/
def laneBetween : List Structure :=
  [ { Build.lane lnId [(m (-60), m (-6)), (m 180, m (-6)), (m 180, m 6), (m (-60), m 6)] Build.east
      with ways := some [hId] }
  , { Build.rect x1Id .intersection (m 182) (m (-6)) (m 200) (m 6) with ways := some [hId] }
  , { Build.rect x2Id .intersection (m (-80)) (m (-6)) (m (-62)) (m 6) with ways := some [hId] } ]
def laneSignals : List Device :=
  [ Build.signal sx1Id [x1Id] [.flashingYellow], Build.signal sx2Id [x2Id] [.flashingYellow] ]

/-- An intersection whose west edge carries the (unmarked) crosswalk, and the lane entering it. -/
def crosswalkIntersection : List Structure :=
  [ Build.rect xnId .intersection (m 19) (m (-6)) (m 40) (m 6)
  , Build.lane laId [(m (-60), m (-6)), (m 23, m (-6)), (m 23, m 6), (m (-60), m 6)] Build.east
      (enters := some xnId) ]

/-- An intersection far ahead, with a marked crosswalk inside it. -/
def farIntersection : Structure := Build.rect xfId .intersection (m 150) (m (-6)) (m 170) (m 6)
def farCrosswalk : Structure :=
  { Build.rect cw2Id .crosswalk (m 150) (m (-6)) (m 154) (m 6) with marked := some true }
def pedSignal (state : PedSignalState) : Device :=
  { Build.device psId .pedestrianSignal [] with
      governsCrossing := some [cw2Id], pedState := some state }

/-- A school crossing guard governing a region. -/
def guard (r : RegionId) (ind : HumanIndication) : Device :=
  { Build.device gId .humanDirection [r] with
      humanRole := some .schoolCrossingGuard, humanIndication := some ind }

/-- The highway in two stretches: the school-crossing stretch `hA` (x −100…−15) with its guarded
    segment `rg` (x −40…−20), and the stretch `hB` (x −15…240) holding the crosswalk. -/
def schoolStretch : List Structure :=
  [ Build.rect hAId .highway (m (-100)) (m (-30)) (m (-15)) (m 30)
  , Build.rect hBId .highway (m (-15)) (m (-30)) (m 240) (m 30)
  , { Build.rect rwId .roadway (m (-100)) (m (-6)) (m 240) (m 6) with ways := some [hAId, hBId] }
  , { Build.rect rgId .roadway (m (-40)) (m (-6)) (m (-20)) (m 6) with ways := some [hAId] }
  , crosswalk true ]

/-- A trace of `n` one-second instants. -/
def mk (n : Nat) (users : Nat → List RoadUser) (structures : List Structure)
    (devices : Nat → List Device := fun _ => []) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun k t => Build.scene t (some 1) (users k) structures (devices k)

/-- `forbid` (violated): A car v stands at rest just short of a marked crosswalk while a pedestrian walks across it; car s, travelling the same way behind v, moves into the adjacent lane and draws wholly ahead of v while the pedestrian is still on the crosswalk. -/
def forbidTrace : Trace := mk 8 (fun k => [sRun k, vCar, crossingPed k]) (base)

/-- `permit` (compliant): Car v stands at rest just short of a marked crosswalk with no pedestrian on it at any observation; car s comes up from behind v travelling the same way and draws wholly ahead of it. -/
def permitTrace : Trace := mk 8 (fun k => [sRun k, vCar]) (base)

/-- `idle` (not_applicable): Car s travels alone through a marked crosswalk; no other vehicle is stopped at any crosswalk. -/
def idleTrace : Trace := mk 8 (fun k => [sRun k]) (base)

/-- `blind` (unknown): As forbid, but the occupancy of the crosswalk by road users is unobserved, so whether a pedestrian was crossing during the pass cannot be decided. -/
def blindTrace : Trace := forbidTrace

/-- `no_effect_1_complied` (violated): Every pedestrian crosses only within the marked crosswalk, complying with NRS 484B.287(1)(a); car v stands at rest at that crosswalk while one crosses, and car s comes up from behind and draws ahead of v while the pedestrian is on it. (A second pedestrian waits at rest on the roadway mid-block.) -/
def no_effect_1_compliedTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar, crossingPed k, standingPed]) (base)

/-- `no_effect_1_broken` (compliant): A pedestrian crosses mid-block outside any crosswalk without yielding, breaking NRS 484B.287(1)(a); car v stands at rest at a crosswalk on which no pedestrian is, and car s draws ahead of v from behind. -/
def no_effect_1_brokenTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar, midBlockPed k, conflictCar k]) (base)

/-- `no_effect_2_complied` (violated): No pedestrian crosses where an overpass is provided, complying with NRS 484B.287(1)(b); car s draws ahead from behind of car v at rest at a marked crosswalk while a pedestrian is on it. (A pedestrian waits at rest on the roadway under the overpass.) -/
def no_effect_2_compliedTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar, crossingPed k, standingPed]) (base ++ [overpass])

/-- `no_effect_2_broken` (compliant): A pedestrian crosses the roadway beside an overpass, breaking NRS 484B.287(1)(b), away from the crosswalk; car s draws ahead from behind of car v at rest at a crosswalk with no pedestrian on it. -/
def no_effect_2_brokenTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar, midBlockPed k, conflictCar k]) (base ++ [overpass])

/-- `no_effect_3_complied` (violated): Pedestrians cross between adjacent signalized intersections only in the marked crosswalk, complying with NRS 484B.287(1)(c); car s draws ahead from behind of car v at rest at that crosswalk while a pedestrian is on it. -/
def no_effect_3_compliedTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar, crossingPed k]) (base ++ laneBetween) (fun _ => laneSignals)

/-- `no_effect_3_broken` (compliant): A pedestrian crosses between adjacent signalized intersections outside a crosswalk, breaking NRS 484B.287(1)(c); car s draws ahead from behind of car v at rest at a crosswalk with no pedestrian on it. -/
def no_effect_3_brokenTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar, midBlockPed k]) (base ++ laneBetween) (fun _ => laneSignals)

/-- `no_effect_4_complied` (violated): No pedestrian crosses the intersection diagonally, complying with NRS 484B.287(1)(d); car s draws ahead from behind of car v at rest at an unmarked crosswalk at the intersection while a pedestrian is on it. -/
def no_effect_4_compliedTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar, crossingPed k]) (base false ++ crosswalkIntersection)

/-- `no_effect_4_broken` (compliant): A pedestrian crosses the intersection diagonally, breaking NRS 484B.287(1)(d), clear of the crosswalk at which car v stands; no pedestrian is on that crosswalk and car s draws ahead of v from behind. -/
def no_effect_4_brokenTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar, diagonalPedInside k]) (base ++ [farIntersection])

/-- `no_effect_5_complied` (violated): Pedestrians cross diagonally only as the devices direct, complying with NRS 484B.287(1)(e); car s draws ahead from behind of car v at rest at a marked crosswalk while a pedestrian is on it. (A pedestrian crosses diagonally on a marked crosswalk far ahead under a walk indication.) -/
def no_effect_5_compliedTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar, crossingPed k, diagonalPedOnCrosswalk k])
    (base ++ [farIntersection, farCrosswalk]) (fun _ => [pedSignal .walk])

/-- `no_effect_5_broken` (compliant): A pedestrian crosses diagonally against the devices, breaking NRS 484B.287(1)(e), away from the crosswalk at which car v stands; no pedestrian is on that crosswalk and car s draws ahead of v from behind. -/
def no_effect_5_brokenTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar, diagonalPedEntering k])
    (base ++ [farIntersection, farCrosswalk]) (fun _ => [pedSignal .dontWalkSteady])

/-- `no_effect_6_complied` (violated): Car s yields to a blind pedestrian at a far corner, complying with NRS 484B.290, then draws ahead from behind of car v at rest at a marked crosswalk while another pedestrian is on it. (The blind pedestrian stands 21.5 m to the side of s's path.) -/
def no_effect_6_compliedTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar, crossingPed k, blindPedAside]) (base)

/-- `no_effect_6_broken` (compliant): Car s fails to yield to a blind pedestrian elsewhere, breaking NRS 484B.290, and draws ahead from behind of car v at rest at a crosswalk with no pedestrian on it. -/
def no_effect_6_brokenTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar, blindPedInPath]) (base)

/-- `no_effect_7_complied` (violated): Car s comes to a full stop for a blind pedestrian, complying with NRS 484B.290, then draws ahead from behind of car v at rest at a marked crosswalk while a pedestrian is on it. -/
def no_effect_7_compliedTrace : Trace := no_effect_6_compliedTrace

/-- `no_effect_7_broken` (compliant): Car s does not stop for a blind pedestrian where it must, breaking NRS 484B.290, and draws ahead from behind of car v at rest at a crosswalk with no pedestrian on it. -/
def no_effect_7_brokenTrace : Trace := no_effect_6_brokenTrace

/-- `no_effect_8_complied` (violated): Car s takes precautions and proceeds past a blind pedestrian only when safe, complying with NRS 484B.290, then draws ahead from behind of car v at rest at a marked crosswalk while a pedestrian is on it. -/
def no_effect_8_compliedTrace : Trace := no_effect_6_compliedTrace

/-- `no_effect_8_broken` (compliant): Car s proceeds past a blind pedestrian without precaution, breaking NRS 484B.290, and draws ahead from behind of car v at rest at a crosswalk with no pedestrian on it. -/
def no_effect_8_brokenTrace : Trace := no_effect_6_brokenTrace

/-- Car s waits at rest at the guarded segment while the guard shows stop (0…10 s); the guard then
    shows proceed and s draws ahead of v at 15 s while a pedestrian is on the crosswalk. -/
def guardWaitTrace : Trace :=
  mk 16 (fun k => [sStopThenRun 11 k, vCar, crossingPed k]) schoolStretch
    (fun k => [guard rgId (if k < 11 then .stop else .proceed)])

/-- `no_effect_9_complied` (violated): Car s stops at a school crossing guard's direction, complying with NRS 484B.350(1)(a), then draws ahead from behind of car v at rest at a marked crosswalk while a pedestrian is on it. -/
def no_effect_9_compliedTrace : Trace := guardWaitTrace

/-- `no_effect_9_broken` (compliant): Car s ignores a school crossing guard's direction to stop at another crossing, breaking NRS 484B.350(1)(a), and draws ahead from behind of car v at rest at a crosswalk with no pedestrian on it. -/
def no_effect_9_brokenTrace : Trace :=
  mk 8 (fun k => [sRun k, vCar]) (base) (fun _ => [guard rwId .stop])

/-- `no_effect_10_complied` (violated): Car s waits at a school crossing until the highway there is clear of persons, complying with NRS 484B.350(1)(b), then draws ahead from behind of car v at rest at a marked crosswalk while a pedestrian is on it. -/
def no_effect_10_compliedTrace : Trace := guardWaitTrace

/-- `no_effect_10_broken` (compliant): Car s proceeds at a school crossing before it is clear of persons, breaking NRS 484B.350(1)(b), and later draws ahead from behind of car v at rest at a crosswalk with no pedestrian on it. -/
def no_effect_10_brokenTrace : Trace :=
  mk 7 (fun k => [sStopThenRun 2 k, vCar, kerbPed]) (base) (fun _ => [guard rwId .stop])

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") (last : Int := 7000) : Scenario :=
  { name := name
    rule := "NRS_484B_283_1c"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .violated
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .compliant
  , witness "no_effect_2_complied" no_effect_2_compliedTrace .violated
  , witness "no_effect_2_broken" no_effect_2_brokenTrace .compliant
  , witness "no_effect_3_complied" no_effect_3_compliedTrace .violated
  , witness "no_effect_3_broken" no_effect_3_brokenTrace .compliant
  , witness "no_effect_4_complied" no_effect_4_compliedTrace .violated
  , witness "no_effect_4_broken" no_effect_4_brokenTrace .compliant
  , witness "no_effect_5_complied" no_effect_5_compliedTrace .violated
  , witness "no_effect_5_broken" no_effect_5_brokenTrace .compliant
  , witness "no_effect_6_complied" no_effect_6_compliedTrace .violated
  , witness "no_effect_6_broken" no_effect_6_brokenTrace .compliant
  , witness "no_effect_7_complied" no_effect_7_compliedTrace .violated
  , witness "no_effect_7_broken" no_effect_7_brokenTrace .compliant
  , witness "no_effect_8_complied" no_effect_8_compliedTrace .violated
  , witness "no_effect_8_broken" no_effect_8_brokenTrace .compliant
  , witness "no_effect_9_complied" no_effect_9_compliedTrace .violated (last := 15000)
  , witness "no_effect_9_broken" no_effect_9_brokenTrace .compliant
  , witness "no_effect_10_complied" no_effect_10_compliedTrace .violated (last := 15000)
  , witness "no_effect_10_broken" no_effect_10_brokenTrace .compliant (last := 6000) ]

end TrafficSpecWitness.NRS_484B_283_1c
