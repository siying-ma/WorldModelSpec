/-
  Witnesses for NRS_484B_287_1b.

  Geometry (every figure the witness's own): a highway region 10 (x ∈ [-100, 100] m,
  y ∈ [-10, 10] m); on it a roadway region 11 (y ∈ [-4, 4] m, lying on highway 10) carrying one
  eastbound lane 12 (same polygon, direction east). A pedestrian overpass region 13 spans the road
  at x ∈ [-3, 3] m. The pedestrian (track 1, half-extent 0.3 × 0.3 × 0.9 m) is at x = 0, starting
  at y = -2 m; a car (track 2, half-extent 2.3 × 0.9 × 0.75 m) drives east along y = 0.
  Three observations at 1 s spacing.

  With the car from x = -25 m at 10 m/s and the pedestrian walking north at 1.5 m/s, the centres'
  closest approach comes 2.47 s, 1.47 s, 0.47 s ahead at a distance of about 1.7 m (horizon 3 s,
  clearance 3 m); with the pedestrian standing, 2.5 s, 1.5 s, 0.5 s ahead at 2 m; creeping at
  0.5 m/s, at 0.75 m. The pedestrian's motion (north) is perpendicular to the lane's axis (east).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_287_1b
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_287_1b

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
/-- A speed in centimetres per second. -/
def cmps (n : Int) : Q := Units.micrometresPerSecond (n * 10000)

-- Binders ↦ tracks: s ↦ 1

def sighted : List RoadUserClass := [.pedestrian]
def blindPed : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

/-- The road: highway, roadway on it, its lane; the overpass when `sep`. -/
def road (sep : Bool) : List Structure :=
  [ Build.rect 10 .highway (m (-100)) (m (-10)) (m 100) (m 10)
  , { Build.rect 11 .roadway (m (-100)) (m (-4)) (m 100) (m 4) with ways := some [10] }
  , Build.lane 12 [(m (-100), m (-4)), (m 100, m (-4)), (m 100, m 4), (m (-100), m 4)] Build.east ]
  ++ (if sep then [Build.rect 13 .pedestrianGradeSeparation (m (-3)) (m (-10)) (m 3) (m 10)] else [])

/-- The pedestrian at (x, y), heading `h`, at `speed`. -/
def ped (cls : List RoadUserClass) (x y : Q) (h : Vec) (speed : Q) : RoadUser :=
  Build.user 1 cls (x, y) h speed (cm 30, cm 30, cm 90)

/-- The car at (x, 0) heading east at `speed`. -/
def car (x : Q) (speed : Q) : RoadUser :=
  Build.user 2 [.motorVehicle] (x, Q.zero) Build.east speed (cm 230, cm 90, cm 75)

def ki (k : Nat) : Int := Int.ofNat k

/-- The car from x = -25 m at 10 m/s. -/
def carAt (k : Nat) : RoadUser := car (m (-25 + 10 * ki k)) (cmps 1000)

/-- Pedestrian walking north from y = -2 m at `v` cm/s. -/
def walker (cls : List RoadUserClass) (v : Int) (k : Nat) : RoadUser :=
  ped cls Q.zero (cm (-200 + v * ki k)) Build.north (cmps v)

/-- Pedestrian standing at y = -2 m. -/
def stander (cls : List RoadUserClass) : RoadUser :=
  ped cls Q.zero (cm (-200)) Build.north Q.zero

def tr (f : Nat → List RoadUser) (sep : Bool := true) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (f k) (road sep) []

/-- `forbid` (violated): A sighted pedestrian walks across the roadway beneath a pedestrian overpass; a vehicle approaches so that their centres would come within the conflict clearance within the horizon; the pedestrian keeps walking. -/
def forbidTrace : Trace := tr fun k => [walker sighted 150 k, carAt k]

/-- `permit` (compliant): The same scene, but the pedestrian stands still until the vehicle has passed. -/
def permitTrace : Trace := tr fun k => [stander sighted, carAt k]

/-- `idle` (not_applicable): A pedestrian crosses the roadway at a point where no pedestrian tunnel or overpass lies. -/
def idleTrace : Trace := tr (fun k => [walker sighted 150 k, carAt k]) (sep := false)

/-- `blind` (unknown): As in forbid, but whether the region the pedestrian crosses at is a pedestrian grade separation is not observed. -/
def blindTrace : Trace := tr fun k => [walker sighted 150 k, carAt k]

/-- `branch_1` (compliant): A pedestrian crosses the roadway under the overpass with no vehicle in the scene: the duty arises and is met. -/
def branch_1Trace : Trace := tr fun k => [walker sighted 150 k]

/-- `branch_2` (not_applicable): A blind pedestrian crosses under the overpass while a vehicle approaches it: NRS_484B_290_o1 applies with this pedestrian as its protected person, so the exception lifts the duty. -/
def branch_2Trace : Trace := tr fun k => [walker blindPed 150 k, carAt k]

/-- `branch_3` (not_applicable): A pedestrian walks east along the lane under the overpass while a
    vehicle approaches: it is not crossing, so the duty does not arise. -/
def branch_3Trace : Trace :=
  tr fun k => [ped sighted (cm (-200 + 150 * ki k)) (cm (-200)) Build.east (cmps 150), carAt k]

/-- `no_effect_1_target` (not_applicable): A blind pedestrian lies in a vehicle's path ahead within the encounter reach under the overpass: NRS_484B_290_o2 applies, this node does not. -/
def no_effect_1_targetTrace : Trace :=
  tr fun k => [ ped blindPed Q.zero (cm (-150)) Build.north Q.zero
              , car (cm (-850 + 300 * ki k)) (cmps 300) ]

/-- `no_effect_1_node` (compliant): A sighted pedestrian under the overpass stands still while a vehicle passes: this node applies, NRS_484B_290_o2 does not. -/
def no_effect_1_nodeTrace : Trace := tr fun k => [stander sighted, carAt k]

/-- `no_effect_2_target` (not_applicable): A vehicle that halted for a blind pedestrian under the overpass moves on: NRS_484B_290_o3 applies, this node does not. -/
def no_effect_2_targetTrace : Trace :=
  tr fun k =>
    [ ped blindPed Q.zero (cm (-250 + 100 * ki k)) Build.north (cmps 100)
    , match k with
      | 0 => car (m (-6)) Q.zero
      | 1 => car (m (-5)) (cmps 200)
      | _ => car (m (-3)) (cmps 300) ]

/-- `no_effect_2_node` (violated): A sighted pedestrian under the overpass walks on into the path of an approaching vehicle: this node applies, NRS_484B_290_o3 does not. -/
def no_effect_2_nodeTrace : Trace := tr fun k => [walker sighted 150 k, carAt k]

/-- `stop_conflict_with_vehicle_on_highway_halt` (compliant): A sighted pedestrian on the roadway beneath a pedestrian overpass lies on the path of a vehicle approaching along the lane so that their centres would come within the conflict clearance within the horizon; the pedestrian stands at rest. -/
def stop_conflict_with_vehicle_on_highway_haltTrace : Trace := tr fun k => [stander sighted, carAt k]

/-- `stop_conflict_with_vehicle_on_highway_drive` (violated): The same situation, the pedestrian walking briskly across the lane in front of the vehicle. -/
def stop_conflict_with_vehicle_on_highway_driveTrace : Trace := tr fun k => [walker sighted 150 k, carAt k]

/-- `stop_conflict_with_vehicle_on_highway_creep` (violated): The same situation, the pedestrian shuffling slowly across the lane in front of the vehicle. -/
def stop_conflict_with_vehicle_on_highway_creepTrace : Trace := tr fun k => [walker sighted 50 k, carAt k]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_287_1b"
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
  , witness "blind" blindTrace (.unknown []) ["st.pedestrian_grade_separation"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .notApplicable
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .compliant
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable
  , witness "no_effect_2_node" no_effect_2_nodeTrace .violated
  , witness "stop_conflict_with_vehicle_on_highway_halt" stop_conflict_with_vehicle_on_highway_haltTrace .compliant
  , witness "stop_conflict_with_vehicle_on_highway_drive" stop_conflict_with_vehicle_on_highway_driveTrace .violated
  , witness "stop_conflict_with_vehicle_on_highway_creep" stop_conflict_with_vehicle_on_highway_creepTrace .violated ]

end TrafficSpecWitness.NRS_484B_287_1b
