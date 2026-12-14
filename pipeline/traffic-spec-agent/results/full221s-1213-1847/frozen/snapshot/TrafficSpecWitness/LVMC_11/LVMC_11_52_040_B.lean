/-
  Witnesses for LVMC_11_52_040_B.

  Geometry (the witness's own figures, none of them in the rule):
    - roadway 1: x ∈ [-100, 100] m, y ∈ [0, 10] m;
    - road edge 2 (the near curb): a strip y ∈ [-0.2, 0] m along the roadway's south side;
    - road edge 3 (the far edge): a strip y ∈ [10, 10.2] m along its north side;
    - car (track 1, motor vehicle): half-length 2.3 m, half-width 0.9 m, heading east, doors
      observed closed. Body 2 m from the near curb: centre y = 2.9 m; a quarter metre from it:
      centre y = 1.15 m. Eighteen inches is 0.4572 m: 2 m breaks it, 0.25 m keeps it.
    - branch_1: parking space 4 (angle marking true) over x ∈ [-5, 5], y ∈ [0, 6] inside the
      roadway; the car stands in it at an angle (heading (3/5, 4/5)), centre (0, 4) m, its body
      1.62 m from the near curb.
  Three observations, one second apart; nothing looks back.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_52_040_B
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_52_040_B

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 230, cm 90, cm 75)

/-- The car with its doors observed closed. -/
def car (pos : Vec) (heading : Vec) (speed : Q) : RoadUser :=
  Build.withSignals (Build.user 1 [.motorVehicle] pos heading speed carExtent)
    (fun g => { g with doorsOpen := some [] })

def roadway : Structure := Build.rect 1 .roadway (m (-100)) (m 0) (m 100) (m 10)
def nearCurb : Structure := Build.rect 2 .roadEdge (m (-100)) (cm (-20)) (m 100) (m 0)
def farEdge : Structure := Build.rect 3 .roadEdge (m (-100)) (m 10) (m 100) (cm 1020)

def street : List Structure := [roadway, nearCurb, farEdge]

/-- `forbid` (violated): A car is at rest, doors closed, in the roadway with its body two metres from the nearest curb (double-parked). -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0, cm 290) Build.east Q.zero ]
      street
      [ ]

/-- `permit` (compliant): The car is at rest, doors closed, in the roadway with its body a quarter metre from the curb. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0, cm 115) Build.east Q.zero ]
      street
      [ ]

/-- `idle` (not_applicable): The car drives along the roadway two metres from the curb. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (10 * (k : Int)), cm 290) Build.east (Units.metresPerSecond 10) ]
      street
      [ ]

/-- `blind` (unknown): The car is at rest in the roadway; the geometry of the road edges is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0, cm 290) Build.east Q.zero ]
      street
      [ ]

/-- The angle-marked parking space of `branch_1`. -/
def angleSpace : Structure :=
  { Build.rect 4 .parkingSpace (m (-5)) (m 0) (m 5) (m 6) with angleMarking := some true }

/-- `branch_1` (not_applicable): The car is at rest at an angle in a parking space whose angle_marking is true, its body more than eighteen inches from the curb: LVMC_11_52_070 applies. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0, m 4) (Units.ratio 3 5, Units.ratio 4 5) Q.zero ]
      (street ++ [angleSpace])
      [ ]

/-- `purpose_standing_or_parking_halt` (violated): A car with doors closed in the roadway, its body two metres from the nearest curb, is at rest. -/
def purpose_standing_or_parking_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ car (m 0, cm 290) Build.east Q.zero ]
      street
      [ ]

/-- `purpose_standing_or_parking_move` (not_applicable): The same car in the same place is moving. -/
def purpose_standing_or_parking_moveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ car (m (5 * (k : Int)), cm 290) Build.east (Units.metresPerSecond 5) ]
      street
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_52_040_B"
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
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "purpose_standing_or_parking_halt" purpose_standing_or_parking_haltTrace .violated
  , witness "purpose_standing_or_parking_move" purpose_standing_or_parking_moveTrace .notApplicable ]

end TrafficSpecWitness.LVMC_11_52_040_B
