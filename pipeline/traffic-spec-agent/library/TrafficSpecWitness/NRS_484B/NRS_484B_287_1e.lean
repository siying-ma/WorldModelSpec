/-
  Witnesses for NRS_484B_287_1e.

  Geometry (metres, +x east, +y north; every figure is the witness's own):
  - highway 1: the square (-50,-50)–(50,50), so every body is on a highway;
  - intersection 2: the square (-10,-10)–(10,10);
  - diagonal crosswalk 3: the band |y − x| ≤ 2 between x + y = −16 and x + y = 16, corners
    (-9,-7), (-7,-9), (9,7), (7,9); marked (unmarked in branch_8);
  - approach lanes entering 2: 10 eastbound (x −40…−10, y −10…0), 11 westbound (x 10…40, y 0…10),
    12 northbound (x 0…10, y −40…−10), 13 southbound (x −10…0, y 10…40);
  - lane 14: a channelised slip lane (x 30…40, y 30…40) with direction (3,4), recorded as entering
    no intersection;
  - idle: intersection 2 with only the east-west approaches 10 and 11, and an ordinary marked
    crosswalk 5 across the west leg inside it (x −10…−7, y −10…10);
  - branch_7: a mid-block marked crosswalk 4 (x −34…−26, y −6…2) outside the intersection.
  The diagonal walker (track 1, half extent 0.3 × 0.3 × 0.9) heads (20/29, 21/29) — 43.6° from
  east, cosine 0.69 with the east-west axis and 0.72 with the north-south one: neither along
  (≥ 0.87) nor across (≤ 0.26) any approach lane — at 1.45 m/s, i.e. velocity (1, 1.05) m/s, from
  (-11,-11) at t = 0 s; it reaches the intersection at 1 s and enters crosswalk 3 at 3 s.
  The vehicle (track 2, half extent 2.25 × 0.9 × 0.75) is a motor vehicle beside the blind walker
  (offset (1.092, −1.04), a 0.31 m gap to its body) or right behind it (0.5 m gap).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_287_1e
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_287_1e

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mm (n : Int) : Q := Units.millimetres n

-- Binders ↦ tracks: s ↦ 1

def sighted : List RoadUserClass := [.pedestrian]
def blindPed : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)
def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The diagonal heading, a unit vector (20, 21, 29). -/
def diagHeading : Vec := (Units.ratio 20 29, Units.ratio 21 29)
def diagSpeed : Q := Units.micrometresPerSecond 1450000

/-- The diagonal walker's position at instant k: (-11 + k, -11 + 1.05 k). -/
def diagPos (k : Nat) : Vec := (cm (-1100 + 100 * (k : Int)), cm (-1100 + 105 * (k : Int)))

def diagWalker (cls : List RoadUserClass) (k : Nat) : RoadUser :=
  Build.user 1 cls (diagPos k) diagHeading diagSpeed pedExtent

def crosswalk (id : RegionId) (boundary : List Vec) (marked : Bool) : Structure :=
  { Build.region id .crosswalk boundary with marked := some marked }

def highway : Structure := Build.rect 1 .highway (m (-50)) (m (-50)) (m 50) (m 50)
def intersection : Structure := Build.rect 2 .intersection (m (-10)) (m (-10)) (m 10) (m 10)
def diagCrosswalk (marked : Bool) : Structure :=
  crosswalk 3 [(m (-9), m (-7)), (m (-7), m (-9)), (m 9, m 7), (m 7, m 9)] marked

def box (x0 y0 x1 y1 : Int) : List Vec := [(m x0, m y0), (m x1, m y0), (m x1, m y1), (m x0, m y1)]

def lane10 : Structure := Build.lane 10 (box (-40) (-10) (-10) 0) Build.east (enters := some 2)
def lane11 : Structure := Build.lane 11 (box 10 0 40 10) Build.west (enters := some 2)
def lane12 : Structure := Build.lane 12 (box 0 (-40) 10 (-10)) Build.north (enters := some 2)
def lane13 : Structure := Build.lane 13 (box (-10) 10 0 40) Build.south (enters := some 2)
def slipLane : Structure := Build.lane 14 (box 30 30 40 40) (m 3, m 4) (entersNone := true)

def diagStructures (marked : Bool := true) : List Structure :=
  [highway, intersection, diagCrosswalk marked, lane10, lane11, lane12, lane13, slipLane]

/-- A pedestrian head directing crossing on the crosswalks `on`. -/
def pedHead (on : List RegionId) (st : PedSignalState) : Device :=
  { Build.device 1 .pedestrianSignal [] with governsCrossing := some on, pedState := some st }

/-- A traffic signal head governing lane 10 and directing crossing on the crosswalks `on`. -/
def trafficHead (on : List RegionId) (ind : SignalIndication) : Device :=
  { Build.signal 2 [10] [ind] with governsCrossing := some on }

/-- The diagonal walker through the standard intersection, with the devices of instant k. -/
def diagTrace (n : Nat) (cls : List RoadUserClass) (devs : Nat → List Device)
    (others : Nat → List RoadUser := fun _ => []) (marked : Bool := true) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (diagWalker cls k :: others k) (diagStructures marked) (devs k)

/-- `forbid` (violated): At an intersection with a marked diagonal crosswalk directed by a pedestrian signal head, a sighted pedestrian steps diagonally into the crosswalk while the head displays dont_walk_steady. -/
def forbidTrace : Trace :=
  diagTrace 5 sighted fun _ => [pedHead [3] .dontWalkSteady]

/-- `permit` (compliant): The same pedestrian enters the diagonal crosswalk while the head directing it displays walk, and keeps crossing as it begins to flash. -/
def permitTrace : Trace :=
  diagTrace 5 sighted fun k => [pedHead [3] (if k ≤ 3 then .walk else .dontWalkFlashing)]

/-- `idle` (not_applicable): A pedestrian crosses one leg of the intersection at right angles to its lanes, within the ordinary marked crosswalk. -/
def idleTrace : Trace :=
  Build.trace 4 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (cm (-850), cm (-1200 + 150 * (k : Int))) Build.north
          (Units.micrometresPerSecond 1500000) pedExtent ]
      [ highway, intersection, crosswalk 5 (box (-10) (-10) (-7) 10) true, lane10, lane11 ]
      [ pedHead [5] .walk ]

/-- `blind` (unknown): As in forbid, but the state of the pedestrian signal head directing the diagonal crosswalk is not observed at the entry. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): A pedestrian enters a marked diagonal crosswalk that no signal head is recorded as directing: no device pertaining to the movement gives an instruction, and the duty is met. -/
def branch_1Trace : Trace :=
  diagTrace 5 sighted fun _ => [pedHead [] .dontWalkSteady, trafficHead [] .circularRed]

/-- The vehicle beside the walker, 0.31 m off its side, keeping pace with it. -/
def besideOffset : Vec := (mm 1092, mm (-1040))
def carBeside (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (Geom.vadd (diagPos k) besideOffset) diagHeading diagSpeed carExtent

/-- `branch_2` (not_applicable): A blind pedestrian enters the diagonal crosswalk against a dont_walk_steady head while a vehicle approaches it: NRS_484B_290_o1 applies with this pedestrian as its protected person, so the exception lifts the duty. -/
def branch_2Trace : Trace :=
  diagTrace 5 blindPed (fun _ => [pedHead [3] .dontWalkSteady]) (fun k => [carBeside k])

/-- The vehicle right behind the walker on its course, 0.5 m from it. -/
def carBehind (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (Geom.vsub (diagPos k) (cm 210, mm 2205)) diagHeading diagSpeed carExtent

/-- `no_effect_1_target` (not_applicable): A blind pedestrian on the diagonal crosswalk lies in a vehicle's path ahead within the encounter reach: NRS_484B_290_o2 applies, this node does not. -/
def no_effect_1_targetTrace : Trace :=
  diagTrace 5 blindPed (fun _ => [pedHead [3] .dontWalkSteady]) (fun k => [carBehind k])

/-- `no_effect_1_node` (violated): A sighted pedestrian enters the diagonal crosswalk against dont_walk_steady with no vehicle near: this node applies, NRS_484B_290_o2 does not. -/
def no_effect_1_nodeTrace : Trace :=
  diagTrace 5 sighted fun _ => [pedHead [3] .dontWalkSteady]

/-- The vehicle halted beside the walker's course for the first two instants, then moving on. -/
def carHaltedThenOn (k : Nat) : RoadUser :=
  if k ≤ 1 then
    Build.user 2 [.motorVehicle] (Geom.vadd (diagPos 1) besideOffset) diagHeading Q.zero carExtent
  else carBeside k

/-- `no_effect_2_target` (not_applicable): A vehicle that halted for a blind pedestrian on the diagonal crosswalk moves on: NRS_484B_290_o3 applies, this node does not. -/
def no_effect_2_targetTrace : Trace :=
  diagTrace 5 blindPed (fun _ => [pedHead [3] .dontWalkSteady]) (fun k => [carHaltedThenOn k])

/-- `no_effect_2_node` (compliant): A sighted pedestrian enters the diagonal crosswalk on walk: this node applies, NRS_484B_290_o3 does not. -/
def no_effect_2_nodeTrace : Trace :=
  diagTrace 5 sighted fun _ => [pedHead [3] .walk]

/-- `branch_3` (violated): a traffic signal head directing crossing on the diagonal crosswalk shows
    circular_red as the pedestrian steps in; no pedestrian head. -/
def branch_3Trace : Trace :=
  diagTrace 5 sighted fun _ => [trafficHead [3] .circularRed]

/-- `branch_4` (compliant): the pedestrian head directing the diagonal crosswalk shows walk and the
    traffic signal head directing it shows circular_green as the pedestrian steps in. -/
def branch_4Trace : Trace :=
  diagTrace 5 sighted fun _ => [pedHead [3] .walk, trafficHead [3] .circularGreen]

/-- `branch_5` (not_applicable): in the diagonal crosswalk the pedestrian walks nearly parallel to
    the north-south lanes (heading (5,12)/13): it moves along them, not diagonally. -/
def branch_5Trace : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (cm (-700 + 50 * (k : Int)), cm (-1200 + 120 * (k : Int)))
          (Units.ratio 5 13, Units.ratio 12 13) (Units.micrometresPerSecond 1300000) pedExtent ]
      (diagStructures) [ pedHead [3] .dontWalkSteady ]

/-- `branch_6` (not_applicable): the pedestrian stands at rest in the diagonal crosswalk while the
    head shows dont_walk_steady. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _ t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (cm (-750), cm (-750)) diagHeading Q.zero pedExtent ]
      (diagStructures) [ pedHead [3] .dontWalkSteady ]

/-- `branch_7` (not_applicable): the pedestrian crosses diagonally a marked mid-block crosswalk away
    from the intersection against a dont_walk_steady head. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (cm (-3500 + 100 * (k : Int)), cm (-700 + 105 * (k : Int)))
          diagHeading diagSpeed pedExtent ]
      (diagStructures ++ [crosswalk 4 (box (-34) (-6) (-26) 2) true])
      [ pedHead [4] .dontWalkSteady ]

/-- `branch_8` (not_applicable): the diagonal crosswalk is not marked; the pedestrian steps in
    against dont_walk_steady. -/
def branch_8Trace : Trace :=
  diagTrace 5 sighted (fun _ => [pedHead [3] .dontWalkSteady]) (marked := false)

/-- `branch_9` (not_applicable): the pedestrian walks diagonally through the intersection outside
    any crosswalk while the diagonal crosswalk's head shows dont_walk_steady. -/
def branch_9Trace : Trace :=
  Build.trace 5 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 sighted (cm (-1100 + 100 * (k : Int)), cm (-600 + 105 * (k : Int)))
          diagHeading diagSpeed pedExtent ]
      (diagStructures) [ pedHead [3] .dontWalkSteady ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_287_1e"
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
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .violated
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable
  , witness "no_effect_2_node" no_effect_2_nodeTrace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .notApplicable
  , witness "branch_7" branch_7Trace .notApplicable
  , witness "branch_8" branch_8Trace .notApplicable
  , witness "branch_9" branch_9Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_287_1e
