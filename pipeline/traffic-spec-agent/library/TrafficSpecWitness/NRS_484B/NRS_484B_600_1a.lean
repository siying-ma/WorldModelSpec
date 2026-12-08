/-
  Witnesses for NRS_484B_600_1a.

  Geometry (every figure here is the witness's own and appears nowhere in the rule):
  - a highway (region 20), the rectangle x ∈ [0, 2000] m, y ∈ [−2, 10] m;
  - lane 10, x ∈ [0, 2000] m, y ∈ [0, 3.6] m, direction east, carrying its width and its sight
    distance; lane 11, y ∈ [3.6, 7.2] m, the adjacent lane east (branch_8 only);
  - x (track 1), a motor vehicle 4.5 m long and 1.8 m wide (half-extents 2.25, 0.9, 0.75 m),
    centred on y = 1.8 m, heading east, at its stated speed, at x = 100 m + speed · k at the k-th
    of three observations one second apart;
  - y (track 2), where present, a motor vehicle of the same size heading east at x's speed, its
    rear the stated surface gap ahead of x's front (in lane 10, or in lane 11 for branch_8).
  - the environment states every surface atom (false unless the narrative sets it) and the
    visibility distance; x's road curvature is stated.
  Reading values (stopping distance = v·2.5 + v²/(2·decel)):
  - forbid: 30 m/s on ice: 75 + 300 = 375 m ≫ 80 m sight distance;
  - permit: 15 m/s dry: 37.5 + 25 = 62.5 m ≤ 200 m; width 3.6 − 1.8 = 1.8 m ≥ 0.45 m;
  - branch_1: 20 m/s dry, gap 10 m < 40 m; branch_2: 25 m/s, 625 · 0.01 = 6.25 > 3 m/s²;
  - branch_3: fog, visibility 50 m < 62.5 m; branch_4: lane 2.0 m, 0.2 m < 0.45 m;
  - branch_5/6: 25 m/s wet road / precipitation, sight 140 m: wet 154.4 m > 140 m (dry 131.9 m
    would hold, branch_11); branch_7: dry 20 m/s, gap 50 m ≥ 40 m; branch_8: the 10 m gap is to a
    vehicle in the adjacent lane, not followed; branch_9: wet 20 m/s gap 60 m < 80 m (dry 40 m
    would hold); branch_10: ice 10 m/s gap 50 m < 60 m (wet 40 m would hold).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_600_1a
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_600_1a

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: x ↦ 1

/-- Lane 10 (y ∈ [0, 3.6] m), east, with its width and sight distance. -/
def lane10 (width : Q) (sight : Option Q) : Structure :=
  let l := Build.lane 10 [(m 0, m 0), (m 2000, m 0), (m 2000, cm 360), (m 0, cm 360)] Build.east
  { l with lane := l.lane.map (fun li => { li with width := some width }), sightDistance := sight }

/-- Lane 11 (y ∈ [3.6, 7.2] m), the adjacent lane east. -/
def lane11 : Structure :=
  let l := Build.lane 11 [(m 0, cm 360), (m 2000, cm 360), (m 2000, cm 720), (m 0, cm 720)] Build.east
  { l with lane := l.lane.map (fun li => { li with width := some (cm 360) }), sightDistance := some (m 200) }

def highway : Structure := Build.rect 20 .highway (m 0) (m (-2)) (m 2000) (m 10)

/-- The environment: surface atoms stated, visibility distance. -/
def envOf (wet precip ice : Bool) (vis : Q) : Env :=
  { precipitation := some precip, wetRoad := some wet, iceOrSnow := some ice, visibility := some vis }

def dryEnv : Env := envOf false false false (m 2000)

/-- x's front position (cm along the lane) at observation k at speed v m/s. -/
def xCentreCm (v : Int) (k : Nat) : Int := 10000 + v * 100 * (Int.ofNat k)

/-- The subject x: classes, speed v m/s, half-width, curvature at its position. -/
def subjectX (cls : List RoadUserClass) (v : Int) (halfWidth : Q) (curv : Q) (k : Nat) : RoadUser :=
  let u := Build.user 1 cls (cm (xCentreCm v k), cm 180) Build.east (Units.metresPerSecond v)
    (cm 225, halfWidth, cm 75)
  { u with roadCurvature := some curv }

/-- A vehicle y ahead of x at the same speed, its rear `gapM` m beyond x's front, centred at `yCm`. -/
def leadY (v : Int) (gapM : Int) (yCm : Int) (k : Nat) : RoadUser :=
  Build.user 2 [.motorVehicle] (cm (xCentreCm v k + 450 + gapM * 100), cm yCm) Build.east
    (Units.metresPerSecond v) (cm 225, cm 90, cm 75)

/-- A three-observation trace of x on lane 10. -/
def roadTrace (v : Int) (env : Env) (sight : Option Q) (curv : Q := Q.zero)
    (laneWidth : Q := cm 360) (halfWidth : Q := cm 90) (cls : List RoadUserClass := [.motorVehicle])
    (lead : Option (Int × Int) := none) (extra : List Structure := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      (subjectX cls v halfWidth curv k :: (match lead with
        | some (gap, yCm) => [leadY v gap yCm k]
        | none => []))
      ([lane10 laneWidth sight, highway] ++ extra)
      []
      (env := env)

/-- `forbid` (violated): x (ru.aggregate vehicle) at kin.speed 30 m/s on a lane with env.ice_or_snow true, st.sight_distance 80 m, env.visibility 1000 m, st.curvature 0, st.lane_width 3.6 m, kin.extent width 1.8 m, no other road user: its stopping distance under the ice model far exceeds 80 m. -/
def forbidTrace : Trace :=
  roadTrace 30 (envOf false false true (m 1000)) (some (m 80))

/-- `permit` (compliant): x at kin.speed 15 m/s, dry surface (env.wet_road, env.ice_or_snow, env.precipitation false), st.sight_distance 200 m, env.visibility 2000 m, st.curvature 0, st.lane_width 3.6 m, kin.extent width 1.8 m; no other road user in the scene, so the traffic bound is met and every other bound holds. -/
def permitTrace : Trace :=
  roadTrace 15 dryEnv (some (m 200))

/-- `idle` (not_applicable): The subject is a bicycle (a device moved by human power, excluded from DEF-NRS-484A-320::vehicle) at 10 m/s: the rule does not apply. -/
def idleTrace : Trace :=
  roadTrace 10 dryEnv (some (m 200)) (halfWidth := cm 30) (cls := [.bicycle])

/-- `blind` (unknown): As permit, but st.sight_distance is not observed at x: the stopping bound cannot be decided and every other bound holds. -/
def blindTrace : Trace :=
  roadTrace 15 dryEnv (some (m 200))

/-- `branch_1` (violated): As permit at 20 m/s, but a vehicle y of the traffic aggregate on the highway is ahead of x in its lane with aligned heading (drv.interaction.following) at rel.surface_gap 10 m, below 20 m/s times the dry headway. -/
def branch_1Trace : Trace :=
  roadTrace 20 dryEnv (some (m 200)) (lead := some (10, 180))

/-- `branch_2` (violated): As permit at 25 m/s with st.sight_distance 300 m, but st.curvature at x 0.01 /m: speed squared times curvature exceeds the lateral bound. -/
def branch_2Trace : Trace :=
  roadTrace 25 dryEnv (some (m 300)) (curv := Q.div (Units.perMetre 1) (Q.ofInt 100))

/-- `branch_3` (violated): as permit, but fog: env.visibility 50 m, below the 62.5 m dry stopping distance at 15 m/s. -/
def branch_3Trace : Trace :=
  roadTrace 15 (envOf false false false (m 50)) (some (m 200))

/-- `branch_4` (violated): as permit, but lane 10 is 2.0 m wide: 0.2 m of clearance, below 15 m/s times the clearance rate. -/
def branch_4Trace : Trace :=
  roadTrace 15 dryEnv (some (m 200)) (laneWidth := cm 200)

/-- `branch_5` (violated): wet road at 25 m/s, sight distance 140 m: the wet stopping distance (154.4 m) exceeds it. -/
def branch_5Trace : Trace :=
  roadTrace 25 (envOf true false false (m 2000)) (some (m 140))

/-- `branch_6` (violated): as branch_5 with precipitation falling and the road not recorded wet. -/
def branch_6Trace : Trace :=
  roadTrace 25 (envOf false true false (m 2000)) (some (m 140))

/-- `branch_7` (compliant): dry, 20 m/s, following y in the lane at a 50 m gap, above 20 m/s times the dry headway. -/
def branch_7Trace : Trace :=
  roadTrace 20 dryEnv (some (m 200)) (lead := some (50, 180))

/-- `branch_8` (compliant): dry, 20 m/s, y 10 m ahead but in the adjacent lane 11: x does not follow it. -/
def branch_8Trace : Trace :=
  roadTrace 20 dryEnv (some (m 200)) (lead := some (10, 540)) (extra := [lane11])

/-- `branch_9` (violated): wet road, 20 m/s, following y at 60 m: above the dry headway, below the wet one. -/
def branch_9Trace : Trace :=
  roadTrace 20 (envOf true false false (m 2000)) (some (m 200)) (lead := some (60, 180))

/-- `branch_10` (violated): icy road, 10 m/s, following y at 50 m: above the wet headway, below the icy one. -/
def branch_10Trace : Trace :=
  roadTrace 10 (envOf false false true (m 2000)) (some (m 200)) (lead := some (50, 180))

/-- `branch_11` (compliant): dry at 25 m/s with sight distance 140 m: the dry stopping distance (131.9 m) is within it. -/
def branch_11Trace : Trace :=
  roadTrace 25 dryEnv (some (m 140))

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_600_1a"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("x", 1)]
    expected := expected
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.sight_distance"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .compliant
  , witness "branch_8" branch_8Trace .compliant
  , witness "branch_9" branch_9Trace .violated
  , witness "branch_10" branch_10Trace .violated
  , witness "branch_11" branch_11Trace .compliant ]

end TrafficSpecWitness.NRS_484B_600_1a
