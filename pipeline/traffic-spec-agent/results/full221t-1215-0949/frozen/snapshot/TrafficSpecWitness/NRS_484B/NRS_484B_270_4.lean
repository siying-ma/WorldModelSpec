/-
  Witnesses for NRS_484B_270_4.

  Geometry (world frame, +x east, +y north; every figure is the witness's own):
    * bicycle lane 10: x ∈ [-250, 150], y ∈ [0, 2], continuing through the intersection;
    * intersection 20: x ∈ [0, 40], y ∈ [-10, 20];
    * general lane 30 (idle only): x ∈ [-250, 150], y ∈ [3, 6].
  The car (track 1, motor vehicle, half-extents 2 m × 1 m × 0.75 m) heads east; in the bicycle lane
  its centre runs at y = 1 m (footprint y ∈ [0, 2]), in the general lane at y = 4.5 m (footprint
  y ∈ [3.5, 5.5], clear of the bicycle lane). Entering: centre x = -10, -4, 2 m at 1 s spacing and
  6 m/s — the front reaches x = 4 m only at the third instant (at -4 m it ends at -2 m, short of the
  intersection). Every scene declares, for the car, `fact.emergency_at_hand` and
  `fact.on_official_business` false (true for the emergency in `branch_1`), records the car not
  disabled, and has no driveway or alley entrance and no human direction, so no case of
  NRS_484B_270_3_o2 holds unless a witness sets one.
  The cyclist (track 2, bicycle): in `no_effect_1_complied` 100 m ahead of the car at the same speed;
  in `no_effect_1_broken` 5 m ahead and nearly stopped at the first instant only (it leaves the
  scene), the car reaching the intersection 30 s later.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_270_4
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_270_4

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n
def mps (n : Int) : Q := Units.metresPerSecond n

-- Binders ↦ tracks: s ↦ 1

def bicycleLane : Structure := Build.rect 10 .bicycleLaneOrPath (m (-250)) (m 0) (m 150) (m 2)
def intersection : Structure := Build.rect 20 .intersection (m 0) (m (-10)) (m 40) (m 20)
def generalLane : Structure := Build.rect 30 .lane (m (-250)) (m 3) (m 150) (m 6)

/-- The car, heading east at centre `(x, y)` and speed `v`, recorded not disabled. -/
def car (x : Q) (v : Q) (y : Q := cm 100) : RoadUser :=
  { Build.user 1 [.motorVehicle] (x, y) Build.east v (m 2, m 1, cm 75) with disabled := some false }

/-- A cyclist in the bicycle lane, heading east. -/
def cyclist (x : Q) (v : Q) : RoadUser :=
  Build.user 2 [.bicycle] (x, cm 100) Build.east v (m 1, cm 30, cm 80)

/-- The source's declarations for the car: no official business; an emergency only where stated. -/
def carFacts (emergency : Bool := false) : List DeclaredFact :=
  [ Build.fact "fact.emergency_at_hand" [1] emergency
  , Build.fact "fact.on_official_business" [1] false ]

def sceneOf (t : Timestamp) (users : List RoadUser) (structures : List Structure)
    (emergency : Bool := false) : Scene :=
  Build.scene t (some 1) users structures [] (facts := carFacts emergency)

/-- The entering car's centre at instant `k`: -10, -4, 2 m. -/
def enteringX (k : Nat) : Q := m (-10 + 6 * (k : Int))

/-- `forbid` (violated): A car drives along a bicycle lane and, still overlapping it, enters an intersection at 6 m/s; no case of NRS_484B_270_3_o2 holds. -/
def forbidTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [car (enteringX k) (mps 6)] [bicycleLane, intersection]

/-- `permit` (compliant): A car in the bicycle lane is at rest short of the intersection. -/
def permitTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [car (m (-10)) Q.zero] [bicycleLane, intersection]

/-- `idle` (not_applicable): A car in a general lane, overlapping no bicycle lane, enters the intersection. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [car (enteringX k) (mps 6) (cm 450)] [bicycleLane, generalLane, intersection]

/-- `blind` (unknown): A car near the bicycle lane enters the intersection, but whether its footprint overlaps the bicycle lane is not observed. -/
def blindTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [car (enteringX k) (mps 6)] [bicycleLane, intersection]

/-- `branch_1` (not_applicable): As forbid, but the source declares an emergency at hand for the car (the case emergency of NRS_484B_270_3_o2 holds). -/
def branch_1Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [car (enteringX k) (mps 6)] [bicycleLane, intersection] (emergency := true)

/-- `no_effect_1_complied` (violated): A car driving within the bicycle lane, with no cyclist or protected pedestrian in conflict (NRS_484B_270_3_o1 applies to a cyclist further ahead and is complied with), enters the intersection. -/
def no_effect_1_compliedTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t
      [car (enteringX k) (mps 6), cyclist (m (90 + 6 * (k : Int))) (mps 6)]
      [bicycleLane, intersection]

/-- The car's centre in `no_effect_1_broken` at instant `k`: -178 + 6k m, entering at k = 30. -/
def brokenX (k : Nat) : Q := m (-178 + 6 * (k : Int))

/-- `no_effect_1_broken` (violated): A car driving within the bicycle lane moves on in conflict with a cyclist in the lane (NRS_484B_270_3_o1 violated) and enters the intersection. -/
def no_effect_1_brokenTrace : Trace :=
  Build.trace 31 0 (Units.seconds 1) fun k t =>
    sceneOf t
      ((car (brokenX k) (mps 6)) ::
        (if k == 0 then [cyclist (m (-173)) (mps 1)] else []))
      [bicycleLane, intersection]

/-- `stop_within_intersection_in_bicycle_lane_halt` (compliant): A car whose footprint overlaps a bicycle lane and, since the previous observation, an intersection, with no case of NRS_484B_270_3_o2 holding, is at rest. -/
def stop_within_intersection_in_bicycle_lane_haltTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    sceneOf t [car (m 10) Q.zero] [bicycleLane, intersection]

/-- `stop_within_intersection_in_bicycle_lane_drive` (violated): The same situation, the car drives on through the intersection at 6 m/s. -/
def stop_within_intersection_in_bicycle_lane_driveTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [car (m (10 + 6 * (k : Int))) (mps 6)] [bicycleLane, intersection]

/-- `stop_within_intersection_in_bicycle_lane_creep` (violated): The same situation, the car creeps through the intersection at 0.5 m/s. -/
def stop_within_intersection_in_bicycle_lane_creepTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    sceneOf t [car (cm (1000 + 50 * (k : Int))) (cm 50)] [bicycleLane, intersection]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_270_4"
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
  , witness "blind" blindTrace (.unknown []) ["rel.occupies"]
  , witness "branch_1" branch_1Trace .notApplicable
  , witness "no_effect_1_complied" no_effect_1_compliedTrace .violated
  , witness "no_effect_1_broken" no_effect_1_brokenTrace .violated
  , witness "stop_within_intersection_in_bicycle_lane_halt" stop_within_intersection_in_bicycle_lane_haltTrace .compliant
  , witness "stop_within_intersection_in_bicycle_lane_drive" stop_within_intersection_in_bicycle_lane_driveTrace .violated
  , witness "stop_within_intersection_in_bicycle_lane_creep" stop_within_intersection_in_bicycle_lane_creepTrace .violated ]

end TrafficSpecWitness.NRS_484B_270_4
