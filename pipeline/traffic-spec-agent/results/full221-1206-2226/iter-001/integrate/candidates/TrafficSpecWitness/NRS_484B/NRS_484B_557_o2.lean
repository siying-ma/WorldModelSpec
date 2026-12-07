/-
  Witnesses for NRS_484B_557_o2.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - highway 30: the square x, y ∈ [-60, 60] m;
  - lane 10: x ∈ [0, 4] m, y ∈ [-40, 40] m, direction north, on highway 30, governed by stop
    sign 40;
  - railroad crossing 20: x ∈ [-20, 24] m, y ∈ [0, 3] m, on highway 30 (its nearest rail at y = 0);
  - car (track 1, motor vehicle): centre at x = 2, heading north, half-length 2 m, half-width 1 m;
    its front is at y + 2, so at y = -11 its body is 9 m (about 29.5 ft) from the crossing, inside
    the band 15 ft (4.572 m) to 50 ft (15.24 m);
  - train (track 2, rail vehicle): centre at y = 1.5 on the crossing line, heading east, 15 m/s.
  Instants every 1 s from t = 0. With the car at (2, y) at 4 m/s and the train at
  x = 2 − 15·(1.5 − y)/4, both centres meet at (2, 1.5): closest approach distance 0 m (below the
  2.5 m clearance) within the 3 s horizon.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_557_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_557_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneStr : Structure :=
  { Build.lane 10 [(m 0, m (-40)), (m 4, m (-40)), (m 4, m 40), (m 0, m 40)] Build.north
    with ways := some [30] }

def crossingStr : Structure :=
  { Build.rect 20 .railwayCrossing (m (-20)) (m 0) (m 24) (m 3)
    with crossingKind := some .railroad, ways := some [30] }

def highwayStr : Structure := Build.rect 30 .highway (m (-60)) (m (-60)) (m 60) (m 60)

def stopSign : Device := Build.sign 40 .stopSign [10]

/-- The car: centre (2, y) heading north at `v`. -/
def car (y : Q) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 2, y) Build.north v (m 2, m 1, cm 75)

/-- The train: centre (x, 1.5) heading east at `v`. -/
def train (x : Q) (v : Q) : RoadUser :=
  Build.user 2 [.railVehicle] (x, cm 150) Build.east v (m 10, cm 150, m 2)

def sceneAt (t : Timestamp) (users : List RoadUser) : Scene :=
  Build.scene t (some 1) users [laneStr, crossingStr, highwayStr] [stopSign]

/-- `forbid` (violated): A car halts 30 ft from the nearest rail on a lane governed by a stop sign, then moves onto the crossing while a train 40 m away approaches at 15 m/s, closing to within 1 m centre distance in 2 s. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sceneAt t [car (m (-11)) (m 0), train (m (-43)) (m 15)]
    | 1 => sceneAt t [car (cm (-650)) (m 4), train (m (-28)) (m 15)]
    | _ => sceneAt t [car (cm (-250)) (m 4), train (m (-13)) (m 15)]

/-- `permit` (compliant): The car halts 30 ft from the nearest rail, waits until no train or vehicle approaches, then crosses. -/
def permitTrace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    let tx : Q := m (30 + 15 * (k : Int))   -- the train is past the crossing, moving away
    match k with
    | 0 => sceneAt t [car (m (-11)) (m 0), train tx (m 15)]
    | 1 => sceneAt t [car (cm (-650)) (m 4), train tx (m 15)]
    | 2 => sceneAt t [car (cm (-250)) (m 4), train tx (m 15)]
    | 3 => sceneAt t [car (cm 150) (m 4), train tx (m 15)]
    | _ => sceneAt t [car (cm 550) (m 4), train tx (m 15)]

/-- `idle` (not_applicable): The car is at rest 30 ft from the nearest rail on the governed lane and has not moved since. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneAt t [car (m (-11)) (m 0), train (m (-43 + 15 * (k : Int))) (m 15)]

/-- `blind` (unknown): As forbid, but the car's speed is not observed. -/
def blindTrace : Trace :=
  Build.masked (Build.manifest ["kin.speed"]) forbidTrace

/-- `branch_1` (not_applicable): The car crosses without ever having been at rest within 15 to 50 ft of the rail (the stop duty of the sibling node is breached; this duty never arises). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sceneAt t [car (cm (-1050)) (m 4), train (m (-43)) (m 15)]
    | 1 => sceneAt t [car (cm (-650)) (m 4), train (m (-28)) (m 15)]
    | _ => sceneAt t [car (cm (-250)) (m 4), train (m (-13)) (m 15)]

/-- `branch_2` (violated): the car halts in the band, then is on the crossing (its reference point
    inside it) when a train arrives, closing to about 1.5 m centre distance in about 1.5 s; before
    that the train stood far off. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sceneAt t [car (m (-11)) (m 0), train (m (-60)) (m 0)]
    | 1 => sceneAt t [car (m (-3)) (m 3), train (m (-60)) (m 0)]
    | _ => sceneAt t [car (cm 150) (m 1), train (m (-20)) (m 15)]

/-- `branch_3` (not_applicable): the car halts 2.5 m (about 8 ft, under 15 ft) from the crossing,
    then moves into the path of the train. -/
def branch_3Trace : Trace :=
  Build.trace 2 0 (Units.seconds 1) fun k t =>
    match k with
    | 0 => sceneAt t [car (cm (-450)) (m 0), train (m (-28)) (m 15)]
    | _ => sceneAt t [car (cm (-250)) (m 4), train (m (-13)) (m 15)]

/-- `branch_4` (not_applicable): the car halts 16.5 m (about 54 ft, over 50 ft) from the crossing,
    then drives on into the path of the train. -/
def branch_4Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    let tr := train (m (-73 + 15 * (k : Int))) (m 15)
    match k with
    | 0 => sceneAt t [car (cm (-1850)) (m 0), tr]
    | 1 => sceneAt t [car (cm (-1450)) (m 4), tr]
    | 2 => sceneAt t [car (cm (-1050)) (m 4), tr]
    | 3 => sceneAt t [car (cm (-650)) (m 4), tr]
    | _ => sceneAt t [car (cm (-250)) (m 4), tr]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (lastT : Timestamp := 2000) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_557_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, lastT)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant (lastT := 4000)
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable (lastT := 1000)
  , witness "branch_4" branch_4Trace .notApplicable (lastT := 4000) ]

end TrafficSpecWitness.NRS_484B_557_o2
