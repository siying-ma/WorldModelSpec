/-
  Witnesses for LVMC_11_40_130.

  Geometry: one roadway (region 10), a rectangle 500 m long east–west and 10 m wide
  (x 0…500, y −5…5). The subject (track 1) rides east along y = 0 from x = 50, moving `speed` m per
  second over three observations 1 s apart; its half-extent is 1 m × 0.3 m × 1 m, so its footprint
  lies within the roadway and it occupies it (occupancy derived from the polygons). The roadway
  carries the scene's sight distance; the environment the surface and the visibility; the user its
  road curvature.

  Against the run's reading (t_pr 2.5 s; a dry 4.9, wet 2.4, ice 1.0 m/s²; lateral 2.6 m/s²),
  stopping distance d = v·t_pr + v²/(2a):
    forbid   v 10, dry: d ≈ 35.2 m > sight 20 m (visibility 1000 m, straight).
    permit   v 3, dry: d ≈ 8.4 m ≤ sight 200 m, visibility 1000 m, straight.
    idle     an electric scooter at 10 m/s on the forbid road: not a bicycle.
    blind    v 5, dry: d ≈ 15.1 m ≤ visibility 1000 m, straight; sight distance masked.
    branch_1 v 6, sight 25 m: dry d ≈ 18.7 m would fit; icy d = 33 m exceeds it.
    branch_2 v 8, dry, sight 200 m, fog: visibility 15 m < d ≈ 26.5 m.
    branch_3 v 8, wet, sight 30 m: dry d ≈ 26.5 m would fit; wet d ≈ 33.3 m exceeds it.
    branch_4 v 6, dry, sight 200 m, bend of curvature 1/10 m: v²κ = 3.6 > 2.6 m/s².
  Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.LVMC_11.LVMC_11_40_130
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.LVMC_11_40_130

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A dry, clear environment with the given visibility. -/
def envOf (wet ice : Bool) (visibility : Q) : Env :=
  { wetRoad := some wet, iceOrSnow := some ice, visibility := some visibility }

/-- The roadway with its sight distance. -/
def roadway (sight : Q) : Structure :=
  { Build.rect 10 .roadway (m 0) (m (-5)) (m 500) (m 5) with sightDistance := some sight }

/-- The common scene generator: the subject of the given classes rides east at `v` m/s. -/
def rideTrace (classes : List RoadUserClass) (v : Int) (sight : Q) (env : Env)
    (curvature : Q := Q.zero) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    let u := Build.user 1 classes (m (50 + v * (k : Int)), m 0) Build.east
      (Units.metresPerSecond v) (m 1, cm 30, m 1)
    Build.scene t (some 1)
      [ { u with roadCurvature := some curvature } ]
      [ roadway sight ]
      []
      (env := env)

/-- `forbid` (violated): A bicycle rides fast toward a crest whose sight distance is shorter than its reaction and braking distance on a dry surface. -/
def forbidTrace : Trace := rideTrace [.bicycle] 10 (m 20) (envOf false false (m 1000))

/-- `permit` (compliant): A bicycle rides slowly on a straight dry road with long sight distance and clear air. -/
def permitTrace : Trace := rideTrace [.bicycle] 3 (m 200) (envOf false false (m 1000))

/-- `idle` (not_applicable): An electric scooter rides fast on the same road; it is not a bicycle. -/
def idleTrace : Trace := rideTrace [.electricScooter] 10 (m 20) (envOf false false (m 1000))

/-- `blind` (unknown): A bicycle rides at moderate speed but the sight distance at its place is not observed, so the stopping bound cannot be decided. -/
def blindTrace : Trace := rideTrace [.bicycle] 5 (m 20) (envOf false false (m 1000))

/-- `branch_1` (violated): A bicycle rides at a speed whose stopping distance fits the sight distance on a dry surface, but the road is icy, and the icy deceleration makes the stopping distance exceed it. -/
def branch_1Trace : Trace := rideTrace [.bicycle] 6 (m 25) (envOf false true (m 1000))

/-- `branch_2` (violated): A bicycle rides on a dry road with long sight distance into fog whose visibility is shorter than its stopping distance. -/
def branch_2Trace : Trace := rideTrace [.bicycle] 8 (m 200) (envOf false false (m 15))

/-- `branch_3` (violated): A bicycle whose dry stopping distance fits the sight distance rides on a wet road, where the wet deceleration makes it exceed it. -/
def branch_3Trace : Trace := rideTrace [.bicycle] 8 (m 30) (envOf true false (m 1000))

/-- `branch_4` (violated): A bicycle with ample sight distance takes a tight bend too fast for the lateral acceleration limit. -/
def branch_4Trace : Trace :=
  rideTrace [.bicycle] 6 (m 200) (envOf false false (m 1000)) (Units.ratio 1 10)

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "LVMC_11_40_130"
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
  , witness "blind" blindTrace (.unknown []) ["st.sight_distance"]
  , witness "branch_1" branch_1Trace .violated
  , witness "branch_2" branch_2Trace .violated
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated ]

end TrafficSpecWitness.LVMC_11_40_130
