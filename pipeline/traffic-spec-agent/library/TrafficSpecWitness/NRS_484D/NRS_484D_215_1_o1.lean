/-
  Witnesses for NRS_484D_215_1_o1.

  Geometry: a highway region 100 spanning x ∈ [-500, 500], y ∈ [-20, 20]; on it (st.on_way) the
  roadway 101 (y ∈ [-7, 7]) and the shoulder 102 (y ∈ [7, 10]). The subject s (track 1, a motor
  vehicle, half extents 2.4 × 0.9 × 0.75 m) drives east in the roadway at y = -3.5 (on the shoulder
  at y = 8.5 in branch_8), three instants one second apart, its position advancing with its speed.
  Every scene states darkness, visibility, wet road and ice; visibility is 1000 m (clear) except in
  the fog scene (100 m).

  Speeds against the reading (t_pr 1.5 s; dry 4.5, wet 3.4, ice 1.5 m/s²; low-beam reach 75 m):
    30 m/s dry: 45 + 100 = 145 m  > 75 (low beam violates)
    10 m/s dry: 15 + 11.1 = 26.1 m < 75 (low beam complies)
    19 m/s wet: 28.5 + 53.1 = 81.6 m > 75 (dry would be 68.6 m < 75)
    15 m/s ice: 22.5 + 75 = 97.5 m > 75 (dry would be 47.5 m < 75)
  The oncoming vehicle of branch_2 (track 2) drives west at y = 3.5, 140 m ahead of s at the first
  instant, closing to 30 m: always within 500 ft (152.4 m). Every figure here is the witness's own.
-/
import TrafficSpec.Rules.NRS_484D.NRS_484D_215_1_o1
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484D_215_1_o1

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

def highway : Structure := Build.rect 100 .highway (m (-500)) (m (-20)) (m 500) (m 20)
def roadway : Structure :=
  { Build.rect 101 .roadway (m (-500)) (m (-7)) (m 500) (m 7) with ways := some [100] }
def shoulder : Structure :=
  { Build.rect 102 .shoulder (m (-500)) (m 7) (m 500) (m 10) with ways := some [100] }
def structures : List Structure := [highway, roadway, shoulder]

def env (dark : Option Bool) (vis : Int) (wet ice : Bool) : Env :=
  { darkness := dark, visibility := some (m vis), wetRoad := some wet, iceOrSnow := some ice }

/-- The subject at instant `k`, driving east at `v` m/s in the lane at `y`. -/
def subj (k : Nat) (v : Int) (y : Q) (lamp : HeadlampState) : RoadUser :=
  Build.withSignals
    (Build.user 1 [.motorVehicle] (m (-100 + v * k), y) Build.east (Units.metresPerSecond v)
      (cm 240, cm 90, cm 75))
    (fun g => { g with headlamp := some lamp })

def onRoadway : Q := cm (-350)
def onShoulder : Q := cm 850

/-- A one-subject scene trace. -/
def simple (v : Int) (y : Q) (lamp : HeadlampState) (e : Env) (devs : List Device := []) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subj k v y lamp] structures devs (env := e)

/-- `forbid` (violated): Night (env.darkness true), dry surface: s, a motor vehicle, travels on the roadway of a highway at a speed whose stopping distance exceeds p.headlamp_sight_distance, with sig.headlamp at low_beam; no vehicle is oncoming. -/
def forbidTrace : Trace := simple 30 onRoadway .lowBeam (env (some true) 1000 false false)

/-- `permit` (compliant): The same night scene with sig.headlamp at high_beam. -/
def permitTrace : Trace := simple 30 onRoadway .highBeam (env (some true) 1000 false false)

/-- `idle` (not_applicable): Daylight (env.darkness false), env.visibility above the borrowed 1,000 feet, no lamps_on sign: s travels on the roadway at highway speed with its headlamps off. -/
def idleTrace : Trace := simple 30 onRoadway .off (env (some false) 1000 false false)

/-- `blind` (unknown): env.darkness is not observed, env.visibility is clear and no lamps_on sign is present; s travels at highway speed with sig.headlamp at low_beam. -/
def blindTrace : Trace := simple 30 onRoadway .lowBeam (env none 1000 false false)

/-- `branch_1` (compliant): Night, dry surface: s travels slowly, its stopping distance well within p.headlamp_sight_distance, with sig.headlamp at low_beam. -/
def branch_1Trace : Trace := simple 10 onRoadway .lowBeam (env (some true) 1000 false false)

/-- `branch_2` (not_applicable): Night: a vehicle oncoming to s (rel.oncoming) lies within the literal 500 feet of it, so NRS_484D_215_1_o2 applies; s travels at highway speed with sig.headlamp at low_beam. -/
def branch_2Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1)
      [ subj k 30 onRoadway .lowBeam
      , Build.withSignals
          (Build.user 2 [.motorVehicle] (m (40 - 25 * k), cm 350) Build.west
            (Units.metresPerSecond 25) (cm 240, cm 90, cm 75))
          (fun g => { g with headlamp := some .lowBeam }) ]
      structures [] (env := env (some true) 1000 false false)

/-- `branch_3` (violated): Night: s travels on the roadway with sig.headlamp off and no vehicle oncoming. -/
def branch_3Trace : Trace := simple 30 onRoadway .off (env (some true) 1000 false false)

/-- `branch_4` (violated): Daylight (env.darkness false) but fog: env.visibility below the borrowed 1,000 feet; s travels at highway speed with its headlamps off and no vehicle oncoming. -/
def branch_4Trace : Trace := simple 30 onRoadway .off (env (some false) 100 false false)

/-- `branch_5` (violated): Night, wet road: s at 19 m/s on low beam; its wet stopping distance
    (81.6 m) exceeds the low-beam reach, though the dry one (68.6 m) would not. -/
def branch_5Trace : Trace := simple 19 onRoadway .lowBeam (env (some true) 1000 true false)

/-- `branch_6` (violated): Night, icy road: s at 15 m/s on low beam; its icy stopping distance
    (97.5 m) exceeds the low-beam reach, though the dry one (47.5 m) would not. -/
def branch_6Trace : Trace := simple 15 onRoadway .lowBeam (env (some true) 1000 false true)

/-- The lamps_on sign governing the roadway, its legend read with no restriction. -/
def lampsOnSign : Device :=
  { Build.sign 1 .regulatorySign [101] with code := some .lampsOn, conditions := some {} }

/-- `branch_7` (violated): Daylight, clear visibility, but a lamps_on sign governs the roadway s
    drives in: s at highway speed with its headlamps off. -/
def branch_7Trace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) [subj k 30 onRoadway .off] structures [lampsOnSign]
      (env := { env (some false) 1000 false false with
                civilTime := some { year := 2026, month := 6, day := 10, weekday := 2,
                                    minuteOfDay := 720 } })

/-- `branch_8` (violated): Night: s drives on the shoulder of the highway at highway speed on
    low beam. -/
def branch_8Trace : Trace := simple 30 onShoulder .lowBeam (env (some true) 1000 false false)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484D_215_1_o1"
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
  , witness "blind" blindTrace (.unknown []) ["env.darkness"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .notApplicable
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated
  , witness "branch_7" branch_7Trace .violated
  , witness "branch_8" branch_8Trace .violated ]

end TrafficSpecWitness.NRS_484D_215_1_o1
