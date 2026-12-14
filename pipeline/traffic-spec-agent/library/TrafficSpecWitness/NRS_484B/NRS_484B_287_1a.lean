/-
  Witnesses for NRS_484B_287_1a.

  Geometry (every figure the witness's own): a highway (region 100) x ∈ [-20, 120], y ∈ [-8, 8]
  m, sidewalks included; its roadway (101) y ∈ [-4, 4], lying on the highway; two lanes, 102
  (y ∈ [-4, 0], eastbound) and 103 (y ∈ [0, 4], westbound). In `idle` a marked crosswalk (104)
  x ∈ [48, 52] spans the roadway.

  The pedestrian (track 1, half-extent 0.3 × 0.3 m) stands at x = 50 m, y = -3 m at the first
  instant, in lane 102, and either stays at rest, walks north at 1.5 m/s ("drive") or shuffles
  north at 0.3 m/s ("creep"). The vehicle (track 2, a motor vehicle, half-extent 2.3 × 0.9 m)
  drives east along lane 102 at y = -2 m at 10 m/s from x = 30 m. Three instants, 0.5 s apart.

  Closest approach of the centres (constant velocities) at each instant: at rest, 1 m away after
  2.0/1.5/1.0 s; walking at 1.5 m/s, about 1.98 m after about 1.97/1.47/0.97 s; at 0.3 m/s, about
  1.1 m. All well inside the 3 s horizon and below the 3 m clearance. Walking north the pedestrian
  moves across the eastbound lane's axis (cosine 0 against 0.87): it crosses.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_287_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_287_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def hwId : RegionId := 100
def rwId : RegionId := 101
def laneEId : RegionId := 102
def laneWId : RegionId := 103
def cwId : RegionId := 104

def highway : Structure := Build.rect hwId .highway (m (-20)) (m (-8)) (m 120) (m 8)
def roadway : Structure :=
  { Build.rect rwId .roadway (m (-20)) (m (-4)) (m 120) (m 4) with ways := some [hwId] }
def laneE : Structure :=
  { Build.lane laneEId [(m (-20), m (-4)), (m 120, m (-4)), (m 120, m 0), (m (-20), m 0)] Build.east
      with ways := some [hwId] }
def laneW : Structure :=
  { Build.lane laneWId [(m (-20), m 0), (m 120, m 0), (m 120, m 4), (m (-20), m 4)] Build.west
      with ways := some [hwId] }
def crosswalk : Structure :=
  { Build.rect cwId .crosswalk (m 48) (m (-4)) (m 52) (m 4) with marked := some true, ways := some [hwId] }

def carriageway : List Structure := [highway, roadway, laneE, laneW]

def pedExtent : Q × Q × Q := (cm 30, cm 30, cm 90)
def vehExtent : Q × Q × Q := (cm 230, cm 90, cm 75)

/-- The pedestrian at instant `k` (0.5 s apart), walking north at `speedCm` cm/s from (50, -3). -/
def pedestrian (classes : List RoadUserClass) (speedCm : Int) (k : Nat) : RoadUser :=
  Build.user 1 classes (m 50, Q.add (m (-3)) (cm (speedCm * (Int.ofNat k) / 2))) Build.north
    (cm speedCm) pedExtent

def sighted : List RoadUserClass := [.pedestrian]
def blindPed : List RoadUserClass := [.pedestrian, .pedestrianWithWhiteCaneOrGuideAnimal]

/-- The vehicle at instant `k`: east along lane 102 at 10 m/s from x = 30 m. -/
def vehicle (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (Q.add (m 30) (m (5 * Int.ofNat k)), m (-2)) Build.east
    (Units.metresPerSecond 10) vehExtent

/-- A vehicle moving off after a halt near the pedestrian: at rest at x = 44 m, then 1 and 2 m/s. -/
def movingOff (k : Nat) : RoadUser :=
  match k with
  | 0 => Build.user 2 [.motorVehicle] (m 44, m (-2)) Build.east (Units.metresPerSecond 0) vehExtent
  | 1 => Build.user 2 [.motorVehicle] (Q.add (m 44) (cm 25), m (-2)) Build.east
           (Units.metresPerSecond 1) vehExtent
  | _ => Build.user 2 [.motorVehicle] (Q.add (m 44) (cm 75), m (-2)) Build.east
           (Units.metresPerSecond 2) vehExtent

def scenes (users : Nat → List RoadUser) (structures : List Structure) : Trace :=
  Build.trace 3 0 (Units.milliseconds 500) fun k t =>
    Build.scene t (some 1) (users k) structures []

/-- `forbid` (violated): A sighted pedestrian walks across a highway's roadway mid-block, outside any crosswalk; a vehicle on the roadway approaches so that their centres would come within the conflict clearance within the horizon; the pedestrian keeps walking. -/
def forbidTrace : Trace :=
  scenes (fun k => [pedestrian sighted 150 k, vehicle k]) carriageway

/-- `permit` (compliant): The same scene, but the pedestrian stands still on the roadway until the vehicle has passed. -/
def permitTrace : Trace :=
  scenes (fun k => [pedestrian sighted 0 k, vehicle k]) carriageway

/-- `idle` (not_applicable): The pedestrian crosses within a marked crosswalk while a vehicle approaches. -/
def idleTrace : Trace :=
  scenes (fun k => [pedestrian sighted 150 k, vehicle k]) (carriageway ++ [crosswalk])

/-- `blind` (unknown): As in forbid, but whether the region the pedestrian stands in is a crosswalk is not observed. -/
def blindTrace : Trace := forbidTrace

/-- `branch_1` (compliant): A pedestrian crosses the roadway mid-block outside any crosswalk with no vehicle in the scene: the duty arises and is met. -/
def branch_1Trace : Trace :=
  scenes (fun k => [pedestrian sighted 150 k]) carriageway

/-- `branch_2` (not_applicable): A pedestrian of the blind-pedestrian class crosses mid-block outside any crosswalk while a vehicle approaches it: NRS_484B_290_o1 applies to that vehicle with this pedestrian as its protected person, so the exception lifts the duty. -/
def branch_2Trace : Trace :=
  scenes (fun k => [pedestrian blindPed 150 k, vehicle k]) carriageway

/-- `no_effect_1_target` (not_applicable): A blind pedestrian lies in a vehicle's path ahead on the roadway within the encounter reach: NRS_484B_290_o2 applies to it, and this node does not apply. -/
def no_effect_1_targetTrace : Trace :=
  scenes (fun k => [pedestrian blindPed 0 k, vehicle k]) carriageway

/-- `no_effect_1_node` (compliant): A sighted pedestrian crossing mid-block stands still while a vehicle passes: this node applies and NRS_484B_290_o2 does not apply to the pedestrian. -/
def no_effect_1_nodeTrace : Trace :=
  scenes (fun k => [pedestrian sighted 0 k, vehicle k]) carriageway

/-- `no_effect_2_target` (not_applicable): A vehicle that halted for a blind pedestrian on the roadway moves on: NRS_484B_290_o3 applies to it, and this node does not apply. -/
def no_effect_2_targetTrace : Trace :=
  scenes (fun k => [pedestrian blindPed 150 k, movingOff k]) carriageway

/-- `no_effect_2_node` (violated): A sighted pedestrian crossing mid-block walks on into the path of an approaching vehicle within the conflict horizon: this node applies and NRS_484B_290_o3 does not apply to the pedestrian. -/
def no_effect_2_nodeTrace : Trace :=
  scenes (fun k => [pedestrian sighted 150 k, vehicle k]) carriageway

/-- `stop_conflict_with_vehicle_on_highway_halt` (compliant): A sighted pedestrian on the roadway mid-block, outside any crosswalk, lies on the path of a vehicle approaching along the lane so that their centres would come within the conflict clearance within the horizon; the pedestrian stands at rest. -/
def stop_conflict_with_vehicle_on_highway_haltTrace : Trace :=
  scenes (fun k => [pedestrian sighted 0 k, vehicle k]) carriageway

/-- `stop_conflict_with_vehicle_on_highway_drive` (violated): The same situation, the pedestrian walking briskly across the lane in front of the vehicle. -/
def stop_conflict_with_vehicle_on_highway_driveTrace : Trace :=
  scenes (fun k => [pedestrian sighted 150 k, vehicle k]) carriageway

/-- `stop_conflict_with_vehicle_on_highway_creep` (violated): The same situation, the pedestrian shuffling slowly across the lane in front of the vehicle. -/
def stop_conflict_with_vehicle_on_highway_creepTrace : Trace :=
  scenes (fun k => [pedestrian sighted 30 k, vehicle k]) carriageway

/-- A northbound lane of a side street (105), x ∈ [100, 104], y ∈ [10, 40]: away from the
    pedestrian, its axis along the pedestrian's motion. -/
def sideLane : Structure :=
  Build.lane 105 [(m 100, m 10), (m 104, m 10), (m 104, m 40), (m 100, m 40)] Build.north

/-- `branch_3` (violated): as in forbid, with a northbound side-street lane the pedestrian does not
    occupy: moving along the axis of a lane it is not on does not make its crossing a walk along. -/
def branch_3Trace : Trace :=
  scenes (fun k => [pedestrian sighted 150 k, vehicle k]) (carriageway ++ [sideLane])

/-- The pedestrian walking east along lane 102 at 1.5 m/s from (50, -3). -/
def pedestrianAlong (k : Nat) : RoadUser :=
  Build.user 1 sighted (Q.add (m 50) (cm (75 * Int.ofNat k)), m (-3)) Build.east
    (cm 150) pedExtent

/-- `branch_4` (not_applicable): the pedestrian walks along the eastbound lane, not across it,
    while the vehicle comes up behind: it crosses no highway. -/
def branch_4Trace : Trace :=
  scenes (fun k => [pedestrianAlong k, vehicle k]) carriageway

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_287_1a"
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
  , witness "blind" blindTrace (.unknown []) ["st.crosswalk"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .notApplicable
  , witness "no_effect_1_target" no_effect_1_targetTrace .notApplicable
  , witness "no_effect_1_node" no_effect_1_nodeTrace .compliant
  , witness "no_effect_2_target" no_effect_2_targetTrace .notApplicable
  , witness "no_effect_2_node" no_effect_2_nodeTrace .violated
  , witness "stop_conflict_with_vehicle_on_highway_halt" stop_conflict_with_vehicle_on_highway_haltTrace .compliant
  , witness "stop_conflict_with_vehicle_on_highway_drive" stop_conflict_with_vehicle_on_highway_driveTrace .violated
  , witness "stop_conflict_with_vehicle_on_highway_creep" stop_conflict_with_vehicle_on_highway_creepTrace .violated ]

end TrafficSpecWitness.NRS_484B_287_1a
