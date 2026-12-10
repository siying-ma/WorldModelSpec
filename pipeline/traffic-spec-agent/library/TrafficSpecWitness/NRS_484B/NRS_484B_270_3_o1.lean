/-
  Witnesses for NRS_484B_270_3_o1.

  Geometry (every figure is the witness's own and appears nowhere in the rule). One highway
  (region 10) along x (east), every other region lying on it (`ways = [10]`):
    - general lane 11: y ∈ [-2, 2];
    - bicycle lane 12: y ∈ [2, 3.9];
    - impassable section 13: x ∈ [0, 20], y ∈ [4, 6] (the strip between the lane and the sidewalk);
    - sidewalk 14: y ∈ [6, 8] for x ≤ 25, widened down to the lane (y ∈ [3.9, 8]) for x > 25, so
      beyond x = 25 nothing impassable lies between the lane and a passable sidewalk.
  Car (track 1, the subject): half-extents 2.3 × 0.9 m. Cyclist / e-bike / e-scooter (track 2):
  0.9 × 0.3 m. Pedestrian (track 2): 0.3 × 0.3 m.

  Cyclist scenes (dt 1 s): the cyclist rides east at 5 m/s along y = 3 from x = 0; the car comes
  south at 5 m/s along x = 11 from y = 13 (closest centre approach 0.71 m at 2.1 s, well inside the
  3 s horizon and the 2.5 m clearance), or stands at (11, 7).
  Pedestrian scenes (dt 1 s): k = 0 on the sidewalk at (x0 − 0.3, 6.3), its body touching the
  impassable section; k = 1 off the sidewalk at (x0 − 0.3, 5.0), still touching it (it left the
  sidewalk there); from k = 2 in the bicycle lane at (x0 + 1.5 k − 2.7, 3.7), its body touching the
  section's lane edge, walking east at 1.5 m/s (dropping to y = 3.4 past x = 21 so as not to touch
  the widened sidewalk). x0 = 0 places the step-off at the section; x0 = −50 m places it 50 m away.
  The car comes south at 5 m/s along x = x0 + 6.3 from y = 33.7: centres meet at k = 6, a conflict
  from k = 3 on.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_3_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_3_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExt : Q × Q × Q := (cm 230, cm 90, cm 75)
def cycExt : Q × Q × Q := (cm 90, cm 30, cm 90)
def pedExt : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- The map: highway, general lane, bicycle lane, impassable section, sidewalk. -/
def structures : List Structure :=
  [ Build.rect 10 .highway (m (-200)) (m (-10)) (m 300) (m 10)
  , { Build.rect 11 .lane (m (-200)) (m (-2)) (m 300) (m 2) with ways := some [10] }
  , { Build.rect 12 .bicycleLaneOrPath (m (-200)) (m 2) (m 300) (cm 390) with ways := some [10] }
  , { Build.rect 13 .impassableSection (m 0) (m 4) (m 20) (m 6) with ways := some [10] }
  , { Build.region 14 .sidewalk
        [(m (-200), m 6), (m 25, m 6), (m 25, cm 390), (m 300, cm 390), (m 300, m 8), (m (-200), m 8)]
      with ways := some [10] } ]

/-- The car crossing the bicycle lane southward at 5 m/s along x = 11, or standing at (11, 7). -/
def crossingCar (moves : Bool) (k : Nat) : RoadUser :=
  if moves then Build.user 1 [.motorVehicle] (m 11, m (13 - 5 * (k : Int))) Build.south (Units.metresPerSecond 5) carExt
  else Build.user 1 [.motorVehicle] (m 11, m 7) Build.south Q.zero carExt

/-- A rider of class `cls` riding east in the bicycle lane at 5 m/s. -/
def rider (cls : List RoadUserClass) (k : Nat) : RoadUser :=
  Build.user 2 cls (m (5 * (k : Int)), m 3) Build.east (Units.metresPerSecond 5) cycExt

def riderTrace (cls : List RoadUserClass) (carMoves : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [crossingCar carMoves k, rider cls k] structures []

/-- The pedestrian's position at step k, the step-off at x0 (cm). -/
def pedPos (x0 : Int) (k : Nat) : Vec :=
  match k with
  | 0 => (cm (x0 - 30), cm 630)
  | 1 => (cm (x0 - 30), cm 500)
  | _ =>
    let x := x0 + 150 * (k : Int) - 270
    (cm x, if x < 2100 then cm 370 else cm 340)

def pedestrian (x0 : Int) (k : Nat) : RoadUser :=
  Build.user 2 [.pedestrian] (pedPos x0 k) Build.east (cm 150) pedExt

/-- The car coming south toward the pedestrian's path along x = x0 + 6.3 m, or standing at
    (x0 + 6.3, 6.0), 2.3 m from the pedestrian's line. -/
def pedCar (x0 : Int) (moves : Bool) (k : Nat) : RoadUser :=
  if moves then Build.user 1 [.motorVehicle] (cm (x0 + 630), cm (3370 - 500 * (k : Int))) Build.south (Units.metresPerSecond 5) carExt
  else Build.user 1 [.motorVehicle] (cm (x0 + 630), m 6) Build.south Q.zero carExt

def pedTrace (x0 : Int) (carMoves : Bool) : Trace :=
  Build.trace 7 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [pedCar x0 carMoves k, pedestrian x0 k] structures []

/-- `forbid` (violated): A cyclist rides in a bicycle lane; a car turning right moves across the lane at 5 m/s, and their centres approach within 2 s to 1 m. -/
def forbidTrace : Trace := riderTrace [.bicycle] true

/-- `permit` (compliant): Same scene, the car halts before the lane and stays at rest while the cyclist passes. -/
def permitTrace : Trace := riderTrace [.bicycle] false

/-- `idle` (not_applicable): A car drives in a general lane; no road user of these aggregates is in any bicycle lane or path. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-50 + 10 * (k : Int)), m 0) Build.east (Units.metresPerSecond 10) carExt ]
      structures []

/-- `blind` (unknown): A cyclist rides beside the car in conflict with it while the car moves, but whether the cyclist's footprint overlaps the bicycle lane is not observed. -/
def blindTrace : Trace := riderTrace [.bicycle] true

/-- `branch_1` (violated): A pedestrian that left the sidewalk at an impassable section walks in the bicycle lane with an impassable strip between the lane and the sidewalk (the case travel_in_bicycle_lane of NRS_484B_297_6_o1 holds); a car moves toward it in conflict. -/
def branch_1Trace : Trace := pedTrace 0 true

/-- `branch_2` (not_applicable): Same as branch_1, except the pedestrian stepped off the sidewalk far from any impassable section, so the case does not hold; no cyclist is in the lane. -/
def branch_2Trace : Trace := pedTrace (-5000) true

/-- `branch_3` (violated): as forbid, the rider on an electric bicycle. -/
def branch_3Trace : Trace := riderTrace [.electricBicycle] true

/-- `branch_4` (violated): as forbid, the rider on an electric scooter. -/
def branch_4Trace : Trace := riderTrace [.electricScooter] true

/-- `branch_5` (compliant): a cyclist in the bicycle lane; the car overtakes it at 10 m/s in the
    general lane; their centres approach within the horizon, but to 3.5 m, beyond the clearance. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-10 + 10 * (k : Int)), cm (-50)) Build.east (Units.metresPerSecond 10) carExt
      , rider [.bicycle] k ]
      structures []

/-- `no_effect_1_complied` (compliant): A detouring pedestrian is in the bicycle lane alongside the impassable section (NRS_484B_297_6_o2 applies and is complied with, the case of o1 holds); the car in conflict with it halts. -/
def no_effect_1_compliedTrace : Trace := pedTrace 0 false

/-- `no_effect_1_broken` (not_applicable): A pedestrian that left the sidewalk at an impassable section walks in the bicycle lane far past it for 30 s beside a passable sidewalk (NRS_484B_297_6_o2 violated); no impassable section lies between the lane and the sidewalk there, so the case travel_in_bicycle_lane fails and no protected road user is in the lane; this node's own words ('a pedestrian as provided in subsection 6') make it inapplicable, not the return duty.
    The pedestrian walks for 80 s; the window is from 20 s (x = 27.3 m, past the widened sidewalk's
    start) to the end, about 50 s beside the passable sidewalk 0.2 m from its body. -/
def no_effect_1_brokenTrace : Trace :=
  Build.trace 80 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (-100 + 5 * (k : Int)), cm (-50)) Build.east (Units.metresPerSecond 5) carExt
      , pedestrian 0 k ]
      structures []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_270_3_o1"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .compliant
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .compliant
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .notApplicable
      (window := some (20000, 79000)) ]

end TrafficSpecWitness.NRS_484B_270_3_o1
