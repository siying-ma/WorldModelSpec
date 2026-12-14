/-
  Witnesses for NRS_484B_560_3_o2.

  Geometry (the witness's own figures; none appears in the rule):
  - Highway 100: x ∈ [-100, 100], y ∈ [-2, 14] (y ∈ [-2, 18] where it carries four lanes).
  - Lanes, each on highway 100 and with painted markings on both sides: 101 eastbound
    y ∈ [0, 4], 102 eastbound y ∈ [4, 8], 103 westbound y ∈ [8, 12]; in `branch_1` also 104
    westbound y ∈ [12, 16].
  - Railroad crossing 200: x ∈ [20, 30] across the highway.
  - A police officer (device 300) by the crossing indicates stop (proceed in `idle`).
  - Car 1 (motor vehicle, half-extents 2.25 × 0.9 × 0.75 m) at rest at (5, 2) heading east: its
    front at x = 7.25, 12.75 m short of the crossing.
  - Truck 2 (half-extents 4 × 1.25 × 1.5 m) at rest at (6, 6) heading east in lane 102: front at
    x = 10, 10 m short of the crossing; the projections on the car's heading share 4.5 m and the
    lateral gap between the bodies is 4.75 − 2.9 = 1.85 m.
  - The set's one member rule: a vehicle is required to halt where a human director indicates stop.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_560_3_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_560_3_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- The library the `requiredBy` reads here: a vehicle is required to be at rest where a human
    director indicates stop. -/
def memberOfficerStop : Rule :=
  { id := "WITNESS_officer_stop"
    laws := []
    binders := [ { name := "s", cls := .atom "ru_motor_vehicle" [.var "s"] [] } ]
    applicability :=
      .existsDevice (.lit "human_direction") "d"
        (.atom "dev_human_direction_indication" [.var "d", .lit "stop"] [])
    obligation := .cmp (.measure "kin_speed" [.var "s"]) .le (.lit Q.zero .metrePerSecond)
    cases :=
      [ { name := "officer_stop"
          kind := .requires .halt
          shown := .cmp (.measure "kin_speed" [.var "s"]) .le (.lit Q.zero .metrePerSecond) } ] }

def box (x0 y0 x1 y1 : Q) : List Vec := [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]

/-- A lane on highway 100 with painted markings on both sides. -/
def markedLane (id : RegionId) (y0 y1 : Int) (dir : Vec) : Structure :=
  let l := Build.lane id (box (m (-100)) (m y0) (m 100) (m y1)) dir
  { l with
      ways := some [100]
      lane := l.lane.map fun li =>
        { li with markingLeft := some (.broken, .white), markingRight := some (.none, .white) } }

def structures (fourLanes : Bool) : List Structure :=
  let top : Int := if fourLanes then 18 else 14
  [ Build.rect 100 .highway (m (-100)) (m (-2)) (m 100) (m top)
  , markedLane 101 0 4 Build.east
  , markedLane 102 4 8 Build.east
  , markedLane 103 8 12 Build.west
  , { Build.rect 200 .railwayCrossing (m 20) (m (-2)) (m 30) (m top) with
        crossingKind := some .railroad } ]
  ++ (if fourLanes then [markedLane 104 12 16 Build.west] else [])

def officer (ind : HumanIndication) : Device :=
  { Build.device 300 .humanDirection [101, 102] (some (m 22, m (-1))) with
      humanRole := some .policeOfficer
      humanIndication := some ind }

def car : RoadUser :=
  Build.user 1 [.motorVehicle] (m 5, m 2) Build.east Q.zero (cm 225, cm 90, cm 75)

def truck : RoadUser :=
  Build.user 2 [.truck] (m 6, m 6) Build.east Q.zero (m 4, cm 125, cm 150)

/-- `forbid` (violated): On a highway with three marked lanes, two in the car's direction, a police officer directs vehicles to stop at a railroad crossing; the car pulls up abreast of a truck already waiting at the crossing. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car, truck] (structures false) [officer .stop]

/-- `permit` (compliant): As forbid, but the car is the only road user waiting: decided with s alone. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car] (structures false) [officer .stop]

/-- `idle` (not_applicable): The car drives over the crossing; no rule requires it to halt there. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (15 + 10 * (k : Int)), m 2) Build.east (Units.metresPerSecond 10)
          (cm 225, cm 90, cm 75) ]
      (structures false) [officer .proceed]

/-- `blind` (unknown): As forbid, but the overlap of the two bodies along the car's heading is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (not_applicable): As forbid, but the highway carries four marked lanes: the duty does not apply. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [car, truck] (structures true) [officer .stop]

/-- `branch_2` (violated): As forbid, but the car (centre (25, 2)) and the truck (centre (26, 6))
    stand abreast on the crossing, and the source gives no ground distance to the crossing
    (`st.region_geometry` unobserved): their being at it is read from the occupancy alone. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 25, m 2) Build.east Q.zero (cm 225, cm 90, cm 75)
      , Build.user 2 [.truck] (m 26, m 6) Build.east Q.zero (m 4, cm 125, cm 150) ]
      (structures false) [officer .stop]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_560_3_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    boundary := boundary
    setMembers := [memberOfficerStop] }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.longitudinal_overlap", "kin.extent", "rel.surface_gap"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated ["st.region_geometry"] ]

end TrafficSpecWitness.NRS_484B_560_3_o2
