/-
  Witnesses for NRS_484B_413_3.

  Geometry: one eastbound lane (region 10), x from −100 m to 300 m, y from 0 to 4 m, direction
  east. s (track 1, a motor vehicle, half-extent 2.25 × 0.9 × 0.75 m) drives along y = 2 m; the
  following road user (track 2) keeps 15 m behind s's reference point in the same lane, heading
  east at s's speed. Observations 1 s apart.

  Stop profile (8 observations): s cruises at 10 m/s, brakes at 2 m/s² from the observation at
  1 s (below the reading's sudden deceleration, above its resolution), and is at rest from 6 s
  on, its sampled acceleration reading zero at rest. The stop is the observation at 6 s.

  Sudden profile (4 observations): s cruises at 20 m/s and brakes at 5 m/s² (above the sudden
  deceleration) at one observation; branch_2 and branch_5 have a mild 1 m/s² slowing first.

  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_413_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_413_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n
def mps2 (n : Int) : Q := Units.metresPerSecondSq n

-- Binders ↦ tracks: s ↦ 1; the following road user is track 2.

/-- One observation of s: position along the lane, speed, longitudinal acceleration, brake lamps,
    arm signal. -/
structure Step where
  x : Q
  v : Q
  a : Q
  lamp : Option Bool
  hand : Option HandSignal

def rest : Step := { x := m 0, v := m 0, a := m 0, lamp := some false, hand := some .noSignal }

def theLane : Structure :=
  Build.lane 10 [(m (-100), m 0), (m 300, m 0), (m 300, m 4), (m (-100), m 4)] Build.east

def carBody : Q × Q × Q := (cm 225, cm 90, cm 75)
def bikeBody : Q × Q × Q := (cm 90, cm 30, cm 75)

def sUser (st : Step) : RoadUser :=
  Build.withSignals
    (Build.withKin (Build.user 1 [.motorVehicle] (st.x, m 2) Build.east st.v carBody)
      fun k => { k with accelLongitudinal := some st.a })
    fun g => { g with brakeLamp := st.lamp, handSignal := st.hand }

def follower (cls : List RoadUserClass) (body : Q × Q × Q) (st : Step) : RoadUser :=
  Build.user 2 cls (Q.sub st.x (m 15), m 2) Build.east st.v body

/-- A trace of s following `steps`, with a follower of the given classes, or none. -/
def build (steps : List Step) (follow : Option (List RoadUserClass × (Q × Q × Q))) : Trace :=
  Build.trace steps.length 0 (Units.seconds 1) fun k t =>
    let st := steps.getD k rest
    let others := match follow with
      | some (cls, body) => [follower cls body st]
      | none => []
    Build.scene t (some 1) (sUser st :: others) [theLane] []

def car : Option (List RoadUserClass × (Q × Q × Q)) := some ([.motorVehicle], carBody)

/-- The stop profile, with the brake lamps and the arm signal per observation. -/
def stopSteps (lamp : Nat → Bool) (hand : Nat → HandSignal) : List Step :=
  [ { x := m 0,  v := mps 10, a := mps2 0,    lamp := some (lamp 0), hand := some (hand 0) }
  , { x := m 10, v := mps 10, a := mps2 (-2), lamp := some (lamp 1), hand := some (hand 1) }
  , { x := m 19, v := mps 8,  a := mps2 (-2), lamp := some (lamp 2), hand := some (hand 2) }
  , { x := m 26, v := mps 6,  a := mps2 (-2), lamp := some (lamp 3), hand := some (hand 3) }
  , { x := m 31, v := mps 4,  a := mps2 (-2), lamp := some (lamp 4), hand := some (hand 4) }
  , { x := m 34, v := mps 2,  a := mps2 (-2), lamp := some (lamp 5), hand := some (hand 5) }
  , { x := m 35, v := mps 0,  a := mps2 0,    lamp := some (lamp 6), hand := some (hand 6) }
  , { x := m 35, v := mps 0,  a := mps2 0,    lamp := some (lamp 7), hand := some (hand 7) } ]

def noLamp : Nat → Bool := fun _ => false
def noHand : Nat → HandSignal := fun _ => .noSignal

/-- `forbid` (violated): s, a vehicle, decelerates at 2 m/s^2 from 10 m/s to rest in its lane with its brake lamps off and sig.hand_signal no_signal; vehicle t follows s in the same lane 15 m behind. -/
def forbidTrace : Trace := build (stopSteps noLamp noHand) car

/-- `permit` (compliant): Same deceleration to rest with t following; s's brake lamps are lit from the first observation of the deceleration. -/
def permitTrace : Trace := build (stopSteps (fun k => k ≥ 1) noHand) car

/-- `idle` (not_applicable): s decelerates to rest with brake lamps off and no other road user in the scene. -/
def idleTrace : Trace := build (stopSteps noLamp noHand) none

/-- `blind` (unknown): s decelerates to rest with t following; sig.brake_lamp is not observed and the hand signal is no_signal. -/
def blindTrace : Trace := build (stopSteps noLamp noHand) car

/-- `branch_1` (violated): s, moving at 20 m/s with t following, brakes at 5 m/s^2 for 1 s (a sudden decrease) without coming to rest, brake lamps off, hand signal no_signal. -/
def branch_1Trace : Trace :=
  build
    [ { x := m 0,     v := mps 20, a := mps2 0,    lamp := some false, hand := some .noSignal }
    , { x := m 20,    v := mps 20, a := mps2 (-5), lamp := some false, hand := some .noSignal }
    , { x := cm 3750, v := mps 15, a := mps2 0,    lamp := some false, hand := some .noSignal }
    , { x := cm 5250, v := mps 15, a := mps2 0,    lamp := some false, hand := some .noSignal } ]
    car

/-- `branch_2` (compliant): s brakes suddenly at 5 m/s^2 with t following and gives the stop_or_slow hand signal at the onset of the slowing, its brake lamps unlit. (The arm signal is shown at the onset of a mild slowing, 1 m/s², and withdrawn at the sudden braking that follows.) -/
def branch_2Trace : Trace :=
  build
    [ { x := m 0,     v := mps 20, a := mps2 0,    lamp := some false, hand := some .noSignal }
    , { x := m 20,    v := mps 20, a := mps2 (-1), lamp := some false, hand := some .stopOrSlow }
    , { x := cm 3950, v := mps 19, a := mps2 (-5), lamp := some false, hand := some .noSignal }
    , { x := m 56,    v := mps 14, a := mps2 0,    lamp := some false, hand := some .noSignal } ]
    car

/-- `branch_3` (compliant): the stop profile with t following; s gives the stop_or_slow arm
    signal at the onset of its braking only, brake lamps unlit, and slows at every observation
    up to the one before the stop. -/
def branch_3Trace : Trace :=
  build (stopSteps noLamp (fun k => if k == 1 then .stopOrSlow else .noSignal)) car

/-- `branch_4` (compliant): the stop profile with t following; s's brake lamps are lit throughout
    the braking and go out at the observation it comes to rest. -/
def branch_4Trace : Trace :=
  build (stopSteps (fun k => k ≥ 1 && k ≤ 5) noHand) car

/-- `branch_5` (violated): s gives the stop_or_slow arm signal at the onset of a mild slowing,
    then coasts (no slowing) for one observation, then brakes suddenly without a signal: the
    signal was not given first of this slowing. -/
def branch_5Trace : Trace :=
  build
    [ { x := m 0,     v := mps 20, a := mps2 0,    lamp := some false, hand := some .noSignal }
    , { x := m 20,    v := mps 20, a := mps2 (-1), lamp := some false, hand := some .stopOrSlow }
    , { x := cm 3950, v := mps 19, a := mps2 0,    lamp := some false, hand := some .noSignal }
    , { x := cm 5850, v := mps 19, a := mps2 (-5), lamp := some false, hand := some .noSignal }
    , { x := m 76,    v := mps 14, a := mps2 0,    lamp := some false, hand := some .noSignal } ]
    car

/-- `branch_6` (not_applicable): the stop profile without any signal, the road user immediately
    to the rear being a bicycle, not a vehicle of the aggregate. -/
def branch_6Trace : Trace := build (stopSteps noLamp noHand) (some ([.bicycle], bikeBody))

def witness (name : String) (τ : Trace) (expected : Verdict) (last : Nat)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_413_3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, last * 1000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated 7
  , witness "permit" permitTrace .compliant 7
  , witness "idle" idleTrace .notApplicable 7
  , witness "blind" blindTrace (.unknown []) 7 ["sig.brake_lamp"]
  , witness "branch_1" branch_1Trace .violated 3
  , witness "branch_2" branch_2Trace .compliant 3
  , witness "branch_3" branch_3Trace .compliant 7
  , witness "branch_4" branch_4Trace .compliant 7
  , witness "branch_5" branch_5Trace .violated 4
  , witness "branch_6" branch_6Trace .notApplicable 7 ]

end TrafficSpecWitness.NRS_484B_413_3
