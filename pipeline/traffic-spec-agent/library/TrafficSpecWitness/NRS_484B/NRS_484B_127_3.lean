/-
  Witnesses for NRS_484B_127_3.

  Geometry (the witness's own figures, nowhere in the rule):
  - A highway region 10, x from -100 m to 300 m, y from -10 m to 10 m, carrying two eastbound lanes:
    lane 11 (y -2 m … 2 m, the right lane) and lane 12 (y 2 m … 6 m, its left neighbour).
  - x (track 1) and y (track 2) are cars, half-extents 2.25 m × 0.9 m × 0.75 m (4.5 m long),
    heading east at 20 m/s; x's centre at (20·k m, 0) at instant k (k = 0, 1, 2, one second apart), y's
    centre `d` metres further east in the same lane, so the surface gap is d − 4.5 m.
  - With the run's reading (design length 5.8 m, entry headway 4 s) the bound at 20 m/s is
    5.8 + 20 · 4 = 85.8 m: forbid has d = 8 m (gap 3.5 m, below a car length), permit d = 125 m
    (gap 120.5 m), branch_speed d = 40 m (gap 35.5 m: above the design length, below the bound only
    through the speed term).
  - asm.outside_business_district is declared true, and the caravan fact declared for (1, 2), except
    where a witness says otherwise.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_127_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_127_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1 (y, quantified inside the rule, is track 2)

def carHalf : Q × Q × Q := (cm 225, cm 90, cm 75)

def highway : Structure := Build.rect 10 .highway (m (-100)) (m (-10)) (m 300) (m 10)

def laneRight : Structure :=
  Build.lane 11 [(m (-100), m (-2)), (m 300, m (-2)), (m 300, m 2), (m (-100), m 2)] Build.east
    (left := some 12) (ordinal := some 2) (count := some 2)

def laneLeft : Structure :=
  Build.lane 12 [(m (-100), m 2), (m 300, m 2), (m 300, m 6), (m (-100), m 6)] Build.east
    (right := some 11) (ordinal := some 1) (count := some 2)

def caravanFact : FactId := "fact.travelling_in_same_organized_group"

/-- One scene at instant `k`: x in lane 11; y (when present) `d` metres ahead of x's centre and
    `lat` metres to its left; the assumption and the pair's fact as given (`none`: not declared). -/
def scn (k : Nat) (t : Timestamp) (xCls yCls : List RoadUserClass) (d lat : Int)
    (structs : List Structure) (asmV : Bool) (factV : Option Bool) (withY : Bool := true) : Scene :=
  let px : Q := m (20 * (k : Int))
  let x := Build.user 1 xCls (px, Q.zero) Build.east (Units.metresPerSecond 20) carHalf
  let y := Build.user 2 yCls (Q.add px (m d), m lat) Build.east (Units.metresPerSecond 20) carHalf
  let s := Build.scene t (some 1) (if withY then [x, y] else [x]) structs []
    (assumptions := [("asm.outside_business_district", asmV)])
  match factV with
  | some v => Build.withFacts s [Build.fact caravanFact [1, 2] v]
  | none => s

def road : List Structure := [highway, laneRight, laneLeft]

/-- `forbid` (violated): asm.outside_business_district declared true; x and y, cars on a highway, are declared members of one group (fact true); x follows y in the same lane with a surface gap shorter than a car length. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn k t [.motorVehicle] [.motorVehicle] 8 0 road true (some true)

/-- `permit` (compliant): Same, with a gap well above the design length plus x's speed times the entry headway. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn k t [.motorVehicle] [.motorVehicle] 125 0 road true (some true)

/-- `idle` (not_applicable): x follows y closely, but the source declares the fact false for the pair (no common group). -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn k t [.motorVehicle] [.motorVehicle] 8 0 road true (some false)

/-- `blind` (unknown): As forbid, but rel.surface_gap between x and y is not observed, nor x's kin.extent, so Core cannot compute the gap. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn k t [.motorVehicle] [.motorVehicle] 8 0 road true (some true)

/-- `branch_1` (not_applicable): x drives alone on the highway: no road user ahead of it. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn k t [.motorVehicle] [.motorVehicle] 8 0 road true none (withY := false)

/-- `branch_2` (violated): as forbid, but y is a vehicle combination (combination-of-vehicles aggregate,
    unresolved for the motor-vehicle one). -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn k t [.motorVehicle] [.vehicleCombination] 8 0 road true (some true)

/-- `branch_3` (not_applicable): as forbid, but the lanes lie on no highway region (x is upon no highway). -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn k t [.motorVehicle] [.motorVehicle] 8 0 [laneRight, laneLeft] true (some true)

/-- `branch_4` (not_applicable): as forbid, but the reading declares the scene inside a business district. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn k t [.motorVehicle] [.motorVehicle] 8 0 road false (some true)

/-- `branch_5` (not_applicable): as forbid, but y travels 8 m ahead in the adjacent lane 12: x follows no member. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn k t [.motorVehicle] [.motorVehicle] 8 4 road true (some true)

/-- `branch_6` (violated): as permit, but the gap is 35.5 m: above the design length, below it plus 20 m/s × the entry headway. -/
def branch_6Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn k t [.motorVehicle] [.motorVehicle] 40 0 road true (some true)

/-- `branch_7` (not_applicable): as forbid, but x is a bicycle, no motor vehicle. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    scn k t [.bicycle] [.motorVehicle] 8 0 road true (some true)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_127_3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["rel.surface_gap", "kin.extent"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "branch_5" branch_5Trace .notApplicable
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_127_3
