/-
  Witnesses for NRS_484B_267_2e.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - One-direction road (`threeLanes`): three eastbound lanes 3.5 m wide from x = −50 m to 400 m,
    L0 (id 10, y 7–10.5, ordinal 1), L1 (id 11, y 3.5–7, ordinal 2), L2 (id 12, y 0–3.5,
    ordinal 3), left to right looking east; `twoLanes` keeps L1 (ordinal 1) and L2 (ordinal 2).
  - Two-way road (`twoWay`): a highway (id 20) carrying eastbound E1 (id 21, ordinal 1) and E2
    (id 22, ordinal 2) and one westbound lane W1 (id 23, ordinal 1) north of E1, every lane on
    the highway; variants put a 1 m median (id 25) or a 2.5 m centre turn lane (id 26) between
    E1 and W1.
  - s (track 1), a car 4.5 m × 1.8 m, eastbound at 15 m/s from x = 0; e (track 2), 6 m × 2.2 m,
    with a lit red flashing front lamp, eastbound at 10 m/s from x = 40 m in L2 (closest approach
    at 8 s, 3.5 m apart), at rest at x = 60 m, or westbound at 10 m/s from x = 250 m.
  - 12 observations 1 s apart (0–11 s); every witness speaks about 8–11 s, where the window of
    p.pull_over_time (8 s) behind lies within the recording.
  - Daylight, dry, visibility 2000 m unless a branch says otherwise. At 15 m/s the required gap is
    47.5 m dry, 55.6 m wet, 97.5 m on ice.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_267_2e
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_267_2e

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- An axis-aligned rectangle. -/
def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- A position along x at instant k: base + rate·k metres. -/
def xAt (base rate : Int) (k : Nat) : Q := m (base + rate * (k : Int))

def threeLanes : List Structure :=
  [ Build.lane 10 (box (m (-50)) (cm 700) (m 400) (cm 1050)) Build.east none (some 11) (some 1) (some 3)
  , Build.lane 11 (box (m (-50)) (cm 350) (m 400) (cm 700)) Build.east (some 10) (some 12) (some 2) (some 3)
  , Build.lane 12 (box (m (-50)) (cm 0) (m 400) (cm 350)) Build.east (some 11) none (some 3) (some 3) ]

def twoLanes : List Structure :=
  [ Build.lane 11 (box (m (-50)) (cm 350) (m 400) (cm 700)) Build.east none (some 12) (some 1) (some 2)
  , Build.lane 12 (box (m (-50)) (cm 0) (m 400) (cm 350)) Build.east (some 11) none (some 2) (some 2) ]

/-- Two-way highway: E2 below E1 (E1's top at `e1Top` cm), W1 from `w1Bottom` cm, and the
    structures `between` (a median or centre turn lane between E1 and W1, or another road). -/
def twoWay (e1Top w1Bottom : Int) (between : List Structure) : List Structure :=
  [ Build.rect 20 .highway (m (-50)) (cm (-100)) (m 400) (cm (w1Bottom + 350))
  , { Build.lane 21 (box (m (-50)) (cm (e1Top - 350)) (m 400) (cm e1Top)) Build.east none (some 22) (some 1) (some 2)
      with ways := some [20] }
  , { Build.lane 22 (box (m (-50)) (cm (e1Top - 700)) (m 400) (cm (e1Top - 350))) Build.east (some 21) none (some 2) (some 2)
      with ways := some [20] }
  , { Build.lane 23 (box (m (-50)) (cm w1Bottom) (m 400) (cm (w1Bottom + 350))) Build.west none none (some 1) (some 1)
      with ways := some [20] } ] ++ between

def redFront : WarningLamp := { colour := .red, mode := .flashing, facing := .front }

def env0 : Env :=
  { darkness := some false, precipitation := some false, wetRoad := some false, iceOrSnow := some false
    visibility := some (m 2000) }

/-- s, the car, at (x, y) heading east at 15 m/s. -/
def car (x y : Q) : RoadUser := Build.user 1 [.motorVehicle] (x, y) Build.east (mps 15) (cm 225, cm 90, cm 75)

/-- e, an emergency vehicle, with the lamps given. -/
def ev (x y : Q) (h : Vec) (v : Q) (lamps : List WarningLamp) : RoadUser :=
  Build.withSignals (Build.user 2 [.emergencyVehicle] (x, y) h v (m 3, cm 110, cm 150))
    fun sg => { sg with warningLamps := some lamps }

/-- e eastbound in L2 at 10 m/s from 40 m ahead of s. -/
def evAhead (k : Nat) (y : Q := cm 175) (lamps : List WarningLamp := [redFront]) : RoadUser :=
  ev (xAt 40 10 k) y Build.east (mps 10) lamps

/-- A trace of 12 observations 1 s apart. -/
def road (structs : List Structure) (users : Nat → List RoadUser) (devices : List Device := [])
    (env : Env := env0) (rels : List MeasuredRelation := []) : Trace :=
  Build.trace 12 0 (Units.seconds 1) fun k t =>
    Build.withRelations (Build.scene t (some 1) (users k) structs devices (env := env)) rels

/-- `forbid` (violated): Three lanes L0, L1, L2 of one direction left to right on a dry clear road in daylight; e, listed ru.emergency_vehicle with a lit flashing red front lamp, moves at 10 m/s in L2; s, a car, moves at 15 m/s in L1 from 40 m behind and stays in L1 for longer than p.pull_over_time; L0 is empty. -/
def forbidTrace : Trace :=
  road threeLanes fun k => [car (xAt 0 15 k) (cm 525), evAhead k]

/-- `permit` (compliant): The same approach, but s moves into L0 within p.pull_over_time and stays there. -/
def permitTrace : Trace :=
  road threeLanes fun k =>
    [car (xAt 0 15 k) (if k ≤ 1 then cm 525 else if k = 2 then cm 700 else cm 875), evAhead k]

/-- `idle` (not_applicable): e moves in L2 with no warning lamp lit. -/
def idleTrace : Trace :=
  road threeLanes fun k => [car (xAt 0 15 k) (cm 525), evAhead k (lamps := [])]

/-- `blind` (unknown): As forbid, but the lane adjacency relations of the lanes are not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): As forbid, but a vehicle occupies L0 4 m beside s throughout: changing lanes is unsafe. -/
def branch_1Trace : Trace :=
  road threeLanes fun k =>
    [ car (xAt 0 15 k) (cm 525), evAhead k
    , Build.user 3 [.motorVehicle] (xAt 0 15 k, cm 925) Build.east (mps 15) (cm 225, cm 90, cm 75) ]

/-- `branch_2` (compliant): Only two lanes L1 and L2 of the direction: no non-adjacent lane is possible. -/
def branch_2Trace : Trace :=
  road twoLanes fun k => [car (xAt 0 15 k) (cm 525), evAhead k]

/-- `branch_3` (not_applicable): As forbid, but a police officer directs traffic in L1, s's lane. -/
def branch_3Trace : Trace :=
  road threeLanes (fun k => [car (xAt 0 15 k) (cm 525), evAhead k])
    (devices := [{ Build.device 30 .humanDirection [11] with
                    humanRole := some .policeOfficer, humanIndication := some .proceed }])

/-- `branch_4` (violated): As forbid, but e is an official vehicle of a regulatory agency, not an emergency vehicle. -/
def branch_4Trace : Trace :=
  road threeLanes fun k =>
    [ car (xAt 0 15 k) (cm 525)
    , { Build.withSignals (Build.user 2 [.officialVehicle, .motorVehicle] (xAt 40 10 k, cm 175) Build.east (mps 10)
            (m 3, cm 110, cm 150)) (fun sg => { sg with warningLamps := some [redFront] })
        with officialKind := some .regulatoryAgency } ]

/-- e at rest in L2 at x = 60 m with the signals given, visible from s. -/
def evStanding (ti : TurnIndicatorState) (hs : HandSignal) : RoadUser :=
  Build.withSignals (ev (m 60) (cm 175) Build.east (mps 0) [redFront])
    fun sg => { sg with turnIndicator := some ti, handSignal := some hs }

def seen : List MeasuredRelation := [Build.relation 1 2 (fun r => { r with visible := some true })]

/-- `branch_5` (violated): e stands in L2 showing a lit left turn indicator, visible from s, which passes it in L1 and stays there. -/
def branch_5Trace : Trace :=
  road threeLanes (fun k => [car (xAt 0 15 k) (cm 525), evStanding .left .noSignal]) (rels := seen)

/-- `branch_6` (violated): As branch_5, but e's driver gives a left hand signal and no indicator is lit. -/
def branch_6Trace : Trace :=
  road threeLanes (fun k => [car (xAt 0 15 k) (cm 525), evStanding .off .left]) (rels := seen)

/-- e westbound at 10 m/s from x = 250 m. -/
def evOncoming (k : Nat) (y : Q) : RoadUser := ev (xAt 250 (-10) k) y Build.west (mps 10) [redFront]

/-- `branch_7` (violated): Two-way highway, no median: s eastbound in E1 (leftmost) stays beside e westbound in W1 (leftmost) across the centre; E2 is free. -/
def branch_7Trace : Trace :=
  road (twoWay 700 700 []) fun k => [car (xAt 0 15 k) (cm 525), evOncoming k (cm 875)]

/-- `branch_8` (compliant): As branch_7, but a 1 m median lies between E1 and W1: the lanes are not adjacent. -/
def branch_8Trace : Trace :=
  road (twoWay 700 800 [{ Build.rect 25 .medianOrDivider (m (-50)) (cm 700) (m 400) (cm 800) with ways := some [20] }])
    fun k => [car (xAt 0 15 k) (cm 525), evOncoming k (cm 975)]

/-- `branch_9` (compliant): As branch_7, but a 2.5 m centre turn lane lies between E1 and W1: the lanes are not adjacent. -/
def branch_9Trace : Trace :=
  road (twoWay 600 850 [{ Build.rect 26 .centreTurnLane (m (-50)) (cm 600) (m 400) (cm 850) with ways := some [20] }])
    fun k => [car (xAt 0 15 k) (cm 500), evOncoming k (cm 970)]

/-- `branch_10` (compliant): As forbid, but at night on ice: s's stopping distance (97.5 m) exceeds what its headlamps show. -/
def branch_10Trace : Trace :=
  road threeLanes (fun k => [car (xAt 0 15 k) (cm 525), evAhead k])
    (env := { env0 with darkness := some true, iceOrSnow := some true })

/-- `branch_11` (compliant): As forbid, but on a wet road in fog with 52 m visibility, below the wet stopping distance (55.6 m). -/
def branch_11Trace : Trace :=
  road threeLanes (fun k => [car (xAt 0 15 k) (cm 525), evAhead k])
    (env := { env0 with wetRoad := some true, visibility := some (m 52) })

/-- `branch_12` (violated): s drives astride the line between L1 and L0 throughout, its footprint on L1 beside e's lane; e keeps to the right of L2. -/
def branch_12Trace : Trace :=
  road threeLanes fun k => [car (xAt 0 15 k) (cm 700), evAhead k (y := cm 225)]

/-- `branch_13` (compliant): Two-way highway, no median: s drives astride the line between E1 and E2
    beside e oncoming in W1, a car 10 m ahead of s in E2; E2 is unsafe to move into and E1, the
    other lane beside s, lies across the centre next to e's lane: no non-adjacent lane is possible.
    A separate road 30 m to the north (highway 40) has its own median and centre turn lane. -/
def branch_13Trace : Trace :=
  road (twoWay 700 700
      [ Build.rect 40 .highway (m (-50)) (m 30) (m 400) (m 50)
      , { Build.rect 25 .medianOrDivider (m (-50)) (m 35) (m 400) (m 36) with ways := some [40] }
      , { Build.rect 26 .centreTurnLane (m (-50)) (m 40) (m 400) (cm 4250) with ways := some [40] } ]) fun k =>
    [ car (xAt 0 15 k) (cm 350), evOncoming k (cm 820)
    , Build.user 3 [.motorVehicle] (xAt 10 15 k, cm 175) Build.east (mps 15) (cm 225, cm 90, cm 75) ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_267_2e"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (8000, 11000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.lane_adjacency"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .compliant
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .compliant ]

end TrafficSpecWitness.NRS_484B_267_2e
