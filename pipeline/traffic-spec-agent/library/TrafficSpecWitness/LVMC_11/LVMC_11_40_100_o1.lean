/-
  Witnesses for LVMC_11_40_100_o1.

  Geometry (the witness's own figures, none in the rule): a roadway (region 10) spans
  x 0..100 m, y 0..10 m; its right-hand road edge (region 11, a curb strip) spans y -0.2..0 m;
  a sidewalk (region 12) spans y -3..-0.2 m. Traffic heads east, so the edge lies on a rider's
  right and its lateral offset (left positive) is minus the rider's y. Riders are 1.8 m long,
  0.6 m wide, move at 2 m/s; three instants 1 s apart, x = 40, 42, 44 m.
  The reading's bound is 1.2 m: a rider at y = 0.6 m keeps it (offset -0.6), one at y = 3 m or
  5 m breaks it (offset -3, -5).
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_100_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_100_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def roadway : Structure := Build.rect 10 .roadway (m 0) (m 0) (m 100) (m 10)
def rightEdge : Structure := Build.rect 11 .roadEdge (m 0) (cm (-20)) (m 100) (m 0)
def sidewalk : Structure := Build.rect 12 .sidewalk (m 0) (m (-3)) (m 100) (cm (-20))

def riderExtent : Q × Q × Q := (cm 90, cm 30, cm 90)

/-- The rider at instant `k`, of classes `cls`, at lateral position `y`, heading `h`, speed `v`. -/
def rider (cls : List RoadUserClass) (k : Nat) (y : Q) (h : Vec := Build.east)
    (v : Q := Units.metresPerSecond 2) : RoadUser :=
  Build.user 1 cls (m (40 + 2 * (k : Int)), y) h v riderExtent

/-- `forbid` (violated): A bicycle rides along the middle of a wide roadway, its right road edge observed far beyond the offset bound to its right, with no road user beside it. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider [.bicycle] k (m 5) ]
      [ roadway, rightEdge, sidewalk ]
      [ ]

/-- `permit` (compliant): A bicycle rides along the roadway close to the curb, the right road edge within the offset bound. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider [.bicycle] k (cm 60) ]
      [ roadway, rightEdge, sidewalk ]
      [ ]

/-- `idle` (not_applicable): An electric scooter rides along a sidewalk; its footprint overlaps no roadway. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider [.electricScooter] k (cm (-150)) ]
      [ roadway, rightEdge, sidewalk ]
      [ ]

/-- `blind` (unknown): A bicycle rides on the roadway away from the curb, but the scene records no road-edge region, so no offset to the right edge can be read. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider [.bicycle] k (m 4) ]
      [ roadway, sidewalk ]
      [ ]

/-- `branch_1` (compliant): A bicycle moves out from the curb while it passes alongside a standing car, its offset to the right edge beyond the bound during the pass. -/
def standingCar : RoadUser :=
  Build.user 2 [.motorVehicle] (m 42, cm 550) Build.east (Units.metresPerSecond 0) (cm 230, cm 90, cm 75)

def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider [.bicycle] k (m 3), standingCar ]
      [ roadway, rightEdge, sidewalk ]
      [ ]

/-- `branch_2` (not_applicable): a bicycle stands at rest in the middle of the roadway; it is not riding. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1)
      [ rider [.bicycle] 0 (m 5) Build.east (Units.metresPerSecond 0) ]
      [ roadway, rightEdge, sidewalk ]
      [ ]

/-- `branch_3` (violated): an electric bicycle rides along the middle of the roadway, far from the right edge. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider [.electricBicycle] k (m 5) ]
      [ roadway, rightEdge, sidewalk ]
      [ ]

/-- `branch_4` (violated): an electric scooter rides along the middle of the roadway, far from the right edge. -/
def branch_4Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ rider [.electricScooter] k (m 5) ]
      [ roadway, rightEdge, sidewalk ]
      [ ]

/-- `branch_5` (violated): a bicycle rides westward close to the edge, which then lies on its left, not its right. -/
def branch_5Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.bicycle] (m (60 - 2 * (k : Int)), cm 60) Build.west
          (Units.metresPerSecond 2) riderExtent ]
      [ roadway, rightEdge, sidewalk ]
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_100_o1"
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
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated ]

end TrafficSpecWitness.LVMC_11_40_100_o1
