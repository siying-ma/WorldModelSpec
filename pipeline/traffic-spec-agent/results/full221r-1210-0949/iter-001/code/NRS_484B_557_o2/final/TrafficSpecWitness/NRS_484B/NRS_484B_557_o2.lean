/-
  Witnesses for NRS_484B_557_o2.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - lane 10: x ∈ [-80, 0], y ∈ [-2, 2], direction east, recorded as entering no intersection;
  - railroad crossing 20: x ∈ [0, 10], y ∈ [-5, 5];
  - intersection 30: x ∈ [100, 120], y ∈ [-10, 10], far from everything (entered by no carrier);
  - stop sign 40 governing lane 10 (absent in `idle`).
  - car (track 1): half-extents 2 × 1 × 1 m, heading east along y = 0. Observations every 1 s,
    k = 0 … 5: centre -30 (10 m/s), -20 (5 m/s): its front 28 m and 18 m from the crossing, more
    than 50 ft; -10 at rest at k = 2, 3: front 8 m from the crossing, within 15–50 ft; -3 (5 m/s):
    front 1 m short; 1 (4 m/s): body over the lane's end and the crossing, the entry.
  - train (track 2, rail vehicle): half-extents 10 × 1.5 × 2 m, at x = 5 heading north at 12 m/s,
    at y = -12 at the entry: relative to the car (4, -12) closing at (-4, 12), closest approach in
    1 s at centre distance 0.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_557_o2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_557_o2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def laneC : Structure :=
  Build.lane 10 [(m (-80), m (-2)), (m 0, m (-2)), (m 0, m 2), (m (-80), m 2)] Build.east
    (entersNone := true)

def crossingX : Structure :=
  { Build.rect 20 .railwayCrossing (m 0) (m (-5)) (m 10) (m 5) with crossingKind := some .railroad }

def farIntersection : Structure :=
  Build.rect 30 .intersection (m 100) (m (-10)) (m 120) (m 10)

def structures : List Structure := [laneC, crossingX, farIntersection]

def stopSign : Device := Build.sign 40 .stopSign [10]

def car (x : Q) (v : Q) : RoadUser :=
  Build.user 1 [.motorVehicle] (x, m 0) Build.east v (m 2, m 1, m 1)

/-- The train at observation k: at y = -12 at k = 5, 12 m/s north. -/
def train (k : Nat) : RoadUser :=
  Build.user 2 [.railVehicle] (m 5, m (12 * (k : Int) - 72)) Build.north (Units.metresPerSecond 12)
    (m 10, cm 150, m 2)

/-- The planned motion: approach, halt 8 m short, enter. -/
def haltThenEnter : Nat → Q × Q
  | 0 => (m (-30), m 10)
  | 1 => (m (-20), m 5)
  | 2 => (m (-10), m 0)
  | 3 => (m (-10), m 0)
  | 4 => (m (-3), m 5)
  | _ => (m 1, m 4)

def mkTrace (motion : Nat → Q × Q) (withTrain : Bool) (devices : List Device) : Trace :=
  Build.trace 6 0 (Units.seconds 1) fun k t =>
    let (x, v) := motion k
    Build.scene t (some 1)
      ([car x v] ++ (if withTrain then [train k] else []))
      structures
      devices

/-- `forbid` (violated): A car halts 8 m from a stop-sign railroad crossing, then enters it while a train approaches the crossing within the conflict horizon to below the clearance. -/
def forbidTrace : Trace := mkTrace haltThenEnter true [stopSign]

/-- `permit` (compliant): The car halts 8 m from the crossing and enters it with no rail vehicle in the scene: decided with s alone. -/
def permitTrace : Trace := mkTrace haltThenEnter false [stopSign]

/-- `idle` (not_applicable): A car enters a railroad crossing from a lane no stop sign governs. -/
def idleTrace : Trace := mkTrace haltThenEnter false []

/-- `blind` (unknown): As forbid, but the class of the approaching road user is not observed, so whether it is a rail vehicle is unknown. -/
def blindTrace : Trace := mkTrace haltThenEnter true [stopSign]

/-- `branch_1` (not_applicable): the car halts 8 m short, backs off beyond 50 ft (a new approach
    start), then drives into the crossing without halting again. -/
def backOff : Nat → Q × Q
  | 0 => (m (-10), m 0)
  | 1 => (m (-10), m 0)
  | 2 => (m (-25), m 5)
  | 3 => (m (-12), m 10)
  | 4 => (m (-3), m 10)
  | _ => (m 1, m 10)

def branch1Trace : Trace := mkTrace backOff false [stopSign]

/-- `branch_2` (not_applicable): the car halts 2 m short of the crossing, closer than 15 ft,
    then enters it. -/
def tooClose : Nat → Q × Q
  | 0 => (m (-30), m 10)
  | 1 => (m (-20), m 5)
  | 2 => (m (-4), m 0)
  | 3 => (m (-4), m 0)
  | 4 => (m (-3), m 1)
  | _ => (m 1, m 4)

def branch2Trace : Trace := mkTrace tooClose false [stopSign]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_557_o2"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := some (0, 5000)
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["ru.rail_vehicle"]
  , witness "branch_1" branch1Trace .notApplicable
  , witness "branch_2" branch2Trace .notApplicable ]

end TrafficSpecWitness.NRS_484B_557_o2
