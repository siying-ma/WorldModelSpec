/-
  Witnesses for NRS_484B_113_3.

  Geometry (the witness's own figures, none in the rule): a highway region 100 m × 40 m centred on
  the origin (id 10) holding a roadway 8 m wide along the x axis (id 11, y ∈ [-4, 4]). Cars are
  4.5 m × 1.8 m bodies; a pedestrian 0.6 m × 0.6 m.
  - forbid / idle / blind: the subject car (track 1) points north at (0, 4) and moves south at
    2 m/s (backing out of a driveway; in `idle` it points south, driving forward); car 2 travels
    east along y = 0 from x = −10 at 5 m/s. The centres meet at t = 2 s from the first instant:
    closest distance 0 m within 3 s. Instants every 0.5 s, three of them, the bodies apart.
  - permit: the subject backs alone along the roadway.
  - branch_1: the subject points north at (0, 2) and backs south at 1 m/s; a pedestrian (track 3)
    walks west along y = 0 from x = 3 at 1.5 m/s: the centres meet 2 s after the first instant.
  - branch_2: the subject points north at (0, 5.5) and backs south at 2 m/s toward a parked car
    (track 2) at rest at (0, 0): the closest approach would be 0 m at 2.75 s, but the parked car is
    not moving traffic. Instants every 0.1 s, the bodies apart.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_113_3
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_113_3

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)
def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)

/-- The highway (the whole public way) and the roadway on it. -/
def structures : List Structure :=
  [ Build.rect 10 .highway (m (-50)) (m (-20)) (m 50) (m 20)
  , Build.rect 11 .roadway (m (-50)) (m (-4)) (m 50) (m 4) ]

/-- A car whose body points along `heading` and that moves along `motion` at `speed`. -/
def car (track : TrackId) (pos heading motion : Vec) (speed : Q) : RoadUser :=
  Build.withKin (Build.user track [.motorVehicle] pos heading speed carExtent)
    fun k => { k with velocity := some (Build.scale motion speed) }

/-- `forbid` (violated): A car backs out of a driveway across the roadway while a car travelling along the roadway approaches it; under constant velocities their centres come within the conflict clearance inside the conflict horizon. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 0, cm (400 - 100 * (k : Int))) Build.north Build.south (m 2)
      , car 2 (cm (-1000 + 250 * (k : Int)), m 0) Build.east Build.east (m 5) ]
      structures
      [ ]

/-- `permit` (compliant): A car backs along an empty roadway; no other road user is in the scene. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car 1 (cm (-100 * (k : Int)), m 2) Build.east Build.west (m 2) ]
      structures
      [ ]

/-- `idle` (not_applicable): A car drives forward toward an approaching car with a closing conflict; it is not backing. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 0, cm (400 - 100 * (k : Int))) Build.south Build.south (m 2)
      , car 2 (cm (-1000 + 250 * (k : Int)), m 0) Build.east Build.east (m 5) ]
      structures
      [ ]

/-- `blind` (unknown): A car moves while a car travelling along the roadway approaches in conflict, but the heading of the subject is not observed, so whether it is backing cannot be decided. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 0, cm (400 - 100 * (k : Int))) Build.north Build.south (m 2)
      , car 2 (cm (-1000 + 250 * (k : Int)), m 0) Build.east Build.east (m 5) ]
      structures
      [ ]

/-- `branch_1` (violated): A car backs out of a parking space while a pedestrian walks behind it; their centres come within the pedestrian clearance inside the pedestrian horizon. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 0, cm (200 - 50 * (k : Int))) Build.north Build.south (m 1)
      , Build.user 3 [.pedestrian] (cm (300 - 75 * (k : Int)), m 0) Build.west (cm 150) pedExtent ]
      structures
      [ ]

/-- `branch_2` (compliant): A car backs slowly toward a parked car at rest at the curb, with no pedestrian present; the parked car is not moving traffic, so no conflict this subsection reads exists. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.milliseconds 100) fun k t =>
    Build.scene t (some 1)
      [ car 1 (m 0, cm (550 - 20 * (k : Int))) Build.north Build.south (m 2)
      , Build.user 2 [.motorVehicle] (m 0, m 0) Build.north Q.zero carExtent ]
      structures
      [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_113_3"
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
  , witness "blind" blindTrace (.unknown []) ["kin.heading"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .compliant ]

end TrafficSpecWitness.NRS_484B_113_3
