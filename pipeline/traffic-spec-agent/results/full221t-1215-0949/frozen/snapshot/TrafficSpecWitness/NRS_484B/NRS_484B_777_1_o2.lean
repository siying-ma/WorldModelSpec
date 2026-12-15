/-
  Witnesses for NRS_484B_777_1_o2.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
  - roadway 10: x ∈ [-50, 100], y ∈ [0, 8]; right road edge 13: a strip y ∈ [-0.1, 0] along it;
    lane 11 (right, y ∈ [0, 4.5], width 4.5 m unless stated), lane 12 (left, y ∈ [4.5, 8], width 3.5 m).
  - the rider (track 1, a bicycle unless stated) heads east at 5 m/s, half-extent 0.9 × 0.25 m, at
    x = -1, 0, 1 over three instants 0.2 s apart, centred at y = 0.6 (body 0.35 – 0.85) near the edge.
  - the parked car (track 2): at rest, doors closed, centred at (0, -1.05), half-extent 2.25 × 0.9 m,
    beyond the right road edge (body y -1.95 – -0.15): the rider passes it 0.5 m clear (door zone).
  - the fast car (track 3): east at 12 m/s in the left lane, y = 6.25, from x = 3 (nearby traffic
    the rider is not commensurate with: 5 < 12 − margin).
  - every scene declares int.left_turn false for the rider at the roadway, unless stated.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_777_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_777_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def step : Q := Units.milliseconds 200

/-- Position along x of a body starting at `x0` cm moving `v` cm per step, at step k. -/
def xAt (x0 v : Int) (k : Nat) : Q := cm (x0 + v * Int.ofNat k)

def rider (cls : RoadUserClass) (y : Q) (k : Nat) : RoadUser :=
  Build.user 1 [cls] (xAt (-100) 100 k, y) Build.east (Units.metresPerSecond 5) (cm 90, cm 25, cm 80)

def doorsShut (u : RoadUser) : RoadUser := Build.withSignals u fun g => { g with doorsOpen := some [] }

def parkedCar (x0 : Int) : RoadUser :=
  doorsShut (Build.user 2 [.motorVehicle] (cm x0, cm (-105)) Build.east Q.zero (cm 225, cm 90, cm 75))

def fastCar (x0 : Int) (k : Nat) : RoadUser :=
  Build.user 3 [.motorVehicle] (xAt x0 240 k, cm 625) Build.east (Units.metresPerSecond 12) (cm 225, cm 90, cm 75)

def withWidth (st : Structure) (w : Q) : Structure :=
  { st with lane := st.lane.map fun li => { li with width := some w } }

def roadway : Structure := Build.rect 10 .roadway (m (-50)) (m 0) (m 100) (m 8)
def roadEdge : Structure := Build.rect 13 .roadEdge (m (-50)) (cm (-10)) (m 100) (m 0)
def laneA (w : Int) : Structure :=
  withWidth (Build.lane 11 [(m (-50), m 0), (m 100, m 0), (m 100, cm 450), (m (-50), cm 450)] Build.east
    (left := some 12)) (cm w)
def laneB : Structure :=
  withWidth (Build.lane 12 [(m (-50), cm 450), (m 100, cm 450), (m 100, m 8), (m (-50), m 8)] Build.east
    (right := some 11)) (cm 350)

def structuresW (laneWidth : Int := 450) (extra : List Structure := []) : List Structure :=
  [roadway, roadEdge, laneA laneWidth, laneB] ++ extra

def intentOf (v : Bool) : DeclaredIntent := { vehicle := 1, target := 10, values := [("int.left_turn", v)] }

def mkTrace (users : Nat → List RoadUser) (structs : List Structure := structuresW)
    (devices : List Device := []) (leftTurn : Bool := false) : Trace :=
  Build.trace 3 0 step fun k t =>
    Build.scene t (some 1) (users k) structs devices (intents := [intentOf leftTurn])

/-- The forbid users: the rider near the edge, the parked car, the fast car. -/
def forbidUsers (cls : RoadUserClass := .bicycle) (extra : Nat → List RoadUser := fun _ => []) :
    Nat → List RoadUser :=
  fun k => [rider cls (cm 60) k, parkedCar 0, fastCar 300 k] ++ extra k

/-- `forbid` (violated): A bicycle rides past a parked car on a roadway, within the door zone of the car, no exception holding. -/
def forbidTrace : Trace := mkTrace (forbidUsers)

/-- `permit` (compliant): The bicycle rides past the parked car clear of its door zone. -/
def permitTrace : Trace :=
  mkTrace fun k => [rider .bicycle (cm 160) k, parkedCar 0, fastCar 300 k]

/-- `idle` (not_applicable): The bicycle rides along the roadway with no vehicle beside it. -/
def idleTrace : Trace :=
  mkTrace fun k => [rider .bicycle (cm 60) k, parkedCar 2500, fastCar 300 k]

/-- `blind` (unknown): As in forbid, but the gap between the bicycle and the car is not observed. -/
def blindTrace : Trace := mkTrace (forbidUsers)

/-- `branch_1` (violated): A bicycle rides past a slower car moving its way, within the door zone of the car, no exception holding. -/
def branch_1Trace : Trace :=
  mkTrace fun k =>
    [ rider .bicycle (cm 60) k
    , doorsShut (Build.user 2 [.motorVehicle] (xAt 0 40 k, cm 200) Build.east (Units.metresPerSecond 2)
        (cm 225, cm 90, cm 75))
    , fastCar 300 k ]

/-- `branch_2` (compliant): As in forbid, but the lane is narrower than a bicycle and a car need side by side. -/
def branch_2Trace : Trace := mkTrace (forbidUsers) (structuresW (laneWidth := 400))

/-- `branch_3` (compliant): As in forbid, with a pedestrian walking ahead of the rider on its right,
    between it and the road edge, within reach. -/
def branch_3Trace : Trace :=
  mkTrace (forbidUsers (extra := fun k =>
    [Build.user 4 [.pedestrian] (xAt 400 20 k, cm 30) Build.east (Units.metresPerSecond 1) (cm 25, cm 25, cm 90)]))

/-- `branch_4` (compliant): As in forbid, with another bicycle ahead of the rider on its right,
    between it and the road edge, within reach. -/
def branch_4Trace : Trace :=
  mkTrace (forbidUsers (extra := fun k =>
    [Build.user 4 [.bicycle] (xAt 400 60 k, cm 30) Build.east (Units.metresPerSecond 3) (cm 90, cm 25, cm 80)]))

/-- `branch_5` (compliant): As in forbid, with a motorcycle stopped ahead of the rider on its right,
    between it and the road edge, within reach. -/
def branch_5Trace : Trace :=
  mkTrace (forbidUsers (extra := fun _ =>
    [doorsShut (Build.user 4 [.motorcycle] (m 8, cm 30) Build.east Q.zero (cm 110, cm 25, cm 70))]))

/-- `branch_6` (violated): As in forbid, with one pedestrian on the rider's right behind it and another
    on its right ahead beyond reach: neither impedes access. -/
def branch_6Trace : Trace :=
  mkTrace (forbidUsers (extra := fun k =>
    [ Build.user 4 [.pedestrian] (xAt (-700) 20 k, cm 30) Build.east (Units.metresPerSecond 1) (cm 25, cm 25, cm 90)
    , Build.user 5 [.pedestrian] (xAt 2400 20 k, cm 30) Build.east (Units.metresPerSecond 1) (cm 25, cm 25, cm 90) ]))

/-- `branch_7` (compliant): As in forbid, with debris lying ahead on the rider's right, between it and
    the road edge, within reach. -/
def branch_7Trace : Trace :=
  mkTrace (forbidUsers)
    (structuresW (extra := [{ Build.rect 14 .obstruction (m 6) (cm 10) (m 7) (cm 30) with
      obstructionKind := some .debris }]))

def maxSign (mphValue : Nat) : Device := Build.speedLimit 50 [10] (Units.mph mphValue) .maximum
def beacon (on : Bool) : Device := { Build.device 51 .speedLimitBeacon [10] with flashing := some on }

/-- The users of the speed witnesses: the fast car far ahead, beyond nearby reach, so the parked
    car is the only nearby traffic. -/
def farUsers : Nat → List RoadUser := fun k => [rider .bicycle (cm 60) k, parkedCar 0, fastCar 4000 k]

/-- `branch_8` (compliant): As in forbid, but the fast car is far ahead, and the rider keeps below the
    posted maximum (beacon flashing): a lawful speed commensurate with the nearby traffic. -/
def branch_8Trace : Trace := mkTrace farUsers (devices := [maxSign 25, beacon true])

/-- `branch_9` (violated): As in branch_8, but the posted maximum in effect (beacon flashing) is below
    the rider's speed. -/
def branch_9Trace : Trace := mkTrace farUsers (devices := [maxSign 10, beacon true])

/-- `branch_10` (compliant): As in branch_9, but the beacon is dark, so the lower maximum is not in
    effect. -/
def branch_10Trace : Trace := mkTrace farUsers (devices := [maxSign 10, beacon false])

/-- `branch_11` (compliant): As in forbid, but the rider has declared it is preparing to turn left. -/
def branch_11Trace : Trace := mkTrace (forbidUsers) (leftTurn := true)

/-- `branch_12` (violated): As in forbid, the rider on an electric scooter. -/
def branch_12Trace : Trace := mkTrace (forbidUsers (cls := .electricScooter))

/-- `branch_13` (violated): As in forbid, the rider on an electric bicycle. -/
def branch_13Trace : Trace := mkTrace (forbidUsers (cls := .electricBicycle))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_777_1_o2"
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
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent", "rel.longitudinal_overlap"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .compliant
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .compliant
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .violated
  , witness "branch_13" branch_13Trace .violated ]

end TrafficSpecWitness.NRS_484B_777_1_o2
