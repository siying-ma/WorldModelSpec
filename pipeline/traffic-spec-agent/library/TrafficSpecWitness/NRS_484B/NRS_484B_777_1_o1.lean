/-
  Witnesses for NRS_484B_777_1_o1.

  Geometry (every figure is the witness's own and appears nowhere in the rule). World frame +x east,
  +y north. Three scenes, one second apart.
  - Wide roadway (region 10): x −100…100 m, y 0…12 m; right road edge (11) the strip y −0.2…0, left
    road edge (12) the strip y 12…12.2; eastbound lane 13 (y 0…6) and westbound lane 14 (y 6…12),
    each recorded 6 m wide; sidewalk 15 (y −3…−0.2).
  - Narrow roadway (branch_1): roadway 10 y 0…7, edges 11 (y −0.2…0) and 12 (y 7…7.2), lanes 13
    (y 0…3.5) and 14 (y 3.5…7), each recorded 3.5 m wide.
  - A maximum speed limit sign (100) of 15 m/s governs the roadway and both lanes.
  - The rider (track 1) heads east at 5 m/s, at x = 5k m in scene k, half-extents 0.9 × 0.3 m.
    Riding out: y = 3 m (3 m from the right edge). Riding near the edge: y = 0.8 m.
  - The rider's left-turn plan at roadway 10 is declared false in every scene but branch_3's.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_777_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_777_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

/-- A lane over the whole length, between `y0` and `y1`, with its recorded width. -/
def laneR (id : RegionId) (y0 y1 : Q) (dir : Vec) (w : Q) : Structure :=
  let l := Build.lane id [(m (-100), y0), (m 100, y0), (m 100, y1), (m (-100), y1)] dir
  { l with lane := some { (l.lane.getD {}) with width := some w } }

def wideRoad : List Structure :=
  [ Build.rect 10 .roadway (m (-100)) (m 0) (m 100) (m 12)
  , Build.rect 11 .roadEdge (m (-100)) (cm (-20)) (m 100) (m 0)
  , Build.rect 12 .roadEdge (m (-100)) (m 12) (m 100) (cm 1220)
  , laneR 13 (m 0) (m 6) Build.east (m 6)
  , laneR 14 (m 6) (m 12) Build.west (m 6)
  , Build.rect 15 .sidewalk (m (-100)) (m (-3)) (m 100) (cm (-20)) ]

def narrowRoad : List Structure :=
  [ Build.rect 10 .roadway (m (-100)) (m 0) (m 100) (m 7)
  , Build.rect 11 .roadEdge (m (-100)) (cm (-20)) (m 100) (m 0)
  , Build.rect 12 .roadEdge (m (-100)) (m 7) (m 100) (cm 720)
  , laneR 13 (m 0) (cm 350) Build.east (cm 350)
  , laneR 14 (cm 350) (m 7) Build.west (cm 350) ]

def sign (v : Q) : Device := Build.speedLimit 100 [10, 13, 14] v .maximum

def beacon (flashing : Bool) : Device :=
  { Build.device 101 .speedLimitBeacon [10, 13, 14] with flashing := some flashing }

/-- The rider, of class `c`, at lateral position `y`, in scene `k`. -/
def rider (c : RoadUserClass) (k : Nat) (y : Q) : RoadUser :=
  Build.user 1 [c] (m (5 * (k : Int)), y) Build.east (mps 5) (cm 90, cm 30, cm 60)

def car (id : TrackId) (pos : Vec) (h : Vec) (v : Q) : RoadUser :=
  Build.user id [.motorVehicle] pos h v (cm 225, cm 90, cm 75)

def leftTurn (b : Bool) : List DeclaredIntent :=
  [{ vehicle := 1, target := 10, values := [("int.left_turn", b)] }]

def sceneOf (t : Timestamp) (users : List RoadUser) (structs : List Structure) (devs : List Device)
    (turn : Bool := false) : Scene :=
  Build.scene t (some 1) users structs devs (intents := leftTurn turn)

def traceOf (f : Nat → Timestamp → Scene) : Trace := Build.trace 3 0 (Units.seconds 1) f

/-- `forbid` (violated): A bicycle rides alone on a wide-laned roadway well out from the right edge, no posted limit exceeded, no obstruction or road user to its right, no left-turn plan declared, and no other traffic nearby. -/
def forbidTrace : Trace :=
  traceOf fun k t => sceneOf t [rider .bicycle k (m 3)] wideRoad [sign (mps 15)]

/-- `permit` (compliant): The same bicycle rides close to the right edge of the roadway. -/
def permitTrace : Trace :=
  traceOf fun k t => sceneOf t [rider .bicycle k (cm 80)] wideRoad [sign (mps 15)]

/-- `idle` (not_applicable): The bicycle rides on a sidewalk, off any roadway. -/
def idleTrace : Trace :=
  traceOf fun k t => sceneOf t [rider .bicycle k (cm (-150))] wideRoad [sign (mps 15)]

/-- `blind` (unknown): As in forbid, but the roadway's edges are not recorded. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): As in forbid, but the lane the bicycle rides in is narrower than a bicycle and a car need side by side. -/
def branch_1Trace : Trace :=
  traceOf fun k t => sceneOf t [rider .bicycle k (cm 250)] narrowRoad [sign (mps 15)]

/-- `branch_2` (compliant): As in forbid, but a car travels the same way close behind the bicycle at about the bicycle's speed, both under the posted limit. -/
def branch_2Trace : Trace :=
  traceOf fun k t =>
    sceneOf t [rider .bicycle k (m 3), car 2 (m (5 * (k : Int) - 8), m 3) Build.east (mps 5)]
      wideRoad [sign (mps 15)]

/-- `branch_3` (compliant): As in forbid, but the trace declares the rider's plan to turn left off the roadway. -/
def branch_3Trace : Trace :=
  traceOf fun k t => sceneOf t [rider .bicycle k (m 3)] wideRoad [sign (mps 15)] (turn := true)

/-- `branch_4` (compliant): As in forbid, but a parked car stands ahead of the bicycle between it and the right edge. -/
def branch_4Trace : Trace :=
  traceOf fun k t =>
    sceneOf t [rider .bicycle k (m 3), car 2 (m 12, cm 120) Build.west (mps 0)]
      wideRoad [sign (mps 15)]

/-- `branch_5` (violated): As in branch_2, but the posted maximum (beacon flashing) is below both speeds. -/
def branch_5Trace : Trace :=
  traceOf fun k t =>
    sceneOf t [rider .bicycle k (m 3), car 2 (m (5 * (k : Int) - 8), m 3) Build.east (mps 5)]
      wideRoad [sign (Units.mph 10), beacon true]

/-- `branch_6` (compliant): As in branch_5, but the sign's beacon is dark: its limit is not in effect. -/
def branch_6Trace : Trace :=
  traceOf fun k t =>
    sceneOf t [rider .bicycle k (m 3), car 2 (m (5 * (k : Int) - 8), m 3) Build.east (mps 5)]
      wideRoad [sign (Units.mph 10), beacon false]

/-- `branch_7` (violated): As in forbid, but a car ahead travels the same way much faster than the bicycle. -/
def branch_7Trace : Trace :=
  traceOf fun k t =>
    sceneOf t [rider .bicycle k (m 3), car 2 (m (8 + 12 * (k : Int)), m 3) Build.east (mps 12)]
      wideRoad [sign (mps 15)]

/-- `branch_8` (compliant): As in forbid, but debris lies ahead to the right, between the bicycle and the right edge. -/
def branch_8Trace : Trace :=
  traceOf fun k t =>
    sceneOf t [rider .bicycle k (m 3)]
      (wideRoad ++ [{ Build.rect 16 .obstruction (m 14) (m 1) (m 15) (m 2) with obstructionKind := some .debris }])
      [sign (mps 15)]

/-- `branch_9` (violated): As in forbid, with an electric bicycle. -/
def branch_9Trace : Trace :=
  traceOf fun k t => sceneOf t [rider .electricBicycle k (m 3)] wideRoad [sign (mps 15)]

/-- `branch_10` (violated): As in forbid, with an electric scooter. -/
def branch_10Trace : Trace :=
  traceOf fun k t => sceneOf t [rider .electricScooter k (m 3)] wideRoad [sign (mps 15)]

/-- `branch_11` (compliant): As in forbid, but a pedestrian stands ahead to the right, facing across the roadway. -/
def branch_11Trace : Trace :=
  traceOf fun k t =>
    sceneOf t [rider .bicycle k (m 3), Build.user 2 [.pedestrian] (m 12, cm 150) Build.north (mps 0) (cm 25, cm 25, cm 90)]
      wideRoad [sign (mps 15)]

/-- `branch_12` (compliant): As in forbid, but another cyclist stands ahead to the right, facing across the roadway. -/
def branch_12Trace : Trace :=
  traceOf fun k t =>
    sceneOf t [rider .bicycle k (m 3), Build.user 2 [.bicycle] (m 12, cm 150) Build.north (mps 0) (cm 90, cm 30, cm 60)]
      wideRoad [sign (mps 15)]

/-- `branch_13` (violated): As in forbid, with objects and road users that do not impede the right
    side: a parked car ahead-right beyond reach, one behind-right, one ahead in the left lane, a
    pedestrian on the sidewalk, a car travelling the same way far behind, debris in the left lane,
    debris on the sidewalk and debris ahead-right beyond reach. -/
def branch_13Trace : Trace :=
  traceOf fun k t =>
    sceneOf t
      [ rider .bicycle k (m 3)
      , car 2 (m 30, cm 120) Build.west (mps 0)
      , car 3 (m (-12), cm 120) Build.west (mps 0)
      , car 4 (m 12, m 9) Build.west (mps 0)
      , Build.user 5 [.pedestrian] (m 8, cm (-150)) Build.north (mps 0) (cm 25, cm 25, cm 90)
      , car 6 (m (5 * (k : Int) - 60), m 3) Build.east (mps 5) ]
      (wideRoad ++
        [ Build.rect 16 .obstruction (m 10) (m 8) (m 11) (m 9)
        , Build.rect 17 .obstruction (m 8) (m (-2)) (m 9) (m (-1))
        , Build.rect 18 .obstruction (m 40) (m 1) (m 41) (m 2) ])
      [sign (mps 15)]

/-- `branch_14` (violated): As in forbid, but the bicycle rides close to the left edge of the roadway. -/
def branch_14Trace : Trace :=
  traceOf fun k t => sceneOf t [rider .bicycle k (cm 1120)] wideRoad [sign (mps 15)]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_777_1_o1"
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
  , witness "blind" blindTrace (.unknown []) ["st.road_edge"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .compliant
  , witness "branch_4" branch_4Trace .compliant
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .compliant
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .compliant
  , witness "branch_12" branch_12Trace .compliant
  , witness "branch_13" branch_13Trace .violated
  , witness "branch_14" branch_14Trace .violated ]

end TrafficSpecWitness.NRS_484B_777_1_o1
