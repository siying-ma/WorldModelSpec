/-
  Witnesses for NRS_484B_117_1.

  Geometry (the witness's own figures, none of them in the rule): a roadway rectangle
  x ∈ [-50, 50] m, y ∈ [0, 5] m; a sidewalk rectangle beside it, x ∈ [-50, 50] m, y ∈ [5, 8] m
  (curb at y = 5, property line at y = 8). In the branch scenes an entrance rectangle
  x ∈ [-3, 3] m, y ∈ [5, 8] m marks where a driveway (private) or an alley (public) crosses the
  sidewalk. The subject (track 1) is a car with half-extents 2.25 × 0.9 × 0.75 m.
  Along the sidewalk the car's centre runs at y = 6.5 m heading east (footprint y ∈ [5.6, 7.4],
  wholly on the sidewalk); on the roadway at y = 2.5 m (footprint y ∈ [1.6, 3.4], off the
  sidewalk). Three observations 1 s apart. Speeds: 5 m/s driving, 1 m/s creeping (ten times the
  standstill tolerance of the reading), 0 at rest.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_117_1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_117_1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

def roadway : Structure := Build.rect 10 .roadway (m (-50)) (m 0) (m 50) (m 5)
def sidewalk : Structure := Build.rect 20 .sidewalk (m (-50)) (m 5) (m 50) (m 8)

/-- A driveway entrance crossing the sidewalk, recorded private. -/
def drivewayEntrance : Structure :=
  { Build.rect 30 .drivewayOrAlleyEntrance (m (-3)) (m 5) (m 3) (m 8) with
    entranceKind := some .driveway, privateWay := some true }

/-- An alley entrance crossing the sidewalk, recorded public. -/
def alleyEntrance : Structure :=
  { Build.rect 30 .drivewayOrAlleyEntrance (m (-3)) (m 5) (m 3) (m 8) with
    entranceKind := some .alley, privateWay := some false }

/-- The car along the sidewalk, moving east at `v` m/s (in hundredths) from x = 0. -/
def carAlongSidewalk (vCm : Int) (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm (vCm * (k : Int)), cm 650) Build.east (cm vCm) carExtent

/-- A sidewalk scene away from any entrance. -/
def sidewalkScene (vCm : Int) (k : Nat) (t : Timestamp) : Scene :=
  Build.scene t (some 1) [carAlongSidewalk vCm k] [roadway, sidewalk] []

/-- `forbid` (violated): A car drives along a sidewalk between the curb and the property line, away from any driveway or alley entrance. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sidewalkScene 500 k t

/-- `permit` (compliant): A car stands at rest with its footprint on a sidewalk away from any entrance. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sidewalkScene 0 k t

/-- `idle` (not_applicable): A car drives along the roadway; its footprint overlaps no sidewalk. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (5 * (k : Int)), cm 250) Build.east (m 5) carExtent ]
      [ roadway, sidewalk ]
      [ ]

/-- `blind` (unknown): A car's footprint overlaps a sidewalk away from any entrance, but its speed is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sidewalkScene 500 k t

/-- The car crossing the sidewalk northward at x = 0, 3 m/s, from the roadway into the entrance. -/
def carCrossing (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (m 0, m (4 + 3 * (k : Int))) Build.north (m 3) carExtent

/-- `branch_1` (not_applicable): A car crosses the sidewalk at a driveway entrance the source records as private, turning into the driveway. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [carCrossing k] [roadway, sidewalk, drivewayEntrance] []

/-- `branch_2` (not_applicable): A car crosses the sidewalk at an alley entrance recorded as public. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [carCrossing k] [roadway, sidewalk, alleyEntrance] []

/-- `stop_within_sidewalk_area_halt` (compliant): A car's footprint overlaps a sidewalk away from any driveway or alley entrance; it stands at rest there. -/
def stop_within_sidewalk_area_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sidewalkScene 0 k t

/-- `stop_within_sidewalk_area_drive` (violated): The same place: the car's footprint overlaps the sidewalk away from any entrance, and it drives along it at an ordinary driving speed. -/
def stop_within_sidewalk_area_driveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sidewalkScene 500 k t

/-- `stop_within_sidewalk_area_creep` (violated): The same place: the car's footprint overlaps the sidewalk away from any entrance, and it creeps along it at walking pace, faster than the standstill tolerance. -/
def stop_within_sidewalk_area_creepTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t => sidewalkScene 100 k t

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_117_1"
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
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "stop_within_sidewalk_area_halt" stop_within_sidewalk_area_haltTrace .compliant
  , witness "stop_within_sidewalk_area_drive" stop_within_sidewalk_area_driveTrace .violated
  , witness "stop_within_sidewalk_area_creep" stop_within_sidewalk_area_creepTrace .violated ]

end TrafficSpecWitness.NRS_484B_117_1
