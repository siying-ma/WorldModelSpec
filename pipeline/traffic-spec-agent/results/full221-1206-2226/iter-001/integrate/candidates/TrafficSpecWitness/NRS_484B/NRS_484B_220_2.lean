/-
  Witnesses for NRS_484B_220_2.

  Geometry (the witness's own figures, nowhere in the rule): a roundabout region 10, the square
  (-30, -30)–(30, 30) m with its reference point (the island's centre) at the origin. The car,
  track 1 (a motor vehicle, half-extent 2.5 × 1 × 0.75 m), runs along x = 20 m on the east side of
  the circulatory roadway at 5 m/s for three instants one second apart.
  - forbid: heading south (y = 5, 0, -5): the cross product of the offset (20, y) with the
    velocity (0, -5) is -100 m²/s, a clockwise component of 5 m/s, fifty times the reading's
    0.1 m/s tolerance.
  - permit: heading north (y = -5, 0, 5): the cross product is +100, counter-clockwise, the
    island on the car's left.
  - idle: a straight roadway region 20, (-100, -5)–(100, 5), no roundabout in the scene.
  - blind: the forbid geometry with kin.velocity masked: the car occupies the roundabout and its
    circulation is unknown.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_220_2
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_220_2

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 250, m 1, cm 75)
def carSpeed : Q := Units.metresPerSecond 5

/-- The roundabout, its reference point at the island's centre. -/
def roundabout : Structure :=
  { Build.rect 10 .roundabout (m (-30)) (m (-30)) (m 30) (m 30) with position := some (m 0, m 0) }

/-- A straight roadway with no roundabout. -/
def straightRoad : Structure := Build.rect 20 .roadway (m (-100)) (m (-5)) (m 100) (m 5)

/-- `forbid` (violated): A car on the circulatory roadway of a roundabout travels clockwise about its centre. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 20, m (5 - 5 * Int.ofNat k)) Build.south carSpeed carExtent
          (some (m (5 * Int.ofNat k))) ]
      [ roundabout ]
      [ ]

/-- `permit` (compliant): The car travels counter-clockwise about the roundabout's centre, the island on its left. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 20, m (-5 + 5 * Int.ofNat k)) Build.north carSpeed carExtent
          (some (m (5 * Int.ofNat k))) ]
      [ roundabout ]
      [ ]

/-- `idle` (not_applicable): The car drives on a straight road with no roundabout. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (5 * Int.ofNat k), m 0) Build.east carSpeed carExtent
          (some (m (5 * Int.ofNat k))) ]
      [ straightRoad ]
      [ ]

/-- `blind` (unknown): The car is on the roundabout but its velocity is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 20, m (5 - 5 * Int.ofNat k)) Build.south carSpeed carExtent
          (some (m (5 * Int.ofNat k))) ]
      [ roundabout ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_220_2"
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
  , witness "blind" blindTrace (.unknown []) ["kin.velocity"] ]

end TrafficSpecWitness.NRS_484B_220_2
