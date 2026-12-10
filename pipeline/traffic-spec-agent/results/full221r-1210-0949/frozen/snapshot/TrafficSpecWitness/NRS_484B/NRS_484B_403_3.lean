/-
  Witnesses for NRS_484B_403_3.

  Geometry (every figure the witness's own; none appears in the rule):
  - One car, track 1 (motor vehicle; half-extent 2 m × 0.9 m × 0.8 m, 4 m/s), sampled every 1 s,
    21 instants (0 … 20 s).
  - Straight travel: 4 m per instant along its heading, yaw rate 0.
  - The U-turn: the turn starts at instant P (the base point), then for 12 instants (P+1 … P+12)
    the yaw rate is 15 deg/s, the heading rotating by 15° per instant (rational directions close to
    the exact ones) and the reference point following a circle of radius 8 m to the left: after the
    turn the car is 16 m to the left of where it began, heading the opposite way, and drives on
    4 m per instant. The heading change over the 20 s window reaches 135° at P+9 and 180° at P+12;
    witnesses expecting not_applicable judge the instants from P+10 to the end (`window`), where the
    turn has been recognized and still holds.
  - East-bound witnesses: P = 5, base (0, 0): before the turn x = -20 … -4 m at y = 0, the turn
    spans x ∈ [-2, 10], y ∈ [-1, 17], then west-bound at y = 16.
  - The highway is a 400 m × 60 m rectangle (x ∈ [-200, 200]) unless the witness splits it.
  - occasion_s6_outside: north-bound, P = 7, base (-40, 20): the car crosses the median at
    x = -40 (y = 4 … 12, through the opening segment x ∈ [-44, -36]) with yaw rate 0, then turns
    left at y ≥ 18 and ends heading south at x = -56.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_403_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_403_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def vadd (a b : Vec) : Vec := (Q.add a.1 b.1, Q.add a.2 b.2)

/-- Headings during an east-starting left U-turn, every 15° (rational directions). -/
def headingTable : List (Int × Int) :=
  [(1, 0), (26, 7), (7, 4), (1, 1), (4, 7), (7, 26), (0, 1), (-7, 26), (-4, 7), (-1, 1), (-7, 4),
   (-26, 7), (-1, 0)]

/-- Reference-point offsets (cm) on a circle of radius 8 m, every 15°. -/
def offsetTable : List (Int × Int) :=
  [(0, 0), (207, 27), (400, 107), (566, 234), (693, 400), (773, 593), (800, 800), (773, 1007),
   (693, 1200), (566, 1366), (400, 1493), (207, 1573), (0, 1600)]

def turnHeading (k : Nat) : Vec :=
  let p := headingTable.getD k (1, 0)
  (Q.ofInt p.1, Q.ofInt p.2)

def turnOffset (k : Nat) : Vec :=
  let p := offsetTable.getD k (0, 0)
  (cm p.1, cm p.2)

/-- The east-starting figure, or the same figure rotated a quarter turn left (north-starting). -/
def rot (north : Bool) (w : Vec) : Vec := if north then (Q.neg w.2, w.1) else w

/-- Position, heading and yaw rate at instant `i`. -/
def pose (north turns : Bool) (base : Vec) (P i : Nat) : Vec × Vec × Q :=
  let d : Int := (i : Int) - (P : Int)
  if !turns || i ≤ P then
    (vadd base (rot north (m (4 * d), Q.zero)), rot north (Q.ofInt 1, Q.zero), Q.zero)
  else if i ≤ P + 12 then
    (vadd base (rot north (turnOffset (i - P))), rot north (turnHeading (i - P)), Units.degrees 15)
  else
    (vadd base (rot north (m (-4 * (d - 12)), m 16)), rot north (Q.ofInt (-1), Q.zero), Q.zero)

def vehicle (p : Vec × Vec × Q) : RoadUser :=
  Build.withKin (Build.user 1 [.motorVehicle] p.1 p.2.1 (Units.metresPerSecond 4) (m 2, cm 90, cm 80))
    fun k => { k with yawRate := some p.2.2 }

def build (n P : Nat) (north turns business : Bool) (base : Vec) (structures : List Structure) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun i t =>
    Build.scene t (some 1) [vehicle (pose north turns base P i)] structures []
      (assumptions := [("asm.in_business_district", business)])

def highway (id : RegionId) (y0 y1 : Int) : Structure :=
  Build.rect id .highway (m (-200)) (m y0) (m 200) (m y1)

def median (id : RegionId) (x0 y0 x1 y1 : Int) (opening : Bool) (way : RegionId) : Structure :=
  { Build.rect id .medianOrDivider (m x0) (m y0) (m x1) (m y1) with
    opening := some opening, ways := some [way] }

def intersection (id : RegionId) (x0 y0 x1 y1 : Int) : Structure :=
  Build.rect id .intersection (m x0) (m y0) (m x1) (m y1)

def origin : Vec := (Q.zero, Q.zero)

/-- `forbid` (violated): asm.in_business_district declared true; s, a vehicle, travels mid-block on a highway with no intersection and no median, and its heading changes by 180 deg within 12 s (kin.yaw_rate about 15 deg/s): the U-turn is recognized while its footprint overlaps the highway. -/
def forbidTrace : Trace :=
  build 21 5 false true true origin [highway 10 (-20) 40]

/-- `permit` (compliant): asm.in_business_district declared true; s travels straight along the highway with kin.yaw_rate 0 throughout; no turn to the opposite direction is recognized. -/
def permitTrace : Trace :=
  build 21 5 false false true origin [highway 10 (-20) 40]

/-- `idle` (not_applicable): asm.in_business_district declared false; s makes the same mid-block U-turn on a highway. -/
def idleTrace : Trace :=
  build 21 5 false true false origin [highway 10 (-20) 40]

/-- `blind` (unknown): asm.in_business_district declared true; s travels on the highway mid-block, its yaw rate is not observed, so the heading change over the window is unknown. -/
def blindTrace : Trace :=
  build 21 5 false false true origin [highway 10 (-20) 40]

/-- `occasion_s4` (violated): Business district; s begins the U-turn mid-block and its footprint first overlaps an intersection only during the last part of the turn: the exception's place does not hold throughout the turn.
    The intersection (y ≥ 13) is overlapped from the eighth turning instant on. -/
def occasion_s4Trace : Trace :=
  build 21 5 false true true origin [highway 10 (-20) 40, intersection 20 (-6) 13 12 30]

/-- `occasion_s4_outside` (not_applicable): Business district; s, travelling mid-block before the turn, enters an intersection and makes the whole U-turn with its footprint overlapping the intersection at every observation of the turn. -/
def occasion_s4_outsideTrace : Trace :=
  build 21 5 false true true origin [highway 10 (-20) 40, intersection 20 (-3) (-3) 12 19]

/-- `occasion_s5` (violated): Business district; s turns through a median opening but its highway carries a median only for the first part of the turn: s's footprint lies off any highway on which a median lies for the rest of the turn, and no intersection is overlapped.
    Highway 10 (y ≤ 5) carries the median 30 (opening set); highway 11 (y ≥ 5) carries none; from
    the sixth turning instant on the car overlaps highway 11 only. -/
def occasion_s5Trace : Trace :=
  build 21 5 false true true origin
    [highway 10 (-20) 5, highway 11 5 40, median 30 (-200) 2 200 4 true 10]

/-- `occasion_s5_outside` (not_applicable): Business district; s, on a highway on which a median lies, makes the U-turn through a median region whose opening attribute is set, on that highway at every observation of the turn. -/
def occasion_s5_outsideTrace : Trace :=
  build 21 5 false true true origin [highway 10 (-20) 40, median 30 (-200) 6 200 10 true 10]

/-- `occasion_s6` (not_applicable): Business district; s on a divided highway throughout the turn overlaps the median region with its opening set during the middle part of the turn only.
    The median is three segments; only the middle one (x ∈ [-4, 12]) has its opening set, and the car
    overlaps it at the fourth to eighth turning instants. -/
def occasion_s6Trace : Trace :=
  build 21 5 false true true origin
    [highway 10 (-20) 40, median 30 (-4) 6 12 10 true 10, median 31 (-200) 6 (-4) 10 false 10,
     median 32 12 6 200 10 false 10]

/-- `occasion_s6_outside` (violated): Business district; s on a divided highway crosses the median opening before the turn begins, then makes the U-turn mid-block elsewhere on the highway without overlapping any opening or intersection while the turn is under way. -/
def occasion_s6_outsideTrace : Trace :=
  build 21 7 true true true (m (-40), m 20)
    [highway 10 (-30) 40, median 30 (-44) 6 (-36) 10 true 10, median 31 (-200) 6 (-44) 10 false 10,
     median 32 (-36) 6 200 10 false 10]

/-- The instants from P+10 (P = 5) to the end: the turn recognized and still held. -/
def turnHeld : Option (Timestamp × Timestamp) := some (15000, 20000)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_403_3"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["kin.yaw_rate"]
  , witness "occasion_s4" occasion_s4Trace .violated
  , witness "occasion_s4_outside" occasion_s4_outsideTrace .notApplicable (window := turnHeld)
  , witness "occasion_s5" occasion_s5Trace .violated
  , witness "occasion_s5_outside" occasion_s5_outsideTrace .notApplicable (window := turnHeld)
  , witness "occasion_s6" occasion_s6Trace .notApplicable (window := turnHeld)
  , witness "occasion_s6_outside" occasion_s6_outsideTrace .violated ]

end TrafficSpecWitness.NRS_484B_403_3
