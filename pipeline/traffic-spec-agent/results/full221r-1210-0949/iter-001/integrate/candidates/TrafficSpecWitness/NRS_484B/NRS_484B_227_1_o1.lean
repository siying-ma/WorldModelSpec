/-
  Witnesses for NRS_484B_227_1_o1.

  Geometry (the witness's own figures): a highway region 100 spans x ∈ [-100, 100], y ∈ [-20, 20].
  The south roadway 21 (y ∈ [-10, -2]) carries lane 11 eastbound; the north roadway 22
  (y ∈ [2, 10]) carries lane 12 westbound; a median 30 (y ∈ [-2, 2]) lies between them. Every part
  records that it lies on highway 100. The car (track 1, motor vehicle, half-extent 2 m × 1 m)
  rides the south lane at y = -6, moving 12 m/s, its position advancing 12 m per 1 s step from
  x = 0. Instants 0, 1000, 2000 ms.

  forbid: westbound on the eastbound lane, median present.        → violated
  permit: eastbound on the eastbound lane.                         → compliant
  idle:   westbound on the eastbound lane, no median on the highway. → not applicable
  blind:  as forbid, lane direction masked.                          → unknown
  branch_1: roadways without lane regions, each carrying a direction; the car westbound on the
            eastbound roadway.                                       → violated (the roadway leaf)
  branch_2: the car at rest on the eastbound lane facing west.       → not applicable (driven)
  branch_3: the car westbound inside an intersection region across the highway (x ∈ [-40, 40]).
                                                                     → not applicable (f6)
  branch_4: the car westbound at y = -2, its footprint over the lane and a median whose opening
            attribute holds (a crossover).                          → not applicable (f6)
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_227_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hwyId : RegionId := 100

def hwy : Structure := Build.rect hwyId .highway (m (-100)) (m (-20)) (m 100) (m 20)

def box (y0 y1 : Int) : List Vec :=
  [(m (-100), m y0), (m 100, m y0), (m 100, m y1), (m (-100), m y1)]

def laneS : Structure := { Build.lane 11 (box (-10) (-2)) Build.east with ways := some [hwyId] }
def laneN : Structure := { Build.lane 12 (box 2 10) Build.west with ways := some [hwyId] }

def roadS : Structure :=
  { Build.rect 21 .roadway (m (-100)) (m (-10)) (m 100) (m (-2)) with ways := some [hwyId] }
def roadN : Structure :=
  { Build.rect 22 .roadway (m (-100)) (m 2) (m 100) (m 10) with ways := some [hwyId] }

/-- Roadways written without lane regions, each carrying its direction. -/
def roadSDir : Structure := { roadS with lane := some { direction := some Build.east } }
def roadNDir : Structure := { roadN with lane := some { direction := some Build.west } }

def median (opening : Bool) : Structure :=
  { Build.rect 30 .medianOrDivider (m (-100)) (m (-2)) (m 100) (m 2) with
    ways := some [hwyId], opening := some opening }

def intersection : Structure :=
  { Build.rect 40 .intersection (m (-40)) (m (-20)) (m 40) (m 20) with ways := some [hwyId] }

def dividedLanes : List Structure := [hwy, roadS, roadN, laneS, laneN, median false]

/-- The car at step `k`: moving `dir` (`sgn` the sign of its x motion) at `v` m/s from x = 0. -/
def car (k : Nat) (y : Q) (dir : Vec) (sgn : Int) (v : Int) : RoadUser :=
  Build.user 1 [.motorVehicle] (m (sgn * v * (k : Int)), y) dir (Units.metresPerSecond v)
    (m 2, m 1, m 1)

/-- `forbid` (violated): A car on a lane of a highway with a median moves at 12 m/s against the lane's designated direction. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k (m (-6)) Build.west (-1) 12 ]
      dividedLanes
      [ ]

/-- `permit` (compliant): The car moves at 12 m/s with the lane's designated direction. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k (m (-6)) Build.east 1 12 ]
      dividedLanes
      [ ]

/-- `idle` (not_applicable): The car moves against a lane's direction on a highway with no median or divider. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k (m (-6)) Build.west (-1) 12 ]
      [ hwy, roadS, roadN, laneS, laneN ]
      [ ]

/-- `blind` (unknown): The car moves on a lane of the divided highway whose designated direction is not recorded. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k (m (-6)) Build.west (-1) 12 ]
      dividedLanes
      [ ]

/-- `branch_1` (violated): roadways without lanes; the car moves west on the eastbound roadway. -/
def branch1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k (m (-6)) Build.west (-1) 12 ]
      [ hwy, roadSDir, roadNDir, median false ]
      [ ]

/-- `branch_2` (not_applicable): the car stands at rest on the eastbound lane, facing west. -/
def branch2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 0, m (-6)) Build.west (Units.metresPerSecond 0)
          (m 2, m 1, m 1) ]
      dividedLanes
      [ ]

/-- `branch_3` (not_applicable): the car moves west on the eastbound lane inside an intersection. -/
def branch3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k (m (-6)) Build.west (-1) 12 ]
      (dividedLanes ++ [intersection])
      [ ]

/-- `branch_4` (not_applicable): the car moves west across a median opening (a crossover). -/
def branch4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car k (m (-2)) Build.west (-1) 12 ]
      [ hwy, roadS, roadN, laneS, laneN, median true ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_227_1_o1"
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
  , witness "blind" blindTrace (.unknown []) ["st.lane_direction"]
  , witness "branch_1" branch1Trace .violated
  , witness "branch_2" branch2Trace .notApplicable
  , witness "branch_3" branch3Trace .notApplicable
  , witness "branch_4" branch4Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_227_1_o1
