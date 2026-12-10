/-
  Witnesses for NRS_484B_227_1_o2.

  Geometry (the witness's own figures, nowhere in the rule): a highway region 10, the rectangle
  x 0..200 m, y -20..20 m. On a divided highway a median region 20 (x 0..200, y -1..1) lies on it
  (`ways := [10]`), its opening attribute false unless stated. `branch_2` adds an intersection
  region 30 (x 40..60, y -20..20) across the highway. The car (track 1, a motor vehicle, half
  extents 2.5 × 1 × 0.75 m) crosses the median northward near x = 50 m, or drives east in the
  northern half (y = 5) clear of the median. Three instants 0.1 s apart; the positions advance
  with the car's speed. The halt speed tolerance is 0.1 m/s: 6 and 0.8 m/s break it by a clear
  margin, 0 keeps it.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_227_1_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_227_1_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

def dt : Q := Units.milliseconds 100

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)

def highway : Structure := Build.rect 10 .highway (m 0) (m (-20)) (m 200) (m 20)

def median (opening : Bool) : Structure :=
  { Build.rect 20 .medianOrDivider (m 0) (m (-1)) (m 200) (m 1) with
      ways := some [10], opening := some opening }

def intersection : Structure :=
  { Build.rect 30 .intersection (m 40) (m (-20)) (m 60) (m 20) with ways := some [10] }

/-- The car crossing the median northward at x = 50 m, at `speedCm` cm/s, at instant `k`. -/
def crossingCar (speedCm : Int) (k : Nat) : RoadUser :=
  let y : Q := Q.add (cm (-60)) (Q.mul (Q.mul (cm speedCm) dt) (Q.ofInt k))
  Build.user 1 [.motorVehicle] (m 50, y) Build.north (cm speedCm) carExtent

def crossingTrace (speedCm : Int) (structures : List Structure) : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1) [crossingCar speedCm k] structures []

-- Binders ↦ tracks: s ↦ 1

/-- `forbid` (violated): A car on a divided highway drives at 6 m/s across a median region with no opening, its footprint overlapping the median. -/
def forbidTrace : Trace := crossingTrace 600 [highway, median false]

/-- `permit` (compliant): The car drives along its lane at 12 m/s, its footprint clear of the median. -/
def permitTrace : Trace :=
  Build.trace 3 0 dt fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle]
          (Q.add (m 50) (Q.mul (Q.mul (m 12) dt) (Q.ofInt k)), m 5) Build.east (m 12) carExtent ]
      [ highway, median false ]
      [ ]

/-- `idle` (not_applicable): A car drives on a highway with no median or divider. -/
def idleTrace : Trace := crossingTrace 600 [highway]

/-- `blind` (unknown): The car's footprint overlaps the median (no opening) and its speed is unrecorded. -/
def blindTrace : Trace := crossingTrace 600 [highway, median false]

/-- `branch_1` (compliant): The car crosses the median through a region whose opening attribute holds. -/
def branch_1Trace : Trace := crossingTrace 600 [highway, median true]

/-- `branch_2` (compliant): The car crosses the median (no opening) at 6 m/s within an intersection. -/
def branch_2Trace : Trace := crossingTrace 600 [highway, median false, intersection]

/-- `stop_within_dividing_section_halt` (compliant): A car's footprint overlaps a median region with no opening, clear of every intersection; it is at rest there. -/
def stop_within_dividing_section_haltTrace : Trace := crossingTrace 0 [highway, median false]

/-- `stop_within_dividing_section_drive` (violated): In the same place the car moves across the median at 6 m/s. -/
def stop_within_dividing_section_driveTrace : Trace := crossingTrace 600 [highway, median false]

/-- `stop_within_dividing_section_creep` (violated): In the same place the car creeps across the median at 0.8 m/s, above the halt speed tolerance. -/
def stop_within_dividing_section_creepTrace : Trace := crossingTrace 80 [highway, median false]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_227_1_o2"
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
  , witness "blind" blindTrace (.unknown []) ["kin.speed"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "stop_within_dividing_section_halt" stop_within_dividing_section_haltTrace .compliant
  , witness "stop_within_dividing_section_drive" stop_within_dividing_section_driveTrace .violated
  , witness "stop_within_dividing_section_creep" stop_within_dividing_section_creepTrace .violated ]

end TrafficSpecWitness.NRS_484B_227_1_o2
