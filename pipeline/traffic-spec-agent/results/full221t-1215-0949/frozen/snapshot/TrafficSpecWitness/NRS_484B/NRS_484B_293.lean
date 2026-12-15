/-
  Witnesses for NRS_484B_293.

  Geometry: a crosswalk (region 10) spans x ∈ [−3, 3] m, y ∈ [−6, 6] m, its reference point at the
  origin. The pedestrian s (track 1, half-extent 0.25 × 0.30 × 0.90 m) walks north at 1.4 m/s from
  y = −2 m, three observations one second apart, so east (+x) is its right. At x = −1.5 m the
  reference point lies 1.5 m to its right (left half); at x = +1.5 m 1.5 m to its left (right half).
  Another pedestrian (track 2) walks abreast; an obstruction (region 20, a barrier) is a strip
  parallel to s's path. Every figure here is the witness's own and appears nowhere in the rule.
-/
import TrafficSpec.Rules.NRS_484B.NRS_484B_293
import TrafficSpec.Core.Evidence.Builders

namespace TrafficSpecWitness.NRS_484B_293

open TrafficSpec

def m (n : Int) : Q := Units.metres n
def cm (n : Int) : Q := Units.centimetres n

-- Binders ↦ tracks: s ↦ 1

/-- A pedestrian heading north at `x`, at observation `k`, walking at `speedCm` cm/s from y = −2 m. -/
def ped (track : TrackId) (x : Q) (k : Nat) (speedCm : Int) : RoadUser :=
  Build.user track [.pedestrian] (x, cm (-200 + speedCm * (Int.ofNat k))) Build.north (cm speedCm)
    (cm 25, cm 30, cm 90)

/-- The crosswalk with its reference point at the origin. -/
def crosswalk : Structure :=
  { Build.rect 10 .crosswalk (m (-3)) (m (-6)) (m 3) (m 6) with
      position := some (Q.zero, Q.zero), marked := some true }

/-- A barrier strip from x0 to x1 along s's path. -/
def barrier (x0 x1 : Q) : Structure :=
  { Build.rect 20 .obstruction x0 (m (-3)) x1 (m 3) with obstructionKind := some .barrier }

/-- s alone on the crosswalk at `x`, with the other users and structures given. -/
def walkTrace (x : Q) (others : Nat → List RoadUser) (extra : List Structure) : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun k t =>
    Build.scene t (some 1) (ped 1 x k 140 :: others k) (crosswalk :: extra) []

/-- `forbid` (violated): s walks at 1.4 m/s across crosswalk c with c's reference point 1.5 m to its right; no other road user or obstruction is in the scene. -/
def forbidTrace : Trace := walkTrace (cm (-150)) (fun _ => []) []

/-- `permit` (compliant): s walks across c with c's reference point 1.5 m to its left. -/
def permitTrace : Trace := walkTrace (cm 150) (fun _ => []) []

/-- `idle` (not_applicable): s stands at rest on c on its left half. -/
def idleTrace : Trace :=
  Build.trace 3 0 (Units.seconds 1) fun _k t =>
    Build.scene t (some 1) [ped 1 (cm (-150)) 0 0] [crosswalk] []

/-- `blind` (unknown): As forbid, but the crosswalk's reference point and boundary are not recorded. -/
def blindTrace : Trace := forbidTrace   -- the manifest masks st.region_geometry

/-- `branch_1` (compliant): s walks on the left half of c because another pedestrian walks abreast on its right with 0.4 m between their bodies. -/
def branch_1Trace : Trace := walkTrace (cm (-150)) (fun k => [ped 2 (cm (-50)) k 140]) []

/-- `branch_2` (compliant): s walks on the left half of c beside a barrier 0.3 m to the right of its body. -/
def branch_2Trace : Trace := walkTrace (cm (-150)) (fun _ => []) [barrier (cm (-90)) (cm (-70))]

/-- `branch_3` (violated): s walks on the left half of c; another pedestrian walks abreast on its left, 0.4 m away. -/
def branch_3Trace : Trace := walkTrace (cm (-150)) (fun k => [ped 2 (cm (-250)) k 140]) []

/-- `branch_4` (violated): s walks on the left half of c; a barrier lies to its right, 2 m from its body. -/
def branch_4Trace : Trace := walkTrace (cm (-150)) (fun _ => []) [barrier (cm 80) (cm 100)]

/-- `branch_5` (violated): s walks on the left half of c; a barrier lies to its left, 0.4 m from its body. -/
def branch_5Trace : Trace := walkTrace (cm (-150)) (fun _ => []) [barrier (cm (-240)) (cm (-220))]

/-- `branch_6` (violated): s walks on the left half of c; another pedestrian walks abreast on its right, 1.9 m away. -/
def branch_6Trace : Trace := walkTrace (cm (-150)) (fun k => [ped 2 (cm 100) k 140]) []

def witness (name : String) (τ : Trace) (expected : Verdict)
    (absent : List String := []) (boundary : String := "") : Scenario :=
  { name := name
    rule := "NRS_484B_293"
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
  , witness "blind" blindTrace (.unknown []) ["st.region_geometry"]
  , witness "branch_1" branch_1Trace .compliant
  , witness "branch_2" branch_2Trace .compliant
  , witness "branch_3" branch_3Trace .violated
  , witness "branch_4" branch_4Trace .violated
  , witness "branch_5" branch_5Trace .violated
  , witness "branch_6" branch_6Trace .violated ]

end TrafficSpecWitness.NRS_484B_293
