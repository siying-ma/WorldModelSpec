/-
  Witnesses for LVMC_11_22_040_o1.

  Geometry (world frame, +x east, +y north), the same in every witness:
    region 10, roadway: x 0…100 m, y −7…0 m;
    region 11, sidewalk: x 0…100 m, y 0…3 m (north of the roadway, up to the storefronts);
    region 12, driveway entrance (kind driveway): x 60…66 m, y −1…3 m, crossing the sidewalk; its
      private attribute is recorded true, except in `branch_2` where it is recorded false.
  The subject (track 1) is a car (motor vehicle) of half-extent 2.25 × 0.9 × 0.75 m. Mid-block on
  the sidewalk it runs east at y = 1.5 m (footprint y 0.6…2.4 m), x from 10 m, well clear of the
  entrance; at the entrance it runs north at x = 63 m. Three instants, one second apart; occupancy
  is derived from the footprints. The reading's halt tolerance is 0.1 m/s: driving is 5 m/s,
  creeping 1 m/s, at rest 0 m/s.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_22_040_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_22_040_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def carExtent : Q × Q × Q := (cm 225, cm 90, cm 75)

/-- The street: roadway, sidewalk and a driveway entrance whose private attribute is `priv`. -/
def street (priv : Bool) : List Structure :=
  [ Build.rect 10 .roadway (m 0) (m (-7)) (m 100) (m 0)
  , Build.rect 11 .sidewalk (m 0) (m 0) (m 100) (m 3)
  , { Build.rect 12 .drivewayOrAlleyEntrance (m 60) (m (-1)) (m 66) (m 3) with
        entranceKind := some .driveway, privateWay := some priv } ]

/-- The car on the sidewalk mid-block, running east at `v` m/s (in cm/s) from x = 10 m. -/
def sidewalkCar (vCm : Int) (k : Nat) : RoadUser :=
  Build.user 1 [.motorVehicle] (cm (1000 + vCm * (k : Int)), cm 150) Build.east (cm vCm) carExtent

/-- A trace of the car mid-block on the sidewalk at `vCm` cm/s. -/
def sidewalkTrace (vCm : Int) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [ sidewalkCar vCm k ] (street true) [ ]

/-- `forbid` (violated): A car drives along the sidewalk past storefronts, its footprint on a sidewalk region and on no driveway entrance. -/
def forbidTrace : Trace := sidewalkTrace 500

/-- `permit` (compliant): A car whose footprint overlaps the sidewalk away from any driveway is at rest. -/
def permitTrace : Trace := sidewalkTrace 0

/-- The car crossing the sidewalk northward at the driveway entrance, 1 m/s. -/
def entranceTrace (priv : Bool) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m 63, cm (-50 + 100 * (k : Int))) Build.north (m 1) carExtent ]
      (street priv) [ ]

/-- `idle` (not_applicable): A car crosses the sidewalk at a driveway entrance recorded private, or drives on the roadway. -/
def idleTrace : Trace := entranceTrace true

/-- `blind` (unknown): A car's footprint overlaps the sidewalk away from any driveway, but its speed is unrecorded. -/
def blindTrace : Trace := sidewalkTrace 500

/-- `stop_within_sidewalk_area_halt` (compliant): A car's footprint overlaps a sidewalk region mid-block, on no driveway entrance; the car is at rest. -/
def stop_within_sidewalk_area_haltTrace : Trace := sidewalkTrace 0

/-- `stop_within_sidewalk_area_drive` (violated): The same car on the same sidewalk region, on no driveway entrance, moves along it at ordinary driving speed. -/
def stop_within_sidewalk_area_driveTrace : Trace := sidewalkTrace 500

/-- `stop_within_sidewalk_area_creep` (violated): The same car on the same sidewalk region, on no driveway entrance, creeps along it at walking pace, above the halt speed tolerance. -/
def stop_within_sidewalk_area_creepTrace : Trace := sidewalkTrace 100

/-- `branch_1` (not_applicable): the car drives east on the roadway at 10 m/s, its footprint on no sidewalk. -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.motorVehicle] (m (10 + 10 * (k : Int)), cm (-350)) Build.east (m 10) carExtent ]
      (street true) [ ]

/-- `branch_2` (violated): the car crosses the sidewalk at an entrance recorded public (not private),
    moving: the exception does not lift the duty. -/
def branch_2Trace : Trace := entranceTrace false

/-- `branch_3` (not_applicable): a pedestrian walks along the sidewalk at 1.4 m/s; no vehicle. -/
def branch_3Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ Build.user 1 [.pedestrian] (cm (1000 + 140 * (k : Int)), cm 150) Build.east (cm 140)
          (cm 25, cm 25, cm 90) ]
      (street true) [ ]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_22_040_o1"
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
  , witness "stop_within_sidewalk_area_halt" stop_within_sidewalk_area_haltTrace .compliant
  , witness "stop_within_sidewalk_area_drive" stop_within_sidewalk_area_driveTrace .violated
  , witness "stop_within_sidewalk_area_creep" stop_within_sidewalk_area_creepTrace .violated
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .notApplicable ]

end TrafficSpecWitness.LVMC_11_22_040_o1
