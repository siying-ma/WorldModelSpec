/-
  Witnesses for NRS_484B_407.

  Geometry (every figure is the witness's own and appears nowhere in the rule):
  - A two-way roadway along the x axis, y ∈ [-5, 25] m, split where a witness needs it into
    roadway regions of different sight distance (90 m < 500 ft = 152.4 m < 300 m, 400 m).
  - Track 1, a motor vehicle (half extents 2 m × 1 m × 0.75 m), observed every second. It
    approaches eastbound along y = 0 at 3 m/s; on a curve it yaws 2 deg/s following the road.
    From the instant `a` (its heading then east) it turns left at 18 deg/s for 10 s, its centre
    moving on a ~10 m-radius half circle to (xa, 20), then drives west at 3 m/s.
    The windowed heading change enters the 135 deg band 7 or 8 s into the turn (the recognition).
  - Headings are written as direction vectors (not unit length) monotone in the angle: each
    observation with a non-zero yaw rate has a heading different from the observation before.
  - Curvature 0.01 1/m on a curve (> 0.001 1/m), 0 on a straight stretch.
  - Crests are rectangular regions: across the roadway (s4_outside), far down the road (idle),
    or 167 m north of the approach line (occasion_s4), so that the body comes within 150 m of it
    only from 7 s into the turn (148.8 m), not 6 s into it (151.8 m).
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_407
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_407

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A direction vector for a heading angle θ (deg, left positive from east), θ ∈ [-90, 180]:
    distinct angles give distinct directions, in the same order. -/
def dirOf (θ : Int) : Vec :=
  if θ ≤ 90 then (Units.ratio (90 - (θ.natAbs : Int)) 90, Units.ratio θ 90)
  else (Units.ratio (90 - θ) 90, Units.ratio (180 - θ) 90)

/-- The centre's offsets during the turn, by second j = 0 … 10 (x in m, y in half metres). -/
def turnX : List Int := [0, 3, 6, 8, 10, 10, 10, 8, 6, 3, 0]
def turnY2 : List Int := [0, 1, 4, 8, 14, 20, 26, 32, 36, 39, 40]

def curve : Q := Units.ratio 1 100
def straight : Q := Units.perMetre 0

/-- Track 1 at a position, heading angle, yaw rate (deg/s) and road curvature. -/
def vehicle (pos : Vec) (θ ω : Int) (curv : Option Q) : RoadUser :=
  let u := Build.user 1 [.motorVehicle] pos (dirOf θ) (Units.metresPerSecond 3) (m 2, m 1, cm 75)
  { u with roadCurvature := curv, kin := { u.kin with yawRate := some (Units.degrees ω) } }

/-- Position, heading angle and yaw rate at second k: the approach up to `a` (angle and yaw from
    `pre`, the angle 0 at `a`), the turn over the next 10 s, then westbound. With `a ≥ n` no turn. -/
def motion (a : Nat) (xa : Int) (pre : Nat → Int × Int) (k : Nat) : Vec × Int × Int :=
  if k ≤ a then
    let (θ, ω) := pre k
    ((m (xa - 3 * ((a : Int) - (k : Int))), m 0), θ, ω)
  else if k ≤ a + 10 then
    let j := k - a
    ((m (xa + turnX.getD j 0), Units.ratio (turnY2.getD j 0) 2), 18 * (j : Int), 18)
  else
    ((m (xa - 3 * ((k : Int) - (a : Int) - 10)), m 20), 180, 0)

def mkTrace (n a : Nat) (xa : Int) (pre : Nat → Int × Int) (curv : Nat → Q)
    (structs : List Structure) : Trace :=
  Build.trace n 0 (Units.seconds 1) fun k t =>
    let (p, θ, ω) := motion a xa pre k
    Build.scene t (some 1) [vehicle p θ ω (some (curv k))] structs []

/-- A roadway region over x ∈ [x0, x1] with a sight distance. -/
def roadway (id : Nat) (x0 x1 : Int) (sight : Option Q) : Structure :=
  { Build.rect id .roadway (m x0) (m (-5)) (m x1) (m 25) with sightDistance := sight }

def crest (id : Nat) (x0 y0 x1 y1 : Int) : Structure :=
  Build.rect id .crest (m x0) (m y0) (m x1) (m y1)

/-- Approaches. -/
def curveApproach (a : Nat) : Nat → Int × Int := fun k => (-2 * ((a : Int) - (k : Int)), 2)
def straightApproach : Nat → Int × Int := fun _ => (0, 0)

/-- `forbid` (violated): s, a vehicle, turns through 180 deg within 15 s on a roadway whose curvature at s is 0.01 1/m; the roadway region s's footprint overlaps carries st.sight_distance 90 m (below 500 ft) throughout the turn. -/
def forbidTrace : Trace :=
  mkTrace 28 12 500 (curveApproach 12) (fun _ => curve) [roadway 10 (-1000) 2000 (some (m 90))]

/-- `permit` (compliant): s drives along the same curve on a roadway region with st.sight_distance 90 m and kin.yaw_rate following the road only; no turn to the opposite direction is recognized. -/
def permitTrace : Trace :=
  mkTrace 30 30 500 (fun k => (-60 + 2 * (k : Int), 2)) (fun _ => curve)
    [roadway 10 (-1000) 2000 (some (m 90))]

/-- `idle` (not_applicable): s makes the same reversal on a straight roadway (curvature 0) far from any crest, the roadway region it occupies carrying st.sight_distance 400 m. -/
def idleTrace : Trace :=
  mkTrace 28 12 500 straightApproach (fun _ => straight)
    [roadway 10 (-1000) 2000 (some (m 400)), crest 20 1500 (-5) 1510 25]

/-- `blind` (unknown): s reverses direction on a curve (curvature 0.01 1/m) on a roadway region whose st.sight_distance is not observed. -/
def blindTrace : Trace :=
  mkTrace 28 12 500 (curveApproach 12) (fun _ => curve) [roadway 10 (-1000) 2000 none]

/-- `occasion_s3` (violated): The roadway region s occupies carries st.sight_distance 90 m throughout; the roadway curvature at s exceeds the resolution only during the second half of the turn, the turn having begun on a straight stretch. -/
def occasion_s3Trace : Trace :=
  mkTrace 28 12 500 straightApproach (fun k => if k ≥ 17 then curve else straight)
    [roadway 10 (-1000) 2000 (some (m 90))]

/-- `occasion_s3_outside` (not_applicable): s travels through a curve, leaves it onto a straight stretch far from any crest, and only then makes the turn on a roadway region with st.sight_distance 90 m: the curve held only before the turn began. (Curve for the first 5 s, straight from 6 s, turn from 30 s; the witness speaks from 30 s on.) -/
def occasion_s3_outsideTrace : Trace :=
  mkTrace 46 30 500 (fun k => if k ≤ 5 then (-10 + 2 * (k : Int), 2) else (0, 0))
    (fun k => if k ≤ 5 then curve else straight)
    [roadway 10 (-1000) 2000 (some (m 90))]

/-- `occasion_s4` (violated): Straight roadway whose region s occupies carries st.sight_distance 90 m throughout; s's body comes within the crest reach only during the last part of the turn. -/
def occasion_s4Trace : Trace :=
  mkTrace 28 12 500 straightApproach (fun _ => straight)
    [roadway 10 (-1000) 2000 (some (m 90)), crest 20 450 167 560 177]

/-- `occasion_s4_outside` (not_applicable): s passes near a crest, moves beyond the crest reach on a straight stretch, then turns on a roadway region with st.sight_distance 90 m. (Crest across the roadway at x 100–110 m, passed at about 15 s; the turn at x 300 m, its body more than 185 m from the crest.) -/
def occasion_s4_outsideTrace : Trace :=
  mkTrace 96 80 300 straightApproach (fun _ => straight)
    [roadway 10 (-1000) 2000 (some (m 90)), crest 20 100 (-5) 110 25]

/-- `occasion_s5` (violated): On a curve throughout the turn; s's footprint overlaps a roadway region with st.sight_distance below 500 ft only during the middle part of the turn, and otherwise only a roadway region with st.sight_distance 300 m. (The 90 m region begins at x 509 m: the body reaches it 3 to 7 s into the turn.) -/
def occasion_s5Trace : Trace :=
  mkTrace 28 12 500 (curveApproach 12) (fun _ => curve)
    [roadway 10 (-1000) 509 (some (m 300)), roadway 11 509 540 (some (m 90)),
     roadway 12 540 2000 (some (m 300))]

/-- `occasion_s5_outside` (not_applicable): On a curve; s overlapped a roadway region with st.sight_distance below 500 ft before the turn began, and at every observation of the turn overlaps only a roadway region with st.sight_distance 300 m. (The 90 m region spans x 350–420 m, left at 14 s; the turn from 40 s, the witness speaking from 40 s on.) -/
def occasion_s5_outsideTrace : Trace :=
  mkTrace 56 40 500 (curveApproach 40) (fun _ => curve)
    [roadway 10 (-1000) 350 (some (m 300)), roadway 11 350 420 (some (m 90)),
     roadway 12 420 2000 (some (m 300))]

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "")
    (window : Option (Timestamp × Timestamp) := none) : Scenario :=
  { name := name
    rule := "NRS_484B_407"
    trace := τ
    reading := {}          -- ignored by the gate: the run's reading is substituted
    manifest := Build.manifest absent
    grounding := [("s", 1)]
    expected := expected
    window := window
    boundary := boundary }

def scenarios : List Scenario :=
  [ witness "forbid" forbidTrace .violated
  , witness "permit" permitTrace .compliant
  , witness "idle" idleTrace .notApplicable
  , witness "blind" blindTrace (.unknown []) ["st.sight_distance"]
  , witness "occasion_s3" occasion_s3Trace .violated
  , witness "occasion_s3_outside" occasion_s3_outsideTrace .notApplicable
      (window := some (30000, 45000))
  , witness "occasion_s4" occasion_s4Trace .violated
  , witness "occasion_s4_outside" occasion_s4_outsideTrace .notApplicable
  , witness "occasion_s5" occasion_s5Trace .violated
  , witness "occasion_s5_outside" occasion_s5_outsideTrace .notApplicable
      (window := some (40000, 55000)) ]

end TrafficSpecWitness.NRS_484B_407
